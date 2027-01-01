model: vscode
description: 'VSCode support'

// VSCode support & intergation
vscode = {
    local
    extension
}

// should update on model modifications
vscode.extension <- dir 'lib/*.m'
