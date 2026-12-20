const std = @import("std");
pub fn main() void { var a: u8 = 1; _ = &a; if (a) std.debug.print("yes\n", .{}); }
