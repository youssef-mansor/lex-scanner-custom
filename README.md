# Lexical Analyzer (Flex)

Lexical analyzer built with Flex to process specialized identifier and number definitions with automated error reporting.

## Features
- **Custom ID Pattern**: `letter (letter|digit)* (([.#$_])? (letter|digit)+)?`
- **Custom NUM Pattern**: `(digit+|digit+"."digit*) ((E|e)(+|-)?digit+)?`
- **Error Handling**: Detects unclosed comments, illegal alphabet characters, malformed IDs, and malformed numbers.
- **Location Tracking**: Reports line and column numbers for all tokens and errors.

## Prerequisites
- Flex (Fast Lexical Analyzer Generator)
- GCC (GNU Compiler Collection)
- Make

## Build and Execution
1. Compile the scanner:
   make
2. Run automated test suite:
   make test
3. Remove generated files:
   make clean

## Directory Structure
- `scanner.l`: Flex specification file.
- `Makefile`: Build and test automation.
- `tests/`: Categorized test input files.