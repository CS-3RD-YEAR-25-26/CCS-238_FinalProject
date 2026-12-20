const std = @import("std");
pub fn main() void {
    const scores = [_]u64{ 85, 92, 78, 64 };
    var i: usize = 4;
    _ = &i;
    std.debug.print("{d}\n", .{scores[i]});
}
