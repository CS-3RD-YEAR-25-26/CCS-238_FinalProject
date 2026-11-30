# Companion program specifications

Three problems, each solved in both Standard ML and Rust (six programs). These are problem statements
and test cases only. Per item 4b of the project requirements, you write the code. Each spec lists:

- the comparative-analysis topics it supplies evidence for (exact titles from the requirements PDF),
- what each program must do,
- test inputs with expected outputs (hard-code the inputs in the program unless a spec says otherwise),
- constructs your comments must explain (item 2c: explain language-specific constructs, not just behavior),
- experiments to run and record for the paper (paste the real compiler output into your notes).

---

## Program 1: Arithmetic expression evaluator

**Files:** `ml/p1_expr_eval.sml`, `rust/p1_expr_eval.rs`
**Topics:** Data Types and Type Systems; Expressions and Control Structures; Subprograms and Parameter Passing (recursion)

### Requirements

1. Define an expression type with exactly five cases: an integer literal, addition, multiplication,
   negation, and division. (ML: one `datatype`. Rust: one `enum`.)
2. `eval`: evaluates an expression to an integer, or reports division by zero. Both versions use
   an option type for this (ML `int option`, Rust `Option<i64>`); Program 3 uses exceptions vs `Result`.
   - Division must truncate toward zero in both languages so the outputs match (see the trap below).
3. `show`: converts an expression to a fully parenthesized string. Binary operators print as
   `(left op right)`, negation as `-(e)`, and negative literals with a leading `-`.
4. `size`: counts the nodes in an expression tree (every case counts as 1).
5. `main` (Rust) or a top-level sequence (ML) prints one line per test:
   `<show> = <value>   [size <n>]`, or `<show> = error: division by zero   [size <n>]`.

### Test cases

| # | Expression (constructor form) | Expected `show` | Expected value | Size |
| --- | --- | --- | --- | --- |
| 1 | Add(Num 2, Mul(Num 3, Num 4)) | `(2 + (3 * 4))` | 14 | 5 |
| 2 | Neg(Add(Num 5, Num -8)) | `-((5 + -8))` | 3 | 4 |
| 3 | Div(Num 20, Add(Num 3, Num 2)) | `(20 / (3 + 2))` | 4 | 5 |
| 4 | Div(Num 7, Add(Num 2, Neg(Num 2))) | `(7 / (2 + -(2)))` | error: division by zero | 6 |
| 5 | Div(Num -7, Num 2) | `(-7 / 2)` | -3 | 3 |

### Traps worth writing about

- **Integer division.** SML's `div` rounds toward negative infinity, so `~7 div 2` is `~4`. SML's
  `quot` (`Int.quot`) truncates toward zero, giving `~3`, which matches Rust's `/`. Test 5 checks this.
  Which one you pick, and why the two languages differ, is a good Expressions and Control Structures point.
- **Negative number syntax.** SML writes negative literals and prints them with `~` (`Int.toString ~8`
  is `"~8"`). Your `show` must still print `-8`, so you will need to handle this yourself.
- **Recursive types.** Rust needs indirection (for example `Box`) for a recursive enum; ML does not.
  Explain why in your comments.

### Comments must explain

- ML: `datatype` and constructors with `of`; clausal function definitions or `case`; how patterns
  bind names; why no type annotations are needed.
- Rust: `enum` variants with data; `Box<T>`; `match` and binding patterns; the return type you
  chose for errors (`Option` or `Result`) and why.

### Experiments to record

1. Delete one case from `eval` in each language. Record the exact SML/NJ message and the exact
   `rustc` message. (One is a warning, the other an error. Confirm this on your own machine.)
2. Run the ML version with that case still missing, on a test that reaches it. Record what happens at runtime.
3. Add a sixth case (subtraction) to the type only, without updating the functions. Record what each
   compiler reports and how many places you had to change. This is maintainability evidence.
4. Copy the type SML/NJ prints for `eval`, `show` and `size` when the file loads.

---

## Program 2: Polymorphic binary search tree

**Files:** `ml/p2_bst.sml`, `rust/p2_bst.rs`
**Topics:** Data Types and Type Systems (parametric polymorphism, inference); Names, Bindings, Scope, and Lifetime (ownership vs garbage collection); Functional Programming

### Requirements

1. Define a generic binary tree type: empty, or a node holding a value and two subtrees.
2. `insert`: adds a value, ignoring duplicates.
   - ML: return a new tree (persistent, functional style). ML has no type classes, so take the
     comparison as a parameter (for example a function returning `order`), or write it for one type
     and explain the limitation.
   - Rust: use a generic `T` with an `Ord` bound. Either consume and return the tree, or take
     `&mut self`. State which you chose and why.
3. `member`: tests whether a value is present.
4. `inorder`: returns the values as a list (ML) or `Vec` (Rust) in sorted order.
5. `height`: the number of nodes on the longest root-to-leaf path (empty tree = 0).
6. Build and print results for both test sets below, using the same generic code for both element types.

### Test cases

**Integers.** Insert in this order: `50, 30, 70, 20, 40, 60, 80, 30`

| Query | Expected |
| --- | --- |
| inorder | `[20, 30, 40, 50, 60, 70, 80]` (duplicate 30 ignored) |
| height | 3 |
| member 60 | true |
| member 65 | false |

**Strings.** Insert in this order: `"pear", "apple", "fig", "kiwi", "apple"`

| Query | Expected |
| --- | --- |
| inorder | `["apple", "fig", "kiwi", "pear"]` |
| height | 4 (pear, apple, fig, kiwi) |
| member "fig" | true |
| member "plum" | false |

### Comments must explain

- ML: type variables like `'a` in the inferred types; how the comparison parameter replaces a type class;
  why the old tree is still usable after `insert` (persistence, garbage collection).
- Rust: generics and the `Ord` trait bound; `Box` or `Option<Box<...>>` for children; whether a
  function borrows (`&`, `&mut`) or takes ownership, and what that means for the caller.

### Experiments to record

1. Copy the inferred types SML/NJ prints for every tree function.
2. Remove the `Ord` bound in Rust and record the compiler error.
3. In Rust, try to use the tree after passing it by value to a function that takes ownership. Record the error.
4. Note where memory is freed in each version: the garbage collector in ML, and drop at the end of
   ownership in Rust.

---

## Program 3: Grade-record parser with error handling

**Files:** `ml/p3_grades.sml`, `rust/p3_grades.rs`
**Topics:** Exception Handling; Expressions and Control Structures; Data Types and Type Systems (records, structs)

### Requirements

1. Input: the eight lines below, hard-coded as a list or array of strings. Reading them from a
   file is optional; if you do, note it in the README.
2. Each line should be `name,score`. Trim spaces around both fields. A line is valid when:
   - it has exactly 2 comma-separated fields,
   - the name is not empty after trimming,
   - the whole score field is an integer (no trailing characters),
   - the score is between 0 and 100 inclusive.
3. Represent a valid line as a record (ML) or struct (Rust) with a name and an integer score.
4. Error handling must use each language's native mechanism:
   - ML: declare one or more `exception`s that carry the reason, `raise` them in the line parser,
     and `handle` them in the loop that processes all lines.
   - Rust: an error `enum`, a parser returning `Result<Record, YourError>`, and the `?` operator in
     at least one helper.
5. Output, in this order: one line per valid record as `record: <name>, <score>`; one line per error as
   `line <n>: <reason>` (lines numbered from 1, reason includes the offending value where there is one); then the count of valid records, the average score
   to one decimal place, and the name with the highest score.

### Test input

```
Ana,92
Ben,78
Cara,abc
Dan
Eve,105
,88
 Fe , 85 
Gus,85abc
```

### Expected results

| Line | Input | Result |
| --- | --- | --- |
| 1 | `Ana,92` | valid: Ana, 92 |
| 2 | `Ben,78` | valid: Ben, 78 |
| 3 | `Cara,abc` | error: score is not an integer: "abc" |
| 4 | `Dan` | error: expected 2 fields, found 1 |
| 5 | `Eve,105` | error: score out of range 0-100: 105 |
| 6 | `,88` | error: name is empty |
| 7 | ` Fe , 85 ` | valid after trimming: Fe, 85 |
| 8 | `Gus,85abc` | error: score is not an integer: "85abc" |

Summary: 3 valid records, average **85.0**, highest **Ana (92)**.

### Traps worth writing about

- **Line 8.** Check how `Int.fromString` handles `"85abc"` in SML/NJ. It may read a leading number
  and ignore the rest, which would wrongly accept the line. Rust's `str::parse::<i32>()` rejects
  the whole string. Record what you observe and how you handled it.
- **Line 7.** Rust's `parse` also rejects surrounding spaces, so trim first.
- **Where the error shows up in the types.** Compare the type of your ML parser function
  (exceptions do not appear in it) with your Rust signature (the error is part of `Result`).

### Comments must explain

- ML: `exception` declarations with `of`; `raise`; `handle` with patterns; record syntax `{name, score}`.
- Rust: the error enum; `Result` and `?`; `struct`; why there is no try/catch.

### Experiments to record

1. Remove the `handle` in ML and run it. Record the uncaught-exception message.
2. In Rust, ignore a `Result` (for example call the parser without using its value) and record the
   warning. Then replace error handling with `.unwrap()` and record the panic on line 3.

---

## Optional stretch: Concurrency

Only if you pick Concurrency as a topic. Sum 1..1,000,000 split across 4 workers. Rust: `std::thread`
with channels or `Arc`. Standard ML '97 has no concurrency in its Definition. SML/NJ provides
Concurrent ML (CML) as a library, which is itself an "absent feature" point. Expected sum: 500000500000. That overflows SML/NJ's
default `int` (63-bit on 64-bit builds, 31-bit on the 32-bit Windows build), so check your build and use
`IntInf.int` or `LargeInt.int` if needed. Rust needs `u64` or `i64`.
