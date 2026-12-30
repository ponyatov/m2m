model: number
description: 'numbers'

digit: r'[0-9]'
sign: r'[+\-]'

int:number r'sign digit+'
uint:int<0..max>
float:number r'int \. digit+ ([eE] sign digit+)?'
