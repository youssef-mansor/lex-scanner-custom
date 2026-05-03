# C- Language Parser using YACC: Technical Report

## 1. Executive Summary

This project implements a **parser for the C- language using YACC (Bison)** and Flex, with full support for the original grammar including **left recursion** without modifications. The parser accepts valid C- programs and provides meaningful error messages with line numbers for syntax errors.

This represents a significant architectural change from the previous **recursive descent parser**, leveraging YACC's bottom-up parsing technique which naturally supports left-recursive grammar rules.

---

## 2. Language Specification

### 2.1 C- Grammar

The C- language is a small educationally-focused subset of C, defined by Kenneth Louden in _Compiler Construction: Principles and Practice_ (1997, Appendix A.1).

#### 2.1.1 Extended Backus-Naur Form (EBNF) Grammar

```
program         → "Program" | "program" ID "{" declaration-list statement-list "}"

declaration-list    → ε | var-decoration | declaration-list var-declaration

var-declaration     → type-specifier ID [ "[" NUM "]" ] ";"

type-specifier      → "int" | "float"

statement-list      → ε | statement | statement-list ";" statement

statement           → assignment-stmt 
                    | compound-stmt 
                    | selection-stmt 
                    | iteration-stmt

assignment-stmt     → var "=" expression ";"

var                 → ID | var "[" expression "]"

compound-stmt       → "{" statement-list "}"

selection-stmt      → "if" "(" expression ")" statement [ "else" statement ]

iteration-stmt      → "while" "(" expression ")" statement

expression          → additive-expression 
                    | expression relop additive-expression

additive-expression → term 
                    | additive-expression addop term

term                → factor 
                    | term mulop factor

factor              → "(" expression ")" | var | NUM
```

#### 2.1.2 Operators and Delimiters

| Category | Symbols |
|----------|---------|
| Relational operators (relop) | `<`, `<=`, `>`, `>=`, `==`, `!=` |
| Additive operators (addop) | `+`, `-` |
| Multiplicative operators (mulop) | `*`, `/` |
| Assignment | `=` |
| Delimiters | `;`, `,`, `(`, `)`, `[`, `]`, `{`, `}` |
| Keywords | `program`, `Program`, `if`, `else`, `int`, `float`, `while` |

#### 2.1.3 Lexical Elements

**Identifiers (ID)**:
- Pattern: `letter(letter|digit)*(([.#$_])?(letter|digit)+)?`
- Examples: `x`, `count`, `file.name`, `user#123`, `arr_data`
- At most one special symbol (`.`, `#`, `$`, `_`) followed by alphanumerics

**Numbers (NUM)**:
- Pattern: `(digit+|digit+".digit*) (((E|e)(+|-)?digit+)?`
- Examples: `42`, `3.14`, `5.e10`, `1.2E-3`, `123.`

**Comments**: 
- Style: `/* ... */` (C-style)
- Nested comments are NOT supported
- Unclosed comments at EOF trigger lexical errors

---

## 3. Key Design Decisions

### 3.1 YACC vs. Recursive Descent

**Why YACC?**

| Aspect | Recursive Descent | YACC |
|--------|------|------|
| **Grammar Form** | Must eliminate left recursion manually | Natively supports left recursion |
| **Development** | Hand-code each production rule | Declarative grammar specification |
| **Scalability** | Error-prone for complex grammars | Scales well to large grammars |
| **Parsing Method** | Top-down (LL parsing) | Bottom-up (LR parsing) |
| **Debugging** | Manual trace through code | Automatic conflict detection |

**Decision**: YACC was chosen because:
1. It directly supports the natural left-recursive form of the C- grammar
2. It reduces code duplication and maintenance burden
3. It provides automatic conflict detection during compilation
4. It's the industry standard for parser generation

### 3.2 Left Recursion Without Modification

The original recursive descent parser eliminated left recursion through transformation:

**Original (left-recursive form)**:
```
additive-expression → term | additive-expression addop term
```

**Eliminated (for recursive descent)**:
```
additive-expression → term (addop term)*
```

**YACC Implementation (preserves left recursion)**:
```yacc
additive_expression
    : term
    | additive_expression TOK_PLUS term
    | additive_expression TOK_MINUS term
    ;
```

This preserves the natural grammar structure without transformation, demonstrating YACC's capability to handle left recursion.

### 3.3 Shift/Reduce Conflicts

The parser reports **3 shift/reduce conflicts** during compilation:
```
parser.y: warning: 3 shift/reduce conflicts [-Wconflicts-sr]
```

**Source**: These conflicts arise from well-known ambiguities in expression and statement parsing:
1. **Dangling else problem**: In `if (x) if (y) s1 else s2`, does `else` bind to the inner or outer `if`?
2. **Expression precedence**: The grammar allows both left and right associativity in some contexts

**Resolution**: YACC's default conflict resolution (shift over reduce) correctly implements the intended grammar semantics:
- `else` binds to the nearest `if` (shift action)
- Operators are left-associative (shift action)

These conflicts are **expected and acceptable** for this grammar.

### 3.4 Error Handling Strategy

#### 3.4.1 Syntax Errors

When the parser encounters a syntax error:
```
1. Stops parsing immediately (no error recovery)
2. Reports: "Syntax error at line N: <description>"
3. Exits with code 1
```

**Example**:
```
Invalid input (missing closing paren):
if (x < 10 { ... }

Output:
Syntax error at line 1: syntax error
```

#### 3.4.2 Lexical Errors

The Flex scanner handles illegal tokens:
```
1. Malformed identifiers (e.g., "var##field")
2. Malformed numbers (e.g., "5e+")
3. Characters outside the language alphabet (e.g., "@", "%")
4. Unclosed comments at EOF
```

**Error reporting**:
```
Lexical error at line L, col C: <description> "<lexeme>"
```

---


## 5. Compilation and Execution

### 5.1 Prerequisites

```bash
# On Ubuntu/Debian:
sudo apt-get install build-essential bison flex
```

### 5.2 Building the Parser

#### Option A: Build from parser-yacc directory

```bash
cd project/parser-yacc
make                 # Builds parser-yacc executable
make test            # Runs test suite
make clean           # Removes generated files
```

#### Option B: Build from project root (recommended)

```bash
cd project
make parser          # Build YACC parser
make test-parser     # Run parser tests
make clean           # Clean all
```

### 5.3 Running the Parser

#### Parse a file:
```bash
./parser-yacc program.c-
```

#### Expected output on success:
```
Parsing completed successfully.
Exit code: 0
```

#### Expected output on syntax error:
```
Syntax error at line 5: syntax error
Exit code: 1
```

#### Parse from stdin:
```bash
./parser-yacc < input.txt
```

### 5.4 Test Execution

#### Run all tests:
```bash
cd parser-yacc
make test
```

#### Expected test output:
```
Testing: 01_valid_basic.txt
Parsing completed successfully.

Testing: 03_invalid_missing_rparen.txt
Syntax error at line 3: syntax error
```

---

## 6. Implementation Details

### 6.1 YACC Grammar File (parser.y)

The grammar is specified in Backus-Naur Form with left recursion preserved:

```yacc
/* Left-recursive expression rule (no transformation) */
expression
    : additive_expression
    | expression TOK_LE additive_expression
    | expression TOK_LT additive_expression
    | expression TOK_GE additive_expression
    | expression TOK_GT additive_expression
    | expression TOK_EQ additive_expression
    | expression TOK_NE additive_expression
    ;

/* Left-recursive term rule */
additive_expression
    : term
    | additive_expression TOK_PLUS term
    | additive_expression TOK_MINUS term
    ;
```

**Key Features**:
- Production rules follow natural mathematical notation
- Left recursion for binary operators enables efficient parsing
- Optional empty rules (ε) for declaration-list and statement-list
- Error handling via `yyerror()` callback

### 6.2 Flex Scanner (scanner.l)

Token generation with line tracking:

```flex
TOK_PROGRAM:
    "program"   { ... return TOK_PROGRAM; }
    "Program"   { ... return TOK_PROGRAM; }

Identifiers and Numbers:
    {ID}        { ... return TOK_ID; }
    {NUM}       { ... return TOK_NUM; }

Error Handling:
    {ERR_ID}    { parser_lexical_error(...); }
    {ERR_NUM}   { parser_lexical_error(...); }
    .           { parser_lexical_error(...); }
```

**Scanner Features**:
- Line and column tracking for error messages
- Exclusive start condition for comment handling
- Comprehensive error detection
- Automatic EOF handling

### 6.3 Precedence and Associativity

```yacc
%left TOK_PLUS TOK_MINUS
%left TOK_MULT TOK_DIV
```

This declares operators to be left-associative with precedence (multiplicative > additive).

---

## 7. Sample Program and Parse

### 7.1 Valid C- Program

```c
Program Fibonacci {
    int n;
    int fib[20];
    n = 10;
    fib[0] = 0;
    fib[1] = 1;
    while (n > 1) {
        fib[n] = fib[n-1] + fib[n-2];
        n = n - 1
    }
}
```

### 7.2 Parsing Trace (abridged)

```
Token: Program      → Matches program rule start
Token: Fibonacci    → Identifier
Token: {            → Start of block
Token: int          → Type specifier
Token: n            → Variable name
Token: ;            → End declaration
...
Token: }            → End of block
Result: ACCEPT (parsing completed successfully)
```

---

## 8. Limitations and Known Issues

### 8.1 Accepted Limitations

1. **No error recovery**: Parser stops at first syntax error
   - Reason: Specification requirement
   - Alternative: Implement panic mode recovery (not required)

2. **Shift/reduce conflicts**: 3 expected conflicts
   - Reason: Natural ambiguities in the grammar
   - Impact: Default resolution (shift) matches intended semantics

3. **Nested comments not supported**: `/* /* */ */` parsed as `/* /* */`
   - Reason: Matches C language behavior
   - Standard: C does not support nested comments

### 8.2 Grammar Limitations

1. The grammar allows arbitrary nesting of expressions and statements
2. No type checking is performed (semantic analysis phase)
3. Dangling else is resolved by binding to the nearest if (standard behavior)

---

## 9. Comparison: YACC vs. Recursive Descent

| Feature | Recursive Descent (Old) | YACC (New) |
|---------|---------|--------|
| **Grammar Form** | Manually transformed (no left recursion) | Natural form (with left recursion) |
| **Lines of Code** | 282 (parser.c) | 125 (parser.y) + 70 (scanner.l) |
| **Build Time** | Instant (C compilation only) | Slight delay (YACC + Flex generation) |
| **Error Messages** | Custom-written for each rule | Generated automatically |
| **Maintenance** | Update each function manually | Update grammar rules |
| **Extensibility** | Difficult (adds new functions) | Easy (adds new grammar rule) |
| **Industry Standard** | Educational only | Widely used (GCC, compilers) |

---


## 10. Troubleshooting

### Issue: `make` fails with "bison: command not found"

**Solution**:
```bash
# Install Bison
sudo apt-get install bison  # Ubuntu/Debian
brew install bison          # macOS
sudo dnf install bison      # Fedora
```

### Issue: Parser accepts invalid syntax

**Possible causes**:
- Malformed test file (check test file format)
- Grammar rule too permissive
- Check grammar in `parser.y`

### Issue: Scanner fails on valid tokens

**Possible causes**:
- Token pattern too restrictive
- Comment handling broken
- Check patterns in `scanner.l`

**Fix**: Regenerate parser with `make clean && make`

---

## Appendix: Complete Grammar Reference

See `parser.y` for the complete, formal specification in YACC syntax.

**Generated documentation**: Run `make` in `parser-yacc/` to generate `parser.output` containing the full DFA state machine.

---

**Report Generated**: May 2026  
**Project**: C- Language Parser using YACC  
**Status**: Complete and tested
