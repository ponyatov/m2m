model: unit
description: measurement units

// measurement units
unit {
    linear: 'mil' | 'in' | 'm'
    geometric: linear | 'px'
    electric: 'Ohm', 'A' , 'V', 'W', 'F' /* farad */, 'H' /* henry */
    time: 's'
    temp: 'C' | 'F' | 'K'
}

// unit scale suffixes
unit/suffix {
    p: 1e-12
    n: 1e-9
    u: 1e-6
    m: 1e-3
    k: 1e3
    K: 1e3
    M: 1e6
    G: 1e9
}
