model: intel
description: Intel architecture set

intel:arch {

    x87:fpu
    mmx:fpu
    sse:fpu
    sse2:sse

    i80:x86<x8>     {  fpu:nil      }
    i86:x86<x16>    {  fpu:nil      }
    i286:x86<x16>   { ?fpu:x87      }
    i386:x86<x32>   { ?fpu:x87,mmx  }
    x86_64:x86<x64> {  fpu:x87,sse2 }
    amd64=x86_64

}
