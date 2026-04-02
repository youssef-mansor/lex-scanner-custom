# Lexical Analyzer (Flex)

Lexical analyzer built with Flex to process specialized identifier and number definitions with automated error reporting.

This repository now also includes a **recursive-descent parser** for Assignment 2 that consumes C- tokens and validates syntax according to the provided grammar.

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
3. Compile the parser:
   make all-parser
4. Run parser test suite:
   make test-parser
5. Run parser manually:
   ./parser [input_file]
6. Remove generated files:
   make clean

## Directory Structure
- `scanner.l`: Flex specification file.
- `Makefile`: Build and test automation.
- `tests/`: Categorized test input files.
- `parser_tokens.h`: Shared token definitions for parser mode.
- `parser_scanner.l`: Flex scanner used by the recursive-descent parser.
- `parser.c`: Recursive-descent parser implementation.
- `parser_tests/`: Parser-oriented valid/invalid syntax tests.