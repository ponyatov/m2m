APP = $(notdir $(CURDIR))

M = $(shell find lib/ -type f -regex '.+\.m$$')

.PHONY: all run

all: bin/$(APP)
run: bin/$(APP)
	$< $(M)

H = $(wildcard inc/*.hpp)
C = $(wildcard src/*.cpp)

LP = tmp/$(APP).lex.cpp
YP = tmp/$(APP).yacc.hpp

CXX    ?= g++
CFLAGS += -DM2M_STANDALONE -I tmp -I inc

# Заголовок с кодами токенов (bison -d) нужен и лексеру, и парсеру.
tmp/$(APP).yacc.cpp: src/$(APP).yacc
	bison -d -o $@ $<
tmp/$(APP).yacc.hpp: tmp/$(APP).yacc.cpp

# Автономный лексер: в режиме -DM2M_STANDALONE у него свой main(),
# поэтому парсер (yacc.cpp) в сборку не включается.
tmp/$(APP).lex.cpp: src/$(APP).lex $(YP)
	flex -o $@ $<

bin/$(APP): $(C) $(LP) $(H) $(YP)
	$(CXX) $(CFLAGS) -o $@ $(C) $(LP)
