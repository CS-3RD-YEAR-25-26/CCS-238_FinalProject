const std = @import("std");
pub fn main() void { var a: u16 = 300; _ = &a; const b: u8 = a; std.debug.print("{d}\n", .{b}); }
