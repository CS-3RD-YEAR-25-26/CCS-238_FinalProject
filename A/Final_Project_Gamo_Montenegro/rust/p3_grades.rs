// ======================================================================
// Program 3: Grade-record parser with error handling  (Rust, edition 2024)
// CCS 238 Final Project: ML (1973) vs Rust (2015)
// Authors: Kirk Henrich C. Gamo, Karlo Roel F. Montenegro (BSCS 4A)
//
// Build and run:  rustc --edition 2024 rust/p3_grades.rs -o p3  &&  ./p3
// Topics: Exception Handling; Expressions and Control Structures;
//         Data Types and Type Systems (structs, enums)
// ======================================================================

use std::fmt;

// ---------------------------------------------------------------------
// 1. A STRUCT: Rust's named-field record. `String` is an owned, growable
// heap string; each Record owns its name.
// ---------------------------------------------------------------------
struct Record {
    name: String,
    score: i32,
}

// ---------------------------------------------------------------------
// 2. Errors are an ordinary, CLOSED enum (not exceptions).
//
// Rust has no exceptions for recoverable errors. A function that can fail
// returns Result<T, E>, an enum with two variants, Ok(T) and Err(E). The
// possible errors are therefore part of the function's TYPE, and because
// ParseError is a closed enum, a `match` on it is checked for
// exhaustiveness (unlike ML's open-ended `exn`).
//
// `#[derive(Debug)]` asks the compiler to generate a Debug implementation.
// Without it, `.unwrap()` on a Result<_, ParseError> does not compile
// (error E0277), because unwrap must be able to print the error it panics on.
// ---------------------------------------------------------------------
#[derive(Debug)]
enum ParseError {
    WrongFieldCount(usize),
    EmptyName,
    NotAnInteger(String),
    OutOfRange(i32),
}

// Implementing the `Display` TRAIT gives ParseError a printable form, so
// it can be used with `{}` in println!. `match self` is exhaustive: adding
// a fifth variant without a message here is a compile-time error.
impl fmt::Display for ParseError {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        match self {
            ParseError::WrongFieldCount(n) => write!(f, "expected 2 fields, found {}", n),
            ParseError::EmptyName => write!(f, "name is empty"),
            ParseError::NotAnInteger(s) => write!(f, "score is not an integer: \"{}\"", s),
            ParseError::OutOfRange(n) => write!(f, "score out of range 0-100: {}", n),
        }
    }
}

// ---------------------------------------------------------------------
// 3. parse_score: &str -> Result<i32, ParseError>
//
// `s.parse::<i32>()` returns Result<i32, ParseIntError>. It accepts an
// optional + or - and then digits only, so "85abc" and " 85" are rejected
// (unlike SML's Int.fromString, which accepts a valid prefix).
//
// `.map_err(...)` converts the library's error into our ParseError.
// The `?` operator then means: if this is Err(e), return Err(e) from
// parse_score right now; if it is Ok(v), continue with v. This is
// explicit, typed error propagation in place of raise/handle.
// ---------------------------------------------------------------------
fn parse_score(s: &str) -> Result<i32, ParseError> {
    let n: i32 = s
        .parse()
        .map_err(|_| ParseError::NotAnInteger(s.to_string()))?;
    if !(0..=100).contains(&n) {
        return Err(ParseError::OutOfRange(n));
    }
    Ok(n)
}

// ---------------------------------------------------------------------
// 4. parse_line: &str -> Result<Record, ParseError>
// Same check order as the ML version: field count, name, score, range.
// `line.split(',')` returns an ITERATOR of &str slices that borrow from
// `line` (no copying); `collect()` gathers them into a Vec. The element
// type Vec<&str> is written once and the rest is inferred.
// ---------------------------------------------------------------------
fn parse_line(line: &str) -> Result<Record, ParseError> {
    let fields: Vec<&str> = line.split(',').collect();
    if fields.len() != 2 {
        return Err(ParseError::WrongFieldCount(fields.len()));
    }
    let name = fields[0].trim();
    if name.is_empty() {
        return Err(ParseError::EmptyName);
    }
    let score = parse_score(fields[1].trim())?; // `?` propagates any score error
    // `name.to_string()` copies the borrowed slice into an owned String, so
    // the Record does not depend on the lifetime of `line`.
    // `score` alone is FIELD INIT SHORTHAND for `score: score`.
    Ok(Record { name: name.to_string(), score })
}

fn main() {
    let input = [
        "Ana,92",
        "Ben,78",
        "Cara,abc",
        "Dan",
        "Eve,105",
        ",88",
        " Fe , 85 ",
        "Gus,85abc",
    ];

    let mut records: Vec<Record> = Vec::new();
    let mut errors: Vec<(usize, ParseError)> = Vec::new();

    // `.iter().enumerate()` yields (index, &line) pairs, counting from 0.
    for (i, line) in input.iter().enumerate() {
        // Handling a Result is an ordinary exhaustive `match`, the
        // counterpart of ML's `handle`.
        match parse_line(line) {
            Ok(r) => records.push(r),
            Err(e) => errors.push((i + 1, e)),
        }
    }

    for r in &records {
        println!("record: {}, {}", r.name, r.score);
    }
    for (i, e) in &errors {
        println!("line {}: {}", i, e);
    }

    // `split_first` returns Option<(&first, &rest)>; `if let` runs the
    // block only when the pattern matches (here: at least one record).
    if let Some((first, rest)) = records.split_first() {
        let count = records.len();
        let total: i32 = records.iter().map(|r| r.score).sum();
        let avg = total as f64 / count as f64; // `as` is an explicit numeric cast
        // Keep the FIRST record on ties, as in the ML version.
        let best = rest
            .iter()
            .fold(first, |b, r| if r.score > b.score { r } else { b });
        println!("valid records: {}", count);
        println!("average score: {:.1}", avg); // {:.1} = one decimal place
        println!("highest: {} ({})", best.name, best.score);
    } else {
        println!("valid records: 0");
    }
}
