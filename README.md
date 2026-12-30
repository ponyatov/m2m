# `m2m`
## model to model transformation language

язык метамоделирования, позволяющий описывать одновременно
- типы
- синтаксис
- процедуры преобразования данных

## model library

```
lib/
  meta/     m2m system implemented in itself
  generic/  generic grammar & semantic shared in most programming & ASCII data languages
```

## VSCode

Поддержка языка `m2m` для Visual Studio Code

Реализовано на чистом JavaScript — без сборки и внешних зависимостей
(кроме `@vscode/vsce`, нужного только для упаковки `.vsix`).

### Локальные настройки проекта

Отладочные и локальные настройки проекта:

```
.vscode/
    c_cpp_properties.json
    launch.json
    extensions.json
    tasks.json
    settings.json
```

### Структура

- **Подсветка синтаксиса**
- **Автодополнение** — ключи, имена моделей рабочей области
  (`use`/`import`/`extends`/`include`), встроенные типы (`type:`, `fn ... =>`),
  сниппеты (`model`, `fn`, `:global`)
- **Hover-подсказки** — по ключам и по ссылкам на модели (с описанием и путём)
- **Структура документа** — иерархический список определений по отступам
- **Сворачивание** блоков по отступам
- **Диагностика** — заголовок `model:`, повторные определения, парность скобок,
  `fn` без `=>`, пустые обязательные значения, неразрешённые ссылки на модели

```
vscode/                                # расширение Visual Studio Code
├── package.json                       # манифест расширения
├── logo.png                           # иконка расширения 128x128
├── extension.js                       # провайдеры completion/hover/symbols/
│                                      #   folding/diagnostics, индекс моделей
└── syntax/
    ├── m2m.tmLanguage.json            # TextMate-грамматика
    └── language-configuration.json    # скобки, комментарии, отступы
```

### Настройки

Раздел `m2m.*` в настройках VS Code:

- `m2m.diagnostics.enable` (bool, по умолчанию `true`) — включить диагностику;
- `m2m.diagnostics.strict` (bool, `false`) — помечать нераспознанные строки;
- `m2m.diagnostics.unresolvedModels` (bool, `true`) — предупреждать о ссылках
  на модели, не найденные в рабочей области;
- `m2m.diagnostics.modelNameMatchesFile` (bool, `false`) — проверять совпадение
  имени модели (`model:`) и имени файла.

### Запуск и отладка

1. Откройте корень репозитория в VS Code.
2. Нажмите `F5` (Run and Debug → конфигурация `m2m`).
   Запустится новый **Extension Development Host** с расширением из
   `vscode/` (`--extensionDevelopmentPath=${workspaceFolder}/vscode`).
3. В открывшемся окне откройте файл `.m` — заработают подсветка,
   автодополнение, hover-подсказки и структура документа.

Для установки расширения в текущий VS Code без отладки:

1. `Ctrl+Shift+P` → `Tasks: Run Task`
2. `vscode: package (.vsix)` — сборка `.vsix`
3. `vscode: install from location` — установка `.vsix`

### Сборка и установка

Задачи VS Code (`Ctrl+Shift+P` → `Tasks: Run Task`):

1. `vscode: npm install` — установка зависимостей;
2. `vscode: package (.vsix)` — сборка `tmp/m2m-0.0.1.vsix`;
3. `vscode: install from location` — установка `.vsix` в VS Code.

Вручную:

```bash
cd vscode
npm install                                    # установит @vscode/vsce
npm run package -- --out ../tmp/m2m-0.0.1.vsix
code --install-extension ../tmp/m2m-0.0.1.vsix --force
```
