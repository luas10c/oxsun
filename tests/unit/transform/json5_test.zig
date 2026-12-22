//! Tests for src/transform/json5.zig
const std = @import("std");
const testing = std.testing;

const json5 = @import("transform").json5;

test "comments and trailing commas are sanitized" {
    const alloc = testing.allocator;
    var parsed = try json5.parse(
        \\{
        \\  // line comment
        \\  "a": 1, /* block */ 'b': 2,
        \\  c: 3,
        \\}
    , alloc);
    defer parsed.deinit();

    try testing.expect(parsed.value == .object);
    const o = parsed.value.object;
    try testing.expectEqual(@as(i64, 1), o.get("a").?.integer);
    try testing.expectEqual(@as(i64, 2), o.get("b").?.integer);
    try testing.expectEqual(@as(i64, 3), o.get("c").?.integer);
}

test "unquoted keys and single-quoted strings" {
    const alloc = testing.allocator;
    var parsed = try json5.parse("{ key: 'value' }", alloc);
    defer parsed.deinit();
    try testing.expectEqualStrings("value", parsed.value.object.get("key").?.string);
}

test "sanitize produces valid JSON" {
    const alloc = testing.allocator;
    const out = try json5.sanitize("{ a: 1, } // hi", alloc);
    defer alloc.free(out);
    var parsed = try std.json.parseFromSlice(std.json.Value, alloc, out, .{});
    defer parsed.deinit();
    try testing.expectEqual(@as(i64, 1), parsed.value.object.get("a").?.integer);
}
