# C- Language Interpreter

A semantic analyzer and interpreter for the C- programming language implemented using Flex and Bison.

## Building

```bash
make clean
make
```

This generates:
- `interpreter`: Executable interpreter
- `parser.tab.c/.h`: Generated parser from parser.y
- `lex.yy.c`: Generated lexer from scanner.l

## Usage

```bash
./interpreter <source_file>
```

Example:
```bash
./interpreter test1.txt
```

## C- Language Features

### Data Types
- `int`: 32-bit integer
- `float`: Floating-point number

### Operators
- Arithmetic: `+`, `-`, `*`, `/`
- Relational: `<`, `<=`, `>`, `>=`, `==`, `!=`
- Assignment: `=`

### Statements
- Variable declaration: `int x;` or `float y;`
- Array declaration: `int arr[10];`
- Assignment: `x = expression;`
- Read input: `read x;`
- Write output: `write x;` or `write x, y, z;`
- Compound block: `{ statements }`
- Conditional: `if (condition) statement [else statement]`
- Loop: `while (condition) statement`

### Program Structure
```
program ProgramName {
    int x;
    float y;
    
    x = 10;
    y = 3.5;
    write x, y
}
```

## Test Files

- `test1.txt`: Basic addition
- `test2.txt`: Multiple operations
- `test_float.txt`: Float arithmetic
- `test_subtract.txt`: Subtraction
- `test_divide.txt`: Division
- `test_comparison.txt`: Comparison operators
- `test_multi_var.txt`: Multiple variables
- `test_error_undeclared.txt`: Error detection
- `test_type_mismatch.txt`: Type mismatch error

## Output Format

The interpreter outputs:
1. Results from `write` statements
2. Symbol table at end showing all variables and their final values
3. Status message (success or error)

Example output:
```
30

========== SYMBOL TABLE ==========
Name                 Type       Value      Line      
==================================
x                    int        10         2         
y                    int        20         3         
z                    int        30         4         
==================================

Interpreter completed successfully.
```

## Error Handling

Errors are reported with line numbers and descriptions:
- Variable used before declaration
- Type mismatch in operations/assignments
- Syntax errors in expressions

## Implementation

- **Lexer**: Flex scanner (scanner.l)
- **Parser**: Bison parser (parser.y) with semantic actions
- **Symbol Table**: Array-based implementation
- **Type System**: Static semantic analysis with type checking

Refer to `INTERPRETER_REPORT.md` for detailed design documentation.
