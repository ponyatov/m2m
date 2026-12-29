model: os
description: 'host operating system interface'

def: 'fn' id args:tuple '=>' type

// current directory
fn cwd => path
// last item in path
fn path.basename => string
