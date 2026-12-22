//! Tests for src/resolver/paths.zig — full-path resolution.
const std = @import("std");
const testing = std.testing;

const paths = @import("resolver").paths;

/// NOTE: `resolveFullPath` returns either a borrowed slice (the input) or an
/// allocated one, and may allocate internally. We run these tests on an arena
/// rather than `testing.allocator`. Ownership should be made uniform; see
/// PENDING.md.
fn arena() std.heap.ArenaAllocator {
    return std.heap.ArenaAllocator.init(testing.allocator);
}

test "relative .ts specifier rewrites to .js" {
    var ar = arena();
    defer ar.deinit();
    const alloc = ar.allocator();
    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();

    const got = try paths.resolveFullPath("./x.ts", threaded.io(), .{ .add_js_extension = true }, alloc);
    try testing.expectEqualStrings("./x.js", got);
}

test ".mts rewrites to .mjs and .cts rewrites to .js" {
    var ar = arena();
    defer ar.deinit();
    const alloc = ar.allocator();
    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();
    const io = threaded.io();

    const m = try paths.resolveFullPath("./x.mts", io, .{ .add_js_extension = true }, alloc);
    try testing.expectEqualStrings("./x.mjs", m);

    const c = try paths.resolveFullPath("./x.cts", io, .{ .add_js_extension = true }, alloc);
    try testing.expectEqualStrings("./x.js", c);
}

test "query/hash suffixes are preserved" {
    var ar = arena();
    defer ar.deinit();
    const alloc = ar.allocator();
    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();

    const got = try paths.resolveFullPath("./x.ts?raw", threaded.io(), .{ .add_js_extension = true }, alloc);
    try testing.expectEqualStrings("./x.js?raw", got);
}

test "specifier with a known runtime extension is left unchanged" {
    var ar = arena();
    defer ar.deinit();
    const alloc = ar.allocator();
    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();

    const got = try paths.resolveFullPath("./x.js", threaded.io(), .{ .add_js_extension = true }, alloc);
    try testing.expectEqualStrings("./x.js", got);
}

test "extensionless bare package specifier is untouched when nothing matches on disk" {
    var ar = arena();
    defer ar.deinit();
    const alloc = ar.allocator();
    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();

    const got = try paths.resolveFullPath("react", threaded.io(), .{ .add_js_extension = true }, alloc);
    try testing.expectEqualStrings("react", got);
}

test "resolveFullPaths is a no-op when disabled" {
    var ar = arena();
    defer ar.deinit();
    const alloc = ar.allocator();
    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();

    const util = @import("../../util.zig");

    var parsed = try util.parseTs("import { a } from \"./x.ts\";", alloc);
    defer parsed.deinit();

    try paths.resolveFullPaths(&parsed.arena, parsed.alloc, threaded.io(), .{});

    const out = try util.render(&parsed, alloc);
    try testing.expect(std.mem.indexOf(u8, out, "\"./x.ts\"") != null);
}

test "dynamic import specifiers are rewritten like static imports" {
    var ar = arena();
    defer ar.deinit();
    const alloc = ar.allocator();
    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();

    const util = @import("../../util.zig");
    var parsed = try util.parseTs("const promise = import(\"./feature.ts\");", alloc);
    defer parsed.deinit();

    try paths.resolveFullPaths(&parsed.arena, parsed.alloc, threaded.io(), .{
        .add_js_extension = true,
        .src_dir = ".",
    });

    const out = try util.render(&parsed, alloc);
    try testing.expect(std.mem.indexOf(u8, out, "import(\"./feature.js\")") != null);
}
