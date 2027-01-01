model: local
description: VSCode project-local configuration

path:dir '~/${APP}/.vscode' {
    extensions
    launch
    settings
    tasks

}

extensions:file extensions.json  {
    recommendations [
        "stkb.rewrap"
        "ms-vscode.makefile-tools"
        "IBM.output-colorizer"
        "usernamehw.errorlens"
        // formatters
        "esbenp.prettier-vscode"
        "foxundermoon.shell-format"
    ]
}

launch:file launch.json {
    version = 0.2.0
    configurations [
        name: ${APP}
        type: extensionHost
        request: launch
        args: [ "--extensionDevelopmentPath=${workspaceFolder}" ]
    ]
}

settings:file settings.json {
    files {
        exclude {
            ".stfolder": true
            ?python {
                "**/__pycache__": true,
                "lib64": true,
                "lib/python*": true,
                "include": true,
            }
            ?node {}
        }
        watcherExclude [
            "ref/**"
            "node_modules/**"
        ]
        associations {".${APP}": "${APP}"}
    }

    editor {
        files {
            eol = '\n'
            insertFinalNewline  = true
            trimTrailingWhitespace = true
            autoSave = afterDelay
            autoSaveDelay = 2222
        }
        editor {
            tabSize = 4
            insertSpaces = true
            detectIndentation = false
            rulers = [80]
            lineNumbers = on
            formatOnSave = false
        }
        "explorer.autoReveal" = false
        "terminal.integrated.copyOnSelection" = true
        "workbench.tree.indent" = 24

    }

    JavaScript {
    }

    Python {}

    MinGW {}

}

tasks:file tasks.json {}
