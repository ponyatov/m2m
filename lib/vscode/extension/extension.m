model: extension
description: 'VSCode extension'

path:dir '~/${APP}/vscode' {
    README
    package
    tsconfig
    src:dir src/**/*.ts
    out:dir out/**/*.js
    giti:file '.gitignore' {
        node_modules
    }
    vscode
    syntax:dir 'syntax'
    grammar
}

README:file 'README.md' {
    # `${APP}` $(VERSION)
    ## ${TITLE}

    (c) $(AUTHOR) <${EMAIL}> ${YEAR} ${LICENSE}

    $(ABOUT)

    ## Build & Run

    ```bash
    cd vscode-extension
    npm install       # установка @types/vscode, typescript
    npm run compile   # однократная сборка в out/
    npm run watch     # сборка в режиме наблюдения
    ```

    Отладка: откройте каталог ${extension.path} в VSCode
    и нажмите `Ctrl+F5` — откроется новое окно Extension Host. Выполните команду
    `${APP}: Hello World` через палитру команд (`Ctrl+Shift+P`).

    ### Build
    ### Install from local directory
    ### .vsix

}



tsconfig:file 'tsconfig.json' {
}

vscode:dir '.vscode' {
    launch
    tasks
}

launch:file 'launch.json' {
    name    = $(APP)
    type    = extensionHost
    request = launch
    args { "--extensionDevelopmentPath=${workspaceFolder}" }
    outFiles { "${workspaceFolder}/${extension.path.out}" }
    preLaunchTask = "${defaultBuildTask}"
}

tasks:file 'tasks.json' {
    tasks:[
        {
            type = npm
            script = watch
            problemMatcher= "$tsc-watch"
            isBackground"= true
            presentation: {
                reveal: never
            }

            group: {
                kind: build,
                isDefault: true
            }
        }
    ]
}

// syntax parsers
grammar:file 'src/**/*.g4' {
    in: %.g4
    out: %.ts
}
