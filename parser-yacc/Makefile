# Makefile for YACC-based C- Parser
# ==================================
# This Makefile builds a parser for the C- language using YACC (Bison) and Flex.
#
# Key features:
# - Left-recursive grammar using YACC
# - Flex-based lexical analyzer
# - Comprehensive error handling with line numbers
# - Test automation

# Variables
CC = gcc
LEX = flex
YACC = bison
YFLAGS = -d -v

TARGET = parser-yacc
PARSER_SRC = parser.y
SCANNER_SRC = scanner.l

# Generated files
PARSER_OUT = parser.tab.c
PARSER_HEADER = parser.tab.h
PARSER_INFO = parser.output
SCANNER_OUT = lex.yy.c

# All generated C files
GEN_C = $(PARSER_OUT) $(SCANNER_OUT)

# Build rules
.PHONY: all clean test

# Default target
all: $(TARGET)

# Link the parser
$(TARGET): $(PARSER_OUT) $(SCANNER_OUT)
	$(CC) -o $(TARGET) $(PARSER_OUT) $(SCANNER_OUT) -lm

# Generate parser from YACC grammar (must be first!)
$(PARSER_OUT) $(PARSER_HEADER): $(PARSER_SRC)
	$(YACC) $(YFLAGS) $<

# Generate scanner from Flex specification (depends on parser header)
$(SCANNER_OUT): $(SCANNER_SRC) $(PARSER_HEADER)
	$(LEX) -o $(SCANNER_OUT) $(SCANNER_SRC)

# Run tests on all parser_tests files
test: $(TARGET)
	@mkdir -p ../parser_tests
	@echo "Starting YACC Parser Test Suite..."
	@for file in ../parser_tests/*.txt; do \
		if [ -f "$$file" ]; then \
			echo ""; \
			echo "--- Testing: $$file ---"; \
			./$(TARGET) $$file || echo "[EXPECTED ERROR OR SUCCESS]"; \
		fi; \
	done

# Clean up generated files
clean:
	rm -f $(TARGET) $(GEN_C) $(PARSER_HEADER) $(PARSER_INFO)
	rm -f *.o

# Help target
help:
	@echo "YACC Parser Makefile"
	@echo "==================="
	@echo "make         - Build the parser"
	@echo "make test    - Run automated test suite"
	@echo "make clean   - Clean generated files"
	@echo "make help    - Show this help message"
