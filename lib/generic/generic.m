model: generic
description: generic grammar & semantic shared in most programming & ASCII data languages

shebang: '#!' path
line_comment: r'//.*$'
block_comment: r'/\*.*\*/'
comment: shebang | line_comment | block_comment

id: [_a-zA-Z][_a-zA-Z0-9]*

digit: [0-9]
sign: [+\-]
int: sign digit+

string: \".*\" | \'.*\'

var: id
global: var
