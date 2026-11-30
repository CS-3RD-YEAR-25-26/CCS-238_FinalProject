# Companion Programs — Pascal vs Nim

Four topics implemented in both Pascal and Nim. See the repository root `Readme.md` for course submission instructions.

## Layout

```
pascal/program_0{1,2,3,4}_*/
nim/program_0{1,2,3,4}_*/
run_all.sh
```

Each folder has a main source, optional `demos/`, and sample input where relevant.

## Programs

| # | Topic | Pascal | Nim |
|---|-------|--------|-----|
| 01 | Validation | Subrange `0..100`, enums, manual parsing | `range[0..100]`, enums, `parseInt` |
| 02 | Recursion | Quicksort + binary search; conformant arrays | Quicksort + binary search; `openArray` |
| 03 | Lifetime | `new`/`dispose`, leaks, cycles | `ref` + `=destroy`, ARC/ORC, cycles |
| 04 | Compile time | Runtime prime sieve | Compile-time `const` sieve, `static`, macros |

## Build & run

From a program folder:

```bash
# Pascal
fpc validation.pas && ./validation < scores.txt
fpc -Cr demos/demo_runtime_range.pas   # range checks
fpc -gh lifetime.pas                   # heaptrc

# Nim
nim c validation.nim && ./validation < scores.txt
nim c --mm:arc lifetime.nim
nim c --mm:orc lifetime.nim
```

Requires FPC 3.2.2+ and Nim 2.4.2+.

To build and run everything at once, from this folder:

```bash
bash run_all.sh
```

Logs go to `outputs/` (not committed).

## Notes

- Some demos intentionally fail to compile or run — that is the point.
