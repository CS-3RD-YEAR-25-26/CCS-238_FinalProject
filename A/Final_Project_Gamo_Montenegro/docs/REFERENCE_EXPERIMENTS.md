# Reference experiment results

These are the results of the experiments in `specs/PROGRAM_SPECS.md`, from a reference run on
24 November 2026 in a Linux test environment with **SML/NJ v110.79** (Ubuntu package) and
**rustc 1.97.0**.

**They are not your submission evidence.** Rerun each experiment on your own machine with your
installed versions (SML/NJ 110.99.x, rustc 1.100.x). Paste *your* output into the paper and Appendix C,
and note any difference from what is below. Line numbers will differ if you edit the files.

Each experiment edits a *copy* of a program. Do not commit the broken copies.

---

## Normal runs

All six programs compile and run with no warnings. Each one produces exactly the expected output in
`specs/PROGRAM_SPECS.md`, and each ML/Rust pair prints identical results.

### Types SML/NJ infers on load (Program 1)

```
datatype expr
  = Add of expr * expr
  | Div of expr * expr
  | Mul of expr * expr
  | Neg of expr
  | Num of int
val eval = fn : expr -> int option
val combine = fn : expr * expr * (int * int -> int option) -> int option
val intToString = fn : int -> string
val show = fn : expr -> string
val size = fn : expr -> int
val report = fn : expr -> unit
```

### Types SML/NJ infers on load (Program 2)

```
datatype 'a tree = Leaf | Node of 'a tree * 'a * 'a tree
val insert = fn : ('a * 'a -> order) -> 'a * 'a tree -> 'a tree
val member = fn : ('a * 'b -> order) -> 'a * 'b tree -> bool
val inorder = fn : 'a tree -> 'a list
val height = fn : 'a tree -> int
val fromList = fn : ('a * 'a -> order) -> 'a list -> 'a tree
```

`member` gets a more general type than written in the spec: the key (`'a`) and the elements (`'b`)
may differ, because `member` never stores the key in the tree. This is a principal type
(Damas & Milner, 1982).

### Types SML/NJ infers on load (Program 3)

```
val parseScore = fn : string -> int
val parseLine = fn : string -> record
val reason = fn : exn -> string
```

The exceptions these functions can raise do not appear in their types. Compare the Rust signatures
`fn parse_score(s: &str) -> Result<i32, ParseError>` and `fn parse_line(line: &str) -> Result<Record, ParseError>`.

---

## Program 1

### E1: delete the `Div` case from `eval`

**SML/NJ**: compiles with a warning, runs, then crashes when it reaches the missing case:

```
p1_nodiv.sml:49.5-54.46 Warning: match nonexhaustive
          Num n => ...
          Add (a,b) => ...
          Mul (a,b) => ...
          Neg e => ...

(2 + (3 * 4)) = 14   [size 5]
-((5 + -8)) = 3   [size 4]
/usr/lib/smlnj/bin/sml: Fatal error -- Uncaught exception Match with 0
 raised at p1_nodiv.sml:54.46
```

**rustc**: refuses to compile:

```
error[E0004]: non-exhaustive patterns: `&Expr::Div(_, _)` not covered
  --> p1_nodiv.rs:50:11
   |
50 |     match e {
   |           ^ pattern `&Expr::Div(_, _)` not covered
...
help: ensure that all possible cases are being handled by adding a match arm with a wildcard pattern or an explicit pattern as shown
```

### E3: add a `Sub` constructor or variant to the type only

Both compilers find all three functions that need updating (`eval`, `show`, `size`).

- **SML/NJ**: 3 × `Warning: match nonexhaustive`. The program still runs, because no test uses `Sub`.
- **rustc**: 3 × `error[E0004]: non-exhaustive patterns: '&Expr::Sub(_, _)' not covered`, so there is no binary.

The detection is the same; the severity differs. This is evidence for maintainability and reliability.

---

## Program 2

### E2: remove the `Ord` bound (`impl<T> Tree<T>` instead of `impl<T: Ord> Tree<T>`)

```
error[E0599]: no method named `cmp` found for type parameter `T` in the current scope
  --> p2_noord.rs:47:38
   = help: items from traits can only be used if the type parameter is bounded by the trait
help: the following traits define an item `cmp`, perhaps you need to restrict type parameter `T` with one of them:
```

(Two errors, one each in `insert` and `member`.)

### E3: use the tree after `insert` has moved it

```
error[E0382]: borrow of moved value: `int_tree`
   --> p2_moved.rs:127:34
    |
113 |     let int_tree = Tree::from_iter([50, 30, 70, 20, 40, 60, 80, 30]);
    |         -------- move occurs because `int_tree` has type `Tree<i32>`, which does not implement the `Copy` trait
...
124 |     let bigger = int_tree.insert(65);
    |                           ---------- `int_tree` moved due to this method call
...
127 |     println!("  old tree: {:?}", int_tree.inorder());
    |                                  ^^^^^^^^ value borrowed here after move
    |
note: `Tree::<T>::insert` takes ownership of the receiver `self`, which moves `int_tree`
```

The ML equivalent (use `intTree` after `insert`) is legal and prints the unchanged old tree.
See the "Persistence" lines in the normal ML output.

---

## Program 3

### Observed `Int.fromString` behavior (SML/NJ)

```
Int.fromString "85abc"  = SOME 85     (accepts a valid prefix, ignores the rest)
Int.fromString "+85"    = SOME 85
Int.fromString "-5"     = SOME ~5
Int.fromString "~5"     = SOME ~5
Int.fromString " 85"    = SOME 85     (skips leading whitespace)
Int.fromString "abc"    = NONE
Int.fromString "99999999999999999999"  raises Overflow
```

This is why `parseScore` validates the whole field before converting.

### E1: remove the `handle` in `parseNumbered`

```
/usr/lib/smlnj/bin/sml: Fatal error -- Uncaught exception NotAnInteger with "abc" raised at p3_nohandle.sml:65.34-65.48
```

The program stops at the first bad line (line 3); no summary is printed.

### E2a: call `parse_line` and ignore its `Result`

```
warning: unused `Result` that must be used
   --> p3_unused.rs:122:5
    |
122 |     parse_line("Zed,50");
    |     ^^^^^^^^^^^^^^^^^^^^
    |
    = note: this `Result` may be an `Err` variant, which should be handled
```

### E2b: replace the `match` with `.unwrap()`

First, without `#[derive(Debug)]` on `ParseError`, it does not compile:

```
error[E0277]: `ParseError` doesn't implement `Debug`
```

With `Debug` derived (as in the final program), it compiles and panics on line 3 with exit code 101:

```
thread 'main' (598) panicked at p3_unwrap.rs:123:39:
called `Result::unwrap()` on an `Err` value: NotAnInteger("abc")
```
