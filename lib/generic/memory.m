model: memory
description: memory model & raw types

memory:byte[addr:uint;size]
slice:[addr;size]

// pointer
ptr<T>: *T = memory.addr
void:ptr<byte>
// dereference
ref<T>: &ptr<T>
