##### Compiler Design

##### Recursive-Descent Parsing

**Objectives:**
1- To develop a recursive-descent parser for a given grammar.
2- To handle syntax errors.

**C- Language**
The language that will be used in this assignment is the language called C- defined in Appendix A of your text. You will use the Scanner you have developed already. The modified rules are:

$1 - program →Program ID \{declaration-list statement-list\}.$

$2- declaration-list → declaration-list  var-declaration | var-declaration$

$3- var-declaration → type-specifier ID;| type-specifier ID [ NUM ] ;$

$4- type-specifier → int | float$

$5- statement-list → statement-list; statement| empty$

$6- statement → assignment-stmt| compound-stmt| selection-stmt| iteration-stmt$

$7- assignment-stmt → var = expression$

$8- var →ID | ID [ expression ]$

$9 - compound-stmt→ \{ statement-list \}$

$10- selection-stmt → if ( expression ) statement | if ( expression ) statement else statement$

$11- iteration-stmt → while ( expression ) statement$

$12- expression →  additive-expression relop additive-expression| additive-expression$

$13- relop → <= | < | > | >= | == | !=$

$14- additive-expression → additive-expression addop term | term$

$15- addop → + | -$

$16- term → term mulop factor | factor$

$17- mulop→ * | /$

$18- factor→ ( expression ) | var | NUM$

**Syntax Error Handling:**
If a syntax error occurs while parsing, an error message should be reported specifying the line number, the look-ahead token that caused the error, and the expected token(s). Compilation can terminate at the first syntax error. Error recovery is not required.

**Output the Parser:**
In case that there are no syntax errors the parser should print out that the parsing has completed successfully.

**Testing:**
* Sample Runs of Test cases


**Grading**
Your grade will be divided into the following components:

1. Correctness and output 70%
2. Grammar completeness and correctness 10%
3. Handling syntax errors and error reporting 10%