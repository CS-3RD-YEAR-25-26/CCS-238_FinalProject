# Elixir

Elixir implementations of the three companion programs:

1. **9×9 Sudoku Solver, Validator, and Uniqueness Checker** (`elixir/sudoku/sudoku.exs`)
2. **Grammar Checker** (`elixir/grammar/grammar.exs`)
3. **Mystery Solver** (`elixir/mystery/mystery.exs`)

Each program reads the same input files as its Prolog version. The Grammar Checker and Mystery Solver write output in exactly the same format as their Prolog versions.

---

## Runtime

- **Implementation:** Elixir 1.20.5 (compiled with Erlang/OTP 29, ERTS 17.1.2)
- **External dependencies:** None (standard library only)

All commands below are run from the `Final_Project_Aquino-Villarin` root directory.

---

## 1. Sudoku Solver

### How to Run

#### Run Full Test Suite (CLI)
```powershell
elixir elixir/sudoku/sudoku.exs
```

#### Interactive IEx REPL
Disable auto-run on load using `SUDOKU_NO_AUTO_RUN`, then call module functions interactively:
```powershell
$env:SUDOKU_NO_AUTO_RUN="1"; iex -r elixir/sudoku/sudoku.exs
```
Example calls at the `iex>` prompt:
```elixir
# Run all 7 test cases + exception & concurrency demos
Sudoku.Demo.run()

# Load, solve, and print a single shared puzzle
{:ok, grid} = Sudoku.Loader.load_file("easy.txt")
{:ok, solved} = Sudoku.Solver.solve(grid)
IO.puts(Sudoku.Board.format(solved))

# Find up to 3 distinct solutions
{:ok, mult} = Sudoku.Loader.load_file("multiple.txt")
{:ok, solutions} = Sudoku.Solver.find_solutions(mult, 3)
length(solutions)
```

### Module Architecture

| Module | Key Functions | Responsibility |
| --- | --- | --- |
| `Sudoku.InvalidBoardError` | `exception/1` | Custom `defexception` struct raised by bang (`solve!/1`) APIs on invalid boards. |
| `Sudoku.Loader` | `load_file/1` | Reads and parses shared `.txt` puzzles from `inputs/sudoku/` using compile-time `__DIR__` and pipe (`\|>`) chains. |
| `Sudoku.Board` | `new/1`, `transpose/1`, `extract_blocks/1`, `verify_solution/1`, `format/1` | Enforces board structure, validates clues/dimensions, verifies solutions, and formats grids. |
| `Sudoku.Solver` | `solve/1`, `solve!/1`, `find_solutions/2`, `solve_batch_concurrent/1` | Precomputes `@peers` at compile time, performs Naked-Single constraint propagation + MRV backtracking, and runs parallel batch solves via `Task.async_stream/3`. |
| `Sudoku.Demo` | `run/0` | Executes all 7 shared test cases plus custom `try/rescue` and BEAM concurrency demos. |

### Language Concepts Exercised

- **Syntax & Semantics:** Modules (`defmodule`), pipe operator (`|>`), compile-time module attributes (`@peers`, `@inputs_dir`), `__DIR__`.
- **Data Types & Specs:** Strong dynamic typing, atoms, structs (`defstruct` / `@enforce_keys`), maps, tagged tuples (`{:ok, _}` / `{:error, _}`), `@type` & `@spec`.
- **Control & Functional Programming:** Pattern-matched multi-clause functions with guards (`when`), `case`, `with` pipelines, tail recursion, `Enum.reduce_while/3`, pure immutable domain threading.
- **Exception Handling:** Idiomatic `{:ok, _} | {:error, _}` pipelines alongside `defexception` + `try/rescue` (`solve!/1`).
- **Concurrency:** Lightweight BEAM processes via `Task.async_stream/3` solving multiple puzzles concurrently (the easy + hard + unsolvable batch took about 38 ms in the captured run; timings vary by machine).

### Verified Output

Captured output and run metadata are stored in:
- `output/elixir/sudoku.txt`
- `output/elixir/logs/sudoku.log`

---

## 2. Grammar Checker

Checks English sentences against a small grammar, shows the parse tree of each valid sentence, and gives a reason for each invalid one. The grammar, lexicon, input format, and output format are the same as the Prolog version; see the [Prolog README](../prolog/README.md#2-grammar-checker).

### How to Run

#### Check All Sentences
```powershell
elixir elixir/grammar/grammar.exs
```
Reads `inputs/grammar/sentences.txt` and writes the results to `output/elixir/grammar.txt`.

#### Check One Sentence
```powershell
elixir elixir/grammar/grammar.exs "the happy cat sleeps"
```
Prints the result only; the output file is not changed.

### Main Functions (`Grammar` module)

| Function | Description |
| --- | --- |
| `sentence/3`, `noun_phrase/3`, `verb_phrase/4` | Grammar rules in continuation-passing style: each rule calls a continuation `k` with the tree it built and the words left over. |
| `adjectives/2`, `prep_phrases/3` | Zero-or-more rules; `||` moves on to the next alternative when a path returns `nil`. |
| `agree?/3` | Number agreement check; `:strict` mode requires a match (or `:any`), `:loose` mode ignores it. |
| `classify/1` | Decides VALID or the reason for INVALID with `cond` (strict parse, unknown word, loose parse). |
| `tokenize/1` | Lowercases a line, splits it into words, and strips punctuation. |
| `main/1` | Checks the whole input file, or only the sentence given on the command line. |

### Language Concepts Exercised

- **Syntax & Semantics:** Module attributes for the lexicon (`@nouns`, `@verbs`), the `~w` sigil, pipe operator (`|>`).
- **Data Types:** Maps for the lexicon, an `:any` atom in place of an unbound variable, parse trees as `{name, children}` tuples printed in Prolog term form.
- **Subprograms:** Anonymous functions passed as continuations, closures that capture variables from the rule that created them.
- **Control & Functional Programming:** Hand-written depth-first search in place of built-in backtracking, `||` for alternatives, multi-clause functions with guards (`when w in @adjectives`), `cond`, `case`.

### Verified Output

- `output/elixir/grammar.txt` (identical to `output/prolog/grammar.txt`)

---

## 3. Mystery Solver

Solves whodunit logic puzzles: every suspect has exactly one weapon and is in exactly one room, the clues narrow down who has what, and the culprit is whoever has a given item. The case file format, result statuses, and output format are the same as the Prolog version; see the [Prolog README](../prolog/README.md#3-mystery-solver).

### How to Run

#### Solve All Cases
```powershell
elixir elixir/mystery/mystery.exs
```
Solves every `.txt` file in `inputs/mystery/` and writes the results to `output/elixir/mystery.txt`.

#### Solve One Case
```powershell
elixir elixir/mystery/mystery.exs inputs/mystery/case1.txt
```
Prints the result only; the output file is not changed.

### Main Functions (`Mystery` module)

| Function | Description |
| --- | --- |
| `permutations/1` | Produces every ordering of a list lazily as a `Stream`. |
| `solutions/2` | Generate and test: weapon orderings, then room orderings, with clue checks at each stage; returns a lazy stream of solutions. |
| `solve/1` | Takes up to two solutions with `Enum.take/2`, then decides SOLVED, PARTIAL, AMBIGUOUS, or NO SOLUTION. |
| `read_case/1`, `parse_lines/1`, `build_case/1` | Read and validate a case file, returning `{:ok, case}` or `{:error, message}`. |
| `case_line/1` | Solves one case and formats its output line; `try/rescue` catches unexpected crashes so one bad case does not stop the rest. |
| `main/1` | Solves every case in `inputs/mystery/`, or only the files given on the command line. |

### Language Concepts Exercised

- **Data Types:** Maps from each name to its owner, tagged tuples (`{:ok, _}` / `{:error, _}`), `MapSet` for detecting repeats.
- **Control & Functional Programming:** Lazy `Stream.flat_map/2` chains in place of backtracking, `Enum.take/2` to stop the search early, `Enum.reduce_while/3`, comprehensions, multi-clause functions with guards, the pin operator (`^key`).
- **Exception Handling:** Errors as return values chained with `with`, compared with Prolog's `throw/catch`; `try/rescue` only for unexpected crashes.
- **Efficiency:** Generate-and-test search; cases are limited to 6 suspects because the number of orderings grows as (n!)².

### Verified Output

- `output/elixir/mystery.txt` (identical to `output/prolog/mystery.txt`)
