/*
 * src/m2m.lex — лексер языка m2m (model-to-model transformation system).
 *
 * Источник истины по грамматике — библиотека моделей lib/*.m:
 *
  * Коды токенов объявлены в грамматике src/m2m.yacc (bison); лексер
 * подключает сгенерированный из неё заголовок m2m.yacc.hpp.
 *
 * Язык строчный и контекстно-зависимый: `model:`, `use:`, `fn` и т.п. —
 * это не зарезервированные слова, а обычные идентификаторы, смысл которых
 * задаёт позиция в строке. Поэтому лексер отдаёт единый токен M2M_ID для
 * всех слов, а разбор контекста оставлен грамматике.
 *
 * Сборка автономного токенизатора (для тестов на lib/*.m): `make run`
 *
 * Без -DM2M_STANDALONE файл компилируется как обычный flex-лексер:
 * функция m2mlex() (псевдоним yylex) вызывается парсером m2mparse().
 */

%{
#include <stdio.h>
#include <stdlib.h>

#include "m2m.yacc.hpp"

/* Текущая позиция: строка и колонка (1-based). */
static int m2m_line = 1;
static int m2m_col = 1;
/* Позиция начала текущего токена (для драйвера и диагностики). */
static int m2m_tokline = 1;
static int m2m_tokcol = 1;

/* Длина строки в UTF-8 символах (колонки должны считаться в символах,
   а не в байтах, иначе не-ASCII текст вроде кириллицы сдвигает позиции). */
static int m2m_utf8len(const char *s, int n)
{
    int i, len = 0;
    for (i = 0; i < n; ++i)
        if (((unsigned char)s[i] & 0xC0) != 0x80) /* не continuation-байт */
            ++len;
    return len;
}

/* Обновляем позицию до выполнения действия правила. */
#define YY_USER_ACTION                                   \
    do {                                                 \
        m2m_tokline = m2m_line;                          \
        m2m_tokcol = m2m_col;                            \
        m2m_col += m2m_utf8len(yytext, (int)yyleng);     \
    } while (0);
%}

%option prefix="m2m"
%option noyywrap nounput noinput nodefault

%x COMMENT

%%

    /* --- комментарии ---------------------------------------------------- */

^"#!"[^\n]*          { /* shebang — пропускаем */ }
"//"[^\n]*           { /* строчный комментарий — пропускаем */ }

"/*"                 { BEGIN(COMMENT); }
<COMMENT>"*/"        { BEGIN(INITIAL); }
<COMMENT>"*"         { /* внутри блочного комментария */ }
<COMMENT>[^*\n]+     { /* внутри блочного комментария */ }
<COMMENT>\n          { m2m_line++; m2m_col = 1; }
<COMMENT><<EOF>>     { BEGIN(INITIAL); return M2MEOF; }

    /* --- строки, регулярки, классы символов ----------------------------- */

[rR]\'([^'\\\n]|\\.)*\'   { return M2M_REGEX; }
[rR]\"([^"\\\n]|\\.)*\"   { return M2M_REGEX; }

\"([^"\\\n]|\\.)*\"       { return M2M_STRING; }
\'([^'\\\n]|\\.)*\'       { return M2M_STRING; }
`([^`\\\n]|\\.)*`         { return M2M_STRING; }

\[([^\]\\ \t\n]|\\.)*\]   { return M2M_CHARCLASS; }

\\.                       { return M2M_ESCAPE; }

    /* --- числа ---------------------------------------------------------- */

0[xX][0-9a-fA-F]+                              { return M2M_INT; }
[0-9]+"."[0-9]+([eE][-+]?[0-9]+)?              { return M2M_FLOAT; }
[0-9]+([eE][-+]?[0-9]+)                        { return M2M_FLOAT; }
[0-9]+                                         { return M2M_INT; }

    /* --- идентификаторы ------------------------------------------------- */

[_A-Za-z][_A-Za-z0-9]*   { return M2M_ID; }

    /* --- операторы (длинные — раньше коротких) -------------------------- */

"?="                     { return M2M_QASSIGN; }
"<-"                     { return M2M_DEP; }
"=>"                     { return M2M_ARROW; }
":="                     { return M2M_DECL; }
"::"                     { return M2M_DCOLON; }

":"                      { return M2M_COLON; }
"="                      { return M2M_ASSIGN; }
"."                      { return M2M_DOT; }
"/"                      { return M2M_SLASH; }
"*"                      { return M2M_STAR; }
"+"                      { return M2M_PLUS; }
"-"                      { return M2M_MINUS; }
"|"                      { return M2M_PIPE; }
"?"                      { return M2M_QUESTION; }
","                      { return M2M_COMMA; }
"("                      { return M2M_LPAREN; }
")"                      { return M2M_RPAREN; }
"["                      { return M2M_LBRACK; }
"]"                      { return M2M_RBRACK; }
"{"                      { return M2M_LBRACE; }
"}"                      { return M2M_RBRACE; }
"$"                      { return M2M_DOLLAR; }
"#"                      { return M2M_HASH; }
"<"                      { return M2M_LT; }
">"                      { return M2M_GT; }
"!"                      { return M2M_BANG; }
"&"                      { return M2M_AMP; }
"%"                      { return M2M_PERCENT; }

    /* --- разделители и «мусор» ------------------------------------------ */

[ \t\r]+                 { /* пробелы и табы — пропускаем */ }
\r?\n                    { m2m_line++; m2m_col = 1; return M2M_NEWLINE; }

.                        { return M2M_ERROR; }

%%

#ifdef M2M_STANDALONE
/* -------------------------------------------------------------------------
 * Автономный драйвер для тестирования лексера на lib/*.m.
 * ---------------------------------------------------------------------- */

static const char *m2m_token_name(int t)
{
    switch (t) {
    case M2M_ID:        return "ID";
    case M2M_INT:       return "INT";
    case M2M_FLOAT:     return "FLOAT";
    case M2M_STRING:    return "STRING";
    case M2M_REGEX:     return "REGEX";
    case M2M_CHARCLASS: return "CHARCLASS";
    case M2M_ESCAPE:    return "ESCAPE";
    case M2M_NEWLINE:   return "NEWLINE";
    case M2M_COLON:     return "COLON";
    case M2M_ASSIGN:    return "ASSIGN";
    case M2M_QASSIGN:   return "QASSIGN";
    case M2M_DEP:       return "DEP";
    case M2M_ARROW:     return "ARROW";
    case M2M_DECL:      return "DECL";
    case M2M_DCOLON:    return "DCOLON";
    case M2M_DOT:       return "DOT";
    case M2M_SLASH:     return "SLASH";
    case M2M_STAR:      return "STAR";
    case M2M_PLUS:      return "PLUS";
    case M2M_MINUS:     return "MINUS";
    case M2M_PIPE:      return "PIPE";
    case M2M_QUESTION:  return "QUESTION";
    case M2M_COMMA:     return "COMMA";
    case M2M_LPAREN:    return "LPAREN";
    case M2M_RPAREN:    return "RPAREN";
    case M2M_LBRACK:    return "LBRACK";
    case M2M_RBRACK:    return "RBRACK";
    case M2M_LBRACE:    return "LBRACE";
    case M2M_RBRACE:    return "RBRACE";
    case M2M_DOLLAR:    return "DOLLAR";
    case M2M_HASH:      return "HASH";
    case M2M_LT:        return "LT";
    case M2M_GT:        return "GT";
    case M2M_BANG:      return "BANG";
    case M2M_AMP:       return "AMP";
    case M2M_PERCENT:   return "PERCENT";
    case M2M_ERROR:     return "ERROR";
    default:            return "?";
    }
}

int main(int argc, char **argv)
{
    int i;
    int rc = 0;

    if (argc < 2) {
        fprintf(stderr, "usage: %s FILE...\n", argv[0]);
        return 2;
    }

    for (i = 1; i < argc; ++i) {
        FILE *f = fopen(argv[i], "rb");
        int t;
        if (!f) {
            fprintf(stderr, "%s: cannot open\n", argv[i]);
            rc = 1;
            continue;
        }

        m2m_line = 1;
        m2m_col = 1;
        m2m_tokline = 1;
        m2m_tokcol = 1;

        m2mrestart(f);
        while ((t = yylex()) != M2MEOF) {
            if (t == M2M_NEWLINE) {
                printf("%s:%d:%d NEWLINE\n", argv[i], m2m_tokline, m2m_tokcol);
            } else {
                printf("%s:%d:%d %s %s\n", argv[i], m2m_tokline, m2m_tokcol,
                       m2m_token_name(t), yytext ? yytext : "");
            }
            if (t == M2M_ERROR) {
                rc = 1;
            }
        }
        fclose(f);
    }

    return rc;
}
#endif /* M2M_STANDALONE */
