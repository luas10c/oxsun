const std = @import("std");
const ast = @import("ast");
const NodeId = ast.NodeId;
const Span = ast.Span;

pub const DefineEntry = struct {
    key: []const u8,
    value: []const u8,
};

pub fn applyDefines(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    defines: []const DefineEntry,
) !void {
    if (defines.len == 0) return;

    var skip = std.AutoHashMapUnmanaged(u32, void).empty;
    defer skip.deinit(alloc);

    // Mark identifier nodes that are property keys, non-computed member props, or binding names
    // so defines never rewrite e.g. `obj.__DEV__`, `{ __DEV__: 1 }`, or `const __DEV__ = 1`.
    for (arena.nodes.items) |node| {
        switch (node) {
            .member_expr => |m| {
                if (!m.computed) try skip.put(alloc, m.prop, {});
            },
            .object_expr => |o| {
                for (o.props) |p| switch (p) {
                    .kv => |kv| if (!kv.computed) try skip.put(alloc, kv.key, {}),
                    .method => |m| if (!m.computed) try skip.put(alloc, m.key, {}),
                    else => {},
                };
            },
            .var_decl => |v| {
                for (v.declarators) |d| {
                    if (arena.get(d.id).* == .ident) try skip.put(alloc, d.id, {});
                }
            },
            .fn_decl => |f| {
                if (f.id) |id| try skip.put(alloc, id, {});
            },
            .class_decl => |c| {
                if (c.id) |id| try skip.put(alloc, id, {});
            },
            else => {},
        }
    }

    var changed = false;
    var name_buf: [256]u8 = undefined;

    for (0..arena.nodes.items.len) |idx| {
        const i: u32 = @intCast(idx);
        const node = arena.get(i).*;
        switch (node) {
            .member_expr => |m| {
                if (m.computed or m.optional) continue;
                const chain = formatMemberChain(arena, i, &name_buf) orelse continue;
                if (lookupDefine(defines, chain)) |val| {
                    arena.getMut(i).* = try makeDefineNode(arena, alloc, val, m.span);
                    changed = true;
                }
            },
            .ident => |id| {
                if (skip.contains(i)) continue;
                if (lookupDefine(defines, id.name)) |val| {
                    arena.getMut(i).* = try makeDefineNode(arena, alloc, val, id.span);
                    changed = true;
                }
            },
            else => {},
        }
    }

    if (!changed) return;

    // Constant folding + dead branch elimination (fixed-point, bounded passes).
    var pass: u8 = 0;
    while (pass < 4) : (pass += 1) {
        var folded = false;
        for (0..arena.nodes.items.len) |idx| {
            const i: u32 = @intCast(idx);
            switch (arena.get(i).*) {
                .unary_expr => |u| {
                    if (u.op == .bang) {
                        if (asStaticBool(arena.get(u.argument).*)) |b| {
                            arena.getMut(i).* = .{ .bool_lit = .{ .value = !b, .span = u.span } };
                            folded = true;
                        }
                    }
                },
                .binary_expr => |b| {
                    if (foldBinary(arena.get(b.left).*, arena.get(b.right).*, b.op)) |res| {
                        arena.getMut(i).* = .{ .bool_lit = .{ .value = res, .span = b.span } };
                        folded = true;
                    }
                },
                .cond_expr => |c| {
                    if (asStaticBool(arena.get(c.cond).*)) |truthy| {
                        const target_id = if (truthy) c.consequent else c.alternate;
                        arena.getMut(i).* = arena.get(target_id).*;
                        folded = true;
                    }
                },
                .if_stmt => |s| {
                    if (asStaticBool(arena.get(s.cond).*)) |truthy| {
                        if (truthy) {
                            arena.getMut(i).* = arena.get(s.consequent).*;
                        } else if (s.alternate) |alt| {
                            arena.getMut(i).* = arena.get(alt).*;
                        } else {
                            arena.getMut(i).* = .{ .empty_stmt = .{ .span = s.span } };
                        }
                        folded = true;
                    }
                },
                else => {},
            }
        }
        if (!folded) break;
    }
}

fn lookupDefine(defines: []const DefineEntry, key: []const u8) ?[]const u8 {
    for (defines) |entry| {
        if (std.mem.eql(u8, entry.key, key)) return entry.value;
    }
    return null;
}

fn formatMemberChain(arena: *const ast.Arena, id: NodeId, buf: *[256]u8) ?[]const u8 {
    var parts: [16][]const u8 = undefined;
    var count: usize = 0;
    var cur = id;

    while (true) {
        if (count >= parts.len) return null;
        switch (arena.get(cur).*) {
            .member_expr => |m| {
                if (m.computed or m.optional) return null;
                const prop = arena.get(m.prop).*;
                if (prop != .ident) return null;
                parts[count] = prop.ident.name;
                count += 1;
                cur = m.object;
            },
            .ident => |ident| {
                parts[count] = ident.name;
                count += 1;
                break;
            },
            else => return null,
        }
    }

    var len: usize = 0;
    var idx = count;
    while (idx > 0) {
        idx -= 1;
        const part = parts[idx];
        const need_dot = len > 0;
        if (len + part.len + @intFromBool(need_dot) > buf.len) return null;
        if (need_dot) {
            buf[len] = '.';
            len += 1;
        }
        @memcpy(buf[len .. len + part.len], part);
        len += part.len;
    }
    return buf[0..len];
}

fn makeDefineNode(arena: *ast.Arena, alloc: std.mem.Allocator, raw_value: []const u8, span: Span) !ast.Node {
    _ = arena;
    const trimmed = std.mem.trim(u8, raw_value, " \t\r\n");
    if (std.mem.eql(u8, trimmed, "true")) return .{ .bool_lit = .{ .value = true, .span = span } };
    if (std.mem.eql(u8, trimmed, "false")) return .{ .bool_lit = .{ .value = false, .span = span } };
    if (std.mem.eql(u8, trimmed, "null")) return .{ .null_lit = .{ .span = span } };
    if (std.mem.eql(u8, trimmed, "undefined")) return .{ .undefined_ref = .{ .span = span } };

    if (trimmed.len >= 2 and ((trimmed[0] == '"' and trimmed[trimmed.len - 1] == '"') or
        (trimmed[0] == '\'' and trimmed[trimmed.len - 1] == '\'')))
    {
        const s = try alloc.create(ast.StrLit);
        s.* = .{
            .raw = try alloc.dupe(u8, trimmed),
            .value = try alloc.dupe(u8, trimmed[1 .. trimmed.len - 1]),
            .span = span,
        };
        return .{ .str_lit = s };
    }

    if (isNumberLiteral(trimmed)) {
        return .{ .num_lit = .{
            .raw = try alloc.dupe(u8, trimmed),
            .span = span,
        } };
    }

    return .{ .ident = .{
        .name = try alloc.dupe(u8, trimmed),
        .span = span,
    } };
}

fn isNumberLiteral(s: []const u8) bool {
    if (s.len == 0) return false;
    var i: usize = 0;
    if (s[i] == '-') {
        i += 1;
        if (i >= s.len) return false;
    }
    var saw_digit = false;
    var saw_dot = false;
    while (i < s.len) : (i += 1) {
        const ch = s[i];
        if (ch >= '0' and ch <= '9') {
            saw_digit = true;
        } else if (ch == '.' and !saw_dot) {
            saw_dot = true;
        } else {
            return false;
        }
    }
    return saw_digit;
}

fn asStaticBool(node: ast.Node) ?bool {
    return switch (node) {
        .bool_lit => |b| b.value,
        .null_lit, .undefined_ref => false,
        else => null,
    };
}

fn foldBinary(left: ast.Node, right: ast.Node, op: ast.BinOp) ?bool {
    const is_eq = op == .eq3 or op == .eq2;
    const is_neq = op == .neq2 or op == .neq;
    if (!is_eq and !is_neq) return null;

    const eq: bool = switch (left) {
        .str_lit => |l| switch (right) {
            .str_lit => |r| std.mem.eql(u8, l.value, r.value),
            else => return null,
        },
        .bool_lit => |l| switch (right) {
            .bool_lit => |r| l.value == r.value,
            else => return null,
        },
        .num_lit => |l| switch (right) {
            .num_lit => |r| std.mem.eql(u8, l.raw, r.raw),
            else => return null,
        },
        .null_lit => switch (right) {
            .null_lit => true,
            .undefined_ref => if (op == .eq2 or op == .neq) true else false,
            else => return null,
        },
        .undefined_ref => switch (right) {
            .undefined_ref => true,
            .null_lit => if (op == .eq2 or op == .neq) true else false,
            else => return null,
        },
        else => return null,
    };

    return if (is_eq) eq else !eq;
}
