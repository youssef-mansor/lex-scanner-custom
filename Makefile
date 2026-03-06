# Variables
CC = gcc
LEX = flex
TARGET = scanner
LEX_OUT = lex.yy.c

# Default build
all: $(TARGET)

$(TARGET): $(LEX_OUT)
	$(CC) $(LEX_OUT) -o $(TARGET)

$(LEX_OUT): scanner.l
	$(LEX) scanner.l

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

# Cleanup
clean:
	rm -f $(TARGET) $(LEX_OUT)