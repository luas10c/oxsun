//! Tests for the positions and source lines in diagnostics.
const std = @import("std");
const testing = std.testing;
const core = @import("core");
const sourceLineAt = @import("diagnostics").sourceLineAt;

test "the source line is the one around the offset" {
    const src = "ab\ncd\r\n\nef";
    try testing.expectEqualStrings("ab", sourceLineAt(src, 0).?);
    try testing.expectEqualStrings("ab", sourceLineAt(src, 2).?);
    try testing.expectEqualStrings("cd", sourceLineAt(src, 4).?);
    try testing.expectEqualStrings("", sourceLineAt(src, 7).?);
    try testing.expectEqualStrings("ef", sourceLineAt(src, 99).?);
    try testing.expectEqualStrings("", sourceLineAt("", 0).?);
}

test "a line that is too long to show has no source line" {
    const src = "ab\n" ++ @as([10_000]u8, @splat('x')) ++ "\ncd";
    try testing.expectEqualStrings("ab", sourceLineAt(src, 1).?);
    try testing.expectEqual(null, sourceLineAt(src, 5_000));
    try testing.expectEqual(null, sourceLineAt(src, 10_000));
    try testing.expectEqualStrings("cd", sourceLineAt(src, 10_005).?);
}

test "every diagnostic of a file has its own position" {
    const src = "import { a } from \"a\";\nimport { b, a } from \"b\";\r\n\n  import a from \"c\";\na(b);";
    var result = try core.compiler.compile(src, "a.ts", .{ .source_maps = true }, testing.io, testing.allocator);
    defer result.deinit(testing.allocator);
    try testing.expectEqual(2, result.diagnostics.len);
    for (result.diagnostics, [_][2]u32{ .{ 2, 13 }, .{ 4, 10 } }) |d, at| {
        try testing.expectEqualStrings("Duplicate identifier 'a'", d.message);
        try testing.expectEqual(at, [2]u32{ d.line, d.col });
    }
}

test "the dev runtime gets the position of every element" {
    var cfg = core.config.Config{ .source_maps = true, .parser = .{ .jsx = true } };
    cfg.transform.react.jsx_runtime = .automatic_dev;
    var result = try core.compiler.compile("a = <b>\n  <c />\n</b>;\n\nd = <e />;", "a.tsx", cfg, testing.io, testing.allocator);
    defer result.deinit(testing.allocator);
    for ([_][]const u8{ "lineNumber: 1,", "lineNumber: 2,", "lineNumber: 5," }) |line| {
        try testing.expect(std.mem.indexOf(u8, result.code, line) != null);
    }
}
