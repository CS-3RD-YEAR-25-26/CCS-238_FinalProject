# Elixir — 9×9 Sudoku Solver

Elixir implementation of **Program 1: 9×9 Sudoku Solver, Validator, and Uniqueness Checker** (`elixir/sudoku/sudoku.exs`).

---

## Runtime

- **Implementation:** Elixir 1.20.5 (compiled with Erlang/OTP 29, ERTS 17.1.2)
- **External dependencies:** None (standard library only)

---

## How to Run

Run from the `Final_Project_Aquino-Villarin` root directory:

### Run Full Test Suite (CLI)
```powershell
elixir elixir/sudoku/sudoku.exs
```

### Interactive IEx REPL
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

---

## Module Architecture

| Module | Key Functions | Responsibility |
| --- | --- | --- |
| `Sudoku.InvalidBoardError` | `exception/1` | Custom `defexception` struct raised by bang (`solve!/1`) APIs on invalid boards. |
| `Sudoku.Loader` | `load_file/1` | Reads and parses shared `.txt` puzzles from `inputs/sudoku/` using compile-time `__DIR__` and pipe (`\|>`) chains. |
| `Sudoku.Board` | `new/1`, `transpose/1`, `extract_blocks/1`, `verify_solution/1`, `format/1` | Enforces board structure, validates clues/dimensions, verifies solutions, and formats grids. |
| `Sudoku.Solver` | `solve/1`, `solve!/1`, `find_solutions/2`, `solve_batch_concurrent/1` | Precomputes `@peers` at compile time, performs Naked-Single constraint propagation + MRV backtracking, and runs parallel batch solves via `Task.async_stream/3`. |
| `Sudoku.Demo` | `run/0` | Executes all 7 shared test cases plus custom `try/rescue` and BEAM concurrency demos. |

---

## Language Concepts Exercised

- **Syntax & Semantics:** Modules (`defmodule`), pipe operator (`|>`), compile-time module attributes (`@peers`, `@inputs_dir`), `__DIR__`.
- **Data Types & Specs:** Strong dynamic typing, atoms, structs (`defstruct` / `@enforce_keys`), maps, tagged tuples (`{:ok, _}` / `{:error, _}`), `@type` & `@spec`.
- **Control & Functional Programming:** Pattern-matched multi-clause functions with guards (`when`), `case`, `with` pipelines, tail recursion, `Enum.reduce_while/3`, pure immutable domain threading.
- **Exception Handling:** Idiomatic `{:ok, _} | {:error, _}` pipelines alongside `defexception` + `try/rescue` (`solve!/1`).
- **Concurrency:** Lightweight BEAM processes via `Task.async_stream/3` solving multiple puzzles concurrently (easy + hard + unsolvable batch in 37.79 ms).

---

## Verified Output

Captured output and run metadata are stored in:
- `output/elixir/sudoku.txt`
- `output/elixir/logs/sudoku.log`
