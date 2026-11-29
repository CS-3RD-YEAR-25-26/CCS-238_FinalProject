const std = @import("std");
const Item = @import("item.zig").Item;
pub fn main() void { var rice = Item.init("rice", 50, 10); rice.sell(3); }
