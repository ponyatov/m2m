model: libc
description: core C library

lib:file<fn[]|var>

libc:lib {
    exit
    io {
        read
        write
        printf
        ?locale {}
    }
    memory {
        malloc:fn(X) { os.malloc (pid,X) }
        free  :fn(X) { os.free   (pid,X) }
    }
    str {
        strcmp:fn
        strlen:fn
    }
}

libc<none,rtos> {
    newlib
}

libc<linux> {
    uClibc
    musl
    glibc
}
