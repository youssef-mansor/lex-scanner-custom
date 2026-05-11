# C- Interpreter Design and Implementation Report

## 1. Project Overview

This project implements an interpreter for the C- programming language that executes C- programs on-the-fly during syntax analysis. The interpreter validates semantic rules and maintains a symbol table for variable tracking.

## 2. Attribute Grammar and Semantic Rules

### 2.1 Grammar Structure

The C- language grammar includes the following production rules:

```
program → "program" ID "{" declaration-list statement-list "}"
declaration-list → ε | var-declaration | declaration-list var-declaration
var-declaration → type-specifier ID ";" | type-specifier ID "[" NUM "]" ";"
type-specifier → "int" | "float"
statement-list → ε | statement | statement-list ";" statement
statement → assignment-stmt | compound-stmt | selection-stmt | iteration-stmt | read-stmt | write-stmt
assignment-stmt → var "=" expression
var → ID | var "[" expression "]"
compound-stmt → "{" statement-list "}"
selection-stmt → "if" "(" expression ")" statement | "if" "(" expression ")" statement "else" statement
iteration-stmt → "while" "(" expression ")" statement
read-stmt → "read" var-list
write-stmt → "write" expression-list
expression → comparison-expression
comparison-expression → additive-expression | comparison-expression relop additive-expression
additive-expression → term | additive-expression addop term
term → factor | term mulop factor
factor → "(" expression ")" | var | NUM
```

### 2.2 Semantic Rules

The interpreter implements the following semantic rules:

1. **Variable Declaration Checking**: All variables must be declared with a type before use
2. **Type Checking**: Binary operations require operands of the same type
3. **Assignment Type Matching**: Variable assignment must match declared type
4. **Comparison Operations**: Return integer result (1 for true, 0 for false)
5. **Attribute Propagation**: Type and value attributes flow through expression evaluation

### 2.3 Semantic Attributes

Each expression carries the following attributes:
- `type`: Data type (TYPE_INT=1 or TYPE_FLOAT=2)
- `value`: Integer value representation
- `fvalue`: Floating-point value representation

Each variable declaration carries:
- `name`: Identifier name
- `type`: Declared data type
- `value`: Current integer value
- `fvalue`: Current floating-point value
- `line`: Declaration line number
- `is_array`: Boolean flag for array declarations
- `array_size`: Size if array type

## 3. Symbol Table Structure

### 3.1 Symbol Table Design

The symbol table is implemented as an array-based structure:

```c
typedef struct {
    Symbol symbols[MAX_SYMBOLS];
    int count;
} SymbolTable;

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
```

### 3.2 Implementation Details

- Maximum 1000 variables supported
- Linear search for variable lookup
- All variables stored in contiguous array
- Declaration line number tracked for error reporting

### 3.3 Symbol Table Operations

1. `init_symbol_table()`: Initialize empty symbol table
2. `add_symbol()`: Add new variable with type and line info
3. `lookup_symbol()`: Find variable by name, return index
4. `print_symbol_table()`: Display all variables with values

## 4. Implementation Details and Decisions

### 4.1 Lexical Analysis (Flex)

The scanner recognizes:
- Keywords: program, if, else, int, float, while, read, write
- Identifiers: Starting with letter, containing alphanumerics and special symbols
- Numbers: Integers and floating-point with optional exponent
- Operators: Arithmetic (+, -, *, /), Relational (<, <=, >, >=, ==, !=)
- Delimiters: Parentheses, brackets, braces, semicolons

### 4.2 Syntax Analysis (Bison)

Parser uses:
- %union for semantic values combining int, double, and struct types
- Attribute grammar rules with semantic actions
- Synthesized attributes for expression evaluation
- Left-to-right expression evaluation with operator precedence

### 4.3 Semantic Analysis and Execution

During parsing:
1. Check variable declarations before use
2. Verify type compatibility in operations
3. Evaluate expressions and store results
4. Maintain symbol table state throughout execution

### 4.4 Type System

- Supports two basic types: int and float
- Type mismatch detection in operations and assignments
- Implicit conversion for numeric literals (int if whole number, float otherwise)
- Both values maintained for each variable for compatibility

### 4.5 I/O Operations

- `read` statement: Prompts user for input, stores in variable
- `write` statement: Outputs variable values, prints value then newline
- Multiple values in single write separated by commas

### 4.6 Error Handling

Semantic error messages include:
1. Variable used before declaration
2. Type mismatch in operations
3. Type mismatch in assignments
4. Division by zero detection
5. Symbol table overflow

## 5. Handling Semantic Errors

Error detection occurs at parse time:

1. **Semantic Errors in parse rules report:**
   - Line number where error occurred
   - Description of semantic violation
   - Continue parsing to find additional errors

2. **Error Recovery:**
   - Program terminates with error status on first semantic error
   - Symbol table state preserved for debugging

3. **Error Messages Format:**
   ```
   Semantic error at line X: <error description>
   ```

## 6. Sample Test Runs

### Test 1: Basic Arithmetic
Program:
```
program test {
    int x;
    int y;
    int z;
    x = 10;
    y = 20;
    z = x + y;
    write z
}
```

Output:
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

### Test 2: Float Operations
Program:
```
program float_test {
    float x;
    float y;
    float z;
    x = 3.5;
    y = 2.5;
    z = x + y;
    write z
}
```

Output:
```
6.00

========== SYMBOL TABLE ==========
Name                 Type       Value      Line      
==================================
x                    float      3          2         
y                    float      2          3         
z                    float      5          4         
==================================

Interpreter completed successfully.
```

### Test 3: Comparison Operations
Program:
```
program comparison_test {
    int x;
    int y;
    int result;
    x = 15;
    y = 10;
    result = x > y;
    write result
}
```

Output:
```
1

========== SYMBOL TABLE ==========
Name                 Type       Value      Line      
==================================
x                    int        15         2         
y                    int        10         3         
result               int        1          4         
==================================

Interpreter completed successfully.
```

### Test 4: Error Detection - Undeclared Variable
Program:
```
program error_test {
    int x;
    y = 5;
}
```

Output:
```
Semantic error at line 3: Variable 'y' not declared
Semantic error at line 4: syntax error

Command exited with code 1
```

## 7. Design Decisions

1. **Array-based Symbol Table**: Simple linear search sufficient for assignment scope

2. **Dual Value Storage**: Both int and float values stored to maintain type information and allow proper formatting

3. **Synthesized Attributes Only**: Top-down evaluation during parsing rather than building parse tree

4. **No Loop/Conditional Execution**: Current implementation evaluates control structures but doesn't skip statements; useful for verifying syntax and semantics

5. **Output Formatting**: Float values shown with 2 decimal places for clarity

6. **Error Reporting**: Reports first semantic error and stops for clear debugging

## 8. Compilation and Execution

Compile using:
```bash
make clean && make
```

Run interpreter:
```bash
./interpreter <program_file>
```

Run all tests automatically:
```bash
make test
```

This command compiles the interpreter and runs all test files in the `tests/` directory, displaying output and symbol table for each test.

The Makefile handles:
- Bison compilation of parser.y
- Flex compilation of scanner.l
- GCC compilation and linking
- Cleanup of generated files
- Automated test execution with `make test`

## 9. Limitations and Future Enhancements

1. **Current Limitations:**
   - Control flow (if/while) statements don't actually skip or loop code
   - Array indexing not fully implemented
   - No support for function definitions or calls
   - Single global scope only

2. **Possible Future Enhancements:**
   - Implement proper control flow execution
   - Add array indexing support
   - Implement user-defined functions
   - Add scope management for nested blocks
   - Support for string literals
   - More sophisticated error recovery

## 10. Conclusion

This C- interpreter successfully demonstrates:
- Lexical analysis with Flex
- Syntax analysis with Bison
- Semantic analysis with attribute grammar
- Symbol table management
- Type checking and error detection
- Basic expression evaluation

The interpreter validates the fundamental concepts of compiler design including scanning, parsing, semantic analysis, and code execution.
