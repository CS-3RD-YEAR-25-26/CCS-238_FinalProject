// Module used by ch11_adt.zig. In Zig every FILE is a struct (a module).
// Only declarations marked `pub` are visible to files that import it.

pub const Item = struct {
    // Note: struct FIELDS are always visible to importers - Zig has no
    // private fields. Hiding happens at the declaration level instead.
    name: []const u8,
    price: u32,
    qty: u32, // u32: a negative quantity cannot even be represented

    pub fn init(name: []const u8, price: u32, qty: u32) Item {
        return .{ .name = name, .price = price, .qty = qty };
    }

    pub fn restock(self: *Item, amount: u32) void {
        self.qty += amount;
    }

    pub fn sell(self: *Item, amount: u32) error{OutOfStock}!void {
        if (amount > self.qty) return error.OutOfStock;
        self.qty -= amount;
    }

    pub fn value(self: Item) u32 {
        return applyMarkup(self.price) * self.qty;
    }
};

// Not `pub`: callable inside this file only.
fn applyMarkup(price: u32) u32 {
    return price;
}
