//! Tests for src/core/cache.zig: save/load roundtrip (format v3,
//! SHA-256 integrity, 128-bit per-entry hashes) and tamper rejection.
const std = @import("std");
const testing = std.testing;

const cache_mod = @import("core").cache;
const CacheStore = cache_mod.CacheStore;

fn makeEntry(alloc: std.mem.Allocator, path: []const u8) !cache_mod.CacheEntry {
    return .{
        .source_hash = (@as(cache_mod.Hash, 1) << 100) | 42,
        .deps = try alloc.dupe(u8, "dep.ts"),
        .dep_hashes = try alloc.dupe(cache_mod.Hash, &.{ 7, 8 }),
        .output_hash = 99,
        .last_modified = 123,
        .source_path = try alloc.dupe(u8, path),
    };
}

test "cache save/load roundtrip preserves entries" {
    const alloc = testing.allocator;
    const io = std.testing.io;

    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const cache_dir = try std.fmt.allocPrint(alloc, ".zig-cache/tmp/{s}/cachedir", .{tmp.sub_path});
    defer alloc.free(cache_dir);

    var store = CacheStore.init(cache_dir);
    defer store.deinit(alloc);
    try store.put(alloc, "src/a.ts", try makeEntry(alloc, "src/a.ts"));
    try store.save(io, alloc);

    var loaded = CacheStore.init(cache_dir);
    defer loaded.deinit(alloc);
    try loaded.load(io, alloc);
    const entry = loaded.get("src/a.ts") orelse return error.TestUnexpectedResult;
    try testing.expectEqual((@as(cache_mod.Hash, 1) << 100) | 42, entry.source_hash);
    try testing.expectEqual(@as(cache_mod.Hash, 99), entry.output_hash);
    try testing.expectEqualStrings("dep.ts", entry.deps);
    try testing.expectEqualSlices(cache_mod.Hash, &.{ 7, 8 }, entry.dep_hashes);
}

test "tampered cache file is rejected on load" {
    const alloc = testing.allocator;
    const io = std.testing.io;

    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const cache_dir = try std.fmt.allocPrint(alloc, ".zig-cache/tmp/{s}/cachedir", .{tmp.sub_path});
    defer alloc.free(cache_dir);

    var store = CacheStore.init(cache_dir);
    defer store.deinit(alloc);
    try store.put(alloc, "src/a.ts", try makeEntry(alloc, "src/a.ts"));
    try store.save(io, alloc);

    // Tamper with one payload byte; SHA-256 mismatch must drop the entry.
    const cache_rel = try std.fmt.allocPrint(alloc, "{s}/cache.txt", .{tmp.sub_path});
    defer alloc.free(cache_rel);
    var content = try tmp.dir.readFileAlloc(io, "cachedir/cache.txt", alloc, std.Io.Limit.limited(1024 * 1024));
    defer alloc.free(content);
    content[content.len - 2] ^= 0x01;
    try tmp.dir.writeFile(io, .{ .sub_path = "cachedir/cache.txt", .data = content });

    var loaded = CacheStore.init(cache_dir);
    defer loaded.deinit(alloc);
    try loaded.load(io, alloc);
    try testing.expect(loaded.get("src/a.ts") == null);
}
