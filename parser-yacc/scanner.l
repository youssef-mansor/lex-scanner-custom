/******************************************************************************
 * File: scanner.l
 * Description: Lexical analyzer for the C- language (for use with YACC parser).
 * 
 * Grammar Source: 
 * Kenneth Louden, Compiler Construction: Principles and Practice, 
 * PWS Publishing Company, 1997. (Appendix A.1)
 * 
 * Lexical Conventions:
 * ID  = letter (letter | digit)* (([.#$_])? (letter | digit)+)?
 * NUM = (digit+ | digit+ "." digit*) (((E|e) (+|-)? digit+))?
 *****************************************************************************/

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

int scanner_line_num = 1;
int scanner_col_num = 1;

extern void parser_lexical_error(const char* message, const char* lexeme, int line, int col);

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
        yyterminate();
    }
}

"program"   { scanner_col_num += yyleng; return TOK_PROGRAM; }
"Program"   { scanner_col_num += yyleng; return TOK_PROGRAM; }
"if"        { scanner_col_num += yyleng; return TOK_IF; }
"else"      { scanner_col_num += yyleng; return TOK_ELSE; }
"int"       { scanner_col_num += yyleng; return TOK_INT; }
"float"     { scanner_col_num += yyleng; return TOK_FLOAT; }
"while"     { scanner_col_num += yyleng; return TOK_WHILE; }

"+"         { scanner_col_num += yyleng; return TOK_PLUS; }
"-"         { scanner_col_num += yyleng; return TOK_MINUS; }
"*"         { scanner_col_num += yyleng; return TOK_MULT; }
"/"         { scanner_col_num += yyleng; return TOK_DIV; }
"<="        { scanner_col_num += yyleng; return TOK_LE; }
"<"         { scanner_col_num += yyleng; return TOK_LT; }
">="        { scanner_col_num += yyleng; return TOK_GE; }
">"         { scanner_col_num += yyleng; return TOK_GT; }
"=="        { scanner_col_num += yyleng; return TOK_EQ; }
"!="        { scanner_col_num += yyleng; return TOK_NE; }
"="         { scanner_col_num += yyleng; return TOK_ASSIGN; }
";"         { scanner_col_num += yyleng; return TOK_SEMI; }
","         { scanner_col_num += yyleng; return TOK_COMMA; }
"("         { scanner_col_num += yyleng; return TOK_LPAREN; }
")"         { scanner_col_num += yyleng; return TOK_RPAREN; }
"["         { scanner_col_num += yyleng; return TOK_LBRACKET; }
"]"         { scanner_col_num += yyleng; return TOK_RBRACKET; }
"{"         { scanner_col_num += yyleng; return TOK_LBRACE; }
"}"         { scanner_col_num += yyleng; return TOK_RBRACE; }

{ID}        { scanner_col_num += yyleng; return TOK_ID; }
{ERR_ID}    { parser_lexical_error("Signal a wrong identifier", yytext, scanner_line_num, scanner_col_num); }

{NUM}       { scanner_col_num += yyleng; return TOK_NUM; }
{ERR_NUM}   { parser_lexical_error("Signal a wrong number", yytext, scanner_line_num, scanner_col_num); }

.           { parser_lexical_error("Character not in alphabet", yytext, scanner_line_num, scanner_col_num); }

<<EOF>>    { return 0; }

%%
