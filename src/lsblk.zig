// this is a study mostly, that explains the tons of comments.
const std: type = @import("std");
const unit: type = @import("unit.zig");
const yuzu: type = @import("yuzu.zig");

/// Struct of a partition.
/// 
/// Contains ```name: []const u8```
/// 
/// and
/// ```bytes: []u64```
const Pat: type = struct {
    name: []const u8,
    bytes: u64,
};

// GET ALL PARTITIONS AVAILABLE
/// Returns all partitions Pat struct, even if they are ```0```.
pub fn getPats(init: std.process.Init) !std.ArrayList(Pat) {
    // INITIALIZATION OF IO AND ALLOCATOR
    const io: std.Io = init.io;
    const allocator = init.gpa;

    // OPENING '/sys/block' WHERE PARTITIONS ARE LOCATED
    var dir: std.Io.Dir = try std.Io.Dir.openDirAbsolute(
        io,
        "/sys/block",
        .{ .iterate = true },
    );
    defer dir.close(io);

    // ARRAY OF PARTITIONS
    var pats: std.ArrayList(Pat) = .empty;
    errdefer {
        // FREEING EVERY ELEMENT ON ERROR
        for (pats.items) |drive| {
            allocator.free(drive.name);
        }
        // FREEING THE ARRAY ALLOCATION ITSELF
        pats.deinit(allocator);
    }

    // DIR ITERATOR
    var it: std.Io.Dir.Iterator = dir.iterate();
    while (try it.next(io)) |entry| {
        // (*) LEARN THIS PATTERN:
        // first, we create a buffer of desired size (in this case, a u8 array of size 128)
        // then, we call a function (uses 'try' if call's return has a '!') that
        // stores its result into the buffer. This pattern is used in functions
        // that stores the returned values into variable referenced by the pointer.
        // IN ZIG, THERE'S NO 'char' TYPE, THEREFORE, '[:0]u8' IS USED HERE INSTEAD.
        // a 'u8' can hold 1 byte (255), therefore, if we have a '[128]u8',
        // it can hold up to 128 (basic ASCII) characters.
        var path_buf: [128]u8 = undefined;
        const size_path: []u8 = try std.fmt.bufPrint(&path_buf, "/sys/block/{s}/size", .{entry.name});

        // HERE, WE OPEN THE 'size' CHILD DIR OF EACH ITERATED DIR
        // IF NOT A FILE (catch) WE IGNORE IT (continue)
        const file: std.Io.File = std.Io.Dir.openFileAbsolute(io, size_path, .{}) catch continue;
        defer file.close(io);

        // SAME PATTERN REFERED ON (*)
        var size_buf: [32]u8 = undefined;
        const bytes_read: usize = try file.readPositionalAll(io, &size_buf, 0);
        // size_buf: HOLDS THE SIZE ITSELF
        // bytes_read: HOLDS A COUNT OF BYTES READ

        // 'parseInt()' CANNOT HOLD CERTAIN CHARACTERS, SO WE TRIM THOSE
        // USING 'std.mem.trim()', and that expects a slice
        // ([]const u8) for its third parameter (values_to_strip), so we
        // also pass a pointer to the array 'std.ascii.whitespace'.
        // "how? we usually put strings there and not arrays!"
        // strings are also arrays duh... idk actually.
        const trimmed: []const u8 = std.mem.trim(u8, size_buf[0..bytes_read], &std.ascii.whitespace);
        // PARSE TRIMMED SIZE BUFFER, RETURN 0 IF ERRORS
        const sectors: u64 = std.fmt.parseInt(u64, trimmed, 10) catch 0;
        // RESIZING SECTORS, SEARCH LATER WHY
        const bytes: u64 = sectors * 512;

        // DUPLICATING ENTRY NAME SO IT SURVIVES PAST 'it.next()' AND 'dir.close()'
        const name_copy = try allocator.dupe(u8, entry.name);
        errdefer allocator.free(name_copy);

        // APPENDING INTO PARTITIONS ARRAY
        try pats.append(allocator, .{ .name = name_copy, .bytes = bytes });
    }

    return pats;
}

/// Ignores empty partitions and prints them formated.
///
/// Parameter ```scalar```: receives a ```u8``` where
///
/// ```1``` returns in ```KiB```,
/// ```2``` returns in ```MiB```,
/// ```3``` returns in ```GiB```,
/// and
/// ```4``` returns in ```TiB```
pub fn print(init: std.process.Init, unit_scalar: u8) !void {
    // INITIALIZING ALLOCATOR
    const allocator = init.gpa;
    const output_unit: []const u8 = switch (unit_scalar) {
        1 => "KiB",
        2 => "MiB",
        3 => "GiB",
        4 => "TiB",
        else => "?",
    };

    var all_pats = try getPats(init);
    defer {
        // FREEING EACH ITEM
        for (all_pats.items) |drive| {
            allocator.free(drive.name);
        }
        // FREEING THE ARRAY ALLOCATION ITSELF
        all_pats.deinit(allocator);
    }

    std.debug.print("{s}Available partitions:{s}\n", .{ yuzu.Esc.txt_cyan, yuzu.Esc.txt_reset });
    for (all_pats.items) |drive| {
        if (drive.bytes > 0) {
            const last_name = all_pats.getLast().name;
            if (std.mem.eql(u8, drive.name, last_name)) {
                std.debug.print("\u{251C}\u{2500}", .{});
            } else {
                std.debug.print("\u{2514}\u{2500}", .{});
            }
            std.debug.print("{s}: {} {s}\n", .{ drive.name, unit.scaleBin(drive.bytes, unit_scalar), output_unit });
        }
    }
}
