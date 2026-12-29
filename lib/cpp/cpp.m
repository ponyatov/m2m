model: cpp
description: 'C/C++ language support'

// C++ implementation
cpp = {
    // compiled or generated code
    bin: dir 'bin/m2m[.exe]'
    // headers
    inc: dir 'inc/*.hpp'
    // source code
    src: dir `src/*.(cpp|lex|yacc)`
}

// empty files forced!
cpp.inc.* = 0
cpp.src.* = 0

tmp/%.lex.cpp  inc/%.lex.hpp  <- src/%.lex  { flex     -o $1 $3 }
tmp/%.yacc.cpp inc/%.yacc.hpp <- src/%.yacc { bison -d -o $1 $3 }
