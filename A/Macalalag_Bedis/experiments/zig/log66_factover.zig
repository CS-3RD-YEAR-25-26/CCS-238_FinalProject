const std = @import("std");
fn fact(n: u64) u64 { return if (n <= 1) 1 else n * fact(n - 1); }
pub fn main() void {
    var n: u64 = 21;
    _ = &n;
    std.debug.print("{d}\n", .{fact(n)});
}
