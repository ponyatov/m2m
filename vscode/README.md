# m2m — расширение Visual Studio Code

Поддержка языка `m2m` (model to model transformation system) для Visual Studio Code.

Реализовано на чистом JavaScript — без сборки и внешних зависимостей
(кроме `@vscode/vsce`, нужного только для упаковки `.vsix`).

## Возможности

- **Подсветка синтаксиса**
- **Автодополнение**
- **Hover-подсказки**
- **Структура документа**

## Структура

```
vscode/                                # расширение Visual Studio Code
├── package.json                       # манифест расширения
├── logo.png                           # иконка расширения 128x128
├── extension.js                       # провайдеры completion/hover/symbols
├── .vscodeignore                      # файлы, исключаемые из .vsix
└── syntax/
    ├── m2m.tmLanguage.json            # TextMate-грамматика
    └── language-configuration.json    # скобки, комментарии, отступы
```

## Разработка

### Запуск и отладка

1. Откройте корень репозитория в VS Code.
2. Нажмите `F5` (Run and Debug → конфигурация `m2m`).
   Запустится новый **Extension Development Host** с расширением из
   `vscode/` (`--extensionDevelopmentPath=${workspaceFolder}/vscode`).
3. В открывшемся окне откройте файл `.m` — заработают подсветка,
   автодополнение, hover-подсказки и структура документа.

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

Для установки из уже собранного `.vsix` без отладки:

1. `Ctrl+Shift+P` → `Tasks: Run Task`
2. `vscode: package (.vsix)` — сборка `.vsix`
3. `vscode: install from location` — установка `.vsix`
