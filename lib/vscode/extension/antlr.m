model: antlr
description: use ANTLR4 in VSCode extension

package {
    scripts {
        "antlr": "antlr4ts -visitor -o . src/**/*.g4",
    }
    dependencies {
        "antlr4ts": "^0.5.0-alpha.4"
    }
    devDependencies {
        "antlr4ts-cli": "^0.5.0-alpha.4",
    }
}

// dependency from ANTLR grammar
file:vscode/syntax/%.* <- file:vscode/src/**/%.g4
