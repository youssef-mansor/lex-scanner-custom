%{
#include <stdio.h>
int line_num = 1;
int col_num = 1;

void print_token(const char* type, const char* lexeme) {
    printf("<%s, \"%s\">\n", type, lexeme);
}

void print_error(const char* message) {
    printf("Error at line %d, col %d: %s\n", line_num, col_num, message);
}
%}

%option noyywrap
%x COMMENT

%%
[ \t]+      { col_num += yyleng; }
\n          { line_num++; col_num = 1; }

"/*"        { BEGIN(COMMENT); col_num += 2; }
<COMMENT>{
    "*/"    { BEGIN(INITIAL); col_num += 2; }
    "\n"    { line_num++; col_num = 1; }
    .       { col_num++; }
    <<EOF>> { print_error("End of file reached inside comment"); yyterminate(); }
}

.           { /* Placeholder for other characters */ col_num++; }
%%

int main() {
    yylex();
    return 0;
}
