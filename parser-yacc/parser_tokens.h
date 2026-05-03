#ifndef PARSER_TOKENS_H
#define PARSER_TOKENS_H

typedef enum {
    TOK_EOF = 0,
    TOK_PROGRAM = 256,
    TOK_IF,
    TOK_ELSE,
    TOK_INT,
    TOK_FLOAT,
    TOK_WHILE,
    TOK_ID,
    TOK_NUM,
    TOK_PLUS,
    TOK_MINUS,
    TOK_MULT,
    TOK_DIV,
    TOK_LE,
    TOK_LT,
    TOK_GE,
    TOK_GT,
    TOK_EQ,
    TOK_NE,
    TOK_ASSIGN,
    TOK_SEMI,
    TOK_COMMA,
    TOK_LPAREN,
    TOK_RPAREN,
    TOK_LBRACKET,
    TOK_RBRACKET,
    TOK_LBRACE,
    TOK_RBRACE
} TokenType;

extern int token_line;
extern int token_col;
extern char token_lexeme[256];

extern int scanner_line_num;
extern int scanner_col_num;

#endif
