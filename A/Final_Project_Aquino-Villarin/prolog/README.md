# Prolog

SWI-Prolog implementations of the three companion programs:

1. **9×9 Sudoku Solver, Validator, and Uniqueness Checker** (`prolog/sudoku/sudoku.pl`)
2. **Grammar Checker** (`prolog/grammar/grammar.pl`)
3. **Mystery Solver** (`prolog/mystery/mystery.pl`)

---

## Runtime

- **Implementation:** SWI-Prolog 11.0.1 (`x64-win64`)
- **External dependencies:** None (standard library only)

All commands below are run from the `Final_Project_Aquino-Villarin` root directory.

> **Windows PowerShell Tip:** If `swipl` is installed but not recognized in an already-open terminal, refresh your `PATH` for the session (adjust the folder to where SWI-Prolog is installed):
> ```powershell
> $env:Path += ";C:\Program Files\swipl\bin"
> ```

---

## 1. Sudoku Solver

### Libraries Used

- `library(clpfd)` — finite-domain constraints (`ins/2`, `all_distinct/1`, `transpose/2`, `labeling/2`)
- `library(lists)` — list utilities (`append/2`, `member/2`)
- `library(solution_sequences)` — `limit/2` for bounded backtracking
- `library(readutil)` — `read_file_to_string/3` for loading shared `.txt` input files

### How to Run

#### Run Full Test Suite (CLI)
```powershell
swipl -q -s prolog/sudoku/sudoku.pl -g main -t halt
```

#### Interactive SWI-Prolog REPL
```powershell
swipl prolog/sudoku/sudoku.pl
```
Example queries at the `?-` prompt:
```prolog
% Run all 7 test cases
?- main.

% Load, solve, and print a single shared puzzle
?- load_puzzle_file('easy.txt', P), solve_sudoku(P, Sol), print_board(Sol).

% Safe solve returning ok(Solution) or error(Reason)
?- load_puzzle_file('unsolvable.txt', P), solve_sudoku_safe(P, Result).

% Find up to 3 distinct solutions
?- load_puzzle_file('multiple.txt', P), find_solutions(P, 3, ok(Sols)), length(Sols, Count).
```

### Exported Predicates (`module(sudoku)`)

| Predicate | Description |
| --- | --- |
| `main/0` | Runs all 7 test cases against `inputs/sudoku/*.txt` with timings and formatted output. |
| `load_puzzle_file/2` | Loads and parses a shared `.txt` puzzle file relative to `sudoku.pl`. |
| `validate_board/1` | Validates 9×9 dimensions, value ranges (`0..9`), and absence of duplicate row/column/box clues. |
| `solve_sudoku/2` | Declaratively constrains and solves a 9×9 puzzle using CLP(FD) with `labeling([ff], Vars)`. |
| `solve_sudoku_safe/2` | Wraps validation and solving with ISO `catch/3` to return `ok(Sol)` or `error(Reason)`. |
| `find_solutions/3` | Finds up to `Max` distinct solutions using `findall/3` and `limit/2`; returns `ok(Solutions)` or `error(Reason)`. |
| `verify_solution/1` | Confirms a completed 9×9 grid satisfies all row, column, and 3×3 block constraints. |
| `print_board/1` | Pretty-prints a 9×9 Sudoku board with 3×3 box dividers. |

### Language Concepts Exercised

- **Syntax & Semantics:** Horn clauses, module directives (`:- module/2`, `:- use_module/1`).
- **Names, Bindings & Lifetime:** Single-assignment logic variables, unification (`=`), anonymous variables (`_`), automatic unbinding on backtrack.
- **Data Types:** Dynamic terms, lists (`[H|T]`), compound result terms (`ok/1`, `error/1`), finite-domain variables.
- **Control & Abstraction:** Implicit backtracking, cut (`!`), if-then-else (`-> ;`), higher-order meta-predicates (`maplist/2`, `maplist/3`, `include/3`).
- **Exception Handling:** ISO `throw/1` and `catch/3` separating malformed/invalid inputs from logical failure (`unsolvable`).
- **Logic Programming:** Separation of declarative constraints from search strategy (`labeling([ff], Vars)`).

### Verified Output

Captured output and run metadata are stored in:
- `output/prolog/sudoku.txt`
- `output/prolog/logs/sudoku.log`

---

## 2. Grammar Checker

Checks English sentences against a small grammar, shows the parse tree of each valid sentence, and gives a reason for each invalid one.

### How to Run

#### Check All Sentences
```powershell
swipl prolog/grammar/grammar.pl
```
Reads `inputs/grammar/sentences.txt` and writes the results to `output/prolog/grammar.txt`.

#### Check One Sentence
```powershell
swipl prolog/grammar/grammar.pl "the happy cat sleeps"
```
Prints the result only; the output file is not changed.

### Grammar

```
sentence    -> noun_phrase verb_phrase
noun_phrase -> determiner adjective* noun prep_phrase*
verb_phrase -> verb [object] prep_phrase*
prep_phrase -> preposition noun_phrase
```

The subject and verb must agree in number (`the dog sleeps`, `the dogs sleep`), and only transitive verbs take an object. Only words in the lexicon are recognized:

| Category | Words |
| --- | --- |
| Determiners | the, a, every, two, many |
| Nouns | dog, cat, student, teacher, professor, book, ball, park (and their plurals) |
| Adjectives | big, small, lazy, happy, old, red |
| Verbs | chases, sees, likes, reads, sleeps, runs, laughs (and their plural forms), chased, read |
| Prepositions | in, on, with, near |

### Input Format

`inputs/grammar/sentences.txt` holds one sentence per line. Case and surrounding punctuation are ignored; blank lines are skipped.

### Output Format

The terminal shows each result with its parse tree drawn as an indented outline. The output file has one line per sentence:
```
STATUS | sentence | parse tree or reason
```
```
VALID | the dog chases the cat | s(np(det(the),n(dog)),vp(v(chases),np(det(the),n(cat))))
INVALID | the dogs chases the cat | number agreement error
```

| Reason | Meaning |
| --- | --- |
| `unknown word '<word>'` | The word is not in the lexicon. |
| `number agreement error` | The sentence only fails because of singular/plural agreement. |
| `does not match the grammar` | The words are known but not in a valid order. |

### Main Predicates

| Predicate | Description |
| --- | --- |
| `sentence//2` | Top-level DCG rule; builds the parse tree while matching words. |
| `noun_phrase//3`, `verb_phrase//3`, `prep_phrases//2` | DCG rules for each phrase; noun and prepositional phrases are mutually recursive. |
| `agree/3` | Number agreement check; `strict` mode requires a match, `loose` mode ignores it. |
| `classify/2` | Decides VALID or the reason for INVALID (strict parse, unknown word, loose parse). |
| `tokenize/2` | Lowercases a line, splits it into words, and strips punctuation. |
| `main/0` | Checks the whole input file, or only the sentence given on the command line. |

### Language Concepts Exercised

- **Syntax & Semantics:** Definite Clause Grammar rules (`-->`) translated into ordinary predicates; the grammar is the parser.
- **Names, Bindings & Lifetime:** Number agreement through a shared logic variable (`Num`) bound by unification; unbound arguments in the lexicon (`det(the, _)`) for words that fit both numbers.
- **Data Types:** Parse trees as compound terms, built with univ (`=..`) so missing parts are left out.
- **Control & Abstraction:** Automatic backtracking for optional and repeated parts, cut (`!`) to commit to one result, `\+` (negation as failure).
- **Logic Programming:** `phrase/2` runs the grammar over a word list; the same rules are reused in strict and loose mode.

### Verified Output

- `output/prolog/grammar.txt`

---

## 3. Mystery Solver

Solves whodunit logic puzzles: every suspect has exactly one weapon and is in exactly one room, the clues narrow down who has what, and the culprit is whoever has a given item.

### How to Run

#### Solve All Cases
```powershell
swipl prolog/mystery/mystery.pl
```
Solves every `.txt` file in `inputs/mystery/` and writes the results to `output/prolog/mystery.txt`.

#### Solve One Case
```powershell
swipl prolog/mystery/mystery.pl inputs/mystery/case1.txt
```
Prints the result only; the output file is not changed.

### Input Format

```
suspects: frontend_dev, backend_dev, tester
weapons: npm_update, merge_conflict, database_reset
rooms: cict_lab, boarding_house, library

same database_reset cict_lab
not tester cict_lab
same frontend_dev npm_update
not frontend_dev library

culprit: database_reset
```

| Line | Meaning |
| --- | --- |
| `suspects:`, `weapons:`, `rooms:` | Comma-separated names. All three lists must be the same size (at most 6), and every name must be unique. |
| `same A B` | A and B belong to the same suspect. |
| `not A B` | A and B do not belong to the same suspect. |
| `culprit: X` | The culprit is whoever has X. |

Names are case-insensitive. Blank lines are skipped.

### Output Format

The terminal shows each result with a suspect / weapon / room table for solved cases. The output file has one line per case:
```
STATUS | case | culprit | details
```
```
SOLVED | case1 | culprit: backend_dev | frontend_dev: npm_update, boarding_house; backend_dev: database_reset, cict_lab; tester: merge_conflict, library
NO SOLUTION | case2 | - | the clues contradict each other
```

| Status | Meaning |
| --- | --- |
| `SOLVED` | Exactly one assignment fits the clues. |
| `PARTIAL` | The culprit is certain, but other details are not. |
| `AMBIGUOUS` | More than one suspect could be the culprit. |
| `NO SOLUTION` | The clues contradict each other. |
| `ERROR` | The case file has a problem (unknown name, missing line, and so on); the reason is shown. |

### Main Predicates

| Predicate | Description |
| --- | --- |
| `solution/3` | Generate and test: tries weapon orderings, then room orderings, with `permutation/2`, checking clues at each stage. |
| `consistent/2`, `holds/2` | Check the clues whose names already have an owner. |
| `solve/2`, `result/3` | Find up to two solutions with `limit/2`, then decide SOLVED, PARTIAL, AMBIGUOUS, or NO SOLUTION. |
| `read_case/2`, `parse_line/2`, `build_case/2` | Read and validate a case file, throwing `case_error` on problems. |
| `case_line/2` | Solves one case and formats its output line; catches errors so one bad case does not stop the rest. |
| `main/0` | Solves every case in `inputs/mystery/`, or only the files given on the command line. |

### Language Concepts Exercised

- **Names, Bindings & Lifetime:** The `same` clue is checked by unification: two lookups share one variable for the owner.
- **Data Types:** Owner lists of `Item-Suspect` pairs; cases and results as compound terms.
- **Control & Abstraction:** Backtracking into `permutation/2` replaces explicit loops; `limit/2` and `findall/3` bound the search; `\+` (negation as failure); lambdas from `library(yall)` with `maplist/4,5`.
- **Exception Handling:** `throw/1` with `case_error` for bad case files, and `catch/3` that turns any error into an ERROR line; `setup_call_cleanup/3` to always close the output file.
- **Logic Programming:** Generate-and-test search; cases are limited to 6 suspects because the number of orderings grows as (n!)².

### Verified Output

- `output/prolog/mystery.txt`
