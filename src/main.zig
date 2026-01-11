const std = @import("std");
const map = @import("map.zig");

const resources_path = "resources/sc1";

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    if (args.len < 2) {
        std.debug.print("Usage: pathlab <command>\n", .{});
        std.debug.print("Commands:\n", .{});
        std.debug.print("  verify-maps\n", .{});
        return;
    }

    const command = args[1];

    if (std.mem.eql(u8, command, "verify-maps")) {
        try verifyMaps(allocator);
    } else {
        std.debug.print("Unknown command: {s}\n", .{command});
    }
}

fn verifyMaps(allocator: std.mem.Allocator) !void {
    var dir = try std.fs.cwd().openDir(resources_path, .{ .iterate = true });
    defer dir.close();

    var iter = dir.iterate();
    while (try iter.next()) |entry| {
        // We only care about .map files
        if (entry.kind != .file) continue;
        if (!std.mem.endsWith(u8, entry.name, ".map")) continue;

        // Build full path
        const path = try std.fs.path.join(allocator, &.{ resources_path, entry.name });
        defer allocator.free(path);

        // Just try to load the map, will return an error if invalid
        var m = map.Map.load(allocator, path) catch |err| {
            std.debug.print("FAIL: {s} - {}\n", .{ entry.name, err });
            continue;
        };
        defer m.deinit();

        std.debug.print("OK: {s} ({}x{})\n", .{ entry.name, m.width, m.height });
    }
}
