model: comment
description: 'comments'

shebang: '#!' path
line_comment: //.*$
block_comment: /\*.*\*/
comment: shebang | line_comment | block_comment
