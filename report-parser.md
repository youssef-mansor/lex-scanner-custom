# Parser Report (Assignment 2)

## 1) Implementation Issues and Decisions

### 1.1 Grammar-to-Parser Mapping
The assignment grammar contains left-recursive productions that cannot be used directly in a recursive-descent parser. The implementation keeps the same language behavior while rewriting parse logic into LL-friendly forms:

- `declaration-list` is parsed as one-or-more declarations.
- `statement-list` is parsed as `statement (';' statement)* | empty`.
- `additive-expression` is parsed iteratively as `term { (+|-) term }`.
- `term` is parsed iteratively as `factor { (*|/) factor }`.

This preserves precedence and left associativity while avoiding infinite recursion.

### 1.2 Scanner/Parser Integration Choice
A parser-specific scanner was introduced instead of reusing the token-printing scanner directly.

- Existing scanner (`scanner.l`) prints tokens for lexical assignment output.
- Parser scanner (`parser_scanner.l`) returns token codes and token metadata (line/column/lexeme) to the parser.

This separation prevents conflicts between lexical-assignment output formatting and parser needs.

### 1.3 Token Set Decisions
The parser assignment grammar requires symbols not present in the original lexical assignment keyword set:

- `Program` keyword (capital P)
- `float` keyword

These were added in parser mode so the parser follows assignment grammar exactly.

### 1.4 Statement Separation Decision
Given rule 5 (`statement-list -> statement-list ; statement | empty`), statements are explicitly separated by semicolons inside `statement-list`.

Consequences:
- `x=1` alone in statement-list is valid.
- `x=1; y=2` is valid.
- A trailing separator before `}` (e.g., `x=1; }`) is invalid because a statement must follow `;`.

### 1.5 Error Strategy Decision
The parser terminates at first syntax error (as allowed by assignment instructions).
---

## 2) Handling Syntax Errors

### 2.1 Required Error Information
On syntax error, output includes:

1. Line number
2. Lookahead token actually found
3. Expected token(s)

Implemented message format:

`Syntax error at line <line>: found <TOKEN_NAME> "<lexeme>", expected <expected set>`

Example:

`Syntax error at line 3: found SEMI ";", expected RPAREN`

### 2.2 Lexical Errors in Parser Mode
If invalid lexical input appears during parser runs (wrong identifier/number, illegal alphabet, unclosed comment), parser scanner reports lexical error and terminates.

Format:

`Lexical error at line <line>, col <col>: <message> "<lexeme>"`

### 2.3 Why First-Error Termination
- Matches assignment (error recovery not required).
- Avoids cascaded, misleading secondary errors.
- Produces stable expected output for test cases.

---

## 3) Test Cases Coverage

Parser tests are organized in `parser_tests/` and cover both acceptance and rejection paths.

### 3.1 Valid Syntax Coverage

- Basic declarations + assignment + loop: `01_valid_basic.txt`
- `if/else` statement form: `02_valid_if_else.txt`
- Nested compounds and control flow: `05_valid_nested_compound.txt`
- Array indexing and arithmetic precedence: `06_valid_array_and_precedence.txt`
- Dangling-else binding behavior: `07_valid_dangling_else.txt`

Expected result for valid inputs:

`Parsing completed successfully.`

### 3.2 Invalid Syntax Coverage

- Missing right parenthesis in expression: `03_invalid_missing_rparen.txt`
- Trailing semicolon with missing statement: `04_invalid_trailing_semicolon.txt`
- Declaration missing type specifier: `08_invalid_missing_type.txt`
- Missing `Program` keyword: `09_invalid_missing_program_keyword.txt`
- Relational expression missing right operand: `10_invalid_unexpected_relop.txt`

Expected result for invalid inputs:

A single deterministic syntax error line with line number, found token, and expected token(s).

---

## 4) Expected Output (Per Test)

| Test File | Category | Expected Output |
|---|---|---|
| `parser_tests/01_valid_basic.txt` | Valid | `Parsing completed successfully.` |
| `parser_tests/02_valid_if_else.txt` | Valid | `Parsing completed successfully.` |
| `parser_tests/03_invalid_missing_rparen.txt` | Invalid | `Syntax error at line 3: found SEMI ";", expected RPAREN` |
| `parser_tests/04_invalid_trailing_semicolon.txt` | Invalid | `Syntax error at line 4: found RBRACE "}", expected ID, LBRACE, IF, or WHILE` |
| `parser_tests/05_valid_nested_compound.txt` | Valid | `Parsing completed successfully.` |
| `parser_tests/06_valid_array_and_precedence.txt` | Valid | `Parsing completed successfully.` |
| `parser_tests/07_valid_dangling_else.txt` | Valid | `Parsing completed successfully.` |
| `parser_tests/08_invalid_missing_type.txt` | Invalid | `Syntax error at line 2: found ID "x", expected INT or FLOAT` |
| `parser_tests/09_invalid_missing_program_keyword.txt` | Invalid | `Syntax error at line 1: found ID "ProgramX", expected PROGRAM` |
| `parser_tests/10_invalid_unexpected_relop.txt` | Invalid | `Syntax error at line 4: found RPAREN ")", expected LPAREN, ID, or NUM` |

---

## 5) Run Instructions for Reproducing Expected Output

1. Build parser:
   - `make all-parser`
2. Run full parser tests:
   - `make test-parser`
3. Run a single input manually:
   - `./parser parser_tests/06_valid_array_and_precedence.txt`

This test suite currently demonstrates correct success-path parsing and deterministic first-error reporting aligned with assignment requirements.
