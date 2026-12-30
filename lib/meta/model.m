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

// match + action:
transform: fn | proc
rule: typedef regex? ('{' transform '}')?
