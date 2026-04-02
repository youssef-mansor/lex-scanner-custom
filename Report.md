# Project Report: C- Lexical Analyzer

## 0. Introduction

C- is a small, statically typed subset of C defined in Appendix A of _Compiler Construction: Principles and Practice_ (Louden, 1997). It supports integers, arrays, and functions, and is commonly used as a teaching language for implementing full compiler pipelines.

This project implements the **lexical analysis** phase: a Flex-based scanner that converts a raw C- source file into a flat stream of annotated tokens, or emits precise error messages when it encounters invalid input.

The token categories recognized are:

| Category | Examples |
|---|---|
| Keywords | `if`, `else`, `int`, `return`, `void`, `while` |
| Identifiers (ID) | `x`, `file.name`, `user#data` |
| Numbers (NUM) | `42`, `3.14`, `5.e10`, `1.2E-3` |
| Operators | `+`, `-`, `*`, `/`, `<=`, `>=`, `==`, `!=`, `=` |
| Delimiters | `;`, `,`, `(`, `)`, `[`, `]`, `{`, `}` |
| Comments | `/* ... */` (stripped silently) |

The language alphabet consists of ASCII letters, digits, the symbols `.`, `#`, `$`, `_`, the operators and delimiters above, whitespace, and `/*` ... `*/` comments. Any other character is outside the alphabet and triggers an error.

## 1. Design Decisions and Assumptions

* **Token Precedence**: Keywords are prioritized by appearing before the generic `ID` rule in the Flex specification. Multi-character operators (e.g., `<=`, `==`) are listed before single-character ones (e.g., `<`, `=`) to ensure correct matching.
* **Error Handling Strategy**:
    * **Comment Error**: An exclusive start condition `%x COMMENT` is used so that comment content is consumed by its own private rule set and never accidentally matched by the main rules. Within `<COMMENT>`, a `<<EOF>>` rule is required because Flex's built-in EOF handling would silently terminate the scanner; overriding it allows a meaningful error to be emitted before stopping. The scanner then calls `yyterminate()` to avoid a second EOF trigger.
    * **Malformed ID/NUM**: Rather than using the catch-all `.` to handle bad tokens character-by-character (which would produce many confusing single-character errors), dedicated `ERR_ID` and `ERR_NUM` patterns greedily consume the entire invalid lexeme in one match. `ERR_ID` is placed *after* `{ID}` so a fully valid identifier wins via Flex's earlier-rule-wins tie-break; `ERR_ID` only fires when the string fails the valid `{ID}` pattern. Similarly, `ERR_NUM` fires only when the exponent marker appears without a following digit.
    * **Alphabet Violation**: A catch-all `.` at the end of the rules handles any single character not matched by any earlier rule (i.e., characters outside the C- alphabet such as `@`, `%`, `!` alone, etc.).


* **Location Tracking**: Every rule updates `col_num` by `yyleng`. Newlines reset `col_num` and increment `line_num`, providing high-fidelity error reporting.

* **Assumptions and Limitations**:
    * Numbers like `5.e10` (decimal point with empty fractional part before exponent) are treated as valid per the grammar rule `digit+ "." digit*` — the fractional part is zero or more digits.
    * Identifiers may contain at most one special symbol character (`.`, `#`, `$`, `_`), and it must be followed by at least one alphanumeric character. A trailing symbol or two consecutive symbols is an error.
    * The scanner recovers from all lexical errors and continues tokenizing subsequent input — it does not abort on the first error.
    * Nested comments are not supported; `/* /* */` closes at the first `*/`.


## 2. Instructions to Run the Program

1. **Build**: Run `make` to generate the scanner from `scanner.l`.
2. **Test**: Run `make test` to automatically process all files in the `tests/` directory.
3. **Manual Execution**: Use `./scanner < [input_file]` to scan a specific file.

## 3. Directory Structure

```text
.
├── Makefile
├── README.md
├── Report.md
├── scanner.l
└── tests
    ├── 01_valid_tokens.txt
    ├── 02_unclosed_comments.txt
    ├── 03_illegal_alphabet.txt
    ├── 04_invalid_identifiers.txt
    ├── 05_invalid_numbers.txt
    ├── 06_no_space_separation.txt
    ├── 07_appendix_a_syntax.txt
    ├── 08_case_sensitivity.txt
    ├── 09_operator_precedence.txt
    ├── 10_dense_syntax.txt
    └── 11_id_edge_cases.txt
    └── 12_invalid_symbol_sequences.txt

```

## 4. Test Inputs and Outputs

| Test Case | Actual Output (abbreviated) |
| --- | --- |
| **01_valid_tokens.txt** | `Line 1, Col 1: <ID, "var1">` · `Line 2, Col 1: <ID, "file.name">` · `Line 3, Col 1: <ID, "user#data">` · `Line 4, Col 1: <NUM, "123">` · `Line 5, Col 1: <NUM, "12.34">` · `Line 6, Col 1: <NUM, "5.e10">` |
| **02_unclosed_comments.txt** | `Error at line 2, col 44: End of file reached inside comment ""` |
| **03_illegal_alphabet.txt** | `Line 1, Col 1: <ID, "var">` · `Error at line 1, col 5: Character not in alphabet "@"` · `Line 1, Col 7: <ID, "value">` · `Error at line 2, col 7: Character not in alphabet "%"` · `Line 2, Col 9: <NUM, "100">` |
| **04_invalid_identifiers.txt** | `Error at line 1, col 1: Signal a wrong identifier "a#"` · `Error at line 2, col 1: Signal a wrong identifier "var."` · `Error at line 3, col 1: Signal a wrong identifier "id$"` |
| **05_invalid_numbers.txt** | `Error at line 1, col 1: Signal a wrong number "23e+"` · `Error at line 2, col 1: Signal a wrong number "12.5E-"` · `Error at line 3, col 1: Signal a wrong number "45.e"` |
| **06_no_space_separation.txt** | `Line 1, Col 1: <NUM, "12">` · `Line 1, Col 3: <ID, "ab">` · `Line 2, Col 1: <NUM, "55">` · `Line 2, Col 3: <ID, "variable_name">` · `Line 3, Col 1: <NUM, "1.2">` · `Line 3, Col 4: <ID, "float_id">` |
| **07_appendix_a_syntax.txt** | `<INT, "int">` · `<ID, "main">` · `<LPAREN, "(">` · `<VOID, "void">` · `<RPAREN, ")">` · `<LBRACE, "{">` · `<INT, "int">` · `<ID, "x">` · `<ASSIGN, "=">` · `<NUM, "10">` · `<SEMI, ";">` · `<IF, "if">` · `<ID, "x">` · `<LE, "<=">` · `<NUM, "20">` · `<RETURN, "return">` · … |
| **08_case_sensitivity.txt** | `Line 1, Col 1: <IF, "if">` · `<ID, "IF">` · `<ID, "If">` · `<ID, "iF">` · `Line 2, Col 1: <INT, "int">` · `<ID, "INT">` |
| **09_operator_precedence.txt** | `<LE, "<=">` · `<LT, "<">` · `<EQ, "==">` · `<ASSIGN, "=">` · `<GE, ">=">` · `<GT, ">">` · `<NE, "!=">` |
| **10_dense_syntax.txt** | `<ID, "count">` · `<ASSIGN, "=">` · `<ID, "count">` · `<PLUS, "+">` · `<NUM, "1">` · `<SEMI, ";">` · `<IF, "if">` · `<LPAREN, "(">` · `<ID, "x">` · `<LE, "<=">` · `<NUM, "10">` · `<RPAREN, ")">` · `<RETURN, "return">` · `<SEMI, ";">` |
| **11_id_edge_cases.txt** | `Line 1, Col 1: <ID, "alpha.omega">` · `Line 2, Col 1: <ID, "beta#test">` · `Line 3, Col 1: <ID, "gamma_value">` · `Line 4, Col 1: <ID, "delta$price">` |
| **12_invalid_symbol_sequences.txt** | `Error at line 1, col 1: Signal a wrong identifier "a##b"` · `Error at line 2, col 1: Signal a wrong identifier "var_#data"` · `Error at line 3, col 1: Signal a wrong identifier "id..test"` · `Error at line 4, col 1: Signal a wrong identifier "user$$123"` · `Error at line 5, col 1: Signal a wrong identifier "a#"` |

## 5. Assignment 2 Extension: Recursive-Descent Parser

The project is extended with a hand-written recursive-descent parser that uses a parser-specific Flex scanner.

### 5.1 Parser Components

- `parser_tokens.h`: token enum and shared token metadata.
- `parser_scanner.l`: scanner that returns token codes (instead of printing token lines).
- `parser.c`: one parsing function per nonterminal with single-token lookahead.

### 5.2 Grammar Handling

Left-recursive productions are implemented in iterative form to make them LL-friendly:

- `additive-expression` and `term` are parsed as loop chains for left-associative operators.
- `statement-list` is parsed as `statement (';' statement)* | empty`.
- `declaration-list` is parsed as one-or-more declarations.

Operator precedence is preserved by parse order:

1. `factor`
2. `term` (`*`, `/`)
3. `additive-expression` (`+`, `-`)
4. `expression` optional relational operator

### 5.3 Syntax Error Output

On first syntax error, parsing terminates and reports:

- line number
- the lookahead token encountered
- expected token(s)

Example format:

`Syntax error at line 3: found SEMI ";", expected RPAREN`

When no syntax errors are found, output is:

`Parsing completed successfully.`