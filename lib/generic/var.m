model: var
description: 'variales and scope views'

scope:map<name,any>+tree<scope>
id: [_a-zA-Z][_a-zA-Z0-9]*
global: var
var: id {
    assign: id '=' any { scope[$1] = $3.eval }
    use   : id { var[$1] }
}
