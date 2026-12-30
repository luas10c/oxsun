const std = @import("std");

const base64_chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

pub const SourceMap = struct {
    mappings: std.ArrayListUnmanaged(Mapping),
    sources: std.ArrayListUnmanaged([]const u8),
    sources_content: std.ArrayListUnmanaged(?[]const u8),
    names: std.ArrayListUnmanaged([]const u8),
    name_map: std.StringHashMapUnmanaged(u32),
    source_root: ?[]const u8 = null,
    alloc: std.mem.Allocator,

    pub const Mapping = struct {
        gen_line: u32,
        gen_col: u32,
        src_line: u32,
        src_col: u32,
        source_idx: u32,
        name_idx: ?u32 = null,
    };

    pub fn init(alloc: std.mem.Allocator) SourceMap {
        return .{
            .mappings = .empty,
            .sources = .empty,
            .sources_content = .empty,
            .names = .empty,
            .name_map = .empty,
            .alloc = alloc,
        };
    }

    pub fn deinit(self: *SourceMap) void {
        self.mappings.deinit(self.alloc);
        self.sources.deinit(self.alloc);
        self.sources_content.deinit(self.alloc);
        self.names.deinit(self.alloc);
        self.name_map.deinit(self.alloc);
    }

    pub fn addName(self: *SourceMap, name: []const u8) !u32 {
        const gop = try self.name_map.getOrPut(self.alloc, name);
        if (gop.found_existing) return gop.value_ptr.*;
        const idx: u32 = @intCast(self.names.items.len);
        try self.names.append(self.alloc, name);
        gop.value_ptr.* = idx;
        return idx;
    }

    pub fn addSource(self: *SourceMap, source: []const u8, content: ?[]const u8) !u32 {
        for (self.sources.items, 0..) |existing, i| {
            if (std.mem.eql(u8, existing, source)) return @intCast(i);
        }
        try self.sources.append(self.alloc, source);
        try self.sources_content.append(self.alloc, content);
        return @intCast(self.sources.items.len - 1);
    }

    pub fn addMapping(self: *SourceMap, mapping: Mapping) !void {
        try self.mappings.append(self.alloc, mapping);
    }

    pub fn toJsonAlloc(self: *const SourceMap) ![]const u8 {
        var has_content = false;
        var content_size: usize = 0;
        for (self.sources_content.items) |c| {
            if (c) |text| {
                has_content = true;
                content_size += text.len + 16;
            }
        }

        var out = std.ArrayListUnmanaged(u8).empty;
        errdefer out.deinit(self.alloc);
        try out.ensureTotalCapacity(
            self.alloc,
            128 + self.mappings.items.len * 7 + self.names.items.len * 10 + content_size,
        );

        try out.appendSlice(self.alloc, "{\"version\":3,");
        if (self.source_root) |root| {
            try out.appendSlice(self.alloc, "\"sourceRoot\":\"");
            try appendJsonEscaped(&out, self.alloc, root);
            try out.appendSlice(self.alloc, "\",");
        }
        try out.appendSlice(self.alloc, "\"sources\":[");
        try appendStringList(&out, self.alloc, self.sources.items);
        try out.append(self.alloc, ']');

        if (has_content) {
            try out.appendSlice(self.alloc, ",\"sourcesContent\":[");
            for (self.sources_content.items, 0..) |content, i| {
                if (i > 0) try out.append(self.alloc, ',');
                if (content) |c| {
                    try out.append(self.alloc, '"');
                    try appendJsonEscaped(&out, self.alloc, c);
                    try out.append(self.alloc, '"');
                } else {
                    try out.appendSlice(self.alloc, "null");
                }
            }
            try out.append(self.alloc, ']');
        }

        try out.appendSlice(self.alloc, ",\"names\":[");
        try appendStringList(&out, self.alloc, self.names.items);
        try out.appendSlice(self.alloc, "],\"mappings\":\"");
        try appendMappings(&out, self);
        try out.appendSlice(self.alloc, "\"}");

        return out.toOwnedSlice(self.alloc);
    }
};

fn appendStringList(out: *std.ArrayListUnmanaged(u8), alloc: std.mem.Allocator, items: []const []const u8) !void {
    for (items, 0..) |item, i| {
        if (i > 0) try out.append(alloc, ',');
        try out.append(alloc, '"');
        try appendJsonEscaped(out, alloc, item);
        try out.append(alloc, '"');
    }
}

fn isSortedMappings(items: []const SourceMap.Mapping) bool {
    if (items.len <= 1) return true;
    var prev = items[0];
    for (items[1..]) |cur| {
        if (cur.gen_line < prev.gen_line or (cur.gen_line == prev.gen_line and cur.gen_col < prev.gen_col)) {
            return false;
        }
        prev = cur;
    }
    return true;
}

fn appendMappings(out: *std.ArrayListUnmanaged(u8), sm: *const SourceMap) !void {
    var owned_sorted: ?[]SourceMap.Mapping = null;
    defer if (owned_sorted) |buf| sm.alloc.free(buf);

    const mappings: []const SourceMap.Mapping = if (isSortedMappings(sm.mappings.items))
        sm.mappings.items
    else blk: {
        const copy = try sm.alloc.dupe(SourceMap.Mapping, sm.mappings.items);
        std.mem.sort(SourceMap.Mapping, copy, {}, lessThanMapping);
        owned_sorted = copy;
        break :blk copy;
    };

    var current_line: u32 = 0;
    var first_in_line = true;
    var prev_gen_col: i64 = 0;
    var prev_src_idx: i64 = 0;
    var prev_src_line: i64 = 0;
    var prev_src_col: i64 = 0;
    var prev_name_idx: i64 = 0;

    for (mappings) |mapping| {
        if (current_line < mapping.gen_line) {
            const delta = mapping.gen_line - current_line;
            try out.appendNTimes(sm.alloc, ';', delta);
            current_line = mapping.gen_line;
            first_in_line = true;
            prev_gen_col = 0;
        }

        // At most 1 comma + 5 VLQ fields (each <= 11 base64 chars for i64).
        try out.ensureUnusedCapacity(sm.alloc, 64);
        if (!first_in_line) out.appendAssumeCapacity(',');
        first_in_line = false;

        appendVlqAssumeCapacity(out, @as(i64, mapping.gen_col) - prev_gen_col);
        appendVlqAssumeCapacity(out, @as(i64, mapping.source_idx) - prev_src_idx);
        appendVlqAssumeCapacity(out, @as(i64, mapping.src_line) - prev_src_line);
        appendVlqAssumeCapacity(out, @as(i64, mapping.src_col) - prev_src_col);
        if (mapping.name_idx) |nidx| {
            appendVlqAssumeCapacity(out, @as(i64, nidx) - prev_name_idx);
            prev_name_idx = nidx;
        }

        prev_gen_col = mapping.gen_col;
        prev_src_idx = mapping.source_idx;
        prev_src_line = mapping.src_line;
        prev_src_col = mapping.src_col;
    }
}

fn lessThanMapping(_: void, lhs: SourceMap.Mapping, rhs: SourceMap.Mapping) bool {
    if (lhs.gen_line != rhs.gen_line) return lhs.gen_line < rhs.gen_line;
    return lhs.gen_col < rhs.gen_col;
}

fn appendJsonEscaped(out: *std.ArrayListUnmanaged(u8), alloc: std.mem.Allocator, value: []const u8) !void {
    var start: usize = 0;
    for (value, 0..) |c, i| {
        if (c >= 0x20 and c != '\\' and c != '"') continue;
        if (i > start) try out.appendSlice(alloc, value[start..i]);
        switch (c) {
            '\\' => try out.appendSlice(alloc, "\\\\"),
            '"' => try out.appendSlice(alloc, "\\\""),
            '\n' => try out.appendSlice(alloc, "\\n"),
            '\r' => try out.appendSlice(alloc, "\\r"),
            '\t' => try out.appendSlice(alloc, "\\t"),
            0x08 => try out.appendSlice(alloc, "\\b"),
            0x0C => try out.appendSlice(alloc, "\\f"),
            else => {
                const hex = "0123456789abcdef";
                try out.appendSlice(alloc, &.{ '\\', 'u', '0', '0', hex[c >> 4], hex[c & 0xf] });
            },
        }
        start = i + 1;
    }
    if (start < value.len) try out.appendSlice(alloc, value[start..]);
}

inline fn appendVlqAssumeCapacity(out: *std.ArrayListUnmanaged(u8), value: i64) void {
    var n = toVlqSigned(value);
    while (true) {
        var digit: u8 = @intCast(n & 31);
        n >>= 5;
        if (n != 0) digit |= 32;
        out.appendAssumeCapacity(base64_chars[digit]);
        if (n == 0) break;
    }
}

fn toVlqSigned(value: i64) u64 {
    if (value < 0) return (@as(u64, @intCast(-value)) << 1) | 1;
    return @as(u64, @intCast(value)) << 1;
}
