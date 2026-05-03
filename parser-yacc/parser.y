%{

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex(void);
extern FILE *yyin;

/* Line tracking from scanner */
extern int scanner_line_num;
extern int scanner_col_num;

void yyerror(const char *message) {
    fprintf(stderr, "Syntax error at line %d: %s\n", scanner_line_num, message);
}

void parser_lexical_error(const char* message, const char* lexeme, int line, int col) {
    fprintf(stderr, "Lexical error at line %d, col %d: %s \"%s\"\n", line, col, message, lexeme);
    exit(EXIT_FAILURE);
}

%}

/* Union for semantic values (not used for this basic parser, but included for completeness) */
%union {
    char id_val[256];
    int num_val;
}

/* Token declarations */
%token TOK_PROGRAM
%token TOK_IF
%token TOK_ELSE
%token TOK_INT
%token TOK_FLOAT
%token TOK_WHILE
%token TOK_ID
%token TOK_NUM
%token TOK_PLUS
%token TOK_MINUS
%token TOK_MULT
%token TOK_DIV
%token TOK_LE
%token TOK_LT
%token TOK_GE
%token TOK_GT
%token TOK_EQ
%token TOK_NE
%token TOK_ASSIGN
%token TOK_SEMI
%token TOK_COMMA
%token TOK_LPAREN
%token TOK_RPAREN
%token TOK_LBRACKET
%token TOK_RBRACKET
%token TOK_LBRACE
%token TOK_RBRACE

/* Start symbol */
%start program

/* Precedence and associativity (optional, for removing/resolving ambiguities) */
%left TOK_PLUS TOK_MINUS
%left TOK_MULT TOK_DIV

%%

/*
 * PROGRAM - Entry point
 * program -> "program" ID "{" declaration-list statement-list "}"
 */
program
    : TOK_PROGRAM TOK_ID TOK_LBRACE declaration_list statement_list TOK_RBRACE
    ;

/*
 * DECLARATION LIST - Left recursive
 * declaration-list -> ε | var-declaration | declaration-list var-declaration
 */
declaration_list
    : /* empty */
    | var_declaration
    | declaration_list var_declaration
    ;

/*
 * VAR DECLARATION
 * var-declaration -> type-specifier ID [[ NUM ]] ;
 */
var_declaration
    : type_specifier TOK_ID TOK_SEMI
    | type_specifier TOK_ID TOK_LBRACKET TOK_NUM TOK_RBRACKET TOK_SEMI
    ;

/*
 * TYPE SPECIFIER
 * type-specifier -> "int" | "float"
 */
type_specifier
    : TOK_INT
    | TOK_FLOAT
    ;

/*
 * STATEMENT LIST - Left recursive
 * statement-list -> ε | statement | statement-list ";" statement
 * 
 * Note: Statements are separated by semicolons, but the list can be empty
 * or start with a single statement. This matches the C- language convention
 * where statements within blocks are separated by semicolons.
 */
statement_list
    : /* empty */
    | statement
    | statement_list TOK_SEMI statement
    ;

/*
 * STATEMENT
 * statement -> assignment-stmt | compound-stmt | selection-stmt | iteration-stmt
 */
statement
    : assignment_stmt
    | compound_stmt
    | selection_stmt
    | iteration_stmt
    ;

/*
 * ASSIGNMENT STATEMENT
 * assignment-stmt -> var "=" expression ;
 */
assignment_stmt
    : var TOK_ASSIGN expression
    ;

/*
 * VAR - Left recursive (can have multiple array indices)
 * var -> ID | var [[ expression ]]
 */
var
    : TOK_ID
    | var TOK_LBRACKET expression TOK_RBRACKET
    ;

/*
 * COMPOUND STATEMENT
 * compound-stmt -> "{" statement-list "}"
 */
compound_stmt
    : TOK_LBRACE statement_list TOK_RBRACE
    ;

/*
 * SELECTION STATEMENT
 * selection-stmt -> "if" "(" expression ")" statement ["else" statement]
 */
selection_stmt
    : TOK_IF TOK_LPAREN expression TOK_RPAREN statement
    | TOK_IF TOK_LPAREN expression TOK_RPAREN statement TOK_ELSE statement
    ;

/*
 * ITERATION STATEMENT
 * iteration-stmt -> "while" "(" expression ")" statement
 */
iteration_stmt
    : TOK_WHILE TOK_LPAREN expression TOK_RPAREN statement
    ;

/*
 * EXPRESSION - Left recursive for binary operations
 * expression -> additive-expression | expression relop additive-expression
 */
expression
    : additive_expression
    | expression TOK_LE additive_expression
    | expression TOK_LT additive_expression
    | expression TOK_GE additive_expression
    | expression TOK_GT additive_expression
    | expression TOK_EQ additive_expression
    | expression TOK_NE additive_expression
    ;

/*
 * ADDITIVE EXPRESSION - Left recursive
 * additive-expression -> term | additive-expression addop term
 */
additive_expression
    : term
    | additive_expression TOK_PLUS term
    | additive_expression TOK_MINUS term
    ;

/*
 * TERM - Left recursive
 * term -> factor | term mulop factor
 */
term
    : factor
    | term TOK_MULT factor
    | term TOK_DIV factor
    ;

/*
 * FACTOR
 * factor -> "(" expression ")" | var | NUM
 */
factor
    : TOK_LPAREN expression TOK_RPAREN
    | var
    | TOK_NUM
    ;

%%

int main(int argc, char **argv) {
    if (argc > 2) {
        fprintf(stderr, "Usage: %s [input_file]\n", argv[0]);
        return EXIT_FAILURE;
    }

    if (argc == 2) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            perror("Failed to open input file");
            return EXIT_FAILURE;
        }
    }

    int result = yyparse();

    if (yyin && yyin != stdin) {
        fclose(yyin);
    }

    if (result == 0) {
        printf("Parsing completed successfully.\n");
        return EXIT_SUCCESS;
    } else {
        return EXIT_FAILURE;
    }
}
