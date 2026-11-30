// ======================================================================
// Program 1: Arithmetic expression evaluator  (Rust, edition 2024)
// CCS 238 Final Project: ML (1973) vs Rust (2015)
// Authors: Kirk Henrich C. Gamo, Karlo Roel F. Montenegro (BSCS 4A)
//
// Build and run:  rustc --edition 2024 rust/p1_expr_eval.rs -o p1  &&  ./p1
// Topics: Data Types and Type Systems; Expressions and Control Structures;
//         Subprograms and Parameter Passing (recursion)
// ======================================================================

// ---------------------------------------------------------------------
// 1. The expression type: an `enum` with data, Rust's algebraic data type.
//
// Each variant is like an ML constructor. Unlike ML, a recursive enum
// cannot contain itself directly: Rust stores values inline, so
// `Add(Expr, Expr)` would need infinite size. `Box<Expr>` is an owning
// pointer to a heap allocation of known size (one pointer), which breaks
// the cycle. When an Expr is dropped, its Boxes are freed automatically
// (ownership), with no garbage collector.
// ---------------------------------------------------------------------
enum Expr {
    Num(i64),
    Add(Box<Expr>, Box<Expr>),
    Mul(Box<Expr>, Box<Expr>),
    Neg(Box<Expr>),
    Div(Box<Expr>, Box<Expr>),
}

// Bring the variants into scope so we can write `Num(2)` instead of `Expr::Num(2)`.
use Expr::*;

// ---------------------------------------------------------------------
// 2. eval: &Expr -> Option<i64>
//
// Rust REQUIRES the parameter and return types in every function
// signature; inference only works inside function bodies. That is a
// deliberate design decision (compare ML, where eval has no annotations).
//
// `&Expr` means eval BORROWS the expression (read-only); the caller keeps
// ownership.
//
// `match` must be EXHAUSTIVE: if a variant is missing, the program does not
// compile (error E0004). Patterns bind names to fields: in `Add(a, b)`,
// `a` and `b` are `&Box<Expr>` because we matched on a reference.
//
// The `?` operator on an Option: if the value is `None`, return `None`
// from eval immediately; otherwise unwrap the `Some` value.
// ---------------------------------------------------------------------
fn eval(e: &Expr) -> Option<i64> {
    match e {
        Num(n) => Some(*n), // `*n` copies the i64 out of the reference
        Add(a, b) => Some(eval(a)? + eval(b)?),
        Mul(a, b) => Some(eval(a)? * eval(b)?),
        Neg(x) => Some(-eval(x)?),
        Div(a, b) => {
            let (x, y) = (eval(a)?, eval(b)?);
            // Rust's integer `/` truncates toward zero: -7 / 2 == -3.
            if y == 0 { None } else { Some(x / y) }
        }
    }
}

// ---------------------------------------------------------------------
// 3. show: &Expr -> String
// `format!` builds a new heap-allocated String; `{}` uses the Display
// trait, which prints negative numbers with "-" (no conversion needed).
// ---------------------------------------------------------------------
fn show(e: &Expr) -> String {
    match e {
        Num(n) => format!("{}", n),
        Add(a, b) => format!("({} + {})", show(a), show(b)),
        Mul(a, b) => format!("({} * {})", show(a), show(b)),
        Neg(x) => format!("-({})", show(x)),
        Div(a, b) => format!("({} / {})", show(a), show(b)),
    }
}

// ---------------------------------------------------------------------
// 4. size: number of nodes. The last expression of a block is its value,
// so no `return` keyword is needed (Rust is expression-based, like ML).
// ---------------------------------------------------------------------
fn size(e: &Expr) -> usize {
    match e {
        Num(_) => 1,
        Neg(x) => 1 + size(x),
        // An OR-PATTERN: several variants with the same shape share one arm.
        Add(a, b) | Mul(a, b) | Div(a, b) => 1 + size(a) + size(b),
    }
}

// Small constructor helpers so the tests read like the ML version.
// Each takes its sub-expressions BY VALUE (ownership moves into the
// helper) and moves them into new Boxes.
fn num(n: i64) -> Expr { Num(n) }
fn add(a: Expr, b: Expr) -> Expr { Add(Box::new(a), Box::new(b)) }
fn mul(a: Expr, b: Expr) -> Expr { Mul(Box::new(a), Box::new(b)) }
fn neg(a: Expr) -> Expr { Neg(Box::new(a)) }
fn div(a: Expr, b: Expr) -> Expr { Div(Box::new(a), Box::new(b)) }

fn report(e: &Expr) {
    // `match` used as an expression: both arms produce a String.
    let value = match eval(e) {
        Some(n) => n.to_string(),
        None => String::from("error: division by zero"),
    };
    println!("{} = {}   [size {}]", show(e), value, size(e));
}

fn main() {
    // `vec![...]` creates a Vec<Expr>. Its element type is INFERRED from
    // the contents; no annotation is needed inside a function body.
    let tests = vec![
        add(num(2), mul(num(3), num(4))),
        neg(add(num(5), num(-8))),
        div(num(20), add(num(3), num(2))),
        div(num(7), add(num(2), neg(num(2)))),
        div(num(-7), num(2)),
    ];

    // `&tests` iterates by reference, so `e` is `&Expr` and nothing is moved.
    for e in &tests {
        report(e);
    }
    // `tests` goes out of scope here: every Expr and Box is freed (drop).
}
