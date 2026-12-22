//! Tests for src/resolver/aliases.zig — tsconfig `paths` pattern matching.
//!
//! `resolveTsconfigPathAlias` allocates with the provided allocator (and
//! `std.fs.path.join` may allocate), so these tests run on an arena.
const std = @import("std");
const testing = std.testing;

const aliases = @import("resolver").aliases;

const Paths = std.StringHashMapUnmanaged([]const []const u8);

fn withPaths(entries: anytype, alloc: std.mem.Allocator) !Paths {
    var map = Paths{};
    inline for (entries) |entry| {
        try map.put(alloc, entry[0], entry[1]);
    }
    return map;
}

test "wildcard captures the middle of the specifier" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const targets = [_][]const u8{"lib/*"};
    var map = try withPaths(.{.{ "@/*", &targets }}, alloc);
    defer map.deinit(alloc);

    const got = try aliases.resolveTsconfigPathAlias("@/components/Button", "src", map, alloc);
    try testing.expect(got != null);
    try testing.expectEqualStrings("src/lib/components/Button", got.?);
}

test "exact pattern only matches the whole specifier" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const targets = [_][]const u8{"./config.json"};
    var map = try withPaths(.{.{ "config", &targets }}, alloc);
    defer map.deinit(alloc);

    const hit = try aliases.resolveTsconfigPathAlias("config", null, map, alloc);
    try testing.expect(hit != null);
    try testing.expectEqualStrings("./config.json", hit.?);

    const miss = try aliases.resolveTsconfigPathAlias("config/extra", null, map, alloc);
    try testing.expect(miss == null);
}

test "prefix and suffix around the wildcard are both honored" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const targets = [_][]const u8{"./src/*"};
    var map = try withPaths(.{.{ "@/*/util", &targets }}, alloc);
    defer map.deinit(alloc);

    const got = try aliases.resolveTsconfigPathAlias("@/http/util", null, map, alloc);
    try testing.expect(got != null);
    try testing.expectEqualStrings("./src/http", got.?);
}

test "specifier shorter than prefix+suffix never matches (no length underflow)" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const targets = [_][]const u8{"./src/*"};
    var map = try withPaths(.{.{ "@/*/util", &targets }}, alloc);
    defer map.deinit(alloc);

    // "@/util" starts with "@/" and ends with "/util" but has no room for
    // the wildcard capture; must not match instead of slicing out of bounds.
    const got = try aliases.resolveTsconfigPathAlias("@/util", null, map, alloc);
    try testing.expect(got == null);
}

test "non-matching specifier returns null" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const targets = [_][]const u8{"./src/*"};
    var map = try withPaths(.{.{ "@/*", &targets }}, alloc);
    defer map.deinit(alloc);

    const got = try aliases.resolveTsconfigPathAlias("react", null, map, alloc);
    try testing.expect(got == null);
}

test "empty target list returns null" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const targets = [_][]const u8{};
    var map = try withPaths(.{.{ "@/*", &targets }}, alloc);
    defer map.deinit(alloc);

    const got = try aliases.resolveTsconfigPathAlias("@/x", null, map, alloc);
    try testing.expect(got == null);
}

test "only the first target is used (fallback chains are PENDING)" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const targets = [_][]const u8{ "./first/*", "./second/*" };
    var map = try withPaths(.{.{ "@/*", &targets }}, alloc);
    defer map.deinit(alloc);

    const got = try aliases.resolveTsconfigPathAlias("@/x", null, map, alloc);
    try testing.expect(got != null);
    try testing.expectEqualStrings("./first/x", got.?);
}

test "without baseUrl the mapped target is returned as-is" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const targets = [_][]const u8{"./src/*"};
    var map = try withPaths(.{.{ "@/*", &targets }}, alloc);
    defer map.deinit(alloc);

    const got = try aliases.resolveTsconfigPathAlias("@/a/b", null, map, alloc);
    try testing.expect(got != null);
    try testing.expectEqualStrings("./src/a/b", got.?);
}
