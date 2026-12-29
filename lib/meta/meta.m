model: meta
description: 'm2m system implemented in itself'

// контекстно-зависимая грамматика
// - c элементами EBNF
// - с семантическими действиями
// - c элементами атрибутной грамматики

use: generic

TITLE ?= meta.model
ABOUT ?= meta.description

module: file '*.m'

dependency: any '<-' any
