const std = @import("std");

/// All the (E)scape (S)equence (C)odes.
pub const Esc = struct {
    pub const txt_black = "\x1b[30m";
    pub const txt_red = "\x1b[31m";
    pub const txt_yellow = "\x1b[32m";
    pub const txt_green = "\x1b[33m";
    pub const txt_blue = "\x1b[34m";
    pub const txt_magenta = "\x1b[35m";
    pub const txt_cyan = "\x1b[36m";
    pub const txt_white = "\x1b[37m";
    pub const txt_reset = "\x1b[39m";
};

/// Turns a optional array (with null terminator) of u8
/// into a non-optional array (with null terminator) of u8.
///
/// (```?[:0]const u8``` => ```[:0]const u8```)
pub fn unwrap(str: ?[:0]const u8) [:0]const u8 {
    if (str) |m| {
        return m;
    } else {
        return "?";
    }
}

/// Returns a ```u8``` from a enum using it's key,
///
/// Return ```0``` if invalid.
pub fn intFromEnum(comptime T: type, str: []const u8) u8 {
    if (std.meta.stringToEnum(T, str)) |i| {
        return @intFromEnum(i);
    } else {
        return 0;
    }
}
