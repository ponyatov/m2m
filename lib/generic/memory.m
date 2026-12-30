model: memory
description: memory model & raw types

memory:byte[addr:uint]

// pointer
ptr<T>: *T = memory.addr
void:ptr<byte>
// dereference
ref<T>: &ptr<T>

byte:u8
short:i16
ushort:u16
int:arch<i16|i32|i64>
uint:arch<u16|u32|u64>
addr:arch<uint>
