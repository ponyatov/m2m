model: string
description: 'generic string type'

string: \".*\" | \'.*\' { interpolate $1 }
regexp: 'r' string

// all chars lower-cased
fn string.lower => string
// all chars upper-cased
fn string.upper => string
