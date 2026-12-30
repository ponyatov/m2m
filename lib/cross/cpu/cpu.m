model: cpu
description: generic CPU specification

i8080  { arch:x8  }
i8086  { arch:i86 }
i80286 { arch:i286 ?fpu:x86 }

i386 {
    i386sx { arch:i386 ?fpu:x86         }
    i486sx { arch:i386  fpu:nil         }
    i486dx { arch:i386  fpu:x87         }
    i586   { arch:i386  fpu:x87,mmx     }
    i686   { arch:i386  fpu:x87,mmx,sse }
}

x86_64 {
}
core2  { arch:x86_64                }
i3
i5
i7
