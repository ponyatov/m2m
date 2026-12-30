model: XML
description: Extensible Markup Language

xml:format ?prolog ?doctype ?root:element (comment|element)*

comment: <!--.*?-->

version enum {
    1.0
}

prolog: <?xml version="{version}" encoding="{encoding}"?>

doctype: <!DOCTYPE .* "{id}.dtd">

element: <tag attr*/> | <tag attr*>(element|string)*</tag>

tag:id

addr: id | id = any
