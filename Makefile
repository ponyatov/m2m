APP = $(notdir $(CURDIR))

M = $(shell find lib/ -type f -regex '.+\.m$$')

.PHONY: all run

all: bin/$(APP)
run: bin/$(APP)
	$< $(M)

H = $(wildcard inc/*.hpp)
C = $(wildcard src/*.cpp)

CP = tmp/*.lex.cpp tmp/%.yacc.cpp
HP = tmp/*.lex.hpp tmp/%.yacc.hpp

CXX    ?= g++
CFLAGS += -DM2M_STANDALONE -I tmp -I inc

tmp/%.lex.cpp: src/%.lex
	flex -o $@ $<
tmp/%.yacc.cpp: src/%.yacc
	bison -d -o $@ $<
