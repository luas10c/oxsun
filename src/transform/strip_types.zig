const std = @import("std");
const ast = @import("parser").ast;
const NodeId = ast.NodeId;

const ConstEnumValue = union(enum) {
    number: []const u8,
    string: []const u8,
};

const ConstEnumInfo = struct {
    members: std.StringHashMapUnmanaged(ConstEnumValue) = .empty,
};

const CrossModuleEnumRef = struct {
    source_file: []const u8,
    enum_name: []const u8,
    member_name: []const u8,
};

pub const StripOptions = struct {
    lower_using: bool = false,
    treat_const_enum_as_enum: bool = false,
};

pub fn stripTypes(arena: *ast.Arena, alloc: std.mem.Allocator) !bool {
    return stripTypesImpl(arena, alloc, .{});
}

pub fn stripTypesAndLowerUsing(arena: *ast.Arena, alloc: std.mem.Allocator) !bool {
    return stripTypesImpl(arena, alloc, .{ .lower_using = true });
}

pub fn stripTypesWithOptions(arena: *ast.Arena, alloc: std.mem.Allocator, opts: StripOptions) !bool {
    return stripTypesImpl(arena, alloc, opts);
}

fn stripTypesImpl(arena: *ast.Arena, alloc: std.mem.Allocator, opts: StripOptions) !bool {
    const lower_using = opts.lower_using;
    const treat_const_enum_as_enum = opts.treat_const_enum_as_enum;
    var has_jsx_nodes = false;
    var const_enums = std.StringHashMapUnmanaged(ConstEnumInfo){};
    var cross_module_refs = std.ArrayListUnmanaged(CrossModuleEnumRef).empty;
    defer {
        var it = const_enums.valueIterator();
        while (it.next()) |info| info.members.deinit(alloc);
        const_enums.deinit(alloc);
        cross_module_refs.deinit(alloc);
    }

    var exported = std.AutoHashMapUnmanaged(u32, void).empty;
    defer exported.deinit(alloc);
    if (!treat_const_enum_as_enum) {
        try collectConstEnums(arena, alloc, &const_enums, &exported);
    }

    var i: u32 = 0;
    while (i < arena.nodes.items.len) : (i += 1) {
        const node = arena.getMut(i);
        switch (node.*) {
            .jsx_element, .jsx_fragment, .jsx_expr_container, .jsx_text => has_jsx_nodes = true,
            else => {},
        }
        switch (node.*) {
            .ts_interface, .ts_type_alias, .raw_decl => {
                node.* = .{ .empty_stmt = .{ .span = node.span() } };
            },
            .ts_enum => |e| {
                if (e.is_const) {
                    if (treat_const_enum_as_enum) {
                        e.is_const = false;
                    } else if (!exported.contains(@intCast(i))) {
                        node.* = .{ .empty_stmt = .{ .span = e.span } };
                    }
                }
            },
            .var_decl => |v| {
                if (v.is_declare) {
                    node.* = .{ .empty_stmt = .{ .span = v.span } };
                }
            },
            .fn_decl => |f| {
                if (f.is_declare) {
                    node.* = .{ .empty_stmt = .{ .span = f.span } };
                }
            },
            .class_decl => |c| {
                if (c.is_declare) {
                    node.* = .{ .empty_stmt = .{ .span = c.span } };
                    continue;
                }
                if (lower_using) {
                    for (c.body) |*m| {
                        if (m.kind == .auto_accessor) m.kind = .field;
                    }
                }
                var dropped = false;
                for (c.body) |m| {
                    const is_callable = m.kind == .method or m.kind == .getter or m.kind == .setter or m.kind == .constructor;
                    const skip = (m.value == null and is_callable) or m.is_declare;
                    if (skip) dropped = true;
                }
                if (dropped) {
                    var kept = std.ArrayListUnmanaged(ast.ClassMember).empty;
                    for (c.body) |m| {
                        const is_callable = m.kind == .method or m.kind == .getter or m.kind == .setter or m.kind == .constructor;
                        const skip = (m.value == null and is_callable) or m.is_declare;
                        if (!skip) try kept.append(alloc, m);
                    }
                    c.body = try kept.toOwnedSlice(alloc);
                }
            },
            .import_decl => |imp| {
                if (imp.is_type_only) {
                    node.* = .{ .empty_stmt = .{ .span = imp.span } };
                    continue;
                }
                const had_specifiers = imp.specifiers.len > 0;
                var dropped = false;
                for (imp.specifiers) |s| {
                    if (s.is_type_only) dropped = true;
                }
                if (dropped) {
                    var kept = std.ArrayListUnmanaged(ast.ImportSpecifier).empty;
                    for (imp.specifiers) |s| {
                        if (!s.is_type_only) try kept.append(alloc, s);
                    }
                    imp.specifiers = try kept.toOwnedSlice(alloc);
                }
                if (had_specifiers and imp.specifiers.len == 0 and imp.attributes.len == 0) {
                    node.* = .{ .empty_stmt = .{ .span = imp.span } };
                }
            },
            .export_decl => |exp| {
                switch (exp.kind) {
                    .decl => |decl_id| {
                        const child_is_declare = switch (arena.get(decl_id).*) {
                            .var_decl => |v| v.is_declare,
                            .fn_decl => |f| f.is_declare,
                            .class_decl => |c| c.is_declare,
                            else => false,
                        };
                        if (child_is_declare) {
                            node.* = .{ .empty_stmt = .{ .span = exp.span } };
                            continue;
                        }
                        switch (arena.get(decl_id).*) {
                            .empty_stmt, .ts_interface, .ts_type_alias, .raw_decl => {
                                node.* = .{ .empty_stmt = .{ .span = exp.span } };
                                continue;
                            },
                            .ts_enum => |e| if (e.is_const and !treat_const_enum_as_enum) {
                                node.* = .{ .empty_stmt = .{ .span = exp.span } };
                                continue;
                            },
                            else => {},
                        }
                    },
                    .named => |*n| {
                        if (n.is_type_only) {
                            node.* = .{ .empty_stmt = .{ .span = exp.span } };
                            continue;
                        }
                        var dropped = false;
                        for (n.specifiers) |s| {
                            if (s.is_type_only) dropped = true;
                        }
                        if (dropped) {
                            var kept = std.ArrayListUnmanaged(ast.ExportSpecifier).empty;
                            for (n.specifiers) |s| {
                                if (!s.is_type_only) try kept.append(alloc, s);
                            }
                            n.specifiers = try kept.toOwnedSlice(alloc);
                        }
                        if (n.specifiers.len == 0 and n.source == null) {
                            node.* = .{ .empty_stmt = .{ .span = exp.span } };
                        }
                    },
                    .all => |a| {
                        if (a.is_type_only) {
                            node.* = .{ .empty_stmt = .{ .span = exp.span } };
                            continue;
                        }
                    },
                    else => {},
                }
            },
            .member_expr => |m| {
                if (try inlineConstEnumMember(arena, alloc, &const_enums, &cross_module_refs, m)) |replacement| {
                    node.* = replacement;
                }
            },
            .ts_as_expr => |e| node.* = arena.get(e.expr).*,
            .ts_satisfies => |e| node.* = arena.get(e.expr).*,
            .ts_instantiation => |e| node.* = arena.get(e.expr).*,
            .ts_non_null => |e| node.* = arena.get(e.expr).*,
            .ts_type_assert => |e| node.* = arena.get(e.expr).*,
            .program => |p| {
                if (lower_using) {
                    const new_body = try wrapUsingInBody(arena, alloc, p.body);
                    arena.getMut(i).program.body = new_body;
                }
            },
            .block => |b| {
                if (lower_using) {
                    const new_body = try wrapUsingInBody(arena, alloc, b.body);
                    arena.getMut(i).block.body = new_body;
                }
            },
            .for_stmt => {
                if (lower_using) try lowerUsingForOf(arena, alloc, i);
            },
            else => {},
        }
    }
    return has_jsx_nodes;
}

fn collectConstEnums(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    const_enums: *std.StringHashMapUnmanaged(ConstEnumInfo),
    exported: *std.AutoHashMapUnmanaged(u32, void),
) !void {
    var has_const_enum = false;
    for (arena.nodes.items) |node| {
        if (node == .ts_enum and node.ts_enum.is_const) {
            has_const_enum = true;
            break;
        }
    }
    if (!has_const_enum) return;

    for (arena.nodes.items) |node| {
        switch (node) {
            .export_decl => |exp| switch (exp.kind) {
                .decl => |id| try exported.put(alloc, @intCast(id), {}),
                .default_decl => |id| try exported.put(alloc, @intCast(id), {}),
                else => {},
            },
            .ts_enum => |e| {
                if (!e.is_const) continue;

                const enum_name = arena.get(e.id).ident.name;
                var info = ConstEnumInfo{};
                var next_auto_value: ?i64 = 0;

                for (e.members) |member| {
                    if (arena.get(member.id).* == .spread_elem) {
                        const spread = arena.get(member.id).spread_elem;
                        const source_name = switch (arena.get(spread.argument).*) {
                            .ident => |id| id.name,
                            else => continue,
                        };
                        if (const_enums.get(source_name)) |source_info| {
                            var it = source_info.members.iterator();
                            while (it.next()) |entry| {
                                try info.members.put(alloc, entry.key_ptr.*, entry.value_ptr.*);
                            }
                        }
                        continue;
                    }
                    const member_name = switch (arena.get(member.id).*) {
                        .ident => |id| id.name,
                        .str_lit => |s| s.value,
                        else => continue,
                    };
                    const value = if (member.init) |init_id| blk: {
                        const explicit = try constEnumInitValue(arena, alloc, init_id);
                        next_auto_value = switch (explicit) {
                            .number => |raw| (std.fmt.parseInt(i64, raw, 10) catch 0) + 1,
                            .string => null,
                        };
                        break :blk explicit;
                    } else blk: {
                        const current = next_auto_value orelse 0;
                        next_auto_value = current + 1;
                        break :blk ConstEnumValue{ .number = try std.fmt.allocPrint(alloc, "{d}", .{current}) };
                    };
                    try info.members.put(alloc, member_name, value);
                }

                try const_enums.put(alloc, enum_name, info);
            },
            else => {},
        }
    }
}

fn parseConstNumber(raw: []const u8) f64 {
    var s = raw;
    var neg = false;
    if (s.len > 0 and s[0] == '-') {
        neg = true;
        s = s[1..];
    }
    if (s.len > 0 and s[0] == '+') s = s[1..];
    if (s.len > 0 and s[s.len - 1] == 'n') s = s[0 .. s.len - 1];
    var base: u8 = 10;
    var digits = s;
    if (s.len > 2 and s[0] == '0') {
        if (s[1] == 'x' or s[1] == 'X') {
            base = 16;
            digits = s[2..];
        } else if (s[1] == 'b' or s[1] == 'B') {
            base = 2;
            digits = s[2..];
        } else if (s[1] == 'o' or s[1] == 'O') {
            base = 8;
            digits = s[2..];
        }
    }
    var val: f64 = 0;
    if (base == 10) {
        val = std.fmt.parseFloat(f64, digits) catch 0;
    } else {
        const i = std.fmt.parseInt(u64, digits, base) catch 0;
        val = @floatFromInt(i);
    }
    if (neg) val = -val;
    return val;
}

fn int32(x: f64) i32 {
    const t = @trunc(x);
    var r: i64 = @intFromFloat(t);
    r = r & 0xFFFFFFFF;
    if (r >= 0x80000000) r -= 0x100000000;
    return @intCast(r);
}

fn formatConstNumber(alloc: std.mem.Allocator, v: f64) ![]const u8 {
    if (std.math.isNan(v)) return try alloc.dupe(u8, "NaN");
    if (std.math.isInf(v)) return try alloc.dupe(u8, if (v > 0) "Infinity" else "-Infinity");
    if (v == @trunc(v) and @abs(v) <= 9007199254740992.0) {
        return try std.fmt.allocPrint(alloc, "{d}", .{@as(i64, @intFromFloat(v))});
    }
    return try std.fmt.allocPrint(alloc, "{d}", .{v});
}

fn evalConstExpr(arena: *const ast.Arena, alloc: std.mem.Allocator, id: NodeId) anyerror!ConstEnumValue {
    switch (arena.get(id).*) {
        .num_lit => |n| return ConstEnumValue{ .number = try formatConstNumber(alloc, parseConstNumber(n.raw)) },
        .str_lit => |s| return ConstEnumValue{ .string = s.value },
        .unary_expr => |u| {
            const inner = try evalConstExpr(arena, alloc, u.argument);
            switch (inner) {
                .number => |raw| {
                    const x = parseConstNumber(raw);
                    const res: f64 = switch (u.op) {
                        .minus => -x,
                        .plus => x,
                        .tilde => @floatFromInt(~int32(x)),
                        else => x,
                    };
                    return ConstEnumValue{ .number = try formatConstNumber(alloc, res) };
                },
                .string => return inner,
            }
        },
        .binary_expr => |b| {
            const l = try evalConstExpr(arena, alloc, b.left);
            const r = try evalConstExpr(arena, alloc, b.right);
            if (b.op == .plus and (l == .string or r == .string)) {
                const ls: []const u8 = if (l == .string) l.string else l.number;
                const rs: []const u8 = if (r == .string) r.string else r.number;
                const out = try alloc.alloc(u8, ls.len + rs.len);
                @memcpy(out[0..ls.len], ls);
                @memcpy(out[ls.len..], rs);
                return ConstEnumValue{ .string = out };
            }
            if (l == .number and r == .number) {
                const a = parseConstNumber(l.number);
                const c = parseConstNumber(r.number);
                const res: f64 = switch (b.op) {
                    .plus => a + c,
                    .minus => a - c,
                    .star => a * c,
                    .slash => a / c,
                    .percent => a - @trunc(a / c) * c,
                    .star2 => std.math.pow(f64, a, c),
                    .amp => @floatFromInt(int32(a) & int32(c)),
                    .pipe => @floatFromInt(int32(a) | int32(c)),
                    .caret => @floatFromInt(int32(a) ^ int32(c)),
                    .lt2 => @floatFromInt(int32(a) << @as(u5, @intCast(int32(c) & 31))),
                    .gt2 => @floatFromInt(int32(a) >> @as(u5, @intCast(int32(c) & 31))),
                    .gt3 => blk: {
                        const ua: u32 = @bitCast(int32(a));
                        const sh: u5 = @intCast(int32(c) & 31);
                        break :blk @floatFromInt(ua >> sh);
                    },
                    else => 0,
                };
                return ConstEnumValue{ .number = try formatConstNumber(alloc, res) };
            }
            return ConstEnumValue{ .number = "0" };
        },
        else => return ConstEnumValue{ .number = "0" },
    }
}

fn constEnumInitValue(arena: *const ast.Arena, alloc: std.mem.Allocator, init_id: NodeId) !ConstEnumValue {
    return evalConstExpr(arena, alloc, init_id);
}

fn quoteJsString(alloc: std.mem.Allocator, s: []const u8) ![]const u8 {
    var out: std.ArrayListUnmanaged(u8) = .empty;
    errdefer out.deinit(alloc);
    try out.append(alloc, '"');
    for (s) |c| switch (c) {
        '"' => try out.appendSlice(alloc, "\\\""),
        '\\' => try out.appendSlice(alloc, "\\\\"),
        '\n' => try out.appendSlice(alloc, "\\n"),
        '\r' => try out.appendSlice(alloc, "\\r"),
        '\t' => try out.appendSlice(alloc, "\\t"),
        else => try out.append(alloc, c),
    };
    try out.append(alloc, '"');
    return out.toOwnedSlice(alloc);
}

fn inlineConstEnumMember(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    const_enums: *const std.StringHashMapUnmanaged(ConstEnumInfo),
    cross_module_refs: *std.ArrayListUnmanaged(CrossModuleEnumRef),
    m: ast.MemberExpr,
) !?ast.Node {
    if (m.optional) return null;

    const enum_name = switch (arena.get(m.object).*) {
        .ident => |id| id.name,
        else => return null,
    };

    const member_name = if (m.computed) switch (arena.get(m.prop).*) {
        .str_lit => |s| s.value,
        else => return null,
    } else switch (arena.get(m.prop).*) {
        .ident => |id| id.name,
        else => return null,
    };


    const info = const_enums.get(enum_name) orelse {
        try cross_module_refs.append(alloc, .{
            .source_file = "",
            .enum_name = enum_name,
            .member_name = member_name,
        });
        return null;
    };
    const value = info.members.get(member_name) orelse return null;
    const comment = try std.fmt.allocPrint(alloc, "{s}.{s}", .{ enum_name, member_name });

    return switch (value) {
        .number => |raw| ast.Node{ .num_lit = .{
            .raw = try std.fmt.allocPrint(alloc, "{s} /* {s} */", .{ raw, comment }),
            .span = m.span,
        } },
        .string => |raw| blk: {
            const sl = try alloc.create(ast.StrLit);
            sl.* = .{
                .raw = try std.fmt.allocPrint(alloc, "{s} /* {s} */", .{ try quoteJsString(alloc, raw), comment }),
                .value = raw,
                .span = m.span,
            };
            break :blk ast.Node{ .str_lit = sl };
        },
    };
}

pub fn lowerUsingDecls(arena: *ast.Arena, alloc: std.mem.Allocator) !void {
    var i: u32 = 0;
    while (i < arena.nodes.items.len) : (i += 1) {
        const node = arena.getMut(i);
        switch (node.*) {
            .class_decl => |c| {
                var changed = false;
                for (c.body) |m| {
                    if (m.kind == .auto_accessor) changed = true;
                }
                if (changed) {
                    var kept = std.ArrayListUnmanaged(ast.ClassMember).empty;
                    for (c.body) |m| {
                        var mm = m;
                        if (mm.kind == .auto_accessor) {
                            mm.kind = .field;
                        }
                        try kept.append(alloc, mm);
                    }
                    c.body = try kept.toOwnedSlice(alloc);
                }
            },
            else => {},
        }
    }
    try lowerUsingBodies(arena, alloc);
}

fn lowerUsingBodies(arena: *ast.Arena, alloc: std.mem.Allocator) !void {
    var i: u32 = 0;
    while (i < arena.nodes.items.len) : (i += 1) {
        switch (arena.get(i).*) {
            .program => {
                const old_body = arena.get(i).program.body;
                const new_body = try wrapUsingInBody(arena, alloc, old_body);
                arena.getMut(i).program.body = new_body;
            },
            .block => {
                const old_body = arena.get(i).block.body;
                const new_body = try wrapUsingInBody(arena, alloc, old_body);
                arena.getMut(i).block.body = new_body;
            },
            .for_stmt => {
                try lowerUsingForOf(arena, alloc, i);
            },
            .switch_stmt => {
                const cases_len = arena.get(i).switch_stmt.cases.len;
                for (0..cases_len) |ci| {
                    const old_body = arena.get(i).switch_stmt.cases[ci].body;
                    const new_body = try wrapUsingInBody(arena, alloc, old_body);
                    arena.getMut(i).switch_stmt.cases[ci].body = new_body;
                }
            },
            else => {},
        }
    }
}

fn lowerUsingForOf(arena: *ast.Arena, alloc: std.mem.Allocator, stmt_id: ast.NodeId) !void {
    const fs = arena.get(stmt_id).for_stmt;
    if (fs.kind != .of) return;
    const init_id = fs.init orelse return;
    if (arena.get(init_id).* != .var_decl) return;
    const vd = arena.get(init_id).var_decl;
    if (vd.kind != .using) return;
    const is_await = vd.is_await;
    const span = fs.span;
    arena.getMut(init_id).var_decl.kind = .@"const";
    arena.getMut(init_id).var_decl.is_await = false;

    const try_block = try arena.push(.{ .block = .{ .body = try alloc.dupe(ast.NodeId, &.{fs.body}), .span = span } });
    var finally_body = std.ArrayListUnmanaged(ast.NodeId).empty;
    defer finally_body.deinit(alloc);
    var k = vd.declarators.len;
    while (k > 0) {
        k -= 1;
        const d = vd.declarators[k];
        if (arena.get(d.id).* != .ident) continue;
        const stmt = try makeDisposeStmt(arena, alloc, d.id, is_await, span);
        try finally_body.append(alloc, stmt);
    }
    const finally_block = try arena.push(.{ .block = .{ .body = try finally_body.toOwnedSlice(alloc), .span = span } });
    const try_stmt = try arena.pushTryStmt(.{ .block = try_block, .handler = null, .finalizer = finally_block, .span = span });
    arena.getMut(stmt_id).for_stmt.body = try_stmt;
}

fn wrapUsingInBody(arena: *ast.Arena, alloc: std.mem.Allocator, body: []ast.NodeId) ![]ast.NodeId {
    var using_idx: ?usize = null;
    for (body, 0..) |stmt_id, j| {
        const n = arena.get(stmt_id);
        if (n.* == .var_decl and n.var_decl.kind == .using) {
            using_idx = j;
            break;
        }
    }
    const idx = using_idx orelse return body;

    const decl_node = arena.getMut(body[idx]);
    const is_await = decl_node.var_decl.is_await;
    const declarators = decl_node.var_decl.declarators;
    const span = decl_node.var_decl.span;
    decl_node.var_decl.kind = .@"const";
    decl_node.var_decl.is_await = false;

    const rest = try wrapUsingInBody(arena, alloc, body[idx + 1 ..]);
    var try_body = std.ArrayListUnmanaged(ast.NodeId).empty;
    defer try_body.deinit(alloc);
    try try_body.appendSlice(alloc, rest);
    const try_block = try arena.push(.{ .block = .{ .body = try try_body.toOwnedSlice(alloc), .span = span } });

    var finally_body = std.ArrayListUnmanaged(ast.NodeId).empty;
    defer finally_body.deinit(alloc);
    var k = declarators.len;
    while (k > 0) {
        k -= 1;
        const d = declarators[k];
        if (arena.get(d.id).* != .ident) continue;
        const stmt = try makeDisposeStmt(arena, alloc, d.id, is_await, span);
        try finally_body.append(alloc, stmt);
    }
    const finally_block = try arena.push(.{ .block = .{ .body = try finally_body.toOwnedSlice(alloc), .span = span } });
    const try_stmt = try arena.pushTryStmt(.{ .block = try_block, .handler = null, .finalizer = finally_block, .span = span });

    var out = std.ArrayListUnmanaged(ast.NodeId).empty;
    errdefer out.deinit(alloc);
    try out.appendSlice(alloc, body[0..idx]);
    try out.append(alloc, body[idx]);
    try out.append(alloc, try_stmt);
    return out.toOwnedSlice(alloc);
}

fn makeDisposeStmt(arena: *ast.Arena, alloc: std.mem.Allocator, name_id: ast.NodeId, is_await: bool, span: ast.Span) !ast.NodeId {
    const ident = arena.get(name_id).ident;
    const cond_lhs = try arena.push(.{ .ident = .{ .name = ident.name, .span = ident.span } });
    const null_lit = try arena.push(.{ .null_lit = .{ .span = span } });
    const cond = try arena.push(.{ .binary_expr = .{ .op = .neq, .left = cond_lhs, .right = null_lit, .span = span } });

    if (is_await) {
        const obj1 = try arena.push(.{ .ident = .{ .name = ident.name, .span = ident.span } });
        const sym1 = try arena.push(.{ .ident = .{ .name = "Symbol", .span = span } });
        const async_prop = try arena.push(.{ .ident = .{ .name = "asyncDispose", .span = span } });
        const sym_async = try arena.push(.{ .member_expr = .{ .object = sym1, .prop = async_prop, .computed = false, .optional = false, .span = span } });
        const m_async = try arena.push(.{ .member_expr = .{ .object = obj1, .prop = sym_async, .computed = true, .optional = false, .span = span } });

        const obj2 = try arena.push(.{ .ident = .{ .name = ident.name, .span = ident.span } });
        const sym2 = try arena.push(.{ .ident = .{ .name = "Symbol", .span = span } });
        const sync_prop = try arena.push(.{ .ident = .{ .name = "dispose", .span = span } });
        const sym_sync = try arena.push(.{ .member_expr = .{ .object = sym2, .prop = sync_prop, .computed = false, .optional = false, .span = span } });
        const m_sync = try arena.push(.{ .member_expr = .{ .object = obj2, .prop = sym_sync, .computed = true, .optional = false, .span = span } });

        const fn_expr = try arena.push(.{ .binary_expr = .{ .op = .question2, .left = m_async, .right = m_sync, .span = span } });
        const d_id = try arena.push(.{ .ident = .{ .name = "_d", .span = span } });
        const decl = try arena.pushVarDecl(.{
            .kind = .@"const",
            .declarators = try alloc.dupe(ast.VarDeclarator, &.{.{ .id = d_id, .init = fn_expr, .type_ann = null, .span = span }}),
            .span = span,
        });
        const d_ref1 = try arena.push(.{ .ident = .{ .name = "_d", .span = span } });
        const null2 = try arena.push(.{ .null_lit = .{ .span = span } });
        const d_cond = try arena.push(.{ .binary_expr = .{ .op = .neq, .left = d_ref1, .right = null2, .span = span } });
        const d_ref2 = try arena.push(.{ .ident = .{ .name = "_d", .span = span } });
        const call_prop = try arena.push(.{ .ident = .{ .name = "call", .span = span } });
        const d_call_mem = try arena.push(.{ .member_expr = .{ .object = d_ref2, .prop = call_prop, .computed = false, .optional = false, .span = span } });
        const this_arg = try arena.push(.{ .ident = .{ .name = ident.name, .span = ident.span } });
        const d_call = try arena.pushCallExpr(.{
            .callee = d_call_mem,
            .args = try alloc.dupe(ast.Argument, &.{.{ .expr = this_arg, .spread = false }}),
            .optional = false,
            .span = span,
        });
        const awaited = try arena.push(.{ .await_expr = .{ .argument = d_call, .span = span } });
        const await_stmt = try arena.push(.{ .expr_stmt = .{ .expr = awaited, .span = span } });
        const inner_if = try arena.push(.{ .if_stmt = .{ .cond = d_cond, .consequent = await_stmt, .alternate = null, .span = span } });
        const blk = try arena.push(.{ .block = .{ .body = try alloc.dupe(ast.NodeId, &.{ decl, inner_if }), .span = span } });
        return arena.push(.{ .if_stmt = .{ .cond = cond, .consequent = blk, .alternate = null, .span = span } });
    }

    const obj = try arena.push(.{ .ident = .{ .name = ident.name, .span = ident.span } });
    const sym = try arena.push(.{ .ident = .{ .name = "Symbol", .span = span } });
    const prop = try arena.push(.{ .ident = .{ .name = "dispose", .span = span } });
    const sym_member = try arena.push(.{ .member_expr = .{ .object = sym, .prop = prop, .computed = false, .optional = false, .span = span } });
    const member = try arena.push(.{ .member_expr = .{ .object = obj, .prop = sym_member, .computed = true, .optional = false, .span = span } });
    const call = try arena.pushCallExpr(.{ .callee = member, .args = &.{}, .optional = true, .span = span });
    const stmt = try arena.push(.{ .expr_stmt = .{ .expr = call, .span = span } });
    return arena.push(.{ .if_stmt = .{ .cond = cond, .consequent = stmt, .alternate = null, .span = span } });
}
