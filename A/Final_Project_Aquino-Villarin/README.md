# Final Project — Prolog vs. Elixir (Aquino & Villarin)

CCS 238 Comparative Programming Languages showcase comparing **SWI-Prolog** and **Elixir** across shared problem inputs.

## Project Structure

- `inputs/` — Shared input `.txt` files organized by problem folder (`sudoku/`, `grammar/`, `mystery/`)
- `prolog/` — SWI-Prolog implementations (`sudoku/sudoku.pl`, `grammar/grammar.pl`, `mystery/mystery.pl`)
- `elixir/` — Elixir implementations (`sudoku/sudoku.exs`, `grammar/grammar.exs`, `mystery/mystery.exs`)
- `output/` — Captured CLI benchmark outputs and logs
- `viewer/` — Zero-dependency live web showcase server and frontend

## Live Dynamic Showcase (`viewer/`)

Start the local server from the project root (requires Node.js; zero external npm dependencies):

```powershell
node viewer/server.js
```

Then open **http://127.0.0.1:3000** in your browser. (Use `--port 8080` or `PORT=8080` to change the port.)

### What is Dynamic
- **Folder & File Scanning (`GET /api/project`):** Automatically discovers subfolders inside `inputs/` (`sudoku`, `grammar`, `mystery`, and any new folder you add), checks whether corresponding `prolog/<problem>/*.pl` and `elixir/<problem>/*.exs` implementations exist and are non-empty, and computes card counts, progress, and case lists live from disk.
- **Real Prolog & Elixir Execution:**
  - `POST /api/sudoku/solve` — Runs both `prolog/sudoku/sudoku.pl` (`swipl`) and `elixir/sudoku/sudoku.exs` (`elixir`) on any `.txt` file in `inputs/sudoku/` (including missing-file checks) or on a custom 9×9 board built in the UI.
  - `POST /api/grammar/run` — Runs both `prolog/grammar/grammar.pl` and `elixir/grammar/grammar.exs` on any `.txt` file in `inputs/grammar/` or on custom sentences typed in the playground, rendering interactive syntax parse trees and live lexicon chips.
  - `POST /api/problem/run` — Generic runner for `mystery` and any additional problem folders added under `inputs/`.
- **Real-Time File Auto-Sync (`GET /api/events`):** Watches `inputs/`, `prolog/`, and `elixir/` via Server-Sent Events so adding, editing, or deleting files updates the browser automatically.
