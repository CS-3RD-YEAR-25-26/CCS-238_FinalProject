const std = @import("std");
pub fn main() void { const x: u32 = 5; { const x: u32 = 6; std.debug.print("{d}\n", .{x}); } std.debug.print("{d}\n", .{x}); }
