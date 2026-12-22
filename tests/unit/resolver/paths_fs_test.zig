//! Filesystem-backed tests for src/resolver/paths.zig extension probing.
//!
//! Fixtures live in a `std.testing.TmpDir`; `resolveFullPath` stats paths
//! relative to the process CWD, so we pass `.zig-cache/tmp/<hash>` as src_dir.
const std = @import("std");
const testing = std.testing;

const paths = @import("resolver").paths;

const Fixture = struct {
    tmp: std.testing.TmpDir,
    rel: []const u8,

    fn relPath(self: Fixture) []const u8 {
        return self.rel;
    }
};

fn makeFixture(alloc: std.mem.Allocator) !Fixture {
    var tmp = std.testing.tmpDir(.{});
    const io = std.testing.io;
    try tmp.dir.createDirPath(io, "bar");
    try tmp.dir.writeFile(io, .{ .sub_path = "foo.ts", .data = "export const foo = 1;\n" });
    try tmp.dir.writeFile(io, .{ .sub_path = "comp.tsx", .data = "export const C = () => null;\n" });
    try tmp.dir.writeFile(io, .{ .sub_path = "bar/index.ts", .data = "export const bar = 1;\n" });

    const rel = try std.fmt.allocPrint(alloc, ".zig-cache/tmp/{s}", .{tmp.sub_path});
    return .{ .tmp = tmp, .rel = rel };
}

test "extensionless relative specifier probes .ts and rewrites to .js" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();
    const io = threaded.io();

    var fixture = try makeFixture(alloc);
    defer fixture.tmp.cleanup();

    const got = try paths.resolveFullPath("./foo", io, .{
        .add_js_extension = true,
        .src_dir = fixture.relPath(),
    }, alloc);
    try testing.expectEqualStrings("./foo.js", got);
}

test "extensionless relative specifier probes .tsx and rewrites to .js" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();
    const io = threaded.io();

    var fixture = try makeFixture(alloc);
    defer fixture.tmp.cleanup();

    const got = try paths.resolveFullPath("./comp", io, .{
        .add_js_extension = true,
        .src_dir = fixture.relPath(),
    }, alloc);
    try testing.expectEqualStrings("./comp.js", got);
}

test "directory specifier resolves to /index.js" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();
    const io = threaded.io();

    var fixture = try makeFixture(alloc);
    defer fixture.tmp.cleanup();

    const got = try paths.resolveFullPath("./bar", io, .{
        .add_js_extension = true,
        .src_dir = fixture.relPath(),
    }, alloc);
    try testing.expectEqualStrings("./bar/index.js", got);
}

test "missing file leaves the specifier unchanged" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();
    const io = threaded.io();

    var fixture = try makeFixture(alloc);
    defer fixture.tmp.cleanup();

    const got = try paths.resolveFullPath("./nope", io, .{
        .add_js_extension = true,
        .src_dir = fixture.relPath(),
    }, alloc);
    try testing.expectEqualStrings("./nope", got);
}

test "bare specifier escaping baseUrl via ../ is not resolved outside it" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();
    const io = threaded.io();

    var fixture = try makeFixture(alloc);
    defer fixture.tmp.cleanup();

    // Fixture has foo.ts at relPath root; baseUrl points one level deeper
    // (nonexistent subdir "src" is fine — the join is purely lexical here),
    // so "x/../../foo" would escape the base and must not resolve.
    const base = try std.fmt.allocPrint(alloc, "{s}/src", .{fixture.relPath()});
    const got = try paths.resolveFullPath("x/../../foo", io, .{
        .base_url = base,
        .src_file = "src/index.ts",
    }, alloc);
    try testing.expectEqualStrings("x/../../foo", got);
}

test "baseUrl resolves an existing bare specifier to a relative path" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();
    const io = threaded.io();

    var fixture = try makeFixture(alloc);
    defer fixture.tmp.cleanup();

    const got = try paths.resolveFullPath("foo", io, .{
        .base_url = fixture.relPath(),
    }, alloc);
    try testing.expect(std.mem.startsWith(u8, got, "./"));
    try testing.expect(std.mem.endsWith(u8, got, "/foo.js"));
}
