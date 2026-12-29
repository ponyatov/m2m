model: vscode
description: 'VSCode support'

// VSCode support & intergation
vscode = {
    local: .vscode
    extension: vscode/
}

// should update on model modifications
vscode.extension <- dir 'lib/*.m'
