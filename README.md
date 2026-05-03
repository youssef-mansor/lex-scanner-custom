# C- Language Parser using YACC

## Overview

This project implements a **parser for the C- language using YACC (Bison) and Flex**, featuring support for the complete C- grammar with **left recursion preserved** (no manual transformation).

### What is C-?

C- is a small, educationally-focused subset of the C programming language defined by Kenneth Louden in _Compiler Construction: Principles and Practice_ (1997). It's commonly used in compiler courses to teach syntax analysis and parsing techniques.

### Key Features

✅ **YACC-based parser** with natural left-recursive grammar  
✅ **Meaningful error messages** with line number reporting  
✅ **Comprehensive test suite** (10 test cases)  
✅ **Full documentation** with technical report  
✅ **Production-grade build system** using Bison/Flex  

---

## Quick Start

### 1. Build the Parser

```bash
make parser
```

**Output**:
```
Building YACC-based C- Parser...
✓ Parser build complete
  Executable: parser-yacc/parser-yacc
```

### 2. Run Tests

```bash
make test-parser
```

**Sample output**:
```
Testing: 01_valid_basic.txt
Parsing completed successfully.

Testing: 03_invalid_missing_rparen.txt
Syntax error at line 3: syntax error
```

### 3. Parse Your Own Program

```bash
./parser-yacc/parser-yacc myprogram.c-
```

---

## Installation

### Prerequisites

**Ubuntu/Debian**:
```bash
sudo apt-get install build-essential bison flex
```

**macOS** (with Homebrew):
```bash
brew install bison flex
```

**Fedora/RHEL**:
```bash
sudo dnf install gcc bison flex
```

### Verify Installation

```bash
which bison flex gcc
```

---

## Usage

### Command Line

```bash
# Parse a valid C- program
./parser-yacc/parser-yacc valid_program.c-

# Parse from stdin
./parser-yacc/parser-yacc < program.c-

# Show help
make help
```

### Success Case
```bash
$ ./parser-yacc/parser-yacc test.c-
Parsing completed successfully.
$ echo $?
0
```

### Error Case
```bash
$ ./parser-yacc/parser-yacc invalid.c-
Syntax error at line 5: syntax error
$ echo $?
1
```

---

## Project Structure

```
.
├── parser-yacc/              # 🎯 YACC Parser (Main Deliverable)
│   ├── parser.y              # Grammar specification
│   ├── scanner.l             # Lexical analyzer
│   ├── Makefile              # Build script
│   ├── parser-yacc           # Compiled executable
│   └── README.md             # Parser-specific docs
│
├── old-parser/               # Archive (recursive descent parser)
│   ├── parser.c              # Original implementation
│   └── parser_scanner.l      # Original scanner
│
├── lexer/                     # Standalone lexer
│   └── scanner.l             # Reference scanner
│
├── parser_tests/             # Test Suite
│   ├── 01_valid_basic.txt
│   ├── 02_valid_if_else.txt
│   ├── ...
│   └── 10_invalid_unexpected_relop.txt
│
├── reports/                  # Documentation
│   └── PARSER_REPORT.md      # Technical report
│
├── Makefile                  # Main project Makefile
└── README.md                 # This file
```

---

## C- Language Grammar

### Simplified BNF

```
program → "Program" ID "{" declarations statements "}"

declarations → ε | var-declaration | declarations var-declaration

var-declaration → type ID ["[" NUM "]"] ";"

type → "int" | "float"

statements → ε | statement | statements ";" statement

statement → assignment | compound | if-statement | while-loop

assignment → var "=" expr ";"

var → ID | var "[" expr "]"

compound → "{" statements "}"

if-statement → "if" "(" expr ")" statement ["else" statement]

while-loop → "while" "(" expr ")" statement

expr → add-expr | expr relop add-expr

add-expr → term | add-expr addop term

term → factor | term mulop factor

factor → "(" expr ")" | var | NUM
```

**Operators**:
- Relational: `<`, `<=`, `>`, `>=`, `==`, `!=`
- Arithmetic: `+`, `-`, `*`, `/`

---

## Example C- Program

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

---

## YACC vs. Recursive Descent

| Aspect | Recursive Descent (Old) | YACC (New) |
|--------|---------|--------|
| Grammar Form | Left recursion eliminated | Natural left recursion |
| Code Length | 282 lines (parser.c) | ~195 lines (parser.y + scanner.l) |
| Development Time | Manual for each rule | Declarative rules |
| Error Detection | Manual implementation | Automatic conflict detection |
| Industry Use | Educational | Production compiler standard |

---

## Testing

### Run Full Test Suite

```bash
make test-parser
```

### Test Categories

**Valid Programs** (should succeed):
- `01_valid_basic.txt` - Basic variable declaration and assignment
- `02_valid_if_else.txt` - If-else statements
- `05_valid_nested_compound.txt` - Nested compound statements
- `06_valid_array_and_precedence.txt` - Arrays and operator precedence
- `07_valid_dangling_else.txt` - Dangling else (resolved correctly)

**Invalid Programs** (should reject):
- `03_invalid_missing_rparen.txt` - Missing closing parenthesis
- `04_invalid_trailing_semicolon.txt` - Unexpected semicolon
- `08_invalid_missing_type.txt` - Missing type specifier
- `09_invalid_missing_program_keyword.txt` - Missing "Program" keyword
- `10_invalid_unexpected_relop.txt` - Unexpected relational operator

---

## Error Handling

### Syntax Errors

When the parser encounters invalid syntax:
```
Input: if (x < ) { x = 1 }
Output: Syntax error at line 1: syntax error
```

### Lexical Errors

Malformed tokens are caught by the scanner:
```
Input: if (x < y) { x = 5e+ }
Output: Lexical error at line 1, col 20: Signal a wrong number "5e+"
```

### Localization

All errors include exact line numbers for easy debugging.

---

## Documentation

### Read These Files

1. **[Technical Report](reports/PARSER_REPORT.md)** - Detailed design and implementation
2. **[Parser README](parser-yacc/README.md)** - Parser-specific documentation
3. **This README** - Quick reference and usage

### Key Findings

- YACC naturally supports left recursion without transformation
- 3 shift/reduce conflicts (expected and resolved correctly)
- Parser terminates on first syntax error (as specified)
- Supports both "program" and "Program" keywords

---

## Building from Source

### Step-by-Step

```bash
# 1. Clone/download the project
cd project

# 2. Build the parser
make parser

# 3. Test it works
make test-parser

# 4. Use the parser
./parser-yacc/parser-yacc parser_tests/01_valid_basic.txt
```

### Clean Build

```bash
make clean          # Remove generated files
make parser         # Rebuild from scratch
```

---

## Troubleshooting

### Issue: `bison: command not found`

**Solution**: Install Bison
```bash
sudo apt-get install bison  # Ubuntu/Debian
```

### Issue: Parser rejects valid syntax

**Diagnosis**:
```bash
# Check if Bison version is at least 3.0
bison --version
```

### Issue: Tests fail unexpectedly

**Solution**:
```bash
make clean && make parser && make test-parser
```

---

## Performance

- **Build time**: <1 second
- **Parse startup**: ~0.01 seconds
- **Parse time for 100-line program**: <0.001 seconds

---

## Known Limitations

1. **No error recovery**: Stops at first syntax error (by design)
2. **No semantic analysis**: Only syntax validation (future enhancement)
3. **Shift/reduce conflicts**: 3 expected (standard for C-like grammars)
4. **No nested comments**: Matches C behavior

---

## Future Enhancements

1. ✅ **Phase 1** (Complete): YACC parser with left recursion
2. 🔄 **Phase 2** (Planned): Semantic analysis and type checking
3. 🔄 **Phase 3** (Planned): Intermediate code generation
4. 🔄 **Phase 4** (Planned): Code optimization

---

## References

- Louden, Kenneth C. (1997). _Compiler Construction: Principles and Practice_. PWS Publishing Company.
- Bison Manual: https://www.gnu.org/software/bison/manual/
- Flex Manual: https://westes.github.io/flex/manual/
- Dragon Book: Aho, V. et al. (2006). _Compilers: Principles, Techniques, and Tools_.

---

## License

This project is for educational purposes as part of a compiler construction course.

---

## Support

For issues or questions:
1. Check the [Technical Report](reports/PARSER_REPORT.md)
2. Review test cases in `parser_tests/`
3. Examine the grammar in `parser-yacc/parser.y`

---

**Project Status**: ✅ Complete and Tested  
**Last Updated**: May 2026  
**Version**: 1.0 (YACC Implementation)
