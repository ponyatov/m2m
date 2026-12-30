model: container
description: container data types

tuple:iter any (',' any)+
tuple[2] : any ',' any

map<key:hashable,value:any>:iter '{' (key ':' value)* '}',

tree:iter
stack:iter<LIFO> { push:fn pop:fn item[] }
queue:iter<FIFO> { push:fn pop:fn item[] }
pqueue:queue<prio:int> { push:fn pop:fn item<prio,any> {} }

collection: tuple | list | vector | map | tree | queue
