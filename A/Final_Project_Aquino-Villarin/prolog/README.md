# Prolog — 9×9 Sudoku Solver

SWI-Prolog implementation of **Program 1: 9×9 Sudoku Solver, Validator, and Uniqueness Checker** (`prolog/sudoku/sudoku.pl`).

---

## Runtime & Libraries

- **Implementation:** SWI-Prolog 11.0.1 (`x64-win64`)
- **Standard libraries used:**
  - `library(clpfd)` — finite-domain constraints (`ins/2`, `all_distinct/1`, `transpose/2`, `labeling/2`)
  - `library(lists)` — list utilities (`append/2`, `member/2`)
  - `library(solution_sequences)` — `limit/2` for bounded backtracking
  - `library(readutil)` — `read_file_to_string/3` for loading shared `.txt` input files

---

## How to Run

Run from the `Final_Project_Aquino-Villarin` root directory:

### Run Full Test Suite (CLI)
```powershell
swipl -q -s prolog/sudoku/sudoku.pl -g main -t halt
```

### Interactive SWI-Prolog REPL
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
?- load_puzzle_file('multiple.txt', P), find_solutions(P, 3, Sols), length(Sols, Count).
```

> **Windows PowerShell Tip:** If `swipl` is installed but not recognized in an already-open terminal, refresh your `PATH` for the session:
> ```powershell
> $env:Path += ";C:\Users\dalla\AppData\Local\Programs\swipl\bin"
> ```

---

## Exported Predicates (`module(sudoku)`)

| Predicate | Description |
| --- | --- |
| `main/0` | Runs all 7 test cases against `inputs/sudoku/*.txt` with timings and formatted output. |
| `load_puzzle_file/2` | Loads and parses a shared `.txt` puzzle file relative to `sudoku.pl`. |
| `validate_board/1` | Validates 9×9 dimensions, value ranges (`0..9`), and absence of duplicate row/column/box clues. |
| `solve_sudoku/2` | Declaratively constrains and solves a 9×9 puzzle using CLP(FD) with `labeling([ff], Vars)`. |
| `solve_sudoku_safe/2` | Wraps validation and solving with ISO `catch/3` to return `ok(Sol)` or `error(Reason)`. |
| `find_solutions/3` | Finds up to `Max` distinct solutions using `findall/3` and `limit/2`. |
| `verify_solution/1` | Confirms a completed 9×9 grid satisfies all row, column, and 3×3 block constraints. |
| `print_board/1` | Pretty-prints a 9×9 Sudoku board with 3×3 box dividers. |

---

## Language Concepts Exercised

- **Syntax & Semantics:** Horn clauses, module directives (`:- module/2`, `:- use_module/1`).
- **Names, Bindings & Lifetime:** Single-assignment logic variables, unification (`=`), anonymous variables (`_`), automatic unbinding on backtrack.
- **Data Types:** Dynamic terms, lists (`[H|T]`), compound result terms (`ok/1`, `error/1`), finite-domain variables.
- **Control & Abstraction:** Implicit backtracking, cut (`!`), if-then-else (`-> ;`), higher-order meta-predicates (`maplist/2`, `maplist/3`, `include/3`).
- **Exception Handling:** ISO `throw/1` and `catch/3` separating malformed/invalid inputs from logical failure (`unsolvable`).
- **Logic Programming:** Separation of declarative constraints from search strategy (`labeling([ff], Vars)`).

---

## Verified Output

Captured output and run metadata are stored in:
- `output/prolog/sudoku.txt`
- `output/prolog/logs/sudoku.log`
