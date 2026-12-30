model: container
description: container data types

tuple: any (',' any)+
tuple[2] : any ',' any

map<key:hashable,value:any>: '{' (key ':' value)* '}',

collection: tuple | list | vector | map | tree
