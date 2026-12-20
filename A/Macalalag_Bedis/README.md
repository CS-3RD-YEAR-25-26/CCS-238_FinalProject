# Forth vs Zig: CCS 238 Final Project

Companion programs for the term paper _Rethinking Low-Level Programming: Comparing Forth's Minimalism and Zig's Explicit Design_,
by Christopher Glenn L. Bedis and Quincy Rodge A. Macalalag BSCS 4A AI.

Each problem is solved in both languages:

| #   | Problem                                           | Forth                | Zig                 |
| --- | ------------------------------------------------- | -------------------- | ------------------- |
| 1   | Factorial, recursive and with a loop              | `forth/factorial.fs` | `zig/factorial.zig` |
| 2   | Inventory record: restock, sell, reject bad input | `forth/inventory.fs` | `zig/inventory.zig` |
| 3   | Vowel counter                                     | `forth/vowels.fs`    | `zig/vowels.zig`    |

## Tools

| Tool   | Version | Platform             |
| ------ | ------- | -------------------- |
| Gforth | 0.7.3   | macOS, Apple silicon |
| Zig    | 0.17.0  | macOS, Apple silicon |

Install on macOS with Homebrew: `brew install gforth zig`

## Running the programs

Forth:

```sh
cd forth
gforth factorial.fs -e bye
gforth inventory.fs -e bye
gforth vowels.fs -e bye
```

`-e bye` exits Gforth after the file runs; without it Gforth stays at its interactive prompt.

Zig:

```sh
cd zig
zig run factorial.zig                    # Debug: panics on the 21! overflow
zig run -O ReleaseFast factorial.zig     # safety checks off: prints a wrong number
zig run inventory.zig
zig run vowels.zig
```

## Expected output

| Program                     | Output                                                                                      |
| --------------------------- | ------------------------------------------------------------------------------------------- |
| factorial.fs                | 120, 120, -4249290049419214848, -4249290049419214848                                        |
| factorial.zig (Debug)       | 120, 120, then `panic: integer overflow`                                                    |
| factorial.zig (ReleaseFast) | 120, 120, 14197454024290336768                                                              |
| inventory.fs                | qty 50, 70, 40, "Refused: only 40 in stock", 40, then 50, -450, -999 (negative-input tests) |
| inventory.zig               | qty 50, 70, 40, "Refused: only 40 in stock", 40                                             |
| vowels.fs / vowels.zig      | 3, 3, 7, 10, 0, 0                                                                           |

The three negative-input cases in `inventory.zig` are commented out because they do not compile;
their compiler errors are recorded in the file.

## Experiments

`experiments/` holds the small test files behind the experiment log cited in the paper
(file names start with the log number). Run them the same way, from inside each folder;
`experiments/zig/item.zig` and the `*_helper.fs` files are imported by other tests, not run on their own.
