model: model
description: m2m model

// model file
model:file '*.m' {
header: {
    model: id
    description: string
    ?use: tuple<grammar> { $1 ||> include }
}
body: rule*
}

// definition
def: rule|fn.def|var.def

// match + action:
transform: fn
optional_item: '?' rule|def
rule: typedef regex? ('{' transform '}')?
