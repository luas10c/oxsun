const std = @import("std");

pub fn match(pattern: []const u8, text: []const u8) bool {
    var budget: usize = 1_000_000;
    return matchBudget(pattern, text, &budget);
}

fn matchBudget(pattern: []const u8, text: []const u8, budget: *usize) bool {
    if (budget.* == 0) return false;
    budget.* -= 1;
    if (findFirstBraceGroup(pattern)) |group| {
        const prefix = pattern[0..group.open_idx];
        const suffix = pattern[group.close_idx + 1 ..];
        const inner = pattern[group.open_idx + 1 .. group.close_idx];

        var it = std.mem.splitScalar(u8, inner, ',');
        while (it.next()) |raw_alt| {
            const alt = std.mem.trim(u8, raw_alt, " ");
            var buf: [1024]u8 = undefined;
            const total_len = prefix.len + alt.len + suffix.len;

            if (total_len <= buf.len) {
                @memcpy(buf[0..prefix.len], prefix);
                @memcpy(buf[prefix.len .. prefix.len + alt.len], alt);
                @memcpy(buf[prefix.len + alt.len .. total_len], suffix);
                if (matchBudget(buf[0..total_len], text, budget)) return true;
            } else {
                const sub_pattern = std.fmt.allocPrint(std.heap.page_allocator, "{s}{s}{s}", .{ prefix, alt, suffix }) catch continue;
                defer std.heap.page_allocator.free(sub_pattern);
                if (matchBudget(sub_pattern, text, budget)) return true;
            }
        }
        return false;
    }

    return matchInner(pattern, text);
}

const BraceGroup = struct {
    open_idx: usize,
    close_idx: usize,
};

fn findFirstBraceGroup(pattern: []const u8) ?BraceGroup {
    var i: usize = 0;
    while (i < pattern.len) : (i += 1) {
        if (pattern[i] == '\\') {
            i += 1;
            continue;
        }

        if (pattern[i] == '{') {
            const open_idx = i;
            var depth: usize = 1;
            var has_comma = false;
            i += 1;

            while (i < pattern.len) : (i += 1) {
                if (pattern[i] == '\\') {
                    i += 1;
                    continue;
                }
                if (pattern[i] == '{') {
                    depth += 1;
                } else if (pattern[i] == '}') {
                    depth -= 1;
                    if (depth == 0) {
                        if (has_comma) {
                            return BraceGroup{ .open_idx = open_idx, .close_idx = i };
                        }
                        break;
                    }
                } else if (pattern[i] == ',' and depth == 1) {
                    has_comma = true;
                }
            }
        }
    }
    return null;
}

fn matchInner(pattern: []const u8, text: []const u8) bool {
    // Memoized recursion over (pattern_idx, text_idx): turns the exponential
    // backtracking on `*`/`**` into O(pattern * text) distinct states.
    var memo = std.AutoHashMapUnmanaged(u64, bool).empty;
    defer memo.deinit(std.heap.page_allocator);
    return matchInnerMemo(pattern, 0, text, 0, &memo);
}

fn matchInnerMemo(pattern: []const u8, pi: usize, text: []const u8, ti: usize, memo: *std.AutoHashMapUnmanaged(u64, bool)) bool {
    const key: u64 = (@as(u64, @intCast(pi)) << 32) | @as(u64, @intCast(ti));
    if (memo.get(key)) |cached| return cached;
    const result = matchInnerStep(pattern, pi, text, ti, memo);
    memo.put(std.heap.page_allocator, key, result) catch {};
    return result;
}

fn matchInnerStep(pattern: []const u8, pi: usize, text: []const u8, ti: usize, memo: *std.AutoHashMapUnmanaged(u64, bool)) bool {
    const p = pattern[pi..];
    const t = text[ti..];
    if (p.len == 0) return t.len == 0;

    if (std.mem.startsWith(u8, p, "**/")) {
        if (matchInnerMemo(pattern, pi + 3, text, ti, memo)) return true;

        var i: usize = 0;
        while (i < t.len) : (i += 1) {
            if (t[i] == '/' and matchInnerMemo(pattern, pi + 3, text, ti + i + 1, memo)) {
                return true;
            }
        }

        return false;
    }

    if (std.mem.startsWith(u8, p, "**")) {
        if (matchInnerMemo(pattern, pi + 2, text, ti, memo)) return true;

        var i: usize = 0;
        while (i < t.len) : (i += 1) {
            if (matchInnerMemo(pattern, pi + 2, text, ti + i + 1, memo)) return true;
        }

        return false;
    }

    if (p[0] == '*') {
        if (matchInnerMemo(pattern, pi + 1, text, ti, memo)) return true;

        var i: usize = 0;
        while (i < t.len and t[i] != '/') : (i += 1) {
            if (matchInnerMemo(pattern, pi + 1, text, ti + i + 1, memo)) return true;
        }

        return false;
    }

    if (t.len == 0) return false;

    if (p[0] == '?') {
        return t[0] != '/' and matchInnerMemo(pattern, pi + 1, text, ti + 1, memo);
    }

    if (p[0] == '\\') {
        if (p.len < 2) return t[0] == '\\' and matchInnerMemo(pattern, pi + 1, text, ti + 1, memo);
        return p[1] == t[0] and matchInnerMemo(pattern, pi + 2, text, ti + 1, memo);
    }

    if (p[0] == '[') {
        if (matchCharClass(p, t[0])) |result| {
            return result.matched and matchInnerMemo(pattern, pi + result.next_pattern_index, text, ti + 1, memo);
        }
    }

    if (p[0] == t[0]) {
        return matchInnerMemo(pattern, pi + 1, text, ti + 1, memo);
    }

    return false;
}

const CharClassResult = struct {
    matched: bool,
    next_pattern_index: usize,
};

fn matchCharClass(pattern: []const u8, char: u8) ?CharClassResult {
    if (char == '/') return null;

    var i: usize = 1;
    var negated = false;

    if (i < pattern.len and (pattern[i] == '!' or pattern[i] == '^')) {
        negated = true;
        i += 1;
    }

    var matched = false;
    var has_content = false;

    while (i < pattern.len) {
        if (pattern[i] == ']' and has_content) {
            return .{
                .matched = if (negated) !matched else matched,
                .next_pattern_index = i + 1,
            };
        }

        const start = pattern[i];
        has_content = true;

        if (i + 2 < pattern.len and pattern[i + 1] == '-' and pattern[i + 2] != ']') {
            const end = pattern[i + 2];

            if (start <= char and char <= end) matched = true;
            i += 3;
            continue;
        }

        if (start == char) matched = true;
        i += 1;
    }

    return null;
}
