const std = @import("std");
const ast = @import("ast");

const bindings = @import("bindings.zig");
const renameLocals = @import("rename_locals.zig").renameLocals;
const NodeId = ast.NodeId;

pub fn minifyProgram(arena: *ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) !void {
    const prog = arena.get(program_id);
    if (prog.* != .program) return;
    const body = try optimizeStmtList(arena, alloc, prog.program.body, .program);
    arena.getMut(program_id).program.body = body;
    try renameLocals(arena, alloc, program_id);
}

fn optimizeStmtList(arena: *ast.Arena, alloc: std.mem.Allocator, body: []NodeId, list: enum { program, inner }) anyerror![]NodeId {
    var write: usize = 0;
    var terminated = false;

    for (body) |stmt_id| {
        // What is at the top can be exported.
        if (terminated and list == .inner and !isNeededWhenUnreachable(arena, stmt_id)) continue;
        const tag = std.meta.activeTag(arena.get(stmt_id).*);
        switch (tag) {
            .empty_stmt => continue,
            .block => {
                const sub = try optimizeStmtList(arena, alloc, arena.get(stmt_id).block.body, .inner);
                arena.getMut(stmt_id).block.body = sub;
                body[write] = stmt_id;
                write += 1;
            },
            .var_decl => {
                const dc = arena.get(stmt_id).var_decl.declarators.len;
                for (0..dc) |i| {
                    if (arena.get(stmt_id).var_decl.declarators[i].init) |init_id| {
                        const folded = try foldExpr(arena, alloc, init_id);
                        arena.getMut(stmt_id).var_decl.declarators[i].init = folded;
                    }
                }
                body[write] = stmt_id;
                write += 1;
            },
            .expr_stmt => {
                const expr_id = arena.get(stmt_id).expr_stmt.expr;
                const folded = try foldExpr(arena, alloc, expr_id);
                arena.getMut(stmt_id).expr_stmt.expr = folded;
                body[write] = stmt_id;
                write += 1;
            },
            .return_stmt => {
                if (arena.get(stmt_id).return_stmt.argument) |arg_id| {
                    const folded = try foldExpr(arena, alloc, arg_id);
                    arena.getMut(stmt_id).return_stmt.argument = folded;
                }
                body[write] = stmt_id;
                write += 1;
                terminated = true;
            },
            .throw_stmt => {
                const arg_id = arena.get(stmt_id).throw_stmt.argument;
                const folded = try foldExpr(arena, alloc, arg_id);
                arena.getMut(stmt_id).throw_stmt.argument = folded;
                body[write] = stmt_id;
                write += 1;
                terminated = true;
            },
            .break_continue => {
                body[write] = stmt_id;
                write += 1;
                terminated = true;
            },
            .if_stmt => {
                const cond_id = try foldExpr(arena, alloc, arena.get(stmt_id).if_stmt.cond);
                const cons_id = arena.get(stmt_id).if_stmt.consequent;
                const alt_opt = arena.get(stmt_id).if_stmt.alternate;
                arena.getMut(stmt_id).if_stmt.cond = cond_id;

                if (evalConstBool(arena, cond_id)) |b| {
                    const taken = if (b) cons_id else alt_opt;
                    const dropped = if (b) alt_opt else cons_id;
                    if (dropped == null or !bindings.declaresVar(arena, dropped.?)) {
                        if (taken) |id| {
                            try optimizeNestedStmt(arena, alloc, id);
                            body[write] = id;
                            write += 1;
                        }
                        continue;
                    }
                }
                try optimizeNestedStmt(arena, alloc, cons_id);
                if (alt_opt) |alt_id| try optimizeNestedStmt(arena, alloc, alt_id);
                body[write] = stmt_id;
                write += 1;
            },
            .fn_decl => {
                const body_id = arena.get(stmt_id).fn_decl.body;
                const opt = try optimizeStmtList(arena, alloc, arena.get(body_id).block.body, .inner);
                arena.getMut(body_id).block.body = opt;
                body[write] = stmt_id;
                write += 1;
            },
            .export_decl => {
                const kind = arena.get(stmt_id).export_decl.kind;
                switch (kind) {
                    .decl => |d| {
                        var single = [1]NodeId{d};
                        const res = try optimizeStmtList(arena, alloc, &single, .program);
                        if (res.len > 0) arena.getMut(stmt_id).export_decl.kind = .{ .decl = res[0] };
                    },
                    .default_decl => |d| {
                        var single = [1]NodeId{d};
                        const res = try optimizeStmtList(arena, alloc, &single, .program);
                        if (res.len > 0) arena.getMut(stmt_id).export_decl.kind = .{ .default_decl = res[0] };
                    },
                    else => {},
                }
                body[write] = stmt_id;
                write += 1;
            },
            else => {
                body[write] = stmt_id;
                write += 1;
            },
        }
    }

    return body[0..write];
}

fn optimizeNestedStmt(arena: *ast.Arena, alloc: std.mem.Allocator, stmt_id: NodeId) anyerror!void {
    if (arena.get(stmt_id).* == .block) {
        const sub = try optimizeStmtList(arena, alloc, arena.get(stmt_id).block.body, .inner);
        arena.getMut(stmt_id).block.body = sub;
    }
}

fn isNeededWhenUnreachable(arena: *const ast.Arena, stmt_id: NodeId) bool {
    return switch (arena.get(stmt_id).*) {
        .fn_decl, .class_decl, .export_decl, .import_decl => true,
        else => bindings.declaresVar(arena, stmt_id),
    };
}

fn foldExpr(arena: *ast.Arena, alloc: std.mem.Allocator, id: NodeId) anyerror!NodeId {
    switch (arena.get(id).*) {
        .unary_expr => |u| {
            // `delete true && x.y` does not delete anything, `delete x.y` does.
            if (u.op == .delete) return id;
            const arg = try foldExpr(arena, alloc, u.argument);
            arena.getMut(id).unary_expr.argument = arg;
            const span = arena.get(id).unary_expr.span;
            if (u.op == .bang) {
                if (evalConstBool(arena, arg)) |b| {
                    return arena.push(.{ .bool_lit = .{ .value = !b, .span = span } });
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
                if (try joinStrings(alloc, arena.get(left).str_lit.raw, arena.get(right).str_lit.raw)) |raw| {
                    const value = try std.mem.concat(alloc, u8, &.{ arena.get(left).str_lit.value, arena.get(right).str_lit.value });
                    return arena.pushStrLit(.{ .raw = raw, .value = value, .span = span });
                }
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
                        const source_len = arena.get(left).num_lit.raw.len + 1 + arena.get(right).num_lit.raw.len;
                        // `1 / 3` is shorter than its value, and only a positive number is a literal.
                        if (!std.math.isFinite(v) or std.math.signbit(v) or raw.len > source_len) return id;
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

fn joinStrings(alloc: std.mem.Allocator, left: []const u8, right: []const u8) !?[]const u8 {
    if (left.len < 2 or right.len < 2 or left[0] != right[0]) return null;
    // `"\0" + "1"` is not `"\01"`.
    if (std.ascii.isDigit(right[1]) and std.mem.indexOfScalar(u8, left, '\\') != null) return null;
    return try std.mem.concat(alloc, u8, &.{ left[0 .. left.len - 1], right[1..] });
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
        .num_lit => |n| blk: {
            if (n.raw.len == 0 or n.raw[n.raw.len - 1] == 'n') break :blk null;
            // Reject legacy octal literals like `010` so `parseFloat` does not treat them as decimal.
            if (n.raw.len > 1 and n.raw[0] == '0' and n.raw[1] >= '0' and n.raw[1] <= '9') break :blk null;
            break :blk std.fmt.parseFloat(f64, n.raw) catch null;
        },
        else => null,
    };
}
