const std = @import("std");
const ast = @import("parser").ast;
const bindings = @import("bindings.zig");
const enums_namespaces = @import("enums_namespaces.zig");
const NodeId = ast.NodeId;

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
    var has_jsx_nodes = false;
    var program_id: ?NodeId = null;
    var has_enums_or_namespaces = false;
    var type_names = std.StringHashMapUnmanaged(void).empty;
    defer type_names.deinit(alloc);
    // `export declare` still decides what a name refers to inside a namespace, so these go last.
    var ambient = std.ArrayListUnmanaged(NodeId).empty;
    defer ambient.deinit(alloc);

    var i: u32 = 0;
    while (i < arena.nodes.items.len) : (i += 1) {
        const node = arena.getMut(i);
        switch (node.*) {
            .jsx_element, .jsx_fragment, .jsx_expr_container, .jsx_text => has_jsx_nodes = true,
            else => {},
        }
        switch (node.*) {
            .raw_decl => |d| {
                try type_names.put(alloc, d.name, {});
                node.* = .{ .empty_stmt = .{ .span = d.span } };
            },
            .ts_interface, .ts_type_alias => {
                node.* = .{ .empty_stmt = .{ .span = node.span() } };
            },
            .ts_enum, .ts_namespace => has_enums_or_namespaces = true,
            .var_decl => |v| if (v.is_declare or v.is_import_alias) try ambient.append(alloc, i),
            .fn_decl => |f| if (f.is_declare) try ambient.append(alloc, i),
            .class_decl => |c| {
                if (c.is_declare) {
                    try ambient.append(alloc, i);
                    continue;
                }
                c.body = try runtimeMembers(alloc, c.body, lower_using);
            },
            .class_expr => |c| c.body = try runtimeMembers(alloc, c.body, lower_using),
            .import_decl => |imp| {
                for (imp.specifiers) |s| {
                    if (imp.is_type_only or s.is_type_only) try type_names.put(alloc, arena.get(s.local).ident.name, {});
                }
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
                    .decl, .default_decl => |decl_id| {
                        const is_ambient = switch (arena.get(decl_id).*) {
                            .var_decl => |v| v.is_declare,
                            .fn_decl => |f| f.is_declare,
                            .class_decl => |c| c.is_declare,
                            .empty_stmt => true,
                            else => false,
                        };
                        if (is_ambient) try ambient.append(alloc, i);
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
                        if (n.specifiers.len == 0 and (dropped or n.source == null)) {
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
            .ts_as_expr => |e| node.* = arena.get(e.expr).*,
            .ts_satisfies => |e| node.* = arena.get(e.expr).*,
            .ts_instantiation => |e| node.* = arena.get(e.expr).*,
            .ts_non_null => |e| node.* = arena.get(e.expr).*,
            .ts_type_assert => |e| node.* = arena.get(e.expr).*,
            .program => |p| {
                program_id = i;
                if (lower_using) {
                    const new_body = try wrapUsingInBody(arena, alloc, p.body, true);
                    arena.getMut(i).program.body = new_body;
                }
            },
            .block => |b| {
                if (lower_using) {
                    const new_body = try wrapUsingInBody(arena, alloc, b.body, false);
                    arena.getMut(i).block.body = new_body;
                }
            },
            .for_stmt => {
                if (lower_using) try lowerUsingForOf(arena, alloc, i);
            },
            else => {},
        }
    }
    if (program_id) |id| {
        if (has_enums_or_namespaces) {
            try enums_namespaces.lower(arena, alloc, id, &type_names, .{ .preserve_const_enums = opts.treat_const_enum_as_enum });
        }
        for (ambient.items) |node_id| {
            const node = arena.getMut(node_id);
            if (node.* == .var_decl and !node.var_decl.is_declare) {
                // This alias is used, so it is a variable from here on.
                node.var_decl.is_import_alias = false;
                continue;
            }
            const span = node.span();
            node.* = .{ .empty_stmt = .{ .span = span } };
        }
        if (type_names.count() > 0) try dropTypeExports(arena, alloc, id, &type_names);
    }
    return has_jsx_nodes;
}

fn runtimeMembers(alloc: std.mem.Allocator, body: []ast.ClassMember, lower_accessors: bool) ![]ast.ClassMember {
    var kept: usize = 0;
    for (body) |*m| {
        if (lower_accessors and m.kind == .auto_accessor) m.kind = .field;
        if (isRuntimeMember(m)) kept += 1;
    }
    if (kept == body.len) return body;
    const out = try alloc.alloc(ast.ClassMember, kept);
    var i: usize = 0;
    for (body) |*m| if (isRuntimeMember(m)) {
        out[i] = m.*;
        i += 1;
    };
    return out;
}

fn isRuntimeMember(m: *const ast.ClassMember) bool {
    if (m.is_declare) return false;
    return switch (m.kind) {
        .method, .getter, .setter, .constructor => m.value != null,
        .field, .auto_accessor => !m.is_abstract,
        .static_block => true,
    };
}

fn dropTypeExports(arena: *ast.Arena, alloc: std.mem.Allocator, program_id: NodeId, type_names: *std.StringHashMapUnmanaged(void)) !void {
    const Values = struct {
        arena: *ast.Arena,
        type_names: *std.StringHashMapUnmanaged(void),

        /// A name that is also a value, such as a class merged with an interface, stays exported.
        pub fn bind(self: @This(), id: NodeId) !void {
            _ = self.type_names.remove(self.arena.get(id).ident.name);
        }
    };
    const body = arena.get(program_id).program.body;
    const values = Values{ .arena = arena, .type_names = type_names };
    try bindings.hoisted(arena, body, values);
    try bindings.lexical(arena, body, values);
    // Type-only imports are already gone.
    for (body) |stmt| switch (arena.get(stmt).*) {
        .import_decl => |i| for (i.specifiers) |s| try values.bind(s.local),
        else => {},
    };
    if (type_names.count() == 0) return;

    for (body) |stmt| switch (arena.get(stmt).*) {
        .export_decl => |exp| switch (exp.kind) {
            .named => |*n| {
                if (n.source != null) continue;
                var kept = std.ArrayListUnmanaged(ast.ExportSpecifier).empty;
                for (n.specifiers) |s| {
                    if (!type_names.contains(arena.get(s.local).ident.name)) try kept.append(alloc, s);
                }
                if (kept.items.len == n.specifiers.len) continue;
                n.specifiers = try kept.toOwnedSlice(alloc);
                if (n.specifiers.len == 0) arena.getMut(stmt).* = .{ .empty_stmt = .{ .span = exp.span } };
            },
            .default_decl => |d| {
                const value = arena.get(d).*;
                if (value != .expr_stmt) continue;
                const name = arena.get(value.expr_stmt.expr).*;
                if (name == .ident and type_names.contains(name.ident.name)) {
                    arena.getMut(stmt).* = .{ .empty_stmt = .{ .span = exp.span } };
                }
            },
            else => {},
        },
        else => {},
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
                const new_body = try wrapUsingInBody(arena, alloc, old_body, true);
                arena.getMut(i).program.body = new_body;
            },
            .block => {
                const old_body = arena.get(i).block.body;
                const new_body = try wrapUsingInBody(arena, alloc, old_body, false);
                arena.getMut(i).block.body = new_body;
            },
            .for_stmt => {
                try lowerUsingForOf(arena, alloc, i);
            },
            .switch_stmt => {
                const cases_len = arena.get(i).switch_stmt.cases.len;
                for (0..cases_len) |ci| {
                    const old_body = arena.get(i).switch_stmt.cases[ci].body;
                    const new_body = try wrapUsingInBody(arena, alloc, old_body, false);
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

fn wrapUsingInBody(arena: *ast.Arena, alloc: std.mem.Allocator, body: []ast.NodeId, is_module_top: bool) ![]ast.NodeId {
    var has_using = false;
    for (body) |stmt_id| {
        const n = arena.get(stmt_id);
        if (n.* == .var_decl and n.var_decl.kind == .using) {
            has_using = true;
            break;
        }
    }
    if (!has_using) return body;

    var hoisted_exports = std.ArrayListUnmanaged(ast.NodeId).empty;
    defer hoisted_exports.deinit(alloc);

    var cur = try std.ArrayListUnmanaged(ast.NodeId).initCapacity(alloc, body.len + 1);
    cur.appendSliceAssumeCapacity(body);
    var idx = cur.items.len;
    while (idx > 0) {
        idx -= 1;
        const n = arena.get(cur.items[idx]);
        if (n.* != .var_decl or n.var_decl.kind != .using) continue;

        const decl_node = arena.getMut(cur.items[idx]);
        const is_await = decl_node.var_decl.is_await;
        const declarators = decl_node.var_decl.declarators;
        const span = decl_node.var_decl.span;
        decl_node.var_decl.kind = .@"const";
        decl_node.var_decl.is_await = false;

        var try_body = std.ArrayListUnmanaged(ast.NodeId).empty;
        defer try_body.deinit(alloc);
        for (cur.items[idx + 1 ..]) |stmt_id| {
            if (is_module_top) switch (arena.get(stmt_id).*) {
                // `import` and `export` are only valid at module top level, not inside `try {}`.
                .import_decl => {
                    try hoisted_exports.append(alloc, stmt_id);
                    continue;
                },
                .export_decl => |e| switch (e.kind) {
                    .named, .all => {
                        try hoisted_exports.append(alloc, stmt_id);
                        continue;
                    },
                    else => {},
                },
                else => {},
            };
            try try_body.append(alloc, stmt_id);
        }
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

        cur.shrinkRetainingCapacity(idx + 1);
        try cur.append(alloc, try_stmt);
    }

    if (hoisted_exports.items.len > 0) {
        try cur.appendSlice(alloc, hoisted_exports.items);
    }
    return cur.toOwnedSlice(alloc);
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
