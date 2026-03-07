# Project Report: C- Lexical Analyzer

## 1. Design Decisions and Assumptions

* **Token Precedence**: Keywords are prioritized by appearing before the generic `ID` rule in the Flex specification. Multi-character operators (e.g., `<=`, `==`) are listed before single-character ones (e.g., `<`, `=`) to ensure correct matching.
* **Error Handling Strategy**:
    * **Comment Error**: A start condition `%x COMMENT` tracks unclosed comments. If `<<EOF>>` is reached before `*/`, an error is triggered.
    * **Malformed ID/NUM**: Specific patterns (`ERR_ID` and `ERR_NUM`) catch partial matches—such as a trailing symbol in an identifier or a dangling exponent sign—reporting them as lexical errors rather than valid tokens.
    * **Alphabet Violation**: A catch-all `.` at the end of the rules handles characters outside the ASCII subset defined for C-.


* **Location Tracking**: Every rule updates `col_num` by `yyleng`. Newlines reset `col_num` and increment `line_num`, providing high-fidelity error reporting.

## 2. Instructions to Run the Program

1. **Build**: Run `make` to generate the scanner from `scanner.l`.
2. **Test**: Run `make test` to automatically process all files in the `tests/` directory.
3. **Manual Execution**: Use `./scanner < [input_file]` to scan a specific file.

## 3. Directory Structure

```text
.
├── Makefile
├── README.md
├── Report.md
├── scanner.l
└── tests
    ├── 01_valid_tokens.txt
    ├── 02_unclosed_comments.txt
    ├── 03_illegal_alphabet.txt
    ├── 04_invalid_identifiers.txt
    ├── 05_invalid_numbers.txt
    ├── 06_no_space_separation.txt
    ├── 07_appendix_a_syntax.txt
    ├── 08_case_sensitivity.txt
    ├── 09_operator_precedence.txt
    ├── 10_dense_syntax.txt
    └── 11_id_edge_cases.txt
    └── 12_invalid_symbol_sequences.txt

```

## 4. Test Inputs and Outputs

| Test Case | Results |
| --- | --- |
| **01_valid_tokens.txt** | `Line 1: <ID, "var1">; Line 2: <ID, "file.name">; Line 3: <ID, "user#data">; Line 4: <NUM, "123">; Line 5: <NUM, "12.34">; Line 6: <NUM, "5.e10">` |
| **02_unclosed_comments.txt** | `Error at line 2, col 44: End of file reached inside comment ""` |
| **03_illegal_alphabet.txt** | `Error line 1, col 5: Character not in alphabet "@"; Error line 2, col 7: Character not in alphabet "%"` |
| **04_invalid_identifiers.txt** | `Error line 1: Signal a wrong identifier "a#"; Error line 2: "var."; Error line 3: "id$"` |
| **05_invalid_numbers.txt** | `Error line 1: Signal a wrong number "23e+"; Error line 2: "12.5E-"; Error line 3: "45.e"` |
| **06_no_space_separation.txt** | `Line 1: <NUM, "12"> <ID, "ab">; Line 3: <NUM, "1.2"> <ID, "float_id">` |
| **07_appendix_a_syntax.txt** | `Tokens: INT, ID "main", LPAREN, VOID, RPAREN, LBRACE, INT, ID "x", ASSIGN, NUM "10", SEMI, IF...` |
| **08_case_sensitivity.txt** | `Line 1: <IF, "if"> <ID, "IF"> <ID, "If"> <ID, "iF">` |
| **09_operator_precedence.txt** | `Line 1: <LE, "<="> <LT, "<">; Line 2: <EQ, "=="> <ASSIGN, "=">` |
| **10_dense_syntax.txt** | `Successfully partitioned: count=count+1; if(x<=10)return;` |
| **11_id_edge_cases.txt** | `<ID, "alpha.omega">; <ID, "beta#test">; <ID, "gamma_value">; <ID, "delta$price">` |
| **12_invalid_symbol_sequences.txt** | `Error: Signal a wrong identifier for sequences like "a##b", "var_#data", and "id..test"` |