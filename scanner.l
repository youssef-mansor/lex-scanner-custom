/******************************************************************************
 * File: scanner.l
 * Description: Lexical analyzer for the C- language.
 * * Grammar Source: 
 * Kenneth Louden, Compiler Construction: Principles and Practice, 
 * PWS Publishing Company, 1997. (Appendix A.1)
 * * Lexical Conventions:
 * ID  = letter (letter | digit)* (([.#$_])? (letter | digit)+)?
 * NUM = (digit+ | digit+ "." digit*) (((E|e) (+|-)? digit+))?
 * * Error Handling:
 * 1. Unclosed comments at EOF.
 * 2. Characters not in the language alphabet.
 * 3. Malformed identifiers (e.g., a# followed by non-alnum).
 * 4. Malformed numbers (e.g., 23e+ followed by non-digit).
 *****************************************************************************/

%{
#include <stdio.h>
#include <stdlib.h>

int line_num = 1;
int col_num = 1;

void print_token(const char* type, const char* lexeme) {
    printf("Line %d, Col %d: <%s, \"%s\">\n", line_num, col_num, type, lexeme);
}

void print_error(const char* message, const char* lexeme) {
    printf("Error at line %d, col %d: %s \"%s\"\n", line_num, col_num, message, lexeme);
}
%}

%option noyywrap

DIGIT       [0-9]
LETTER      [a-zA-Z]
ALNUM       [a-zA-Z0-9]
SYMBOL      [\.#\$_]

/* ID = letter (letter | digit)* (([.#$_])? (letter | digit)+)? */
ID          {LETTER}{ALNUM}*({SYMBOL}{ALNUM}+)?

/* Error 3 Fix: Catch ID prefix followed by symbols in wrong places */
ERR_ID      {LETTER}{ALNUM}*{SYMBOL}+({SYMBOL}|{ALNUM})*

/* NUM = (digit+ | digit+ "." digit*) ((E|e) (+|-)? digit+)? */
NUM_BASE    ({DIGIT}+|{DIGIT}+"."{DIGIT}*)
NUM         {NUM_BASE}([Ee][+-]?{DIGIT}+)?
ERR_NUM     {NUM_BASE}[Ee][+-]?

%x COMMENT

%%
[ \t]+      { col_num += yyleng; }
\n          { line_num++; col_num = 1; }

"/*"        { BEGIN(COMMENT); col_num += 2; }
<COMMENT>{
    "*/"    { BEGIN(INITIAL); col_num += 2; }
    "\n"    { line_num++; col_num = 1; }
    .       { col_num++; }
    <<EOF>> { print_error("End of file reached inside comment", ""); yyterminate(); }
}

"else"      { print_token("ELSE", yytext); col_num += yyleng; }
"if"        { print_token("IF", yytext); col_num += yyleng; }
"int"       { print_token("INT", yytext); col_num += yyleng; }
"return"    { print_token("RETURN", yytext); col_num += yyleng; }
"void"      { print_token("VOID", yytext); col_num += yyleng; }
"while"     { print_token("WHILE", yytext); col_num += yyleng; }

"+"         { print_token("PLUS", yytext); col_num += yyleng; }
"-"         { print_token("MINUS", yytext); col_num += yyleng; }
"*"         { print_token("MULT", yytext); col_num += yyleng; }
"/"         { print_token("DIV", yytext); col_num += yyleng; }
"<="        { print_token("LE", yytext); col_num += yyleng; }
"<"         { print_token("LT", yytext); col_num += yyleng; }
">="        { print_token("GE", yytext); col_num += yyleng; }
">"         { print_token("GT", yytext); col_num += yyleng; }
"=="        { print_token("EQ", yytext); col_num += yyleng; }
"!="        { print_token("NE", yytext); col_num += yyleng; }
"="         { print_token("ASSIGN", yytext); col_num += yyleng; }
";"         { print_token("SEMI", yytext); col_num += yyleng; }
","         { print_token("COMMA", yytext); col_num += yyleng; }
"("         { print_token("LPAREN", yytext); col_num += yyleng; }
")"         { print_token("RPAREN", yytext); col_num += yyleng; }
"["         { print_token("LBRACKET", yytext); col_num += yyleng; }
"]"         { print_token("RBRACKET", yytext); col_num += yyleng; }
"{"         { print_token("LBRACE", yytext); col_num += yyleng; }
"}"         { print_token("RBRACE", yytext); col_num += yyleng; }

{ID}        { print_token("ID", yytext); col_num += yyleng; }
{ERR_ID}    { print_error("Signal a wrong identifier", yytext); col_num += yyleng; }

{NUM}       { print_token("NUM", yytext); col_num += yyleng; }
{ERR_NUM}   { print_error("Signal a wrong number", yytext); col_num += yyleng; }

.           { print_error("Character not in alphabet", yytext); col_num++; }
%%

int main() {
    yylex();
    return 0;
}