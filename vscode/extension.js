// m2m — поддержка языка model-to-model transformation для Visual Studio Code.
// Реализация на чистом JavaScript (без сборки и без зависимостей).
'use strict';

const vscode = require('vscode');

// Язык, которому соответствует расширение (см. contributes.languages в package.json).
const LANGUAGE = 'm2m';
// Раздел настроек расширения (см. contributes.configuration в package.json).
const CONFIG_SECTION = 'm2m';

// --- Регулярные выражения грамматики строк ---------------------------------

// Имя ключа/модели/класса: буква/подчёркивание, далее буквы, цифры, '.', '-'.
const NAME = '[A-Za-z_][\\w.\\-]*';

// key: value | key ?= value | key <- value | key = value | key:scope = value
// key может начинаться с опционального '?' (напр. '?cdrom:proc'),
// scope может содержать generic- и bracket-суффиксы (':iter<LIFO>',
// ':[component]', ':binary,executable').
// op := '?=' | '<-' | '=>' | ':=' | ':' | '='
const LINE_RE = new RegExp(
  '^(\\s*)(\\??)(' +
    NAME +
    ')(?:\\s*:([^\\s:]+))?\\s*(\\?=|<-|=>|:=|:|=)\\s*(.*)$'
);

// Объявление функции: fn name => type | def name => type
const FN_RE = new RegExp('^(\\s*)(fn|def)\\s+(' + NAME + ')\\s*(=>)\\s*(.*)$');

// Заголовок блока с фигурной скобкой: name { (напр. 'task {', 'unit/suffix {')
const BRACE_RE = new RegExp('^(\\s*)(\\??)([A-Za-z_][\\w.\\-/]*)\\s*(\\{)\\s*$');

// --- Метаданные известных ключей (автодополнение и hover) -------------------

const KEYWORDS = {
  model: {
    detail: 'model <name>',
    docs: 'Имя модели/метамодели. Обязательная первая строка файла `.m`.',
    sample: 'model: meta',
    snippet: 'model: ${1:name}',
  },
  description: {
    detail: 'description <text>',
    docs: 'Текстовое описание модели (используется в hover и документации).',
    sample: "description: 'm2m system implemented in itself'",
    snippet: 'description: ${1:text}',
  },
  version: {
    detail: 'version <semver>',
    docs: 'Версия модели в формате semver.',
    sample: 'version: 0.0.1',
    snippet: 'version: ${1:0.0.1}',
  },
  use: {
    detail: 'use <model>',
    docs: 'Подключение модели/метамодели по имени (зависимость).',
    sample: 'use: generic',
    snippet: 'use: ${1:generic}',
  },
  import: {
    detail: 'import <model>',
    docs: 'Импорт модели по имени.',
    sample: 'import: meta',
    snippet: 'import: ${1:meta}',
  },
  include: {
    detail: 'include <path>',
    docs: 'Включение внешнего `.m` файла по пути.',
    sample: "include: 'lib/base.m'",
    snippet: "include: ${1:'lib/base.m'}",
  },
  extends: {
    detail: 'extends <model>',
    docs: 'Наследование модели/метамодели от другой модели.',
    sample: 'extends: base',
    snippet: 'extends: ${1:base}',
  },
  fn: {
    detail: 'fn <name> => <type>',
    docs: 'Объявление функции модели.',
    sample: 'fn string.lower => string',
    snippet: 'fn ${1:name} => ${2:string}',
  },
  def: {
    detail: "def: 'fn' id args:tuple '=>' type",
    docs: 'Правило-определение синтаксической формы функции.',
    sample: "def: 'fn' id args:tuple '=>' type",
  },
  global: {
    detail: '<name>:global = <value>',
    docs: 'Присваивание значения в глобальной области видимости.',
    sample: "AUTHOR:global = 'Dmitry Ponyatov'",
    snippet: '${1:NAME}:global = ${2:value}',
  },
  // Константы значений
  true: { detail: 'true', docs: 'Логическая истина.', sample: 'enabled: true' },
  false: { detail: 'false', docs: 'Логическая ложь.', sample: 'enabled: false' },
  null: { detail: 'null', docs: 'Пустое значение.', sample: 'default: null' },
  none: { detail: 'none', docs: 'Пустое значение (альтернативная форма).', sample: 'value: none' },
  nil: { detail: 'nil', docs: 'Пустое значение (альтернативная форма).', sample: 'value: nil' },
};

// Встроенные типы данных для автодополнения значений `type:` и `fn ... =>`.
// Синхронизировано с типами, объявленными в библиотеке моделей lib/*.m
// (lib/generic/type.m, number.m, string.m, container.m, fs.m, var.m).
const BUILTIN_TYPES = [
  'any',
  'binary',
  'bool',
  'callable',
  'collection',
  'dir',
  'executable',
  'file',
  'float',
  'fn',
  'hash',
  'id',
  'int',
  'iter',
  'list',
  'map',
  'nil',
  'none',
  'number',
  'path',
  'pqueue',
  'queue',
  'regex',
  'scalar',
  'size',
  'stack',
  'string',
  'text',
  'tree',
  'tuple',
  'unit',
  'vector',
];

// --- Парсер строк ----------------------------------------------------------

// Удаляет строчный комментарий `//`, не затрагивая содержимое строк.
function stripComment(line) {
  let inString = null;
  let out = '';
  for (let i = 0; i < line.length; i++) {
    const ch = line[i];
    if (inString) {
      out += ch;
      if (ch === '\\') {
        out += line[i + 1] || '';
        i++;
      } else if (ch === inString) {
        inString = null;
      }
    } else if (ch === '"' || ch === "'") {
      inString = ch;
      out += ch;
    } else if (ch === '/' && line[i + 1] === '/') {
      break;
    } else {
      out += ch;
    }
  }
  return out;
}

// Разбирает одну строку модели в структуру {indent, name, scope, op, value, ...}.
function parseLine(raw) {
  const code = stripComment(raw);

  const fn = FN_RE.exec(code);
  if (fn) {
    return {
      isFn: true,
      keyword: fn[2],
      indent: fn[1].length,
      name: fn[3],
      nameStart: code.indexOf(fn[3], fn[1].length),
      op: fn[4],
      value: fn[5].trim(),
    };
  }

  const br = BRACE_RE.exec(code);
  if (br) {
    return {
      isFn: false,
      isBlock: true,
      optional: br[2] === '?',
      indent: br[1].length,
      name: br[3],
      nameStart: br[1].length + br[2].length,
      scope: null,
      op: '{',
      value: '',
    };
  }

  const m = LINE_RE.exec(code);
  if (!m) {
    return {
      unrecognized: true,
      indent: (raw.match(/^\s*/) || [''])[0].length,
    };
  }

  return {
    isFn: false,
    optional: m[2] === '?',
    indent: m[1].length,
    name: m[3],
    nameStart: m[1].length + m[2].length,
    scope: m[4] || null,
    op: m[5],
    value: m[6].trim(),
  };
}

// --- Индекс моделей рабочей области ---------------------------------------

// Map: имя модели -> {name, uri, description}
let index = new Map();
let refreshTimer = null;

async function refreshIndex() {
  const map = new Map();
  let uris = [];
  try {
    uris = await vscode.workspace.findFiles(
      '**/*.m',
      '**/{node_modules,.git,tmp,bin}/**',
      3000
    );
  } catch (e) {
    uris = [];
  }

  for (const uri of uris) {
    try {
      const doc = await vscode.workspace.openTextDocument(uri);
      const text = doc.getText();
      const m = /^\s*model\s*:\s*([A-Za-z_][\w.\-]*)/m.exec(text);
      if (!m) {
        continue;
      }
      const d = /^\s*description\s*:\s*(.+)$/m.exec(text);
      map.set(m[1], {
        name: m[1],
        uri,
        description: d ? d[1].trim().replace(/^['"]|['"]$/g, '') : '',
      });
    } catch (e) {
      // файл недоступен — пропускаем
    }
  }

  index = map;
}

function scheduleRefresh() {
  if (refreshTimer) {
    clearTimeout(refreshTimer);
  }
  refreshTimer = setTimeout(async () => {
    await refreshIndex();
    revalidateAll();
  }, 400);
}

// --- Настройки -------------------------------------------------------------

function getConfig() {
  const c = vscode.workspace.getConfiguration(CONFIG_SECTION);
  return {
    enable: c.get('diagnostics.enable', true),
    strict: c.get('diagnostics.strict', false),
    unresolvedModels: c.get('diagnostics.unresolvedModels', true),
    modelNameMatchesFile: c.get('diagnostics.modelNameMatchesFile', false),
  };
}

// --- Автодополнение --------------------------------------------------------

function keywordItems() {
  return Object.keys(KEYWORDS).map((key) => {
    const info = KEYWORDS[key];
    const item = new vscode.CompletionItem(
      key,
      info.snippet
        ? vscode.CompletionItemKind.Snippet
        : vscode.CompletionItemKind.Keyword
    );
    item.detail = info.detail;
    item.documentation = new vscode.MarkdownString(info.docs);
    item.insertText = info.snippet
      ? new vscode.SnippetString(info.snippet)
      : `${key}: `;
    item.filterText = key;
    return item;
  });
}

function modelItems(prefix) {
  const items = [];
  for (const [name, info] of index) {
    if (prefix && !name.startsWith(prefix)) {
      continue;
    }
    const item = new vscode.CompletionItem(name, vscode.CompletionItemKind.Module);
    item.detail = info.description || 'model';
    item.documentation = new vscode.MarkdownString(info.description || '');
    item.filterText = name;
    items.push(item);
  }
  return items;
}

function typeItems(prefix) {
  return BUILTIN_TYPES.filter((t) => !prefix || t.startsWith(prefix)).map((t) => {
    const item = new vscode.CompletionItem(t, vscode.CompletionItemKind.TypeParameter);
    item.detail = 'builtin type';
    item.filterText = t;
    return item;
  });
}

function provideCompletionItems(document, position) {
  const before = document
    .lineAt(position.line)
    .text.slice(0, position.character);

  // Значение директив подключения моделей: use/import/extends/include.
  const modelCtx = /^\s*(use|import|extends|include)\s*:\s*([\w.\-/]*)$/.exec(
    before
  );
  if (modelCtx) {
    return modelItems(modelCtx[2]);
  }

  // Значение типа: type: <T> или fn ... => <T>.
  const typeCtx =
    /^\s*type\s*:\s*([\w.\-]*)$/.exec(before) ||
    /=>\s*([\w.\-]*)$/.exec(before);
  if (typeCtx) {
    return typeItems(typeCtx[1] || '');
  }

  // Ключи в начале строки (до двоеточия).
  if (!/:/.test(before)) {
    return keywordItems();
  }

  return undefined;
}

// --- Hover-подсказки -------------------------------------------------------

function provideHover(document, position) {
  const range = document.getWordRangeAtPosition(
    position,
    /[A-Za-z_][\w.\-]*/
  );
  if (!range) {
    return undefined;
  }

  const word = document.getText(range);
  const line = document.lineAt(position.line).text;
  const info = KEYWORDS[word];

  if (info) {
    const md = new vscode.MarkdownString();
    md.appendCodeblock(info.detail, LANGUAGE);
    md.appendMarkdown(`\n\n${info.docs}\n\n`);
    if (info.sample) {
      md.appendMarkdown('Пример:\n');
      md.appendCodeblock(info.sample, LANGUAGE);
    }
    return new vscode.Hover(md, range);
  }

  // Ссылка на модель (use/import/extends) — показываем описание из workspace.
  const refCtx = /^\s*(use|import|extends)\s*:/.test(line);
  const model = index.get(word);
  if (model && refCtx) {
    const md = new vscode.MarkdownString();
    md.appendMarkdown(`**${model.name}** — модель\n\n`);
    if (model.description) {
      md.appendMarkdown(`${model.description}\n\n`);
    }
    md.appendMarkdown(`\`${vscode.workspace.asRelativePath(model.uri)}\``);
    return new vscode.Hover(md, range);
  }

  return undefined;
}

// --- Структура документа ---------------------------------------------------

function symbolKind(p) {
  if (p.isFn) {
    return vscode.SymbolKind.Function;
  }
  if (p.op === '{') {
    return vscode.SymbolKind.Object;
  }
  if (p.op === ':' || p.op === ':=') {
    if (p.name === 'model') {
      return vscode.SymbolKind.Module;
    }
    if (['use', 'import', 'include', 'extends'].includes(p.name)) {
      return vscode.SymbolKind.Interface;
    }
    if (p.value === '') {
      return vscode.SymbolKind.Object;
    }
    return vscode.SymbolKind.Field;
  }
  if (p.op === '=' || p.op === '?=' || p.op === '<-') {
    return vscode.SymbolKind.Variable;
  }
  if (p.op === '=>') {
    return vscode.SymbolKind.Function;
  }
  return vscode.SymbolKind.Field;
}

function buildSymbolTree(document) {
  const roots = [];
  const stack = [];

  for (let i = 0; i < document.lineCount; i++) {
    const p = parseLine(document.lineAt(i).text);
    if (p.unrecognized || !p.name) {
      continue;
    }

    const node = {
      name: p.name,
      detail: p.isFn ? `fn => ${p.value}` : `${p.op}${p.value ? ' ' + p.value : ''}`,
      kind: symbolKind(p),
      line: i,
      start: p.nameStart,
      nameLen: p.name.length,
      indent: p.indent,
      endLine: i,
      children: [],
    };

    while (stack.length && stack[stack.length - 1].indent >= p.indent) {
      stack.pop();
    }
    if (stack.length) {
      stack[stack.length - 1].children.push(node);
    } else {
      roots.push(node);
    }
    stack.push(node);
  }

  return roots;
}

function finalizeSymbols(node) {
  let end = node.line;
  for (const child of node.children) {
    end = Math.max(end, finalizeSymbols(child));
  }
  node.endLine = end;
  return end;
}

function toDocumentSymbol(document, node) {
  const endLineText = document.lineAt(node.endLine).text;
  const range = new vscode.Range(node.line, 0, node.endLine, endLineText.length);
  const selectionRange = new vscode.Range(
    node.line,
    node.start,
    node.line,
    node.start + node.nameLen
  );
  const sym = new vscode.DocumentSymbol(
    node.name,
    node.detail,
    node.kind,
    range,
    selectionRange
  );
  sym.children = node.children.map((c) => toDocumentSymbol(document, c));
  return sym;
}

function provideDocumentSymbols(document) {
  const roots = buildSymbolTree(document);
  roots.forEach(finalizeSymbols);
  return roots.map((n) => toDocumentSymbol(document, n));
}

// --- Сворачивание по отступам ---------------------------------------------

function provideFoldingRanges(document) {
  const ranges = [];
  const stack = [];

  for (let i = 0; i < document.lineCount; i++) {
    const raw = document.lineAt(i).text;
    if (raw.trim() === '') {
      continue;
    }
    const indent = (raw.match(/^\s*/) || [''])[0].length;

    while (stack.length && stack[stack.length - 1].indent >= indent) {
      const top = stack.pop();
      if (i - 1 > top.line) {
        ranges.push(new vscode.FoldingRange(top.line, i - 1));
      }
    }
    stack.push({ line: i, indent });
  }

  while (stack.length) {
    const top = stack.pop();
    if (document.lineCount - 1 > top.line) {
      ranges.push(new vscode.FoldingRange(top.line, document.lineCount - 1));
    }
  }

  return ranges;
}

// --- Диагностика -----------------------------------------------------------

let diagnosticCollection;

function makeDiag(document, line, start, end, message, severity, code) {
  const range = new vscode.Range(line, start, line, end);
  const diag = new vscode.Diagnostic(range, message, severity);
  diag.source = 'm2m';
  if (code) {
    diag.code = code;
  }
  return diag;
}

// Проверка парности скобок с учётом строк.
function scanBrackets(document, code, line, stack, diags) {
  const pairs = { ')': '(', ']': '[', '}': '{' };
  let inString = null;

  for (let c = 0; c < code.length; c++) {
    const ch = code[c];
    if (inString) {
      if (ch === '\\') {
        c++;
      } else if (ch === inString) {
        inString = null;
      }
      continue;
    }
    if (ch === '"' || ch === "'") {
      inString = ch;
    } else if (ch === '(' || ch === '[' || ch === '{') {
      stack.push({ ch, line, col: c });
    } else if (ch === ')' || ch === ']' || ch === '}') {
      const top = stack.pop();
      if (!top || top.ch !== pairs[ch]) {
        diags.push(
          makeDiag(
            document,
            line,
            c,
            c + 1,
            `Непарная закрывающая скобка '${ch}'`,
            vscode.DiagnosticSeverity.Error,
            'bracket'
          )
        );
      }
    }
  }
}

function validateDocument(document, modelIndex, cfg) {
  const diags = [];
  const lines = document.getText().split(/\r?\n/);

  const requiredKeys = new Set([
    'model',
    'description',
    'version',
    'use',
    'import',
    'include',
    'extends',
  ]);
  const refKeys = new Set(['use', 'import', 'extends']);

  const seen = new Map();
  const bracketStack = [];
  let firstMeaningful = -1;
  let modelName = null;
  let modelLine = -1;

  for (let i = 0; i < lines.length; i++) {
    const raw = lines[i];
    const code = stripComment(raw);

    if (code.trim() === '') {
      continue;
    }
    if (i === 0 && raw.trimStart().startsWith('#!')) {
      continue;
    }
    if (firstMeaningful === -1) {
      firstMeaningful = i;
    }

    scanBrackets(document, code, i, bracketStack, diags);

    const p = parseLine(raw);

    if (p.unrecognized) {
      if (cfg.strict) {
        diags.push(
          makeDiag(
            document,
            i,
            0,
            raw.length,
            'Нераспознанная конструкция',
            vscode.DiagnosticSeverity.Information,
            'unrecognized'
          )
        );
      }
      continue;
    }

    // fn без '=>'
    if (!p.isFn && /^\s*fn\s/.test(code) && !/=>/.test(code)) {
      diags.push(
        makeDiag(
          document,
          i,
          0,
          raw.length,
          "Объявление 'fn' должно содержать '=>'",
          vscode.DiagnosticSeverity.Error,
          'fn'
        )
      );
    }

    // обязательное значение
    if (!p.isFn && p.op === ':' && requiredKeys.has(p.name) && p.value === '') {
      diags.push(
        makeDiag(
          document,
          i,
          p.nameStart,
          p.nameStart + p.name.length,
          `У ключа '${p.name}' отсутствует значение`,
          vscode.DiagnosticSeverity.Warning,
          'empty'
        )
      );
    }

    if (!p.isFn && p.name === 'model') {
      modelName = p.value.replace(/^['"]|['"]$/g, '');
      modelLine = i;
    }

    // дубликаты на одном уровне
    const dupKey = `${p.indent}::${p.scope || ''}::${p.name}::${p.op}`;
    if (seen.has(dupKey)) {
      diags.push(
        makeDiag(
          document,
          i,
          p.nameStart,
          p.nameStart + p.name.length,
          `Повторное определение '${p.name}' (см. строку ${seen.get(dupKey) + 1})`,
          vscode.DiagnosticSeverity.Warning,
          'duplicate'
        )
      );
    } else {
      seen.set(dupKey, i);
    }

    // неразрешённые ссылки на модели
    if (cfg.unresolvedModels && !p.isFn && refKeys.has(p.name)) {
      const value = p.value.replace(/^['"]|['"]$/g, '');
      if (
        /^[A-Za-z_][\w.\-]*$/.test(value) &&
        modelIndex.size > 0 &&
        !modelIndex.has(value)
      ) {
        diags.push(
          makeDiag(
            document,
            i,
            p.nameStart,
            p.nameStart + p.name.length,
            `Модель '${value}' не найдена в рабочей области`,
            vscode.DiagnosticSeverity.Warning,
            'unresolved'
          )
        );
      }
    }
  }

  // незакрытые скобки
  for (const b of bracketStack) {
    diags.push(
      makeDiag(
        document,
        b.line,
        b.col,
        b.col + 1,
        `Незакрытая скобка '${b.ch}'`,
        vscode.DiagnosticSeverity.Error,
        'bracket'
      )
    );
  }

  // заголовок модели должен быть первой значимой строкой
  if (
    firstMeaningful !== -1 &&
    (modelLine === -1 || modelLine !== firstMeaningful)
  ) {
    diags.push(
      makeDiag(
        document,
        firstMeaningful,
        0,
        lines[firstMeaningful].length,
        "Файл модели должен начинаться со строки 'model: <name>'",
        vscode.DiagnosticSeverity.Warning,
        'model'
      )
    );
  }

  // имя модели и имя файла
  if (cfg.modelNameMatchesFile && modelName) {
    const base = document.uri.path.split('/').pop().replace(/\.m$/, '');
    if (modelName !== base) {
      diags.push(
        makeDiag(
          document,
          modelLine,
          0,
          lines[modelLine].length,
          `Имя модели '${modelName}' не совпадает с именем файла '${base}'`,
          vscode.DiagnosticSeverity.Information,
          'modelname'
        )
      );
    }
  }

  return diags;
}

function validate(document, cfg) {
  if (!cfg.enable) {
    diagnosticCollection.delete(document.uri);
    return;
  }
  diagnosticCollection.set(document.uri, validateDocument(document, index, cfg));
}

function revalidateAll() {
  const cfg = getConfig();
  if (!cfg.enable) {
    diagnosticCollection.clear();
    return;
  }
  for (const doc of vscode.workspace.textDocuments) {
    if (doc.languageId === LANGUAGE) {
      validate(doc, cfg);
    }
  }
}

// --- Активация -------------------------------------------------------------

function activate(context) {
  const selector = { language: LANGUAGE };

  diagnosticCollection = vscode.languages.createDiagnosticCollection('m2m');
  context.subscriptions.push(diagnosticCollection);

  refreshIndex().then(() => revalidateAll());

  context.subscriptions.push(
    vscode.languages.registerCompletionItemProvider(
      selector,
      { provideCompletionItems },
      ':'
    ),
    vscode.languages.registerHoverProvider(selector, { provideHover }),
    vscode.languages.registerDocumentSymbolProvider(selector, {
      provideDocumentSymbols,
    }),
    vscode.languages.registerFoldingRangeProvider(selector, {
      provideFoldingRanges,
    })
  );

  context.subscriptions.push(
    vscode.workspace.onDidOpenTextDocument((doc) => {
      if (doc.languageId === LANGUAGE) {
        validate(doc, getConfig());
      }
    }),
    vscode.workspace.onDidChangeTextDocument((e) => {
      if (e.document.languageId === LANGUAGE) {
        validate(e.document, getConfig());
      }
    }),
    vscode.workspace.onDidSaveTextDocument((doc) => {
      if (doc.languageId === LANGUAGE) {
        scheduleRefresh();
      }
    }),
    vscode.workspace.onDidCloseTextDocument((doc) => {
      diagnosticCollection.delete(doc.uri);
    }),
    vscode.workspace.onDidChangeConfiguration((e) => {
      if (e.affectsConfiguration(CONFIG_SECTION)) {
        scheduleRefresh();
      }
    })
  );
}

function deactivate() {
  if (refreshTimer) {
    clearTimeout(refreshTimer);
  }
}

module.exports = { activate, deactivate };
