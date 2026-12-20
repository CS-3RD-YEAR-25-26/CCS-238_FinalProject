// Compiler: rustc 1.85.0 (standard library only, no external crates)

// borrows a string slice (&str) and returns an owned heap-allocated String
fn caesar(text: &str, shift: i32) -> String {
    // .chars() decodes the UTF-8 slice into an iterator of char values,
    // and .map() transforms each char using a closure
    text.chars()
        .map(|c| {
            if c.is_ascii_alphabetic() {
                // `if` is an expression in Rust; b'A' and b'a' are u8 byte literals
                let base = if c.is_ascii_uppercase() { b'A' } else { b'a' };
                let offset = (c as u8 - base) as i32;
                // `if` is an expression in Rust; b'A' and b'a' are u8 byte literals
                let shifted = (offset + shift).rem_euclid(26) as u8;
                // no semicolon means this expression is returned from the closure
                (base + shifted) as char
            } else {
                c
            }
        })

        // consumes the iterator and collects the chars into the return type (String)
        .collect()
}

fn main() {
    let message = "Chicken Jockey";
    let shift = 13;

    let encrypted = caesar(message, shift);
    // passes &encrypted as a shared reference (borrowing it) to avoid moving ownership
    let decrypted = caesar(&encrypted, -shift);

    println!("Original:  {}", message);
    println!("Encrypted: {}", encrypted);
    println!("Decrypted: {}", decrypted);
}