# Final Project Companion Programs



This file contains Fortran and Rust programs serving as companion pieces for the final project.



##### Fortran

OnlineGDB: https://www.onlinegdb.com/



OnlineGDB is used as a compiler and editor in creating the Fortran Programs. To run in Online GDB:

* Upload the Fortran Folder to OnlineGDB (Requires an Account)
* or Copy Paste the Code to OnlineGDB and set the language to Fortran

  * With programs containing external files, manually upload the extra files.


##### Rust Programs

## Requirements

* Rust & Cargo (`rustc 1.85.0` or newer)

## Project Structure

```text
├── Cargo.toml
└── src/
    ├── random_dice.jpg
    ├── caesar.rs
    ├── compress.rs
    └── matrix.rs
```

*(Binary targets are defined via `[[bin]]` entries in `Cargo.toml`.)*

## Running the Programs

Run each binary target from the project root directory:

### 1. Matrix Multiplication

```bash
cargo run --bin matrix_mult
```

### 2. Image Compression

```bash
cargo run --bin image_compress
```

*Reads `src/random_dice.jpg` and generates `compressed_dice.jpg` in the project root. Feel free to delete the existing `compressed_dice.jpg` before running the command if you'd like to watch it recreate the file.*

### 3. Caesar Cipher

```bash
cargo run --bin caesar
```

*(Note: Ensure the name after `--bin` matches the `name` field set under `[[bin]]` in your `Cargo.toml`.)*