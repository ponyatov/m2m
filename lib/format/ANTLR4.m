model: antlr4
description: grammar specification

g4:file '*.g4' {
    out: JS|TS|Python|C++
}

minimal {
    grammar ${g4.basename};

    schematic : LINE* EOF ;

    LINE : '<' ~[<>]* '>' ;
    WS   : [ \t\r\n]+ -> skip ;
}
