const std = @import("std");

/// 128-bit cache key: two Wyhash streams with independent seeds combined.
/// Per-entry hashes were u64 before; widening halves the accidental-collision
/// risk space (and any tampered entry still has to pass the payload SHA-256).
pub const Hash = u128;

pub const Hasher128 = struct {
    lo: std.hash.Wyhash,
    hi: std.hash.Wyhash,

    pub fn init() Hasher128 {
        return .{
            .lo = std.hash.Wyhash.init(0),
            .hi = std.hash.Wyhash.init(0xa0761d6478bd642f),
        };
    }

    pub fn update(self: *Hasher128, bytes: []const u8) void {
        self.lo.update(bytes);
        self.hi.update(bytes);
    }

    pub fn final(self: *Hasher128) Hash {
        return (@as(Hash, self.hi.final()) << 64) | @as(Hash, self.lo.final());
    }
};

pub const CacheEntry = struct {
    source_hash: Hash,
    deps: []const u8,
    dep_hashes: []const Hash,
    output_hash: Hash,
    last_modified: i128,
    source_path: []const u8,

    pub fn deinit(entry: *CacheEntry, alloc: std.mem.Allocator) void {
        alloc.free(entry.source_path);
        alloc.free(entry.deps);
        alloc.free(entry.dep_hashes);
    }
};

pub const CacheStore = struct {
    entries: std.StringHashMapUnmanaged(CacheEntry),
    cache_dir: []const u8,

    pub fn init(cache_dir: []const u8) CacheStore {
        return .{
            .entries = .{},
            .cache_dir = cache_dir,
        };
    }

    pub fn deinit(self: *CacheStore, alloc: std.mem.Allocator) void {
        var it = self.entries.iterator();
        while (it.next()) |entry| {
            alloc.free(entry.key_ptr.*);
            entry.value_ptr.deinit(alloc);
        }
        self.entries.deinit(alloc);
    }

    pub fn get(self: *CacheStore, path: []const u8) ?CacheEntry {
        return self.entries.get(path);
    }

    pub fn put(self: *CacheStore, alloc: std.mem.Allocator, path: []const u8, entry: CacheEntry) !void {
        // Duplicate BEFORE touching the existing entry: freeing the old
        // key/value first left dangling pointers in the map on OOM.
        const key = try alloc.dupe(u8, path);
        errdefer alloc.free(key);
        const gop = try self.entries.getOrPut(alloc, key);
        if (gop.found_existing) {
            alloc.free(key);
            gop.value_ptr.deinit(alloc);
        }
        gop.value_ptr.* = entry;
    }

    pub fn isStale(self: *CacheStore, path: []const u8, current_hash: Hash) bool {
        const entry = self.entries.get(path) orelse return true;
        return entry.source_hash != current_hash;
    }

    fn sha256Hex(data: []const u8) [64]u8 {
        // Cache format v2: SHA-256 over the payload (replaces CRC32, which
        // was trivially forgeable field-by-field).
        var digest: [32]u8 = undefined;
        std.crypto.hash.sha2.Sha256.hash(data, &digest, .{});
        return std.fmt.bytesToHex(digest, .lower);
    }

    fn fieldIsSafe(field: []const u8) bool {
        // Fields are '|'-separated with no escaping: refuse to persist
        // entries whose key/deps would corrupt the format when re-parsed.
        return std.mem.indexOfAny(u8, field, "|\n\r") == null;
    }

    pub fn save(self: *CacheStore, io: std.Io, alloc: std.mem.Allocator) !void {
        const cache_path = try std.fs.path.join(alloc, &.{ self.cache_dir, "cache.txt" });
        defer alloc.free(cache_path);

        std.Io.Dir.cwd().createDirPath(io, self.cache_dir) catch |err| {
            std.log.warn("cache: failed to create cache dir: {}", .{err});
        };

        var lines = std.ArrayListUnmanaged(u8).empty;
        defer lines.deinit(alloc);

        var it = self.entries.iterator();
        while (it.next()) |entry| {
            if (!fieldIsSafe(entry.key_ptr.*) or !fieldIsSafe(entry.value_ptr.deps) or
                !fieldIsSafe(entry.value_ptr.source_path))
            {
                std.log.warn("cache: skipping entry with unsafe path characters: {s}", .{entry.key_ptr.*});
                continue;
            }
            const head = try std.fmt.allocPrint(alloc, "{s}|{d}|{s}|", .{
                entry.key_ptr.*,
                entry.value_ptr.source_hash,
                entry.value_ptr.deps,
            });
            defer alloc.free(head);
            try lines.appendSlice(alloc, head);

            for (entry.value_ptr.dep_hashes, 0..) |hash, i| {
                if (i > 0) try lines.append(alloc, ',');
                const hs = try std.fmt.allocPrint(alloc, "{d}", .{hash});
                defer alloc.free(hs);
                try lines.appendSlice(alloc, hs);
            }

            const tail = try std.fmt.allocPrint(alloc, "|{d}|{d}|{s}\n", .{
                entry.value_ptr.output_hash,
                entry.value_ptr.last_modified,
                entry.value_ptr.source_path,
            });
            defer alloc.free(tail);
            try lines.appendSlice(alloc, tail);
        }

        // Write to a temp file in the same directory, then rename over the
        // target: a crash mid-write must not leave a truncated cache that
        // load() would partially accept.
        const tmp_path = try std.fs.path.join(alloc, &.{ self.cache_dir, "cache.txt.tmp" });
        defer alloc.free(tmp_path);

        const file = try std.Io.Dir.cwd().createFile(io, tmp_path, .{ .truncate = true });
        errdefer file.close(io);

        const header = try std.fmt.allocPrint(alloc, "nxcache3|{s}|\n", .{sha256Hex(lines.items)[0..]});
        defer alloc.free(header);
        try file.writeStreamingAll(io, header);
        try file.writeStreamingAll(io, lines.items);
        file.close(io);

        try std.Io.Dir.cwd().rename(tmp_path, std.Io.Dir.cwd(), cache_path, io);
    }

    pub fn load(self: *CacheStore, io: std.Io, alloc: std.mem.Allocator) !void {
        {
            var it = self.entries.iterator();
            while (it.next()) |entry| {
                alloc.free(entry.key_ptr.*);
                entry.value_ptr.deinit(alloc);
            }
        }
        self.entries.clearRetainingCapacity();

        const cache_path = std.fs.path.join(alloc, &.{ self.cache_dir, "cache.txt" }) catch return;
        defer alloc.free(cache_path);

        const content = std.Io.Dir.cwd().readFileAlloc(io, cache_path, alloc, std.Io.Limit.limited(10 * 1024 * 1024)) catch |err| switch (err) {
            error.FileNotFound => return,
            else => return,
        };
        defer alloc.free(content);

        // Validate header (format v3: SHA-256 hex of the payload, 128-bit
        // per-entry hashes). v1 (CRC32) and v2 (64-bit hashes) files are
        // treated as absent — the cache regenerates.
        var lines = std.mem.splitScalar(u8, content, '\n');
        const header_line = lines.next() orelse return;
        if (!std.mem.startsWith(u8, header_line, "nxcache3|")) return;
        var header_parts = std.mem.splitScalar(u8, header_line, '|');
        _ = header_parts.next(); // "nxcache3"
        const stored_hex = header_parts.next() orelse return;
        if (stored_hex.len != 64) return;
        var stored_digest: [32]u8 = undefined;
        _ = std.fmt.hexToBytes(&stored_digest, stored_hex) catch return;

        const data_start = header_line.len + 1; // +1 for the newline
        if (data_start >= content.len) return;
        const payload = content[data_start..];
        var actual_digest: [32]u8 = undefined;
        std.crypto.hash.sha2.Sha256.hash(payload, &actual_digest, .{});
        if (!std.mem.eql(u8, &actual_digest, &stored_digest)) return;

        while (lines.next()) |line| {
            if (line.len == 0) continue;

            var parts = std.mem.splitScalar(u8, line, '|');
            const path = parts.next() orelse continue;
            const source_hash = std.fmt.parseInt(Hash, parts.next() orelse continue, 10) catch continue;
            const deps = parts.next() orelse continue;
            const dep_hashes_str = parts.next() orelse continue;
            const output_hash = std.fmt.parseInt(Hash, parts.next() orelse continue, 10) catch continue;
            const last_modified = std.fmt.parseInt(i128, parts.next() orelse continue, 10) catch continue;
            const source_path = parts.rest();

            var dep_hashes_list = std.ArrayListUnmanaged(Hash).empty;
            defer dep_hashes_list.deinit(alloc);

            if (dep_hashes_str.len > 0) {
                var hash_parts = std.mem.splitScalar(u8, dep_hashes_str, ',');
                while (hash_parts.next()) |hp| {
                    if (hp.len == 0) continue;
                    dep_hashes_list.append(alloc, std.fmt.parseInt(Hash, hp, 10) catch continue) catch continue;
                }
            }

            const deps_dup = alloc.dupe(u8, deps) catch continue;
            const dep_hashes_owned = dep_hashes_list.toOwnedSlice(alloc) catch {
                alloc.free(deps_dup);
                continue;
            };
            const source_path_dup = alloc.dupe(u8, source_path) catch {
                alloc.free(deps_dup);
                alloc.free(dep_hashes_owned);
                continue;
            };
            var entry = CacheEntry{
                .source_hash = source_hash,
                .deps = deps_dup,
                .dep_hashes = dep_hashes_owned,
                .output_hash = output_hash,
                .last_modified = last_modified,
                .source_path = source_path_dup,
            };

            const key = alloc.dupe(u8, path) catch {
                entry.deinit(alloc);
                continue;
            };
            // entries.put stores `key` as-is; ownership moves to the map.
            self.entries.put(alloc, key, entry) catch {
                alloc.free(key);
                entry.deinit(alloc);
                continue;
            };
        }
    }

    pub fn clear(self: *CacheStore, alloc: std.mem.Allocator) void {
        var it = self.entries.iterator();
        while (it.next()) |entry| {
            alloc.free(entry.key_ptr.*);
            entry.value_ptr.deinit(alloc);
        }
        self.entries.clearRetainingCapacity();
    }
};

pub const IncrementalInfo = struct {
    store: CacheStore,
    dirty_files: std.ArrayListUnmanaged([]const u8) = .empty,
    clean_files: std.ArrayListUnmanaged([]const u8) = .empty,

    pub fn checkFiles(self: *IncrementalInfo, files: []const []const u8, io: std.Io, alloc: std.mem.Allocator) !void {
        self.dirty_files.clearRetainingCapacity();
        self.clean_files.clearRetainingCapacity();

        for (files) |file| {
            const content = std.Io.Dir.cwd().readFileAlloc(io, file, alloc, std.Io.Limit.limited(64 * 1024 * 1024)) catch {
                try self.dirty_files.append(alloc, file);
                continue;
            };
            defer alloc.free(content);

            const hash = hashBytes(content);

            if (self.store.isStale(file, hash)) {
                try self.dirty_files.append(alloc, file);
            } else {
                try self.clean_files.append(alloc, file);
            }
        }
    }

    pub fn markDirty(self: *IncrementalInfo, path: []const u8, alloc: std.mem.Allocator) !void {
        try self.dirty_files.append(alloc, path);
    }

    pub fn markClean(self: *IncrementalInfo, path: []const u8, alloc: std.mem.Allocator) !void {
        try self.clean_files.append(alloc, path);
    }
};

pub fn hashBytes(bytes: []const u8) Hash {
    var hasher = Hasher128.init();
    hasher.update(bytes);
    return hasher.final();
}

pub fn hashFile(path: []const u8, io: std.Io, alloc: std.mem.Allocator) !Hash {
    const content = try std.Io.Dir.cwd().readFileAlloc(io, path, alloc, std.Io.Limit.limited(64 * 1024 * 1024));
    defer alloc.free(content);
    return hashBytes(content);
}
