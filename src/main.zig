const std = @import("std");

// PROJECT MODULES
const lsblk = @import("lsblk.zig");

// LIBRARIES
const yuzu = @import("yuzu.zig");
const unit = @import("unit.zig");

pub fn main(init: std.process.Init) !void {
    // GETTING AN ARRAY OF THE ARGS
    var i_args = try init.minimal.args.iterateAllocator(init.gpa);
    defer i_args.deinit();

    // THE FIRST ARGUMENT IS IGNORED AS IT IS ALWAYS THE PATH ITSELF
    _ = i_args.next();

    // METRIC ARG
    const metric = i_args.next();
    // HERE, WE USE THE 'Bin' ENUM FROM THE UNIT MODULE CONTAINING
    // ALL THE POSSIBLE BINARY UNITS
    const scalar: u8 = yuzu.intFromEnum(unit.Bin, yuzu.unwrap(metric));

    // DEBUG! PRINT PARTITIONS
    try lsblk.print(init, scalar);
}
