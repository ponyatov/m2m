model: type
description: type system

type:id ('<' generic '>')?
typedef : id ':' type regex?

any:type
none:type
iterable:type
hashable:type
fn:type

scalar:hashable id|string|regex|number unit?
