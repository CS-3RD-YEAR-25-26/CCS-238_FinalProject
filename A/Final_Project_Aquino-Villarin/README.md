# Final Project — Prolog vs. Elixir (Aquino & Villarin)

CCS 238 Comparative Programming Languages showcase comparing **SWI-Prolog** and **Elixir** across shared problem inputs.

## Companion Programs

Each program is written in both languages and reads the same input files.

1. **9×9 Sudoku Solver, Validator, and Uniqueness Checker**
2. **Grammar Checker**
3. **Mystery Solver**

Details, run commands, and the language concepts each program covers are in:

- [Prolog README](prolog/README.md)
- [Elixir README](elixir/README.md)

## Prerequisites

| Tool | Version used | Needed for |
| --- | --- | --- |
| SWI-Prolog | 11.0.1 | Prolog programs, and live Prolog runs in the viewer |
| Elixir | 1.20.5 (Erlang/OTP 29) | Elixir programs, and live Elixir runs in the viewer |
| Node.js | 22.18.0 | The viewer server only |

No external libraries or npm packages are needed.

## Project Structure

- `inputs/` — Shared input `.txt` files organized by problem folder (`sudoku/`, `grammar/`, `mystery/`)
- `prolog/` — SWI-Prolog implementations (`sudoku/sudoku.pl`, `grammar/grammar.pl`, `mystery/mystery.pl`)
- `elixir/` — Elixir implementations (`sudoku/sudoku.exs`, `grammar/grammar.exs`, `mystery/mystery.exs`)
- `output/` — Captured CLI outputs and logs for both languages
- `viewer/` — Zero-dependency live web showcase server and frontend

## Quick Start (CLI)

All commands are run from this folder (`Final_Project_Aquino-Villarin`).

| Program | Prolog | Elixir |
| --- | --- | --- |
| Sudoku | `swipl -q -s prolog/sudoku/sudoku.pl -g main -t halt` | `elixir elixir/sudoku/sudoku.exs` |
| Grammar | `swipl prolog/grammar/grammar.pl` | `elixir elixir/grammar/grammar.exs` |
| Mystery | `swipl prolog/mystery/mystery.pl` | `elixir elixir/mystery/mystery.exs` |

## Live Dynamic Showcase (`viewer/`)

Start the local server from the project root:

```powershell
node viewer/server.js
```

Then open **http://127.0.0.1:3000** in your browser. (Use `--port 8080` or `PORT=8080` to change the port.)

The viewer runs the Prolog and Elixir programs live, so `swipl` and `elixir` must be installed and on your `PATH` (or in their default install folders).
