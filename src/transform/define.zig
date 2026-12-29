const std = @import("std");
const ast = @import("ast");
const bindings = @import("bindings.zig");
const scope_walker = @import("scope_walker.zig");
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

    var uses = Uses{ .arena = arena, .alloc = alloc };
    defer uses.deinit();
    try uses.find(defines);

    var changed = false;
    var name_buf: [256]u8 = undefined;

    for (0..arena.nodes.items.len) |idx| {
        switch (arena.get(@intCast(idx)).*) {
            .object_expr => |o| for (o.props) |*prop| {
                // `{ name }` becomes `{ name: value }`.
                if (prop.* != .shorthand) continue;
                const value = prop.shorthand;
                if (!uses.free.contains(value) or uses.assigned.contains(value)) continue;
                const ident = switch (arena.get(value).*) {
                    .ident => |id| id,
                    else => continue,
                };
                if (lookupDefine(defines, ident.name) == null) continue;
                const key = try arena.push(.{ .ident = ident });
                prop.* = .{ .kv = .{ .key = key, .value = value, .computed = false, .span = ident.span } };
            },
            else => {},
        }
    }
    for (0..arena.nodes.items.len) |idx| {
        const i: u32 = @intCast(idx);
        if (uses.assigned.contains(i)) continue;
        switch (arena.get(i).*) {
            .member_expr => |m| {
                if (m.computed or m.optional) continue;
                const chain = formatMemberChain(arena, i, &name_buf) orelse continue;
                const val = lookupDefine(defines, chain) orelse continue;
                if (!uses.free.contains(rootOf(arena, i))) continue;
                const node = try makeDefineNode(arena, alloc, val, m.span);
                arena.getMut(i).* = node;
                changed = true;
            },
            .ident => |id| {
                if (!uses.free.contains(i)) continue;
                const val = lookupDefine(defines, id.name) orelse continue;
                const node = try makeDefineNode(arena, alloc, val, id.span);
                arena.getMut(i).* = node;
                changed = true;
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
                        // `(true ? o.m : f)()` calls `o.m` without `this`.
                        if (arena.get(target_id).* == .member_expr and uses.callees.contains(i)) continue;
                        arena.getMut(i).* = arena.get(target_id).*;
                        folded = true;
                    }
                },
                .if_stmt => |s| {
                    if (asStaticBool(arena.get(s.cond).*)) |truthy| {
                        const dropped = if (truthy) s.alternate else s.consequent;
                        if (dropped) |id| if (bindings.declaresVar(arena, id)) continue;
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

/// Where names refer to something outside of this file.
const Uses = struct {
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    /// How many enclosing scopes declare the first name of a define.
    declared: std.StringHashMapUnmanaged(u32) = .empty,
    /// Names of the scopes being visited, innermost last.
    names: std.ArrayListUnmanaged([]const u8) = .empty,
    scopes: std.ArrayListUnmanaged(usize) = .empty,

    /// Identifiers that no scope of the file declares.
    free: std.AutoHashMapUnmanaged(NodeId, void) = .empty,
    /// What `=`, `++`, `delete` or a loop writes to.
    assigned: std.AutoHashMapUnmanaged(NodeId, void) = .empty,
    callees: std.AutoHashMapUnmanaged(NodeId, void) = .empty,

    fn deinit(self: *Uses) void {
        self.declared.deinit(self.alloc);
        self.names.deinit(self.alloc);
        self.scopes.deinit(self.alloc);
        self.free.deinit(self.alloc);
        self.assigned.deinit(self.alloc);
        self.callees.deinit(self.alloc);
    }

    fn find(self: *Uses, defines: []const DefineEntry) !void {
        for (defines) |entry| {
            const end = std.mem.indexOfScalar(u8, entry.key, '.') orelse entry.key.len;
            try self.declared.put(self.alloc, entry.key[0..end], 0);
        }
        const walker = scope_walker.ScopeWalker(Uses){ .arena = self.arena, .handler = self };
        for (self.arena.nodes.items, 0..) |node, id| switch (node) {
            .program => |p| {
                try self.open(.body, &.{});
                for (p.body) |stmt| switch (self.arena.get(stmt).*) {
                    .import_decl => |i| for (i.specifiers) |s| try self.bind(s.local),
                    else => {},
                };
                try walker.visit(@intCast(id));
                self.close();
            },
            .assign_expr => |a| try self.assigns(a.left),
            .update_expr => |u| try self.assigns(u.argument),
            .unary_expr => |u| if (u.op == .delete) try self.assigns(u.argument),
            .for_stmt => |f| if (f.kind != .plain) if (f.init) |target| try self.assigns(target),
            .call_expr => |c| try self.callees.put(self.alloc, c.callee, {}),
            .tagged_template => |t| try self.callees.put(self.alloc, t.tag, {}),
            else => {},
        };
    }

    fn assigns(self: *Uses, target: NodeId) !void {
        const Targets = struct {
            uses: *Uses,

            pub fn bind(targets: @This(), id: NodeId) !void {
                try targets.uses.assigned.put(targets.uses.alloc, id, {});
            }
        };
        if (self.arena.get(target).* == .member_expr) return self.assigned.put(self.alloc, target, {});
        try bindings.inPattern(self.arena, target, Targets{ .uses = self });
    }

    // What the scope walker reports.

    pub fn open(self: *Uses, _: scope_walker.ScopeKind, _: []const NodeId) !void {
        try self.scopes.append(self.alloc, self.names.items.len);
    }

    pub fn close(self: *Uses) void {
        const mark = self.scopes.pop().?;
        for (self.names.items[mark..]) |name| self.declared.getPtr(name).?.* -= 1;
        self.names.shrinkRetainingCapacity(mark);
    }

    pub fn bind(self: *Uses, id: NodeId) !void {
        const name = switch (self.arena.get(id).*) {
            .ident => |i| i.name,
            else => return,
        };
        const count = self.declared.getPtr(name) orelse return;
        count.* += 1;
        try self.names.append(self.alloc, name);
    }

    pub fn declares(_: *Uses, _: NodeId, _: scope_walker.Declaration) !void {}

    pub fn references(self: *Uses, id: NodeId) !void {
        const count = self.declared.get(self.arena.get(id).ident.name) orelse return;
        if (count == 0) try self.free.put(self.alloc, id, {});
    }
};

/// `a` of `a.b.c`
fn rootOf(arena: *const ast.Arena, id: NodeId) NodeId {
    var root = id;
    while (arena.get(root).* == .member_expr) root = arena.get(root).member_expr.object;
    return root;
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
    const trimmed = std.mem.trim(u8, raw_value, " \t\r\n");
    if (std.mem.eql(u8, trimmed, "true")) return .{ .bool_lit = .{ .value = true, .span = span } };
    if (std.mem.eql(u8, trimmed, "false")) return .{ .bool_lit = .{ .value = false, .span = span } };
    if (std.mem.eql(u8, trimmed, "null")) return .{ .null_lit = .{ .span = span } };
    if (std.mem.eql(u8, trimmed, "undefined")) return .{ .undefined_ref = .{ .span = span } };

    if (isStringLiteral(trimmed)) {
        const s = try alloc.create(ast.StrLit);
        s.* = .{
            .raw = try alloc.dupe(u8, trimmed),
            .value = try alloc.dupe(u8, trimmed[1 .. trimmed.len - 1]),
            .span = span,
        };
        return .{ .str_lit = s };
    }

    if (isNumberLiteral(trimmed)) {
        const digits = std.mem.trimStart(u8, trimmed, "-");
        const number: ast.Node = .{ .num_lit = .{ .raw = try alloc.dupe(u8, digits), .span = span } };
        if (digits.len == trimmed.len) return number;
        return .{ .unary_expr = .{ .op = .minus, .prefix = true, .argument = try arena.push(number), .span = span } };
    }

    // Any other expression is copied as it is, with parentheses unless it is a name such as `a.b`.
    const is_name = for (trimmed) |ch| {
        if (!std.ascii.isAlphanumeric(ch) and ch != '_' and ch != '$' and ch != '.') break false;
    } else true;
    return .{ .ident = .{
        .name = if (is_name) try alloc.dupe(u8, trimmed) else try std.fmt.allocPrint(alloc, "({s})", .{trimmed}),
        .span = span,
    } };
}

fn isStringLiteral(text: []const u8) bool {
    if (text.len < 2 or (text[0] != '"' and text[0] != '\'')) return false;
    var i: usize = 1;
    while (i < text.len) : (i += 1) {
        if (text[i] == '\\') i += 1 else if (text[i] == text[0]) return i == text.len - 1;
    }
    return false;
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
