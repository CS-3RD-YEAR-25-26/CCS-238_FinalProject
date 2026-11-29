const std = @import("std");
fn sumOfSquares(a: u64, b: u64) u64 { return a*a + b*b; }
pub fn main() void { std.debug.print("{d}\n", .{sumOfSquares(3)}); }
