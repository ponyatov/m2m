model: meta
description: 'm2m system implemented in itself'
use: generic

TITLE ?= meta.model
ABOUT ?= meta.description

module: file '*.m'

dependency: any '<-' any
