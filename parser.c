#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser_tokens.h"

extern int yylex(void);
extern FILE *yyin;

static int lookahead;

static const char *token_name(int token) {
    switch (token) {
        case TOK_EOF: return "EOF";
        case TOK_PROGRAM: return "PROGRAM";
        case TOK_IF: return "IF";
        case TOK_ELSE: return "ELSE";
        case TOK_INT: return "INT";
        case TOK_FLOAT: return "FLOAT";
        case TOK_WHILE: return "WHILE";
        case TOK_ID: return "ID";
        case TOK_NUM: return "NUM";
        case TOK_PLUS: return "PLUS";
        case TOK_MINUS: return "MINUS";
        case TOK_MULT: return "MULT";
        case TOK_DIV: return "DIV";
        case TOK_LE: return "LE";
        case TOK_LT: return "LT";
        case TOK_GE: return "GE";
        case TOK_GT: return "GT";
        case TOK_EQ: return "EQ";
        case TOK_NE: return "NE";
        case TOK_ASSIGN: return "ASSIGN";
        case TOK_SEMI: return "SEMI";
        case TOK_COMMA: return "COMMA";
        case TOK_LPAREN: return "LPAREN";
        case TOK_RPAREN: return "RPAREN";
        case TOK_LBRACKET: return "LBRACKET";
        case TOK_RBRACKET: return "RBRACKET";
        case TOK_LBRACE: return "LBRACE";
        case TOK_RBRACE: return "RBRACE";
        default: return "UNKNOWN";
    }
}

static void syntax_error(const char *expected) {
    fprintf(stderr,
            "Syntax error at line %d: found %s \"%s\", expected %s\n",
            token_line,
            token_name(lookahead),
            token_lexeme,
            expected);
    exit(EXIT_FAILURE);
}

void parser_lexical_error(const char* message, const char* lexeme, int line, int col) {
    fprintf(stderr, "Lexical error at line %d, col %d: %s \"%s\"\n", line, col, message, lexeme);
    exit(EXIT_FAILURE);
}

static void advance(void) {
    lookahead = yylex();
    if (lookahead == TOK_EOF) {
        token_line = scanner_line_num;
        token_col = scanner_col_num;
        snprintf(token_lexeme, sizeof(token_lexeme), "<EOF>");
    }
}

static void match(int expected) {
    if (lookahead == expected) {
        advance();
    } else {
        syntax_error(token_name(expected));
    }
}

static int is_relop(int token) {
    return token == TOK_LE || token == TOK_LT || token == TOK_GT || token == TOK_GE || token == TOK_EQ || token == TOK_NE;
}

static int starts_statement(int token) {
    return token == TOK_ID || token == TOK_LBRACE || token == TOK_IF || token == TOK_WHILE;
}

static void parse_program(void);
static void parse_declaration_list(void);
static void parse_var_declaration(void);
static void parse_type_specifier(void);
static void parse_statement_list(void);
static void parse_statement(void);
static void parse_assignment_stmt(void);
static void parse_var(void);
static void parse_compound_stmt(void);
static void parse_selection_stmt(void);
static void parse_iteration_stmt(void);
static void parse_expression(void);
static void parse_additive_expression(void);
static void parse_term(void);
static void parse_factor(void);

static void parse_program(void) {
    match(TOK_PROGRAM);
    match(TOK_ID);
    match(TOK_LBRACE);
    parse_declaration_list();
    parse_statement_list();
    match(TOK_RBRACE);

    if (lookahead != TOK_EOF) {
        syntax_error("EOF");
    }
}

static void parse_declaration_list(void) {
    if (lookahead != TOK_INT && lookahead != TOK_FLOAT) {
        syntax_error("INT or FLOAT");
    }

    while (lookahead == TOK_INT || lookahead == TOK_FLOAT) {
        parse_var_declaration();
    }
}

static void parse_var_declaration(void) {
    parse_type_specifier();
    match(TOK_ID);

    if (lookahead == TOK_LBRACKET) {
        match(TOK_LBRACKET);
        match(TOK_NUM);
        match(TOK_RBRACKET);
    }

    match(TOK_SEMI);
}

static void parse_type_specifier(void) {
    if (lookahead == TOK_INT) {
        match(TOK_INT);
    } else if (lookahead == TOK_FLOAT) {
        match(TOK_FLOAT);
    } else {
        syntax_error("INT or FLOAT");
    }
}

static void parse_statement_list(void) {
    if (!starts_statement(lookahead)) {
        return;
    }

    parse_statement();

    while (lookahead == TOK_SEMI) {
        match(TOK_SEMI);
        parse_statement();
    }
}

static void parse_statement(void) {
    if (lookahead == TOK_ID) {
        parse_assignment_stmt();
    } else if (lookahead == TOK_LBRACE) {
        parse_compound_stmt();
    } else if (lookahead == TOK_IF) {
        parse_selection_stmt();
    } else if (lookahead == TOK_WHILE) {
        parse_iteration_stmt();
    } else {
        syntax_error("ID, LBRACE, IF, or WHILE");
    }
}

static void parse_assignment_stmt(void) {
    parse_var();
    match(TOK_ASSIGN);
    parse_expression();
}

static void parse_var(void) {
    match(TOK_ID);

    if (lookahead == TOK_LBRACKET) {
        match(TOK_LBRACKET);
        parse_expression();
        match(TOK_RBRACKET);
    }
}

static void parse_compound_stmt(void) {
    match(TOK_LBRACE);
    parse_statement_list();
    match(TOK_RBRACE);
}

static void parse_selection_stmt(void) {
    match(TOK_IF);
    match(TOK_LPAREN);
    parse_expression();
    match(TOK_RPAREN);
    parse_statement();

    if (lookahead == TOK_ELSE) {
        match(TOK_ELSE);
        parse_statement();
    }
}

static void parse_iteration_stmt(void) {
    match(TOK_WHILE);
    match(TOK_LPAREN);
    parse_expression();
    match(TOK_RPAREN);
    parse_statement();
}

static void parse_expression(void) {
    parse_additive_expression();

    if (is_relop(lookahead)) {
        advance();
        parse_additive_expression();
    }
}

static void parse_additive_expression(void) {
    parse_term();

    while (lookahead == TOK_PLUS || lookahead == TOK_MINUS) {
        advance();
        parse_term();
    }
}

static void parse_term(void) {
    parse_factor();

    while (lookahead == TOK_MULT || lookahead == TOK_DIV) {
        advance();
        parse_factor();
    }
}

static void parse_factor(void) {
    if (lookahead == TOK_LPAREN) {
        match(TOK_LPAREN);
        parse_expression();
        match(TOK_RPAREN);
    } else if (lookahead == TOK_ID) {
        parse_var();
    } else if (lookahead == TOK_NUM) {
        match(TOK_NUM);
    } else {
        syntax_error("LPAREN, ID, or NUM");
    }
}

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

    advance();
    parse_program();
    printf("Parsing completed successfully.\n");

    if (yyin && yyin != stdin) {
        fclose(yyin);
    }

    return EXIT_SUCCESS;
}
