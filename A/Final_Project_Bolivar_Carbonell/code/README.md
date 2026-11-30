# Companion Programs (`code/`)

This directory holds the parallel corpus of companion programs for the CCS 238 comparative study (**1962 LISP 1.5 subset on SBCL** vs. **modern Clojure 1.12**).

## Layout
- `code/lisp/` — Historical LISP programs restricted to the documented 77-symbol 1962 LISP 1.5 subset (`data/lisp15-allowlist.txt`), executed on SBCL and audited mechanically by `scripts/subset_check.py`.
- `code/clojure/idiomatic/` — Idiomatic modern Clojure programs solving the exact same 3 problems.
- `code/clojure/literal/` — Stage B minimally repaired literal Clojure transliterations of `p01_symdiff` and `p02_records` (derived from untouched Stage A outputs in `data/translation/stage_a/`, with every repair logged in `data/translation/repairs.csv`).

## Program Inventory

| Problem | LISP 1.5 Subset (`code/lisp/`) | Idiomatic Clojure (`code/clojure/idiomatic/`) | Literal Clojure (`code/clojure/literal/`) | Concepts Contrasted |
|---------|--------------------------------|-----------------------------------------------|-------------------------------------------|---------------------|
| **P1: Symbolic Differentiator & Evaluator** | `p01_symdiff.lisp` | `p01_symdiff.clj` | `p01_symdiff.clj` (6 repairs: `R01`–`R06`) | Homoiconic S-expressions, `COND` vs. flat `cond`/`case`, `CAR`/`CADR`/`CADDR` vs. destructuring, dotted-pair alists vs. persistent maps, immediately invoked `LAMBDA` vs. `let` |
| **P2: Record Processing Pipeline** | `p02_records.lisp` | `p02_records.clj` | `p02_records.clj` (8 repairs: `R07`–`R14`) | `MAPLIST` + Lisp-2 `FUNCTION`/`FUNCALL` vs. Lisp-1 `->>`/`map`/`filter`, imperative `PROG`/`GO`/`SETQ`/`RETURN` vs. immutable `loop`/`recur`, alists vs. keyword maps |
| **P3: Stateful Account Ledger & Snapshots** | `p03_ledger.lisp` | `p03_ledger.clj` | *(optional / `RPLACD` probed in Phase 5)* | In-place `RPLACD` cons-cell mutation, silent snapshot aliasing & $O(n)$ defensive `COPY-TREE` vs. immutable HAMT inside `atom`/`swap!`, $O(1)$ snapshots, and 4-thread concurrent `future` updates |

## Prerequisites
Verified tool versions are recorded in `docs/environment.md`:
- **SBCL** (`sbcl 2.2.9.debian`)
- **Clojure CLI** (`1.12.7.1681`, Clojure `1.12.7`) + **OpenJDK 21**
- **Python 3.12** (for `subset_check.py`, `translate.py`, and `compare_outputs.py`)

## Running & Verifying Programs

```bash
# 1. Check that all LISP programs conform to the 1962 LISP 1.5 allowlist
make subset

# 2. Run all companion programs (3 LISP + 3 idiomatic Clojure + 2 literal Clojure)
make run-all

# 3. Verify byte-for-byte identical (COMPARE ...) outputs across variants
python3 scripts/compare_outputs.py

# 4. Re-run Stage A mechanical transliteration & record outcomes
make translate

# 5. Run the original 1961/1962 MIT LISP 1.5 smoke tests on Open SIMH i7094
make lisp15-smoke
```

Run any individual program directly:

```bash
# LISP 1.5 subset (SBCL)
sbcl --script code/lisp/p01_symdiff.lisp
sbcl --script code/lisp/p02_records.lisp
sbcl --script code/lisp/p03_ledger.lisp

# Idiomatic Clojure
clojure -M code/clojure/idiomatic/p01_symdiff.clj
clojure -M code/clojure/idiomatic/p02_records.clj
clojure -M code/clojure/idiomatic/p03_ledger.clj

# Stage B literal Clojure transliterations
clojure -M code/clojure/literal/p01_symdiff.clj
clojure -M code/clojure/literal/p02_records.clj
```
