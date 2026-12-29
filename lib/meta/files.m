model: files
description: 'm2m project file structure'

// model library
lib = dir 'lib/*.m'

// documentation (empty!)
doc = dir 'doc/'

// any temporary files
tmp = dir 'tmp/'

// reference source code for side projects (code analisys etc)
ref = dir 'ref/'

// pure JS implementation of m2m
js = bin / 'm2m.js'
