model: package
description: extension package specification

package:file 'package.json' {
    name
    displayName
    description
    version = 0.0.1
    publisher = $(whoami)
    engines { vscode = 1.75.0 }
    categories [Other]
    activationEvents []
    main:file './out/extension.js'
    contributes {
        commands []
    }
    scripts {
        antlr
    }
    dependencies {
        antlr
    }
    devDependencies {
        antlr
    }
}
