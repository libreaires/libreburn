const std = @import("std");

// ENUMS
/// All binary metric units,
/// from ```KiB``` (```1```),
/// to ```TiB``` (```4```)
pub const Bin = enum(u8) {
    KiB = 1,
    MiB = 2,
    GiB = 3,
    TiB = 4,
};

// RESCALING BINARY UNITS
/// Rescales a binary unit using
/// ```value / pow(1024, times)```
pub fn scaleBin(value: u64, times: u64) u64 {
    const divider = std.math.pow(u64, 1024, times);
    return value / divider;
}
