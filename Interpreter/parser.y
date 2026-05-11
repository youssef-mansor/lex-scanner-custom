%{

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

extern int yylex(void);
extern FILE *yyin;
extern int scanner_line_num;
extern int scanner_col_num;

#define MAX_SYMBOLS 1000
#define MAX_SCOPE 100

typedef struct {
    char name[256];
    int type;
    int value;
    double fvalue;
    int line;
    int is_array;
    int array_size;
    int *array_values;
} Symbol;

typedef struct {
    Symbol symbols[MAX_SYMBOLS];
    int count;
} SymbolTable;

SymbolTable symbol_table;
int scope_level = 0;

int TYPE_INT = 1;
int TYPE_FLOAT = 2;

void yyerror(const char *message) {
    fprintf(stderr, "Semantic error at line %d: %s\n", scanner_line_num, message);
}

void parser_lexical_error(const char* message, const char* lexeme, int line, int col) {
    fprintf(stderr, "Lexical error at line %d, col %d: %s \"%s\"\n", line, col, message, lexeme);
    exit(EXIT_FAILURE);
}

void init_symbol_table() {
    symbol_table.count = 0;
}

int lookup_symbol(const char *name) {
    for (int i = 0; i < symbol_table.count; i++) {
        if (strcmp(symbol_table.symbols[i].name, name) == 0) {
            return i;
        }
    }
    return -1;
}

void add_symbol(const char *name, int type, int line, int is_array, int array_size) {
    if (lookup_symbol(name) != -1) {
        char err[256];
        sprintf(err, "Variable '%s' already declared at line %d", name, symbol_table.symbols[lookup_symbol(name)].line);
        yyerror(err);
        return;
    }
    
    if (symbol_table.count >= MAX_SYMBOLS) {
        yyerror("Symbol table overflow");
        return;
    }
    
    strcpy(symbol_table.symbols[symbol_table.count].name, name);
    symbol_table.symbols[symbol_table.count].type = type;
    symbol_table.symbols[symbol_table.count].line = line;
    symbol_table.symbols[symbol_table.count].value = 0;
    symbol_table.symbols[symbol_table.count].fvalue = 0.0;
    symbol_table.symbols[symbol_table.count].is_array = is_array;
    symbol_table.symbols[symbol_table.count].array_size = array_size;
    
    if (is_array) {
        symbol_table.symbols[symbol_table.count].array_values = (int *)malloc(array_size * sizeof(int));
        for (int i = 0; i < array_size; i++) {
            symbol_table.symbols[symbol_table.count].array_values[i] = 0;
        }
    }
    
    symbol_table.count++;
}

void print_symbol_table() {
    printf("\n========== SYMBOL TABLE ==========\n");
    printf("%-20s %-10s %-10s %-10s\n", "Name", "Type", "Value", "Line");
    printf("==================================\n");
    for (int i = 0; i < symbol_table.count; i++) {
        const char *type_str = (symbol_table.symbols[i].type == TYPE_INT) ? "int" : "float";
        if (symbol_table.symbols[i].is_array) {
            printf("%-20s %-10s %s[%d]     %-10d\n", 
                symbol_table.symbols[i].name, 
                type_str,
                "[array]",
                symbol_table.symbols[i].array_size,
                symbol_table.symbols[i].line);
        } else {
            printf("%-20s %-10s %-10d %-10d\n", 
                symbol_table.symbols[i].name, 
                type_str, 
                symbol_table.symbols[i].value,
                symbol_table.symbols[i].line);
        }
    }
    printf("==================================\n");
}

%}

%union {
    char id_val[256];
    double num_val;
    struct {
        int type;
        int value;
        double fvalue;
    } expr_val;
    struct {
        int type;
        int value;
        double fvalue;
        char name[256];
    } var_val;
}

%token TOK_PROGRAM
%token TOK_IF
%token TOK_ELSE
%token TOK_INT
%token TOK_FLOAT
%token TOK_WHILE
%token TOK_READ
%token TOK_WRITE
%token <id_val> TOK_ID
%token <num_val> TOK_NUM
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

%type <expr_val> expression additive_expression term factor
%type <var_val> var
%type <expr_val> comparison_expression
%type <num_val> type_specifier

%start program

%left TOK_PLUS TOK_MINUS
%left TOK_MULT TOK_DIV
%left TOK_LE TOK_LT TOK_GE TOK_GT TOK_EQ TOK_NE

%%

program
    : TOK_PROGRAM TOK_ID TOK_LBRACE declaration_list statement_list TOK_RBRACE
    {
        print_symbol_table();
    }
    ;

declaration_list
    : 
    | var_declaration
    | declaration_list var_declaration
    ;

var_declaration
    : type_specifier TOK_ID TOK_SEMI
    {
        int type = ($1 == TOK_INT) ? TYPE_INT : TYPE_FLOAT;
        add_symbol($2, type, scanner_line_num, 0, 0);
    }
    | type_specifier TOK_ID TOK_LBRACKET TOK_NUM TOK_RBRACKET TOK_SEMI
    {
        int type = ($1 == TOK_INT) ? TYPE_INT : TYPE_FLOAT;
        add_symbol($2, type, scanner_line_num, 1, $4);
    }
    ;

type_specifier
    : TOK_INT
    {
        $$ = TOK_INT;
    }
    | TOK_FLOAT
    {
        $$ = TOK_FLOAT;
    }
    ;

statement_list
    : 
    | statement
    | statement_list TOK_SEMI statement
    ;

statement
    : assignment_stmt
    | compound_stmt
    | selection_stmt
    | iteration_stmt
    | read_stmt
    | write_stmt
    ;

assignment_stmt
    : var TOK_ASSIGN expression
    {
        int idx = lookup_symbol($1.name);
        if (idx == -1) {
            char err[256];
            sprintf(err, "Variable '%s' not declared", $1.name);
            yyerror(err);
        } else {
            if (symbol_table.symbols[idx].type != $3.type) {
                char err[256];
                sprintf(err, "Type mismatch in assignment to '%s'", $1.name);
                yyerror(err);
            } else {
                symbol_table.symbols[idx].value = $3.value;
                symbol_table.symbols[idx].fvalue = $3.fvalue;
            }
        }
    }
    ;

read_stmt
    : TOK_READ var_list
    ;

var_list
    : var
    {
        int idx = lookup_symbol($1.name);
        if (idx == -1) {
            char err[256];
            sprintf(err, "Variable '%s' not declared", $1.name);
            yyerror(err);
        } else {
            printf("Input for %s: ", $1.name);
            if (symbol_table.symbols[idx].type == TYPE_INT) {
                scanf("%d", &symbol_table.symbols[idx].value);
            } else {
                scanf("%f", &symbol_table.symbols[idx].fvalue);
            }
        }
    }
    | var_list TOK_COMMA var
    {
        int idx = lookup_symbol($3.name);
        if (idx == -1) {
            char err[256];
            sprintf(err, "Variable '%s' not declared", $3.name);
            yyerror(err);
        } else {
            printf("Input for %s: ", $3.name);
            if (symbol_table.symbols[idx].type == TYPE_INT) {
                scanf("%d", &symbol_table.symbols[idx].value);
            } else {
                scanf("%f", &symbol_table.symbols[idx].fvalue);
            }
        }
    }
    ;

write_stmt
    : TOK_WRITE expression_list
    {
        printf("\n");
    }
    ;

expression_list
    : expression
    {
        if ($1.type == TYPE_INT) {
            printf("%d", $1.value);
        } else {
            printf("%.2f", $1.fvalue);
        }
    }
    | expression_list TOK_COMMA expression
    {
        if ($3.type == TYPE_INT) {
            printf(" %d", $3.value);
        } else {
            printf(" %.2f", $3.fvalue);
        }
    }
    ;

var
    : TOK_ID
    {
        strcpy($$.name, $1);
        int idx = lookup_symbol($1);
        if (idx != -1) {
            $$.type = symbol_table.symbols[idx].type;
            $$.value = symbol_table.symbols[idx].value;
            $$.fvalue = symbol_table.symbols[idx].fvalue;
        }
    }
    ;

compound_stmt
    : TOK_LBRACE statement_list TOK_RBRACE
    ;

selection_stmt
    : TOK_IF TOK_LPAREN expression TOK_RPAREN statement
    {
        if ($3.value == 0) {
        }
    }
    | TOK_IF TOK_LPAREN expression TOK_RPAREN statement TOK_ELSE statement
    {
        if ($3.value == 0) {
        }
    }
    ;

iteration_stmt
    : TOK_WHILE TOK_LPAREN expression TOK_RPAREN statement
    {
    }
    ;

expression
    : comparison_expression
    {
        $$ = $1;
    }
    ;

comparison_expression
    : additive_expression
    {
        $$ = $1;
    }
    | comparison_expression TOK_LE additive_expression
    {
        $$.type = TYPE_INT;
        $$.value = ($1.value <= $3.value) ? 1 : 0;
    }
    | comparison_expression TOK_LT additive_expression
    {
        $$.type = TYPE_INT;
        $$.value = ($1.value < $3.value) ? 1 : 0;
    }
    | comparison_expression TOK_GE additive_expression
    {
        $$.type = TYPE_INT;
        $$.value = ($1.value >= $3.value) ? 1 : 0;
    }
    | comparison_expression TOK_GT additive_expression
    {
        $$.type = TYPE_INT;
        $$.value = ($1.value > $3.value) ? 1 : 0;
    }
    | comparison_expression TOK_EQ additive_expression
    {
        $$.type = TYPE_INT;
        $$.value = ($1.value == $3.value) ? 1 : 0;
    }
    | comparison_expression TOK_NE additive_expression
    {
        $$.type = TYPE_INT;
        $$.value = ($1.value != $3.value) ? 1 : 0;
    }
    ;

additive_expression
    : term
    {
        $$ = $1;
    }
    | additive_expression TOK_PLUS term
    {
        if ($1.type != $3.type) {
            yyerror("Type mismatch in addition");
            $$.type = TYPE_INT;
            $$.value = 0;
        } else {
            $$.type = $1.type;
            $$.value = $1.value + $3.value;
            $$.fvalue = $1.fvalue + $3.fvalue;
        }
    }
    | additive_expression TOK_MINUS term
    {
        if ($1.type != $3.type) {
            yyerror("Type mismatch in subtraction");
            $$.type = TYPE_INT;
            $$.value = 0;
        } else {
            $$.type = $1.type;
            $$.value = $1.value - $3.value;
            $$.fvalue = $1.fvalue - $3.fvalue;
        }
    }
    ;

term
    : factor
    {
        $$ = $1;
    }
    | term TOK_MULT factor
    {
        if ($1.type != $3.type) {
            yyerror("Type mismatch in multiplication");
            $$.type = TYPE_INT;
            $$.value = 0;
        } else {
            $$.type = $1.type;
            $$.value = $1.value * $3.value;
            $$.fvalue = $1.fvalue * $3.fvalue;
        }
    }
    | term TOK_DIV factor
    {
        if ($1.type != $3.type) {
            yyerror("Type mismatch in division");
            $$.type = TYPE_INT;
            $$.value = 0;
        } else if ($3.value == 0) {
            yyerror("Division by zero");
            $$.type = TYPE_INT;
            $$.value = 0;
        } else {
            $$.type = $1.type;
            $$.value = $1.value / $3.value;
            $$.fvalue = $1.fvalue / $3.fvalue;
        }
    }
    ;

factor
    : TOK_LPAREN expression TOK_RPAREN
    {
        $$ = $2;
    }
    | var
    {
        int idx = lookup_symbol($1.name);
        if (idx == -1) {
            char err[256];
            sprintf(err, "Variable '%s' not declared", $1.name);
            yyerror(err);
            $$.type = TYPE_INT;
            $$.value = 0;
        } else {
            $$.type = symbol_table.symbols[idx].type;
            $$.value = symbol_table.symbols[idx].value;
            $$.fvalue = symbol_table.symbols[idx].fvalue;
        }
    }
    | TOK_NUM
    {
        if ($1 == (int)$1) {
            $$.type = TYPE_INT;
            $$.value = (int)$1;
            $$.fvalue = $1;
        } else {
            $$.type = TYPE_FLOAT;
            $$.value = (int)$1;
            $$.fvalue = $1;
        }
    }
    ;

%%

int main(int argc, char **argv) {
    if (argc > 2) {
        fprintf(stderr, "Usage: %s [input_file]\n", argv[0]);
        return EXIT_FAILURE;
    }

    init_symbol_table();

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
        printf("\nInterpreter completed successfully.\n");
        return EXIT_SUCCESS;
    } else {
        return EXIT_FAILURE;
    }
}
