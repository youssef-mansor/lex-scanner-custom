# Variables
CC = gcc
LEX = flex
TARGET = scanner
LEX_OUT = lex.yy.c
PARSER_TARGET = parser
PARSER_LEX_OUT = parser_lex.yy.c

# Default build
all: $(TARGET)

all-parser: $(PARSER_TARGET)

$(TARGET): $(LEX_OUT)
	$(CC) $(LEX_OUT) -o $(TARGET)

$(LEX_OUT): scanner.l
	$(LEX) scanner.l

$(PARSER_TARGET): parser.c $(PARSER_LEX_OUT) parser_tokens.h
	$(CC) parser.c $(PARSER_LEX_OUT) -o $(PARSER_TARGET)

$(PARSER_LEX_OUT): parser_scanner.l parser_tokens.h
	$(LEX) -o $(PARSER_LEX_OUT) parser_scanner.l

# Test Automation
test: $(TARGET)
	@mkdir -p tests
	@echo "Starting Lexical Analysis Test Suite..."
	@for file in tests/*.txt; do \
		echo "--- Running: $$file ---"; \
		./$(TARGET) < $$file; \
		echo "---------------------------"; \
		echo ""; \
	done

test-parser: $(PARSER_TARGET)
	@mkdir -p parser_tests
	@echo "Starting Recursive-Descent Parser Test Suite..."
	@for file in parser_tests/*.txt; do \
		echo "--- Running: $$file ---"; \
		./$(PARSER_TARGET) $$file; \
		echo "---------------------------"; \
		echo ""; \
	done

# Cleanup
clean:
	rm -f $(TARGET) $(LEX_OUT) $(PARSER_TARGET) $(PARSER_LEX_OUT)