model: fs
description: 'generic filesystem'

path: id ('/' id)*
extension: id
file:iterable path ('.' extension)*
dir:tree path

text:file
binary:file
executable:file

tuple: any (',' any)+
list: '[' any* ']'
map: '{' (key:any)* '}'
container : tuple | list | map
