# `m2m`
## model to model transformation system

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
- **Автодополнение**
- **Hover-подсказки**
- **Структура документа**

```
vscode/                                # расширение Visual Studio Code
├── package.json                       # манифест расширения
├── extension.js                       # провайдеры completion/hover/symbols
└── syntax/
    ├── m2m.tmLanguage.json            # TextMate-грамматика
    └── language-configuration.json    # скобки, комментарии, отступы
```

### Запуск и отладка

1. Откройте корень репозитория в VS Code.
2. Ctrl+Alt+P
3. Tasks: Run Task...
4. vscode: install from location... `${workspaceFolder}`

### Сборка и установка

```bash
cd vscode
npm install          # установит @vscode/vsce
npm run package      # создаст m2m-0.0.1.vsix
npm run install:ext  # установит .vsix в VS Code
```
