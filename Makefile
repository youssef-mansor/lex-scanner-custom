# Main Makefile for C- Compiler Project
# ======================================
# This Makefile orchestrates building various components of the C- compiler project.
#
# Targets:
#   make parser       - Build the YACC-based parser
#   make test-parser  - Run parser tests
#   make clean        - Clean all generated files
#   make help         - Show this help message
#
# YACC Parser (New - Primary deliverable):
#   Uses Bison/YACC with natural left-recursive grammar
#
# Note: The old recursive-descent parser is archived in old-parser/

.PHONY: parser test-parser clean help all scanner

PARSER_DIR = parser-yacc

# Default target - build the YACC parser
all: parser

# ============================================
# YACC Parser Targets (New Implementation)
# ============================================

# Build YACC parser
parser:
	@echo "Building YACC-based C- Parser..."
	@$(MAKE) -C $(PARSER_DIR)
	@echo "✓ Parser build complete"
	@echo "  Executable: $(PARSER_DIR)/parser-yacc"
	@echo "  Usage: ./$(PARSER_DIR)/parser-yacc <input_file>"

# Run parser test suite
test-parser: parser
	@echo ""
	@echo "Running YACC Parser Test Suite..."
	@echo "=================================="
	@$(MAKE) -C $(PARSER_DIR) test

# ============================================
# Cleanup
# ============================================

# Clean all generated files
clean:
	@echo "Cleaning generated files..."
	@$(MAKE) -C $(PARSER_DIR) clean
	@rm -f scanner parser
	@echo "✓ Cleanup complete"

# ============================================
# Information Targets
# ============================================

# Display help
help:
	@echo "C- Compiler Project - Main Makefile"
	@echo "====================================="
	@echo ""
	@echo "Primary targets (YACC parser - recommended):"
	@echo "  make parser       - Build the YACC-based parser"
	@echo "  make test-parser  - Run comprehensive parser test suite"
	@echo "  make clean        - Remove all generated files"
	@echo ""
	@echo "Quick start:"
	@echo "  1. make parser           # Build the parser"
	@echo "  2. make test-parser      # Test with all test cases"
	@echo "  3. ./parser-yacc/parser-yacc <input-file>  # Parse a file"
	@echo ""
	@echo "Additional targets:"
	@echo "  make help         - Show this help message"
	@echo "  make info         - Show project structure"
	@echo ""

# Show project structure and status
info:
	@echo ""
	@echo "C- Language Parser Project Structure"
	@echo "====================================="
	@echo ""
	@echo "Directories:"
	@echo "  parser-yacc/    - YACC parser implementation (MAIN DELIVERABLE)"
	@echo "  old-parser/     - Archive: Original recursive descent parser"
	@echo "  lexer/          - Standalone lexical analyzer"
	@echo "  parser_tests/   - Test suite (10 test files)"
	@echo "  reports/        - Technical documentation"
	@echo ""
	@echo "Key files:"
	@echo "  parser-yacc/parser.y      - YACC grammar specification"
	@echo "  parser-yacc/scanner.l     - Flex lexical analyzer"
	@echo "  parser-yacc/Makefile      - Build script for parser"
	@echo "  reports/PARSER_REPORT.md  - Comprehensive technical report"
	@echo ""
	@echo "Current build status:"
	@if [ -f "$(PARSER_DIR)/parser-yacc" ]; then \
		echo "  ✓ Parser executable exists: $(PARSER_DIR)/parser-yacc"; \
		ls -lh $(PARSER_DIR)/parser-yacc | awk '{print "    Size: " $$5 ", Built: " $$6" "$$7" "$$8}'; \
	else \
		echo "  ✗ Parser not built. Run: make parser"; \
	fi
	@echo ""
