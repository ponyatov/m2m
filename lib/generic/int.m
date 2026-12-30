model: int
description: integers

// raw memory byte
byte:u8

// bit field
bit: 'b' uint<1..uint.max>
b8:bit,byte

// integers (defined using LLVM primitives)
short:i16
ushort:u16
int:arch<i16|i32|i64>
uint:arch<u16|u32|u64>
addr:arch<uint>
