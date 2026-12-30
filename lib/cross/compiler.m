model: compiler
description: (cross)compilers

compiler:lang

C:lang {
    compiler {
        z88dk { home:http://z88dk.org } // The z80 development kit
        sdcc                            // Small Device C Compiler
        dev86
        tcc<i86,i286>                   // Turbo C++ 3.0
        bcc<i86,i286,i386>              // Borland C++ Compiler
        builder                         // Borland C++Builder
        gcc                             // GNU Compilers Collection
        watcom                          // OpenWatcom
        vc                              // Microsoft Visual C++
    }
}

C++:C {
    tcc
    bcc
    g++
    watcom
    vc
}

Rust:lang {

}
