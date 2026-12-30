model: type
description: type system

type:id ?('<' generic '>')
typedef: id ':' type ?regex

any:type
none:type
nil:type '()'

// sizeable: collection item count can be treated in type check
size:type
// iterable type
iter:type
// hashable type: value can be hashed & used as a key
hash:type
// callable type
fn:type

scalar:hash id|string|regex|number unit?
