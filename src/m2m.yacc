%define api.prefix {m2m}
%define parse.error verbose
%defines

%start model

/* --- литералы --------------------------------------------------------- */
%token M2M_ID        "identifier"
%token M2M_INT       "integer"
%token M2M_FLOAT     "float"
%token M2M_STRING    "string"
%token M2M_REGEX     "regexp"
%token M2M_CHARCLASS "character-class"
%token M2M_ESCAPE    "escape"

/* --- структурные ------------------------------------------------------ */
%token M2M_NEWLINE   "end-of-line"

/* --- операторы и пунктуация ------------------------------------------- */
%token M2M_COLON     ":"
%token M2M_ASSIGN    "="
%token M2M_QASSIGN   "?="
%token M2M_DEP       "<-"
%token M2M_ARROW     "=>"
%token M2M_DECL      ":="
%token M2M_DCOLON    "::"
%token M2M_DOT       "."
%token M2M_SLASH     "/"
%token M2M_STAR      "*"
%token M2M_PLUS      "+"
%token M2M_MINUS     "-"
%token M2M_PIPE      "|"
%token M2M_QUESTION  "?"
%token M2M_COMMA     ","
%token M2M_LPAREN    "("
%token M2M_RPAREN    ")"
%token M2M_LBRACK    "["
%token M2M_RBRACK    "]"
%token M2M_LBRACE    "{"
%token M2M_RBRACE    "}"
%token M2M_DOLLAR    "$"
%token M2M_HASH      "#"
%token M2M_LT        "<"
%token M2M_GT        ">"
%token M2M_BANG      "!"
%token M2M_AMP       "&"
%token M2M_PERCENT   "%"

/* --- ошибки лексера --------------------------------------------------- */
%token M2M_ERROR     "error"

%%

/* Заглушка: полная контекстно-зависимая грамматика будет описана отдельно.
   Пока принимаем любую последовательность токенов построчно — этого
   достаточно, чтобы собрать лексер и сгенерировать общий m2m.yacc.hpp. */
model
    : /* empty */
    | model line
    ;

line
    : M2M_NEWLINE
    | tokens M2M_NEWLINE
    ;

tokens
    : token
    | tokens token
    ;

token
    : M2M_ID
    | M2M_INT
    | M2M_FLOAT
    | M2M_STRING
    | M2M_REGEX
    | M2M_CHARCLASS
    | M2M_ESCAPE
    | M2M_COLON
    | M2M_ASSIGN
    | M2M_QASSIGN
    | M2M_DEP
    | M2M_ARROW
    | M2M_DECL
    | M2M_DCOLON
    | M2M_DOT
    | M2M_SLASH
    | M2M_STAR
    | M2M_PLUS
    | M2M_MINUS
    | M2M_PIPE
    | M2M_QUESTION
    | M2M_COMMA
    | M2M_LPAREN
    | M2M_RPAREN
    | M2M_LBRACK
    | M2M_RBRACK
    | M2M_LBRACE
    | M2M_RBRACE
    | M2M_DOLLAR
    | M2M_HASH
    | M2M_LT
    | M2M_GT
    | M2M_BANG
    | M2M_AMP
    | M2M_PERCENT
    | M2M_ERROR
    ;

%%
