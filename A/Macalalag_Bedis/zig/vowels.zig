const std = @import("std");

// True if c is a vowel, either case. y is not counted.
// u8 is one byte, Zig's character type for ASCII text.
fn isVowel(c: u8) bool {
    // switch must cover every possible u8 value, so else is required.
    return switch (std.ascii.toLower(c)) {
        'a', 'e', 'i', 'o', 'u' => true,
        else => false,
    };
}

// []const u8 is a slice: a pointer plus a length, like Forth's ( addr len ) but typed.
// usize is the unsigned integer the size of a pointer, used for counts and indexes.
fn countVowels(s: []const u8) usize {
    var n: usize = 0;
    for (s) |c| { // |c| captures each byte of the slice in turn
        if (isVowel(c)) n += 1;
    }
    return n;
}

pub fn main() void {
    // String literals coerce to []const u8; the length travels with the slice.
    std.debug.print("{d}\n", .{countVowels("hello world")}); // 3
    std.debug.print("{d}\n", .{countVowels("HELLO WORLD")}); // 3
    std.debug.print("{d}\n", .{countVowels("Programming Languages")}); // 7
    std.debug.print("{d}\n", .{countVowels("AEIOU aeiou")}); // 10
    std.debug.print("{d}\n", .{countVowels("rhythm")}); // 0
    std.debug.print("{d}\n", .{countVowels("")}); // 0
}
