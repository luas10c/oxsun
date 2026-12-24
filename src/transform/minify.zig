//! Real JS minification pass: constant folding, dead code elimination, and local name mangling.
const std = @import("std");
const ast = @import("ast");

const NodeId = ast.NodeId;

const MANGLE_ALPHA = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_$";

pub fn minifyProgram(arena: *ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) !void {
    const prog = arena.get(program_id);
    if (prog.* != .program) return;
    const body = try optimizeStmtList(arena, alloc, prog.program.body);
    arena.getMut(program_id).program.body = body;
}

fn optimizeStmtList(arena: *ast.Arena, alloc: std.mem.Allocator, old_body: []const NodeId) anyerror![]NodeId {
    var out = std.ArrayListUnmanaged(NodeId).empty;
    var terminated = false;

    for (old_body) |stmt_id| {
        if (terminated) break;
        const tag = std.meta.activeTag(arena.get(stmt_id).*);
        switch (tag) {
            .empty_stmt => continue,
            .block => {
                const sub = try optimizeStmtList(arena, alloc, arena.get(stmt_id).block.body);
                arena.getMut(stmt_id).block.body = sub;
                try out.append(alloc, stmt_id);
            },
            .var_decl => {
                const dc = arena.get(stmt_id).var_decl.declarators.len;
                for (0..dc) |i| {
                    if (arena.get(stmt_id).var_decl.declarators[i].init) |init_id| {
                        const folded = try foldExpr(arena, alloc, init_id);
                        arena.getMut(stmt_id).var_decl.declarators[i].init = folded;
                    }
                }
                try out.append(alloc, stmt_id);
            },
            .expr_stmt => {
                const expr_id = arena.get(stmt_id).expr_stmt.expr;
                const folded = try foldExpr(arena, alloc, expr_id);
                arena.getMut(stmt_id).expr_stmt.expr = folded;
                try out.append(alloc, stmt_id);
            },
            .return_stmt => {
                if (arena.get(stmt_id).return_stmt.argument) |arg_id| {
                    const folded = try foldExpr(arena, alloc, arg_id);
                    arena.getMut(stmt_id).return_stmt.argument = folded;
                }
                try out.append(alloc, stmt_id);
                terminated = true;
            },
            .throw_stmt => {
                const arg_id = arena.get(stmt_id).throw_stmt.argument;
                const folded = try foldExpr(arena, alloc, arg_id);
                arena.getMut(stmt_id).throw_stmt.argument = folded;
                try out.append(alloc, stmt_id);
                terminated = true;
            },
            .break_continue => {
                try out.append(alloc, stmt_id);
                terminated = true;
            },
            .if_stmt => {
                const cond_id = try foldExpr(arena, alloc, arena.get(stmt_id).if_stmt.cond);
                const cons_id = arena.get(stmt_id).if_stmt.consequent;
                const alt_opt = arena.get(stmt_id).if_stmt.alternate;
                arena.getMut(stmt_id).if_stmt.cond = cond_id;

                if (evalConstBool(arena, cond_id)) |b| {
                    if (b) {
                        try optimizeNestedStmt(arena, alloc, cons_id);
                        try out.append(alloc, cons_id);
                    } else if (alt_opt) |alt_id| {
                        try optimizeNestedStmt(arena, alloc, alt_id);
                        try out.append(alloc, alt_id);
                    }
                    continue;
                }
                try optimizeNestedStmt(arena, alloc, cons_id);
                if (alt_opt) |alt_id| try optimizeNestedStmt(arena, alloc, alt_id);
                try out.append(alloc, stmt_id);
            },
            .fn_decl => {
                const body_id = arena.get(stmt_id).fn_decl.body;
                const opt = try optimizeStmtList(arena, alloc, arena.get(body_id).block.body);
                arena.getMut(body_id).block.body = opt;
                try mangleFunctionLocals(arena, alloc, arena.get(stmt_id).fn_decl.params, body_id);
                try out.append(alloc, stmt_id);
            },
            .export_decl => {
                const kind = arena.get(stmt_id).export_decl.kind;
                switch (kind) {
                    .decl => |d| {
                        const res = try optimizeStmtList(arena, alloc, &.{d});
                        if (res.len > 0) arena.getMut(stmt_id).export_decl.kind = .{ .decl = res[0] };
                    },
                    .default_decl => |d| {
                        const res = try optimizeStmtList(arena, alloc, &.{d});
                        if (res.len > 0) arena.getMut(stmt_id).export_decl.kind = .{ .default_decl = res[0] };
                    },
                    else => {},
                }
                try out.append(alloc, stmt_id);
            },
            else => try out.append(alloc, stmt_id),
        }
    }

    return try out.toOwnedSlice(alloc);
}

fn optimizeNestedStmt(arena: *ast.Arena, alloc: std.mem.Allocator, stmt_id: NodeId) anyerror!void {
    if (arena.get(stmt_id).* == .block) {
        const sub = try optimizeStmtList(arena, alloc, arena.get(stmt_id).block.body);
        arena.getMut(stmt_id).block.body = sub;
    }
}

fn foldExpr(arena: *ast.Arena, alloc: std.mem.Allocator, id: NodeId) anyerror!NodeId {
    switch (arena.get(id).*) {
        .unary_expr => |u| {
            const arg = try foldExpr(arena, alloc, u.argument);
            arena.getMut(id).unary_expr.argument = arg;
            const span = arena.get(id).unary_expr.span;
            if (u.op == .bang) {
                if (evalConstBool(arena, arg)) |b| {
                    return arena.push(.{ .bool_lit = .{ .value = !b, .span = span } });
                }
            }
            if (u.op == .minus) {
                if (parseSimpleNum(arena, arg)) |n| {
                    const raw = try std.fmt.allocPrint(alloc, "{d}", .{-n});
                    return arena.push(.{ .num_lit = .{ .raw = raw, .span = span } });
                }
            }
            return id;
        },
        .binary_expr => |b| {
            const left = try foldExpr(arena, alloc, b.left);
            const right = try foldExpr(arena, alloc, b.right);
            const span = arena.get(id).binary_expr.span;
            arena.getMut(id).binary_expr.left = left;
            arena.getMut(id).binary_expr.right = right;

            if (b.op == .amp2) {
                if (evalConstBool(arena, left)) |lb| {
                    return if (lb) right else left;
                }
            }
            if (b.op == .pipe2) {
                if (evalConstBool(arena, left)) |lb| {
                    return if (lb) left else right;
                }
            }
            if (b.op == .plus and arena.get(left).* == .str_lit and arena.get(right).* == .str_lit) {
                const lv = arena.get(left).str_lit.value;
                const rv = arena.get(right).str_lit.value;
                const joined = try std.fmt.allocPrint(alloc, "{s}{s}", .{ lv, rv });
                const raw = try std.fmt.allocPrint(alloc, "\"{s}\"", .{joined});
                return arena.push(.{ .str_lit = .{ .raw = raw, .value = joined, .span = span } });
            }
            if (parseSimpleNum(arena, left)) |ln| {
                if (parseSimpleNum(arena, right)) |rn| {
                    const val: ?f64 = switch (b.op) {
                        .plus => ln + rn,
                        .minus => ln - rn,
                        .star => ln * rn,
                        .slash => if (rn != 0) ln / rn else null,
                        .percent => if (rn != 0) @rem(ln, rn) else null,
                        else => null,
                    };
                    if (val) |v| {
                        const raw = try std.fmt.allocPrint(alloc, "{d}", .{v});
                        return arena.push(.{ .num_lit = .{ .raw = raw, .span = span } });
                    }
                    const bval: ?bool = switch (b.op) {
                        .lt => ln < rn,
                        .lte => ln <= rn,
                        .gt => ln > rn,
                        .gte => ln >= rn,
                        .eq2, .eq3 => ln == rn,
                        .neq, .neq2 => ln != rn,
                        else => null,
                    };
                    if (bval) |bv| {
                        return arena.push(.{ .bool_lit = .{ .value = bv, .span = span } });
                    }
                }
            }
            return id;
        },
        .cond_expr => |c| {
            const cond = try foldExpr(arena, alloc, c.cond);
            const cons = try foldExpr(arena, alloc, c.consequent);
            const alt = try foldExpr(arena, alloc, c.alternate);
            arena.getMut(id).cond_expr.cond = cond;
            arena.getMut(id).cond_expr.consequent = cons;
            arena.getMut(id).cond_expr.alternate = alt;
            if (evalConstBool(arena, cond)) |b| {
                return if (b) cons else alt;
            }
            return id;
        },
        .call_expr => |c| {
            for (c.args, 0..) |arg, i| {
                const folded = try foldExpr(arena, alloc, arg.expr);
                arena.getMut(id).call_expr.args[i].expr = folded;
            }
            return id;
        },
        else => return id,
    }
}

fn evalConstBool(arena: *const ast.Arena, id: NodeId) ?bool {
    return switch (arena.get(id).*) {
        .bool_lit => |b| b.value,
        .null_lit, .undefined_ref => false,
        .num_lit => |n| blk: {
            const v = std.fmt.parseFloat(f64, n.raw) catch break :blk null;
            break :blk v != 0 and !std.math.isNan(v);
        },
        .str_lit => |s| s.value.len > 0,
        else => null,
    };
}

fn parseSimpleNum(arena: *const ast.Arena, id: NodeId) ?f64 {
    return switch (arena.get(id).*) {
        .num_lit => |n| std.fmt.parseFloat(f64, n.raw) catch null,
        else => null,
    };
}

fn mangleFunctionLocals(arena: *ast.Arena, alloc: std.mem.Allocator, params: []const NodeId, body_id: NodeId) !void {
    if (arena.get(body_id).* != .block) return;
    if (containsEval(arena, arena.get(body_id).block.body)) return;

    var mapping = std.StringHashMapUnmanaged([]const u8).empty;
    defer mapping.deinit(alloc);
    var counter: usize = 0;

    for (params) |p| {
        if (arena.get(p).* == .ident) {
            const name = arena.get(p).ident.name;
            if (name.len > 1 and !mapping.contains(name)) {
                const short = try nextShortName(alloc, &counter);
                try mapping.put(alloc, name, short);
            }
        }
    }
    for (arena.get(body_id).block.body) |sid| {
        if (arena.get(sid).* != .var_decl) continue;
        for (arena.get(sid).var_decl.declarators) |d| {
            if (arena.get(d.id).* != .ident) continue;
            const name = arena.get(d.id).ident.name;
            if (name.len > 1 and !mapping.contains(name)) {
                const short = try nextShortName(alloc, &counter);
                try mapping.put(alloc, name, short);
            }
        }
    }

    if (mapping.count() == 0) return;
    for (params) |p| rewriteIdents(arena, p, &mapping);
    rewriteIdentsInStmts(arena, arena.get(body_id).block.body, &mapping);
}

fn containsEval(arena: *const ast.Arena, stmts: []const NodeId) bool {
    for (stmts) |sid| {
        switch (arena.get(sid).*) {
            .expr_stmt => |e| if (arena.get(e.expr).* == .call_expr) {
                const callee = arena.get(arena.get(e.expr).call_expr.callee);
                if (callee.* == .ident and std.mem.eql(u8, callee.ident.name, "eval")) return true;
            },
            else => {},
        }
    }
    return false;
}

fn nextShortName(alloc: std.mem.Allocator, counter: *usize) ![]const u8 {
    const idx = counter.*;
    counter.* += 1;
    if (idx < MANGLE_ALPHA.len) {
        const s = try alloc.alloc(u8, 1);
        s[0] = MANGLE_ALPHA[idx];
        return s;
    }
    const base = MANGLE_ALPHA[idx % MANGLE_ALPHA.len];
    const num = idx / MANGLE_ALPHA.len;
    return try std.fmt.allocPrint(alloc, "{c}{d}", .{ base, num });
}

fn rewriteIdentsInStmts(arena: *ast.Arena, stmts: []const NodeId, map: *const std.StringHashMapUnmanaged([]const u8)) void {
    for (stmts) |sid| rewriteIdents(arena, sid, map);
}

fn rewriteIdents(arena: *ast.Arena, id: NodeId, map: *const std.StringHashMapUnmanaged([]const u8)) void {
    switch (arena.getMut(id).*) {
        .ident => |*x| {
            if (map.get(x.name)) |short| x.name = short;
        },
        .block => |b| rewriteIdentsInStmts(arena, b.body, map),
        .var_decl => |vd| for (vd.declarators) |d| {
            rewriteIdents(arena, d.id, map);
            if (d.init) |init_id| rewriteIdents(arena, init_id, map);
        },
        .expr_stmt => |e| rewriteIdents(arena, e.expr, map),
        .return_stmt => |r| if (r.argument) |a| rewriteIdents(arena, a, map),
        .throw_stmt => |t| rewriteIdents(arena, t.argument, map),
        .if_stmt => |s| {
            rewriteIdents(arena, s.cond, map);
            rewriteIdents(arena, s.consequent, map);
            if (s.alternate) |alt| rewriteIdents(arena, alt, map);
        },
        .binary_expr => |b| {
            rewriteIdents(arena, b.left, map);
            rewriteIdents(arena, b.right, map);
        },
        .unary_expr => |u| rewriteIdents(arena, u.argument, map),
        .assign_expr => |a| {
            rewriteIdents(arena, a.left, map);
            rewriteIdents(arena, a.right, map);
        },
        .cond_expr => |c| {
            rewriteIdents(arena, c.cond, map);
            rewriteIdents(arena, c.consequent, map);
            rewriteIdents(arena, c.alternate, map);
        },
        .call_expr => |c| {
            rewriteIdents(arena, c.callee, map);
            for (c.args) |arg| rewriteIdents(arena, arg.expr, map);
        },
        .member_expr => |m| {
            rewriteIdents(arena, m.object, map);
            if (m.computed) rewriteIdents(arena, m.prop, map);
        },
        .array_expr => |a| for (a.elements) |el| if (el) |eid| rewriteIdents(arena, eid, map),
        .object_expr => |o| for (o.props) |p| switch (p) {
            .kv => |kv| {
                if (kv.computed) rewriteIdents(arena, kv.key, map);
                rewriteIdents(arena, kv.value, map);
            },
            .shorthand => |sh| rewriteIdents(arena, sh, map),
            .spread => |sp| rewriteIdents(arena, sp, map),
            .method => |m| rewriteIdents(arena, m.value, map),
        },
        else => {},
    }
}
