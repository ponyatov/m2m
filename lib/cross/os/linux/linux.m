model: linux
description: Linux

linux:os {
    pid.max = arch<x32> ? ushort : uint(2^22)
}

elf:binary,executable
app:elf

git:app
make:app
curl:app
