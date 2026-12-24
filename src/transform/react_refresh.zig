//! React Fast Refresh instrumentation (`$RefreshReg$` / `$RefreshSig$`).
const std = @import("std");
const ast = @import("ast");
const analyze = @import("./react_compiler/analyze.zig");

const NodeId = ast.NodeId;
const ZERO_SPAN = ast.Span{ .start = 0, .end = 0 };

const ComponentEntry = struct {
    name: []const u8,
    sig_id: ?[]const u8 = null,
    fn_block: ?NodeId = null,
};

pub fn transformFastRefresh(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    filename: []const u8,
    program_id: NodeId,
) !void {
    const prog = arena.get(program_id);
    if (prog.* != .program) return;

    var entries = std.ArrayListUnmanaged(ComponentEntry).empty;
    defer entries.deinit(alloc);
    var needs_sig = false;

    for (prog.program.body) |stmt_id| {
        const target = unwrapExport(arena, stmt_id);
        switch (arena.get(target).*) {
            .fn_decl => |f| {
                const name = if (f.id) |id| arena.get(id).ident.name else continue;
                if (!analyze.isComponentName(name)) continue;
                if (!analyze.bodyReturnsJsx(arena, arena.get(f.body).block.body)) continue;
                const sig = try collectHookSignature(arena, alloc, f.body);
                if (sig != null) needs_sig = true;
                try entries.append(alloc, .{ .name = name, .sig_id = sig, .fn_block = f.body });
            },
            .var_decl => |vd| {
                for (vd.declarators) |d| {
                    if (arena.get(d.id).* != .ident) continue;
                    const name = arena.get(d.id).ident.name;
                    if (!analyze.isComponentName(name)) continue;
                    const init_id = d.init orelse continue;
                    const body_opt: ?NodeId = switch (arena.get(init_id).*) {
                        .arrow_fn => |a| if (arena.get(a.body).* == .block) a.body else null,
                        .fn_expr => |f| f.body,
                        else => null,
                    };
                    const body_id = body_opt orelse {
                        if (analyze.exprContainsJsx(arena, init_id)) {
                            try entries.append(alloc, .{ .name = name });
                        }
                        continue;
                    };
                    if (!analyze.bodyReturnsJsx(arena, arena.get(body_id).block.body)) continue;
                    const sig = try collectHookSignature(arena, alloc, body_id);
                    if (sig != null) needs_sig = true;
                    try entries.append(alloc, .{ .name = name, .sig_id = sig, .fn_block = body_id });
                }
            },
            else => {},
        }
    }

    if (entries.items.len == 0) return;

    const old_body = arena.get(program_id).program.body;
    var new_body = std.ArrayListUnmanaged(NodeId).empty;

    if (needs_sig) {
        const sig_decl = try buildRefreshSigDecl(arena, alloc);
        try new_body.append(alloc, sig_decl);
    }

    try new_body.appendSlice(alloc, old_body);

    for (entries.items) |entry| {
        if (entry.sig_id) |sig| {
            if (entry.fn_block) |blk_id| {
                try prependSigCall(arena, alloc, blk_id);
            }
            const sig_call = try buildSigRegisterStmt(arena, alloc, entry.name, sig);
            try new_body.append(alloc, sig_call);
        }
        const reg_call = try buildRegStmt(arena, alloc, entry.name, filename);
        try new_body.append(alloc, reg_call);
    }

    arena.getMut(program_id).program.body = try new_body.toOwnedSlice(alloc);
}

fn unwrapExport(arena: *const ast.Arena, stmt_id: NodeId) NodeId {
    return switch (arena.get(stmt_id).*) {
        .export_decl => |exp| switch (exp.kind) {
            .decl => |d| d,
            .default_decl => |d| d,
            else => stmt_id,
        },
        else => stmt_id,
    };
}

fn collectHookSignature(arena: *const ast.Arena, alloc: std.mem.Allocator, block_id: NodeId) !?[]const u8 {
    var hooks = std.ArrayListUnmanaged([]const u8).empty;
    defer hooks.deinit(alloc);
    collectHooksInBlock(arena, alloc, arena.get(block_id).block.body, &hooks);
    if (hooks.items.len == 0) return null;

    var buf = std.ArrayListUnmanaged(u8).empty;
    for (hooks.items, 0..) |h, i| {
        if (i > 0) try buf.appendSlice(alloc, "\\n");
        try buf.appendSlice(alloc, h);
    }
    return try buf.toOwnedSlice(alloc);
}

fn collectHooksInBlock(arena: *const ast.Arena, alloc: std.mem.Allocator, stmts: []const NodeId, out: *std.ArrayListUnmanaged([]const u8)) void {
    for (stmts) |sid| {
        switch (arena.get(sid).*) {
            .var_decl => |vd| for (vd.declarators) |d| {
                if (d.init) |init_id| collectHooksInExpr(arena, alloc, init_id, out);
            },
            .expr_stmt => |e| collectHooksInExpr(arena, alloc, e.expr, out),
            else => {},
        }
    }
}

fn collectHooksInExpr(arena: *const ast.Arena, alloc: std.mem.Allocator, id: NodeId, out: *std.ArrayListUnmanaged([]const u8)) void {
    switch (arena.get(id).*) {
        .call_expr => |c| {
            if (analyze.isHookCall(arena, c.callee)) {
                const name = switch (arena.get(c.callee).*) {
                    .ident => |x| x.name,
                    .member_expr => |m| if (arena.get(m.prop).* == .ident) arena.get(m.prop).ident.name else "useHook",
                    else => "useHook",
                };
                out.append(alloc, name) catch {};
            }
        },
        else => {},
    }
}

fn buildRefreshSigDecl(arena: *ast.Arena, alloc: std.mem.Allocator) !NodeId {
    const id = try arena.push(.{ .ident = .{ .name = "_s", .span = ZERO_SPAN } });
    const callee = try arena.push(.{ .ident = .{ .name = "$RefreshSig$", .span = ZERO_SPAN } });
    const call = try arena.push(.{ .call_expr = .{ .callee = callee, .args = &.{}, .optional = false, .span = ZERO_SPAN } });
    const decls = try alloc.alloc(ast.VarDeclarator, 1);
    decls[0] = .{ .id = id, .init = call, .span = ZERO_SPAN };
    return arena.push(.{ .var_decl = .{ .kind = .@"var", .declarators = decls, .span = ZERO_SPAN } });
}

fn prependSigCall(arena: *ast.Arena, alloc: std.mem.Allocator, block_id: NodeId) !void {
    const callee = try arena.push(.{ .ident = .{ .name = "_s", .span = ZERO_SPAN } });
    const call = try arena.push(.{ .call_expr = .{ .callee = callee, .args = &.{}, .optional = false, .span = ZERO_SPAN } });
    const stmt = try arena.push(.{ .expr_stmt = .{ .expr = call, .span = ZERO_SPAN } });
    const old_body = arena.get(block_id).block.body;
    const new_body = try alloc.alloc(NodeId, old_body.len + 1);
    new_body[0] = stmt;
    @memcpy(new_body[1..], old_body);
    arena.getMut(block_id).block.body = new_body;
}

fn buildSigRegisterStmt(arena: *ast.Arena, alloc: std.mem.Allocator, comp_name: []const u8, sig: []const u8) !NodeId {
    const callee = try arena.push(.{ .ident = .{ .name = "_s", .span = ZERO_SPAN } });
    const comp_id = try arena.push(.{ .ident = .{ .name = comp_name, .span = ZERO_SPAN } });
    const raw = try std.fmt.allocPrint(alloc, "\"{s}\"", .{sig});
    const sig_lit = try arena.push(.{ .str_lit = .{ .raw = raw, .value = sig, .span = ZERO_SPAN } });
    const args = try alloc.alloc(ast.Argument, 2);
    args[0] = .{ .expr = comp_id, .spread = false };
    args[1] = .{ .expr = sig_lit, .spread = false };
    const call = try arena.push(.{ .call_expr = .{ .callee = callee, .args = args, .optional = false, .span = ZERO_SPAN } });
    return arena.push(.{ .expr_stmt = .{ .expr = call, .span = ZERO_SPAN } });
}

fn buildRegStmt(arena: *ast.Arena, alloc: std.mem.Allocator, comp_name: []const u8, filename: []const u8) !NodeId {
    const callee = try arena.push(.{ .ident = .{ .name = "$RefreshReg$", .span = ZERO_SPAN } });
    const comp_id = try arena.push(.{ .ident = .{ .name = comp_name, .span = ZERO_SPAN } });
    const label = if (filename.len > 0)
        try std.fmt.allocPrint(alloc, "{s} {s}", .{ filename, comp_name })
    else
        comp_name;
    const raw = try std.fmt.allocPrint(alloc, "\"{s}\"", .{label});
    const label_lit = try arena.push(.{ .str_lit = .{ .raw = raw, .value = label, .span = ZERO_SPAN } });
    const args = try alloc.alloc(ast.Argument, 2);
    args[0] = .{ .expr = comp_id, .spread = false };
    args[1] = .{ .expr = label_lit, .spread = false };
    const call = try arena.push(.{ .call_expr = .{ .callee = callee, .args = args, .optional = false, .span = ZERO_SPAN } });
    return arena.push(.{ .expr_stmt = .{ .expr = call, .span = ZERO_SPAN } });
}
