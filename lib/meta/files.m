model: files
description: m2m project file structure

// VSCode support & intergation
vscode = {
    local: .vscode
    extension: vscode/
}

// model library
lib = dir 'lib/*.m'

// documentation (empty!)
doc = dir 'doc/'

// any temporary files
tmp = dir 'tmp/'

// reference source code for side projects (code analisys etc)
ref = dir 'ref/'

// C++ implementation (empty files forced!)
cpp = [
    inc = dir 'inc/*.hpp'
    src = dir `src/*.(cpp|lex|yacc)`
]

// compiled or generated code
bin = dir 'bin/m2m[.exe]'

// pure JS implementation of m2m
js = bin / 'm2m.js'
