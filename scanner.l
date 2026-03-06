%{
#include <stdio.h>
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

/* ID = letter (letter | digit)* (([.#$_])? (letter | digit)+)? */
ID          {LETTER}{ALNUM}*([.#$_]{ALNUM}+)?
/* Error 3: Letter/digits followed by symbol with no alphanumeric trailing */
ERR_ID      {LETTER}{ALNUM}*[.#$_]

/* NUM = (digit+ | digit+ "." digit*) ((E|e) (+|-)? digit+)? */
NUM_BASE    ({DIGIT}+|{DIGIT}+"."{DIGIT}*)
NUM         {NUM_BASE}([Ee][+-]?{DIGIT}+)?
/* Error 4: Number and exponent sign with no digits trailing */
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