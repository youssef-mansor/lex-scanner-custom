%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser_tokens.h"

int scanner_line_num = 1;
int scanner_col_num = 1;

int token_line = 1;
int token_col = 1;
char token_lexeme[256];

static void set_token_text(void) {
    token_line = scanner_line_num;
    token_col = scanner_col_num;
    snprintf(token_lexeme, sizeof(token_lexeme), "%s", yytext);
}

void parser_lexical_error(const char* message, const char* lexeme, int line, int col);
%}

%option noyywrap

DIGIT       [0-9]
LETTER      [a-zA-Z]
ALNUM       [a-zA-Z0-9]
SYMBOL      [\.#\$_]
ID          {LETTER}{ALNUM}*({SYMBOL}{ALNUM}+)?
ERR_ID      {LETTER}{ALNUM}*{SYMBOL}+({SYMBOL}|{ALNUM})*
NUM_BASE    ({DIGIT}+|{DIGIT}+"."{DIGIT}*)
NUM         {NUM_BASE}([Ee][+-]?{DIGIT}+)?
ERR_NUM     {NUM_BASE}[Ee][+-]?

%x COMMENT
%%
[ \t]+      { scanner_col_num += yyleng; }
\n          { scanner_line_num++; scanner_col_num = 1; }

"/*"        { BEGIN(COMMENT); scanner_col_num += 2; }
<COMMENT>{
    "*/"    { BEGIN(INITIAL); scanner_col_num += 2; }
    "\n"    { scanner_line_num++; scanner_col_num = 1; }
    .       { scanner_col_num++; }
    <<EOF>> {
        parser_lexical_error("End of file reached inside comment", "", scanner_line_num, scanner_col_num);
        return TOK_EOF;
    }
}

"Program"   { set_token_text(); scanner_col_num += yyleng; return TOK_PROGRAM; }
"if"        { set_token_text(); scanner_col_num += yyleng; return TOK_IF; }
"else"      { set_token_text(); scanner_col_num += yyleng; return TOK_ELSE; }
"int"       { set_token_text(); scanner_col_num += yyleng; return TOK_INT; }
"float"     { set_token_text(); scanner_col_num += yyleng; return TOK_FLOAT; }
"while"     { set_token_text(); scanner_col_num += yyleng; return TOK_WHILE; }

"+"         { set_token_text(); scanner_col_num += yyleng; return TOK_PLUS; }
"-"         { set_token_text(); scanner_col_num += yyleng; return TOK_MINUS; }
"*"         { set_token_text(); scanner_col_num += yyleng; return TOK_MULT; }
"/"         { set_token_text(); scanner_col_num += yyleng; return TOK_DIV; }
"<="        { set_token_text(); scanner_col_num += yyleng; return TOK_LE; }
"<"         { set_token_text(); scanner_col_num += yyleng; return TOK_LT; }
">="        { set_token_text(); scanner_col_num += yyleng; return TOK_GE; }
">"         { set_token_text(); scanner_col_num += yyleng; return TOK_GT; }
"=="        { set_token_text(); scanner_col_num += yyleng; return TOK_EQ; }
"!="        { set_token_text(); scanner_col_num += yyleng; return TOK_NE; }
"="         { set_token_text(); scanner_col_num += yyleng; return TOK_ASSIGN; }
";"         { set_token_text(); scanner_col_num += yyleng; return TOK_SEMI; }
","         { set_token_text(); scanner_col_num += yyleng; return TOK_COMMA; }
"("         { set_token_text(); scanner_col_num += yyleng; return TOK_LPAREN; }
")"         { set_token_text(); scanner_col_num += yyleng; return TOK_RPAREN; }
"["         { set_token_text(); scanner_col_num += yyleng; return TOK_LBRACKET; }
"]"         { set_token_text(); scanner_col_num += yyleng; return TOK_RBRACKET; }
"{"         { set_token_text(); scanner_col_num += yyleng; return TOK_LBRACE; }
"}"         { set_token_text(); scanner_col_num += yyleng; return TOK_RBRACE; }

{ID}        { set_token_text(); scanner_col_num += yyleng; return TOK_ID; }
{ERR_ID}    { parser_lexical_error("Signal a wrong identifier", yytext, scanner_line_num, scanner_col_num); }

{NUM}       { set_token_text(); scanner_col_num += yyleng; return TOK_NUM; }
{ERR_NUM}   { parser_lexical_error("Signal a wrong number", yytext, scanner_line_num, scanner_col_num); }

.           { parser_lexical_error("Character not in alphabet", yytext, scanner_line_num, scanner_col_num); }
%%
