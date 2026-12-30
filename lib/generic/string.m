model: string
description: 'generic string type'

raw_string:hash,size  \".*\" | \'.*\'
string    :!size      '`' raw_string '`' { interpolate $2 }
regex     :fn(string) r' raw_string

// all chars lower-cased
fn string.lower => string
// all chars upper-cased
fn string.upper => string
