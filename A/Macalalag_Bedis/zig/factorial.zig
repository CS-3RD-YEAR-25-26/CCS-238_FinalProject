const std = @import("std");

// Recursive factorial.
// u64 is an unsigned 64-bit integer (0 to 18,446,744,073,709,551,615).
// The parameter type comes after n; the return type comes after the parameter list.
// Here both types are written in the signature, so the compiler checks every call against them.
fn fact(n: u64) u64 {
    if (n <= 1) return 1; // covers 0! and 1!
    // A function can call itself by name; Forth needs RECURSE because a word
    // isn't visible until its definition ends.
    return n * fact(n - 1);
}

// Iterative factorial.
fn factLoop(n: u64) u64 {
    // var, not const: both are reassigned in the loop.
    var result: u64 = 1;
    var i: u64 = 2;
    // The expression after : runs at the end of each iteration, like C's for-step.
    // for (2..n + 1) |i| works too; while is used here to mirror the C-style loop.
    while (i <= n) : (i += 1) {
        result *= i;
    }
    return result;
}

pub fn main() void {
    // {d} prints an integer in decimal; .{ } is a tuple holding the arguments.
    // std.debug.print writes to stderr.
    std.debug.print("fact(5)     = {d}\n", .{fact(5)});
    std.debug.print("factLoop(5) = {d}\n", .{factLoop(5)});

    // 21! = 51,090,942,171,709,440,000 exceeds the u64 maximum, so 21 * fact(20) overflows.
    // Debug keeps overflow checks; ReleaseFast removes them, making overflow undefined behavior.
    // Measured:
    //   Debug:       panic: integer overflow (at the * in fact)
    //   ReleaseFast: fact(21) = 14197454024290336768 (wrong; true value is 51090942171709440000)
    // Gforth wraps silently with no check (see factorial.fs).
    std.debug.print("fact(21)    = {d}\n", .{fact(21)});
}
