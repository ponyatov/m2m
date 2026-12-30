model: operator
description: transform operators

pipe:operator A:any '|>' B:fn { B(A) }
iter:operator A:iterable '||>' B:fn { B.map(A) }
