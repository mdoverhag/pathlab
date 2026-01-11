// Map parser for Moving AI benchmark maps
// Format: https://movingai.com/benchmarks/formats.html
//
// Header:
//   type octile
//   height Y
//   width X
//   map
//
// Grid characters:
//   .  - passable terrain
//   G  - passable terrain
//   @  - out of bounds
//   O  - out of bounds
//   T  - trees (unpassable)
//   S  - swamp (passable from regular terrain)
//   W  - water (traversable, but not passable from terrain)

const std = @import("std");

pub const Map = struct {
    width: usize,
    height: usize,
    grid: []u8,
    allocator: std.mem.Allocator,

    pub fn load(allocator: std.mem.Allocator, path: []const u8) !Map {
        const file = try std.fs.cwd().openFile(path, .{});
        defer file.close();

        const contents = try file.readToEndAlloc(allocator, 2 * 1024 * 1024);
        defer allocator.free(contents);

        return loadFromBytes(allocator, contents);
    }

    pub fn loadFromBytes(allocator: std.mem.Allocator, contents: []const u8) !Map {
        var lines = std.mem.splitScalar(u8, contents, '\n');

        // First line: "type octile", skip it
        _ = lines.next();

        // Second line: "height Y"
        const height_line = lines.next() orelse return error.InvalidFormat;
        const height = try parseSizeLine(height_line);

        // Third line: "width X"
        const width_line = lines.next() orelse return error.InvalidFormat;
        const width = try parseSizeLine(width_line);

        // Fourth line: "map", skip it
        _ = lines.next();

        // Allocate the grid
        const grid = try allocator.alloc(u8, width * height);
        errdefer allocator.free(grid);
        @memset(grid, 0);

        // Parse the grid lines
        var y: usize = 0;
        while (lines.next()) |line| {
            if (line.len == 0) continue; // skip empty lines
            if (line.len != width) return error.InvalidFormat;
            for (0..width) |x| {
                const cell = line[x];
                const passable = cell == '.' or cell == 'G' or cell == 'S';
                grid[y * width + x] = if (passable) 1 else 0;
            }
            y += 1;
        }

        return Map{
            .width = width,
            .height = height,
            .grid = grid,
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *Map) void {
        self.allocator.free(self.grid);
    }

    fn parseSizeLine(line: []const u8) !usize {
        var parts = std.mem.splitScalar(u8, line, ' ');
        _ = parts.next(); // skip "height" or "width"
        const num_str = parts.next() orelse return error.InvalidFormat;
        return std.fmt.parseInt(usize, num_str, 10);
    }
};

test "parseSizeLine parses height" {
    const result = try Map.parseSizeLine("height 512");
    try std.testing.expectEqual(@as(usize, 512), result);
}

test "parseSizeLine parses width" {
    const result = try Map.parseSizeLine("width 1024");
    try std.testing.expectEqual(@as(usize, 1024), result);
}

test "parseSizeLine returns error on missing number" {
    const result = Map.parseSizeLine("height");
    try std.testing.expectError(error.InvalidFormat, result);
}

test "parseSizeLine returns error on invalid number" {
    const result = Map.parseSizeLine("height abc");
    try std.testing.expectError(error.InvalidCharacter, result);
}

test "loadFromBytes returns error on missing height" {
    const data = "type octile\n";
    const result = Map.loadFromBytes(std.testing.allocator, data);
    try std.testing.expectError(error.InvalidFormat, result);
}

test "loadFromBytes returns error on missing width" {
    const data = "type octile\nheight 10\n";
    const result = Map.loadFromBytes(std.testing.allocator, data);
    try std.testing.expectError(error.InvalidFormat, result);
}

test "loadFromBytes returns error on line too short" {
    const data = "type octile\nheight 2\nwidth 3\nmap\n...\n..";
    const result = Map.loadFromBytes(std.testing.allocator, data);
    try std.testing.expectError(error.InvalidFormat, result);
}

test "loadFromBytes returns error on line too long" {
    const data = "type octile\nheight 2\nwidth 3\nmap\n...\n....";
    const result = Map.loadFromBytes(std.testing.allocator, data);
    try std.testing.expectError(error.InvalidFormat, result);
}

test "loadFromBytes parses 8x8 maze with all chars" {
    const data =
        \\type octile
        \\height 8
        \\width 8
        \\map
        \\....G...
        \\.TTTTTT.
        \\.T....T.
        \\.TSSSST.
        \\.TSWWST.
        \\.TSSSST.
        \\.TTTTTT.
        \\@O@O@O@O
    ;
    var m = try Map.loadFromBytes(std.testing.allocator, data);
    defer m.deinit();
    try std.testing.expectEqual(@as(usize, 8), m.width);
    try std.testing.expectEqual(@as(usize, 8), m.height);
    const expected = [_]u8{
        1, 1, 1, 1, 1, 1, 1, 1, // ....G...
        1, 0, 0, 0, 0, 0, 0, 1, // .TTTTTT.
        1, 0, 1, 1, 1, 1, 0, 1, // .T....T.
        1, 0, 1, 1, 1, 1, 0, 1, // .TSSSST.
        1, 0, 1, 0, 0, 1, 0, 1, // .TSWWST.
        1, 0, 1, 1, 1, 1, 0, 1, // .TSSSST.
        1, 0, 0, 0, 0, 0, 0, 1, // .TTTTTT.
        0, 0, 0, 0, 0, 0, 0, 0, // @O@O@O@O
    };
    try std.testing.expectEqualSlices(u8, &expected, m.grid);
}
