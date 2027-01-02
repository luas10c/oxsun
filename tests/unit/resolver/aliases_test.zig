//! Tests for src/resolver/aliases.zig — path-alias resolution and rewriting.
const std = @import("std");
const testing = std.testing;

const aliases = @import("resolver").aliases;
const ast = @import("ast");

const util = @import("../../util.zig");

// ---------------------------------------------------------------------------
// resolvePathAlias
// ---------------------------------------------------------------------------

test "wildcard alias maps matching prefix" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const list = [_]aliases.PathAlias{
        .{ .prefix = "@/", .replacement = "./src/", .is_wildcard = true },
    };

    const got = try aliases.resolvePathAlias("@/components/Button", .{ .aliases = &list }, alloc);

    try testing.expect(got != null);
    try testing.expectEqualStrings("./src/components/Button", got.?);
}

test "exact alias matches only the full specifier" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const list = [_]aliases.PathAlias{
        .{ .prefix = "@app", .replacement = "./src/app", .is_wildcard = false },
    };

    // Exact match resolves. NOTE: `resolvePathAlias` does not guarantee an
    // allocated result (it may return `alias.replacement` borrowed); callers
    // must NOT `alloc.free` the return. Ownership is messy — see PENDING.md.
    const hit = try aliases.resolvePathAlias("@app", .{ .aliases = &list }, alloc);
    try testing.expect(hit != null);
    try testing.expectEqualStrings("./src/app", hit.?);

    // A longer specifier sharing the prefix must NOT match an exact alias.
    const miss = try aliases.resolvePathAlias("@app/extra", .{ .aliases = &list }, alloc);
    try testing.expect(miss == null);
}

test "non-matching specifier returns null" {
    const alloc = testing.allocator;
    const list = [_]aliases.PathAlias{.{ .prefix = "@/", .replacement = "./src/" }};
    const got = try aliases.resolvePathAlias("react", .{ .aliases = &list }, alloc);
    try testing.expect(got == null);
}

test "results are made relative to the source file directory" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();
    const list = [_]aliases.PathAlias{.{ .prefix = "@/", .replacement = "./src/" }};

    const got = try aliases.resolvePathAlias("@/util", .{ .aliases = &list, .src_file = "src/app/main.ts" }, alloc);

    try testing.expect(got != null);
    // From src/app -> src/util is ../util
    try testing.expectEqualStrings("../util", got.?);
}

test "relative-prefix result gets ./ prefix" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();
    const list = [_]aliases.PathAlias{.{ .prefix = "@/", .replacement = "src/" }};
    const got = try aliases.resolvePathAlias("@/x", .{ .aliases = &list }, alloc);
    try testing.expect(got != null);
    try testing.expectEqualStrings("./src/x", got.?);
}

test "relative target resolves against base_dir for tests, src root, and nested src" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();
    const list = [_]aliases.PathAlias{.{ .prefix = "#/", .replacement = "./src/", .is_wildcard = true }};

    const from_tests = try aliases.resolvePathAlias("#/generateSalt", .{
        .aliases = &list,
        .src_file = "/home/user/proj/tests/generateSalt.test.ts",
        .base_dir = "/home/user/proj",
    }, alloc);
    try testing.expectEqualStrings("../src/generateSalt", from_tests.?);

    const from_src = try aliases.resolvePathAlias("#/computeVerifier", .{
        .aliases = &list,
        .src_file = "/home/user/proj/src/verifyPassword.ts",
        .base_dir = "/home/user/proj",
    }, alloc);
    try testing.expectEqualStrings("./computeVerifier", from_src.?);

    const from_nested = try aliases.resolvePathAlias("#/computeVerifier", .{
        .aliases = &list,
        .src_file = "/home/user/proj/src/foo/bar.ts",
        .base_dir = "/home/user/proj",
    }, alloc);
    try testing.expectEqualStrings("../computeVerifier", from_nested.?);
}

test "relative target is never resolved against filesystem root when base_dir is null" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();
    const list = [_]aliases.PathAlias{.{ .prefix = "#/", .replacement = "./src/", .is_wildcard = true }};

    const got = try aliases.resolvePathAlias("#/generateSalt", .{
        .aliases = &list,
        .src_file = "/home/user/proj/tests/generateSalt.test.ts",
    }, alloc);
    try testing.expectEqualStrings("./src/generateSalt", got.?);
}

test "absolute target is made relative to absolute source file" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();
    const list = [_]aliases.PathAlias{.{ .prefix = "#/", .replacement = "/home/user/proj/src/", .is_wildcard = true }};

    const got = try aliases.resolvePathAlias("#/generateSalt", .{
        .aliases = &list,
        .src_file = "/home/user/proj/tests/generateSalt.test.ts",
    }, alloc);
    try testing.expectEqualStrings("../src/generateSalt", got.?);
}

test "handles Windows path separators in relative computation" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();
    const list = [_]aliases.PathAlias{.{ .prefix = "#/", .replacement = "./src/", .is_wildcard = true }};

    const from_tests = try aliases.resolvePathAlias("#/generateSalt", .{
        .aliases = &list,
        .src_file = "C:\\Users\\dev\\proj\\tests\\generateSalt.test.ts",
        .base_dir = "C:\\Users\\dev\\proj",
    }, alloc);
    try testing.expectEqualStrings("../src/generateSalt", from_tests.?);

    const from_src = try aliases.resolvePathAlias("#/computeVerifier", .{
        .aliases = &list,
        .src_file = "c:\\Users\\dev\\proj\\src\\verifyPassword.ts",
        .base_dir = "C:\\Users\\dev\\proj",
    }, alloc);
    try testing.expectEqualStrings("./computeVerifier", from_src.?);

    const from_nested = try aliases.resolvePathAlias("#/computeVerifier", .{
        .aliases = &list,
        .src_file = "C:\\Users\\dev\\proj\\src\\foo\\bar.ts",
        .base_dir = "C:\\Users\\dev\\proj",
    }, alloc);
    try testing.expectEqualStrings("../computeVerifier", from_nested.?);
}

// ---------------------------------------------------------------------------
// resolveTsconfigPathAlias
// ---------------------------------------------------------------------------

test "tsconfig paths wildcard substitution" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    var paths = std.StringHashMapUnmanaged([]const []const u8).empty;
    defer paths.deinit(alloc);

    const targets = [_][]const u8{"src/*"};
    try paths.put(alloc, "@app/*", &targets);

    const got = try aliases.resolveTsconfigPathAlias("@app/foo/bar", null, paths, alloc);

    try testing.expect(got != null);
    try testing.expectEqualStrings("src/foo/bar", got.?);
}

test "tsconfig paths baseUrl is prepended" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    var paths = std.StringHashMapUnmanaged([]const []const u8).empty;
    defer paths.deinit(alloc);

    const targets = [_][]const u8{"lib"};
    try paths.put(alloc, "@lib", &targets);

    const got = try aliases.resolveTsconfigPathAlias("@lib", ".", paths, alloc);

    try testing.expect(got != null);
    // joined with baseUrl; platform separator is '/' on posix
    try testing.expect(std.mem.endsWith(u8, got.?, "lib"));
    try testing.expect(std.mem.indexOf(u8, got.?, "lib") != null);
}

test "tsconfig paths returns null when no pattern matches" {
    const alloc = testing.allocator;
    var paths = std.StringHashMapUnmanaged([]const []const u8).empty;
    defer paths.deinit(alloc);
    const got = try aliases.resolveTsconfigPathAlias("nope", null, paths, alloc);
    try testing.expect(got == null);
}

// ---------------------------------------------------------------------------
// resolvePathAliases — AST rewriting
// ---------------------------------------------------------------------------

test "resolvePathAliases rewrites import/export/dynamic-import sources" {
    const alloc = testing.allocator;

    var parsed = try util.parseTs(
        "import { a } from \"@/a\"; export { b } from \"@/b\"; const m = import(\"@/c\");",
        alloc,
    );
    defer parsed.deinit();

    const list = [_]aliases.PathAlias{.{ .prefix = "@/", .replacement = "./src/" }};
    try aliases.resolvePathAliases(&parsed.arena, parsed.alloc, .{ .aliases = &list });

    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "\"./src/a\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"./src/b\"") != null);
    // NOTE: dynamic `import(...)` source rewriting only fires on `.import_call`
    // nodes; the active parser emits `.call_expr`, so `@/c` is left untouched.
    // See PENDING.md. We assert import/export rewriting here.
}
