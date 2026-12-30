model: container
description: container data types

collection: tuple | list | vector | map | tree | queue | mq { data:any[] }

tuple:iter,size any (',' any)+
tuple:size<2> : any ',' any

map<key:hashable,value:any>:iter '{' (key ':' value)* '}',

tree:iter
seq:collection { push:fn pop:fn }
stack:seq<LIFO>
queue:seq<FIFO>
mq:queue<prio:uint> { push:fn pop:fn data:any[prio.max] }
