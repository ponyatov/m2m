model: fn
description: 'function | callable'

callable:type
fn:callable {

    // definition
    def:
        // named or lambda
        'fn' ?NAME:id
        // arguments: OCaml-like with space delimited arguments
        //            or comma-separated tuple with optional ()
        ?ARGS:nil|any+|tuple
        // return type
        ?RETURN:any '=>' type
        // optional function body
        ?BODY: '{' transform '}'

    // can be passed & used as value (ref)
    use: fn

    // apply to arguments
    // Ocaml-like space delimited
    // or algolic comma-separeted with optional ()
    apply: fn any+ | fn tuple<any>
}

proc:fn => ()
