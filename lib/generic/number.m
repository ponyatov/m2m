model: number
description: 'numbers'

digit: r'[0-9]'
sign: r'[+\-]'

int:number r'sign digit+'
float:number r'int \. digit+ ([eE] sign digit+)?'
