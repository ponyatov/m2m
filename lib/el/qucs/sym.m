model: sym
description: Qucs symbol

sym:file '*.sym' {
    Qucs Schematic ${qucs.version}
    Symbol
}

Symbol {
    .ID
    (Line)*
}
