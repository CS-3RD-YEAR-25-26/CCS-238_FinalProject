# CCS 238 Final Project: ML (1973) vs Rust (2015)

**Line of inquiry:** ML's influence on a systems language: enums, matching, inference
**Authors:** Kirk Henrich C. Gamo and Karlo Roel F. Montenegro, BSCS 4A, West Visayas State University CICT
**Course:** CCS 238 Programming Languages, 1st Semester SY 2026-2027
**Instructor:** Prof. John Cristopher A. Mateo

This repository holds the companion programs for our comparative term paper. Each problem is solved
once in Standard ML (`ml/`) and once in Rust (`rust/`). The problem statements and test cases are in
`specs/PROGRAM_SPECS.md`.

## Repository layout

```
Final_Project_Gamo_Montenegro/
├── README.md               this file
├── specs/
│   └── PROGRAM_SPECS.md    problem statements, test inputs, expected outputs
├── ml/                     Standard ML '97 sources (SML/NJ)
│   ├── p1_expr_eval.sml
│   ├── p2_bst.sml
│   └── p3_grades.sml
├── rust/                   Rust sources (single-file programs, compiled with rustc)
│   ├── p1_expr_eval.rs
│   ├── p2_bst.rs
│   └── p3_grades.rs
└── docs/
    ├── REFERENCE_EXPERIMENTS.md   reference compiler output for every experiment
    └── outputs/            screenshots and logs of each program's output
```

## Toolchains used

The output screenshots and reference output in this repository come from a reference run, not from our own machines:

| Language | Implementation | Exact version string | How we got it |
| --- | --- | --- | --- |
| Standard ML '97 | Standard ML of New Jersey (SML/NJ) | `v110.79` | reference run (Ubuntu 24.04.5 LTS) |
| Rust | rustc (stable) | `1.97.0` | reference run (Ubuntu 24.04.5 LTS) |

Note: SML/NJ ships a 32-bit MSI installer for Windows. Under WSL or Linux, use the Linux build instructions below.

## Installing the toolchains on Windows

### Rust (rustup)

1. Download `rustup-init.exe` (x64 for most laptops) from https://rustup.rs, or use the shortcut https://win.rustup.rs.
2. Run it. If it says the MSVC build tools are missing, let it install the Visual Studio C++ Build Tools,
   then continue with the default install.
3. Close and reopen your terminal so `%USERPROFILE%\.cargo\bin` is on your PATH.
4. Check it: `rustc --version` and `cargo --version`. Copy the `rustc` line into the table above.

### Standard ML of New Jersey (SML/NJ)

SML/NJ's Windows installer is a 32-bit MSI. The newest legacy release, 110.99.9 (November 2025),
had no Windows MSI yet when we checked on 24 November 2026, so use the newest 110.99.x release that has one.

1. Open https://www.smlnj.org/, go to the release list, and choose the newest 110.99.x release with a
   Windows `.msi` file.
2. Run the MSI with the default options. It adds the folder containing `sml` to your PATH and sets
   `SMLNJ_HOME`.
3. Open a new Command Prompt or PowerShell window and run `sml`. Copy the first line it prints
   (the version banner) into the table above, then quit with Ctrl+Z, then Enter.

**Alternative if the MSI won't install:** use WSL (Ubuntu). Run `wsl --install` in an administrator
PowerShell, restart, then follow the Linux build instructions at https://github.com/smlnj/legacy.
If you do this, note "SML/NJ under WSL" in the toolchain table, and run all the `sml` commands below from the WSL shell.

## How to run the ML programs (SML/NJ)

Run each file with **empty standard input**. SML/NJ loads the file, runs it, prints the type it
inferred for every top-level binding, then reaches end of input and exits.

Linux, macOS or WSL:

```
sml ml/p1_expr_eval.sml < /dev/null
sml ml/p2_bst.sml < /dev/null
sml ml/p3_grades.sml < /dev/null
```

Windows Command Prompt (`cmd`):

```
sml ml\p1_expr_eval.sml < NUL
sml ml\p2_bst.sml < NUL
sml ml\p3_grades.sml < NUL
```

PowerShell has no `<` redirection, so call cmd from PowerShell:

```
cmd /c "sml ml\p1_expr_eval.sml < NUL"
```

Or run `sml ml\p1_expr_eval.sml` without redirection. It stays at the `-` prompt; quit with Ctrl+Z, then Enter.

The program's own output comes first, then lines such as `val eval = fn : expr -> int option`.
Keep both: the inferred types are evidence for the type-inference sections of the paper.

We deliberately did **not** end the files with `OS.Process.exit`. In our reference run, exiting that
way skipped the printing of inferred types.

## How to run the Rust programs (rustc)

Each program is a single file with its own `main`. Compile with edition 2024, then run:

```
rustc --edition 2024 rust/p1_expr_eval.rs -o p1
rustc --edition 2024 rust/p2_bst.rs -o p2
rustc --edition 2024 rust/p3_grades.rs -o p3
```

Then run `./p1`, `./p2`, `./p3` on Linux, macOS or WSL, or `.\p1.exe`, `.\p2.exe`, `.\p3.exe` on Windows.

The compiled binaries are listed in `.gitignore` and are not committed.

## Expected output

Each program prints the results of the test cases listed in `specs/PROGRAM_SPECS.md`.
Screenshots of runs are in `docs/outputs/`, named `p1_ml.png`, `p1_rust.png`, and so on.
`docs/REFERENCE_EXPERIMENTS.md` shows the output of a reference run (SML/NJ 110.79, rustc 1.97.0),
including every spec experiment. The screenshots in docs/outputs/ come from that reference run, not from our own machines.
