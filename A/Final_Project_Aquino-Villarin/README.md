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