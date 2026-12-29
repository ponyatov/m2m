model: filesystem
description: 'generic filesystem'

path: id ('/' id)*
extension: id
file: path ('.' extension) *
dir: path

tuple: any (',' any)+
list: '[' any* ']'
map: '{' (key:any)* '}'
container : tuple | list | map
