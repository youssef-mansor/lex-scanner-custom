CC = gcc
YACC = bison
LEX = flex
CFLAGS = -std=c99 -Wall -g

TARGET = interpreter
SOURCES = parser.y scanner.l
OBJECTS = parser.tab.o lex.yy.o
GENERATED = parser.tab.c parser.tab.h lex.yy.c parser.output

all: $(TARGET)

$(TARGET): $(OBJECTS)
	$(CC) $(CFLAGS) -o $@ $^

parser.tab.c parser.tab.h: parser.y
	$(YACC) -d $<

lex.yy.c: scanner.l parser.tab.h
	$(LEX) $<

%.o: %.c
	$(CC) $(CFLAGS) -c $<

test: $(TARGET)
	@echo "Running all tests..."
	@for testfile in tests/*.txt; do \
		echo "\n--- $$testfile ---"; \
		./$(TARGET) "$$testfile" 2>&1 | head -20; \
	done

clean:
	rm -f $(OBJECTS) $(GENERATED) $(TARGET)

.PHONY: all clean test
