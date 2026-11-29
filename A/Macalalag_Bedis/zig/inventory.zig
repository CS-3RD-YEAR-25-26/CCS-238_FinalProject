const std = @import("std");

// Inventory record. Mirrors the begin-structure layout in inventory.fs.
// Fields are unsigned, so a negative price or quantity can't be stored.
const Item = struct {
    price: u32,
    qty: u32,

    // Add n to stock. Returns error.Overflow if the total exceeds u32.
    pub fn restock(self: *Item, n: u32) error{Overflow}!void {
        self.qty = try std.math.add(u32, self.qty, n);
    }

    // Remove n from stock. Returns error.OutOfStock if n > qty;
    // the caller decides how to report it.
    pub fn sell(self: *Item, n: u32) error{OutOfStock}!void {
        if (n > self.qty) return error.OutOfStock;
        self.qty -= n;
    }

    pub fn print(self: Item) void {
        std.debug.print("price {d} qty {d}\n", .{ self.price, self.qty });
    }
};

pub fn main() !void {
    var widget = Item{ .price = 120, .qty = 50 };
    widget.print(); // price 120 qty 50

    try widget.restock(20);
    widget.print(); // price 120 qty 70

    try widget.sell(30);
    widget.print(); // price 120 qty 40

    // Oversell: caught so the demo continues.
    widget.sell(100) catch |err| switch (err) {
        error.OutOfStock => std.debug.print("Refused: only {d} in stock\n", .{widget.qty}),
    };
    widget.print(); // price 120 qty 40

    // Forth bad cases #83-85. Each line is left commented out so the file compiles.

    // #83: direct write to the field
    // widget.qty = -999;
    // error: type 'u32' cannot represent integer value '-999'

    // #84: negative sale
    // widget.sell(-10) catch {};
    // error: type 'u32' cannot represent integer value '-10'

    // #85: negative restock
    // try widget.restock(-500);
    // error: type 'u32' cannot represent integer value '-500'
}
