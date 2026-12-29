// m2m — поддержка языка model-to-model transformation для Visual Studio Code.
// Реализация на чистом JavaScript (без сборки и без зависимостей).
'use strict';

const vscode = require('vscode');

// Язык, которому соответствует расширение (см. contributes.languages в package.json).
const LANGUAGE = 'm2m';

// Известные ключи моделей/метамоделей m2m с описаниями и примерами.
// Используются для автодополнения и всплывающих подсказок.
const KEYWORDS = {
  model: {
    detail: 'model <name>',
    docs: 'Объявление имени модели/метамодели.',
    sample: 'model: meta',
  },
  description: {
    detail: 'description <text>',
    docs: 'Текстовое описание модели.',
    sample: 'description: m2m system implemented in itself',
  },
  version: {
    detail: 'version <semver>',
    docs: 'Версия модели в формате semver.',
    sample: 'version: 0.0.1',
  },
  import: {
    detail: 'import <model>',
    docs: 'Подключение другой модели (метамодели) по имени.',
    sample: 'import: meta',
  },
  include: {
    detail: 'include <path>',
    docs: 'Включение внешнего .m файла в текущую модель.',
    sample: 'include: lib/base.m',
  },
  extends: {
    detail: 'extends <model>',
    docs: 'Наследование метамодели от другой модели.',
    sample: 'extends: base',
  },
  class: {
    detail: 'class <Name>',
    docs: 'Объявление класса метамодели (блок с вложенными свойствами).',
    sample: 'class: Node',
  },
  attribute: {
    detail: 'attribute <name>',
    docs: 'Атрибут (свойство) класса метамодели.',
    sample: 'attribute: name',
  },
  reference: {
    detail: 'reference <name>',
    docs: 'Ссылка (ассоциация) между классами метамодели.',
    sample: 'reference: target',
  },
  type: {
    detail: 'type <datatype>',
    docs: 'Тип данных атрибута или ссылки.',
    sample: 'type: string',
  },
  transform: {
    detail: 'transform <name>',
    docs: 'Объявление трансформации model-to-model.',
    sample: 'transform: gen',
  },
  rule: {
    detail: 'rule <name>',
    docs: 'Правило трансформации внутри блока transform.',
    sample: 'rule: Node2Table',
  },
  source: {
    detail: 'source <model>',
    docs: 'Модель-источник трансформации.',
    sample: 'source: in',
  },
  target: {
    detail: 'target <model>',
    docs: 'Модель-приёмник (результат) трансформации.',
    sample: 'target: out',
  },
  mapping: {
    detail: 'mapping <expr>',
    docs: 'Отображение элементов источника на элементы приёмника.',
    sample: 'mapping: $self -> Table',
  },
  template: {
    detail: 'template <text>',
    docs: 'Шаблон генерации текста (code generation).',
    sample: 'template: "CREATE TABLE $name"',
  },
  // Константы значений
  true: { detail: 'true', docs: 'Логическая истина.', sample: 'enabled: true' },
  false: { detail: 'false', docs: 'Логическая ложь.', sample: 'enabled: false' },
  null: { detail: 'null', docs: 'Пустое значение.', sample: 'default: null' },
};

const KEY_RE = /^\s*([A-Za-z_][\w.\-]*)\s*:/;

function activate(context) {
  const selector = { language: LANGUAGE };

  // Автодополнение ключей в начале строки.
  const completionProvider = vscode.languages.registerCompletionItemProvider(
    selector,
    {
      provideCompletionItems(document, position) {
        const linePrefix = document
          .lineAt(position.line)
          .text.slice(0, position.character);

        // Подсказываем ключи только в начале строки (до двоеточия).
        if (/:/.test(linePrefix)) {
          return undefined;
        }

        return Object.keys(KEYWORDS).map((key) => {
          const info = KEYWORDS[key];
          const item = new vscode.CompletionItem(
            key,
            vscode.CompletionItemKind.Keyword
          );
          item.detail = info.detail;
          item.documentation = new vscode.MarkdownString(info.docs);
          item.insertText = `${key}: `;
          item.filterText = key;
          return item;
        });
      },
    },
    ':' // триггер-символ
  );

  // Всплывающие подсказки (hover) по ключам.
  const hoverProvider = vscode.languages.registerHoverProvider(selector, {
    provideHover(document, position) {
      const range = document.getWordRangeAtPosition(
        position,
        /[A-Za-z_][\w.\-]*/
      );
      if (!range) {
        return undefined;
      }
      const word = document.getText(range);
      const info = KEYWORDS[word];
      if (!info) {
        return undefined;
      }
      const md = new vscode.MarkdownString();
      md.appendCodeblock(info.detail, LANGUAGE);
      md.appendMarkdown(`\n\n${info.docs}\n\n`);
      md.appendMarkdown('Пример:\n');
      md.appendCodeblock(info.sample, LANGUAGE);
      return new vscode.Hover(md, range);
    },
  });

  // Структура документа: ключи верхнего уровня как символы.
  const symbolProvider = vscode.languages.registerDocumentSymbolProvider(
    selector,
    {
      provideDocumentSymbols(document) {
        const symbols = [];
        for (let i = 0; i < document.lineCount; i++) {
          const text = document.lineAt(i).text;
          const m = KEY_RE.exec(text);
          if (!m) {
            continue;
          }
          const key = m[1];
          const start = text.indexOf(key);
          const range = new vscode.Range(i, start, i, start + key.length);
          const info = KEYWORDS[key];
          const sym = new vscode.DocumentSymbol(
            key,
            info ? info.detail : '',
            info
              ? vscode.SymbolKind.Key
              : vscode.SymbolKind.Field,
            range,
            range
          );
          symbols.push(sym);
        }
        return symbols;
      },
    }
  );

  context.subscriptions.push(
    completionProvider,
    hoverProvider,
    symbolProvider
  );
}

function deactivate() {}

module.exports = { activate, deactivate };
