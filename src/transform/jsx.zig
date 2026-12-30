const std = @import("std");

const ast = @import("ast");
const lexer = @import("lexer");

const NodeId = ast.NodeId;

pub const JsxRuntime = enum { classic, automatic, automatic_dev };

pub const JsxConfig = struct {
    runtime: JsxRuntime = .classic,
    factory: []const u8 = "React.createElement",
    fragment: []const u8 = "React.Fragment",
    import_source: []const u8 = "react",
};

pub const JsxNames = struct {
    jsx: []const u8 = "_jsx",
    jsxs: []const u8 = "_jsxs",
    fragment: []const u8 = "_fragment",
};

pub fn transformJsx(arena: *ast.Arena, alloc: std.mem.Allocator, cfg: JsxConfig, program_id: NodeId) !void {
    var has_jsx = false;
    var has_jsx_name = false;
    var has_jsxs_name = false;
    var has_frag_name = false;
    for (arena.nodes.items) |node| switch (node) {
        .jsx_element, .jsx_fragment, .jsx_expr_container, .jsx_text => {
            has_jsx = true;
        },
        .ident => |id| {
            if (id.name.len == 4 and std.mem.eql(u8, id.name, "_jsx")) has_jsx_name = true;
            if (id.name.len == 5 and std.mem.eql(u8, id.name, "_jsxs")) has_jsxs_name = true;
            if (id.name.len == 9 and std.mem.eql(u8, id.name, "_fragment")) has_frag_name = true;
        },
        else => {},
    };
    if (!has_jsx) return;

    var needs_jsx = false;
    var needs_jsxs = false;
    var needs_fragment = false;

    var names = JsxNames{};
    if (has_jsx_name or has_jsxs_name or has_frag_name) {
        var used = std.StringHashMapUnmanaged(void).empty;
        defer used.deinit(alloc);
        for (arena.nodes.items) |node| switch (node) {
            .ident => |id| try used.put(alloc, id.name, {}),
            else => {},
        };
        names.jsx = try makeUniqueName(alloc, "_jsx", &used);
        try used.put(alloc, names.jsx, {});
        names.jsxs = try makeUniqueName(alloc, "_jsxs", &used);
        try used.put(alloc, names.jsxs, {});
        names.fragment = try makeUniqueName(alloc, "_fragment", &used);
        try used.put(alloc, names.fragment, {});
    }

    var i: u32 = 0;
    while (i < arena.nodes.items.len) : (i += 1) {
        switch (arena.getMut(i).*) {
            .jsx_element => |el| {
                if (cfg.runtime == .automatic) {
                    if (el.children.len > 1) {
                        needs_jsxs = true;
                    } else {
                        needs_jsx = true;
                    }
                }
                const call = try buildJsxCall(arena, alloc, cfg, el.*, names);
                arena.getMut(i).* = arena.get(call).*;
            },
            .jsx_fragment => |frag| {
                if (cfg.runtime == .automatic) {
                    needs_fragment = true;
                    if (frag.children.len > 1) {
                        needs_jsxs = true;
                    } else {
                        needs_jsx = true;
                    }
                }
                const call = try buildFragmentCall(arena, alloc, cfg, frag, names);
                arena.getMut(i).* = arena.get(call).*;
            },
            .jsx_expr_container => |c| {
                if (c.expr) |e| arena.getMut(i).* = arena.get(e).*;
            },
            .jsx_text => |t| {
                const raw = try std.fmt.allocPrint(alloc, "\"{s}\"", .{t.raw});
                const sl = try alloc.create(ast.StrLit);
                sl.* = .{ .raw = raw, .value = t.raw, .span = t.span };
                arena.getMut(i).* = .{ .str_lit = sl };
            },
            else => {},
        }
    }

    if (cfg.runtime == .automatic and (needs_jsx or needs_jsxs or needs_fragment)) {
        try injectJsxRuntimeImport(arena, alloc, cfg, program_id, needs_jsx, needs_jsxs, needs_fragment, names);
    }
}

fn makeUniqueName(alloc: std.mem.Allocator, base: []const u8, used: *const std.StringHashMapUnmanaged(void)) ![]const u8 {
    if (!used.contains(base)) return base;
    var i: usize = 1;
    while (true) : (i += 1) {
        const candidate = try std.fmt.allocPrint(alloc, "{s}{d}", .{ base, i });
        if (!used.contains(candidate)) return candidate;
    }
}

fn buildJsxCall(arena: *ast.Arena, alloc: std.mem.Allocator, cfg: JsxConfig, el: ast.JsxElement, names: JsxNames) !NodeId {
    const name_node = el.opening.name;
    const tag_str: []const u8 = switch (arena.get(name_node).*) {
        .jsx_name => |n| n.name,
        .jsx_member_expr => "Component",
        else => "",
    };
    const is_component = switch (arena.get(name_node).*) {
        .jsx_name => |n| n.name.len > 0 and std.ascii.isUpper(n.name[0]),
        .jsx_member_expr => true,
        else => false,
    };

    const tag_arg = if (is_component)
        if (arena.get(name_node).* == .jsx_member_expr)
            name_node
        else
            try arena.push(.{ .ident = .{ .name = tag_str, .span = el.span } })
    else blk: {
        const raw = try std.fmt.allocPrint(alloc, "\"{s}\"", .{tag_str});
        break :blk try arena.pushStrLit(.{ .raw = raw, .value = tag_str, .span = el.span });
    };

    const props_node = try buildProps(arena, alloc, el.opening.attrs, el.children, cfg, el.span);

    if (cfg.runtime == .automatic) {
        const factory_name: []const u8 = if (el.children.len > 1) names.jsxs else names.jsx;
        const callee = try arena.push(.{ .ident = .{ .name = factory_name, .span = el.span } });
        var args = std.ArrayListUnmanaged(ast.Argument).empty;
        try args.append(alloc, .{ .expr = tag_arg, .spread = false });
        try args.append(alloc, .{ .expr = props_node, .spread = false });
        if (extractKeyAttr(arena, el.opening.attrs)) |key_node| {
            try args.append(alloc, .{ .expr = key_node, .spread = false });
        }
        return arena.pushCallExpr(.{
            .callee = callee,
            .args = try args.toOwnedSlice(alloc),
            .optional = false,
            .span = el.span,
        });
    }

    var args = std.ArrayListUnmanaged(ast.Argument).empty;
    try args.append(alloc, .{ .expr = tag_arg, .spread = false });
    try args.append(alloc, .{ .expr = props_node, .spread = false });
    for (el.children) |child| {
        try args.append(alloc, .{ .expr = child, .spread = false });
    }

    const callee = try arena.push(.{ .ident = .{ .name = cfg.factory, .span = el.span } });
    return arena.pushCallExpr(.{
        .callee = callee,
        .args = try args.toOwnedSlice(alloc),
        .optional = false,
        .span = el.span,
    });
}

fn isValidJsIdent(name: []const u8) bool {
    if (name.len == 0) return false;
    if (!(std.ascii.isAlphabetic(name[0]) or name[0] == '_' or name[0] == '$')) return false;
    for (name[1..]) |c| {
        if (!(std.ascii.isAlphanumeric(c) or c == '_' or c == '$')) return false;
    }
    return true;
}

fn extractKeyAttr(arena: *ast.Arena, attrs: []const ast.JsxAttr) ?NodeId {
    var key: ?NodeId = null;
    for (attrs) |attr| switch (attr) {
        .named => |n| {
            if (std.mem.eql(u8, arena.get(n.name).jsx_name.name, "key")) {
                if (n.value) |v| {
                    if (arena.get(v).* == .jsx_expr_container) {
                        key = arena.get(v).jsx_expr_container.expr;
                    } else {
                        key = v;
                    }
                } else {
                    key = arena.push(.{ .bool_lit = .{ .value = true, .span = n.span } }) catch null;
                }
            }
        },
        else => {},
    };
    return key;
}

fn buildProps(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    attrs: []const ast.JsxAttr,
    children: []const NodeId,
    cfg: JsxConfig,
    span: lexer.token.Span,
) !NodeId {
    if (attrs.len == 0 and (children.len == 0 or cfg.runtime == .classic)) {
        if (attrs.len == 0 and children.len == 0) {
            if (cfg.runtime == .automatic) {
                return arena.push(.{ .object_expr = .{ .props = &.{}, .span = span } });
            }
            return arena.push(.{ .null_lit = .{ .span = span } });
        }
    }

    var props = std.ArrayListUnmanaged(ast.ObjectProp).empty;

    for (attrs) |attr| {
        switch (attr) {
            .spread => |s| try props.append(alloc, .{ .spread = s }),
            .named => |n| {
                if (cfg.runtime == .automatic and std.mem.eql(u8, arena.get(n.name).jsx_name.name, "key")) continue;
                const raw_val = n.value orelse try arena.push(.{ .bool_lit = .{ .value = true, .span = n.span } });
                const val = blk: {
                    if (arena.get(raw_val).* == .jsx_expr_container) {
                        const expr = arena.get(raw_val).jsx_expr_container.expr;
                        break :blk expr orelse try arena.push(.{ .bool_lit = .{ .value = true, .span = n.span } });
                    }
                    break :blk raw_val;
                };
                const attr_name = arena.get(n.name).jsx_name.name;
                const key = if (isValidJsIdent(attr_name))
                    try arena.push(.{ .ident = .{ .name = attr_name, .span = n.span } })
                else blk: {
                    const raw = try std.fmt.allocPrint(alloc, "\"{s}\"", .{attr_name});
                    break :blk try arena.pushStrLit(.{ .raw = raw, .value = attr_name, .span = n.span });
                };
                try props.append(alloc, .{ .kv = .{ .key = key, .value = val, .computed = false, .span = n.span } });
            },
        }
    }

    if (cfg.runtime == .automatic and children.len > 0) {
        var unwrapped = std.ArrayListUnmanaged(NodeId).empty;
        for (children) |c| {
            if (arena.get(c).* == .jsx_expr_container) {
                if (arena.get(c).jsx_expr_container.expr) |e| try unwrapped.append(alloc, e);
            } else {
                try unwrapped.append(alloc, c);
            }
        }
        const uw = try unwrapped.toOwnedSlice(alloc);
        if (uw.len == 0) {} else {
            const children_val = if (uw.len == 1)
                uw[0]
            else blk: {
                var elems = std.ArrayListUnmanaged(?NodeId).empty;
                for (uw) |c| try elems.append(alloc, c);
                break :blk try arena.push(.{ .array_expr = .{ .elements = try elems.toOwnedSlice(alloc), .span = span } });
            };
            const children_key = try arena.push(.{ .ident = .{ .name = "children", .span = span } });
            try props.append(alloc, .{ .kv = .{ .key = children_key, .value = children_val, .computed = false, .span = span } });
        }
    }

    if (props.items.len == 0) return arena.push(.{ .null_lit = .{ .span = span } });

    return arena.push(.{ .object_expr = .{ .props = try props.toOwnedSlice(alloc), .span = span } });
}

fn buildFragmentCall(arena: *ast.Arena, alloc: std.mem.Allocator, cfg: JsxConfig, frag: ast.JsxFragment, names: JsxNames) !NodeId {
    if (cfg.runtime == .automatic) {
        const frag_ref = try arena.push(.{ .ident = .{ .name = names.fragment, .span = frag.span } });
        const factory_name: []const u8 = if (frag.children.len > 1) names.jsxs else names.jsx;
        const callee = try arena.push(.{ .ident = .{ .name = factory_name, .span = frag.span } });

        var props = std.ArrayListUnmanaged(ast.ObjectProp).empty;
        if (frag.children.len > 0) {
            const children_val = if (frag.children.len == 1)
                frag.children[0]
            else blk: {
                var elems = std.ArrayListUnmanaged(?NodeId).empty;
                for (frag.children) |c| try elems.append(alloc, c);
                break :blk try arena.push(.{ .array_expr = .{ .elements = try elems.toOwnedSlice(alloc), .span = frag.span } });
            };
            const key = try arena.push(.{ .ident = .{ .name = "children", .span = frag.span } });
            try props.append(alloc, .{ .kv = .{ .key = key, .value = children_val, .computed = false, .span = frag.span } });
        }
        const props_node = if (props.items.len > 0)
            try arena.push(.{ .object_expr = .{ .props = try props.toOwnedSlice(alloc), .span = frag.span } })
        else
            try arena.push(.{ .object_expr = .{ .props = &.{}, .span = frag.span } });

        var args = std.ArrayListUnmanaged(ast.Argument).empty;
        try args.append(alloc, .{ .expr = frag_ref, .spread = false });
        try args.append(alloc, .{ .expr = props_node, .spread = false });
        return arena.pushCallExpr(.{
            .callee = callee,
            .args = try args.toOwnedSlice(alloc),
            .optional = false,
            .span = frag.span,
        });
    }

    const callee = try arena.push(.{ .ident = .{ .name = cfg.factory, .span = frag.span } });
    const frag_ref = try arena.push(.{ .ident = .{ .name = cfg.fragment, .span = frag.span } });
    const null_props = try arena.push(.{ .null_lit = .{ .span = frag.span } });

    var args = std.ArrayListUnmanaged(ast.Argument).empty;
    try args.append(alloc, .{ .expr = frag_ref, .spread = false });
    try args.append(alloc, .{ .expr = null_props, .spread = false });
    for (frag.children) |c| try args.append(alloc, .{ .expr = c, .spread = false });

    return arena.pushCallExpr(.{
        .callee = callee,
        .args = try args.toOwnedSlice(alloc),
        .optional = false,
        .span = frag.span,
    });
}

fn injectJsxRuntimeImport(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: JsxConfig,
    program_id: NodeId,
    needs_jsx: bool,
    needs_jsxs: bool,
    needs_fragment: bool,
    names: JsxNames,
) !void {
    const span = lexer.token.Span{ .start = 0, .end = 0 };

    var specifiers = std.ArrayListUnmanaged(ast.ImportSpecifier).empty;

    if (needs_jsx) {
        const local = try arena.push(.{ .ident = .{ .name = names.jsx, .span = span } });
        const imported = try arena.push(.{ .ident = .{ .name = "jsx", .span = span } });
        try specifiers.append(alloc, .{
            .kind = .named,
            .local = local,
            .imported = imported,
            .is_type_only = false,
            .span = span,
        });
    }
    if (needs_jsxs) {
        const local = try arena.push(.{ .ident = .{ .name = names.jsxs, .span = span } });
        const imported = try arena.push(.{ .ident = .{ .name = "jsxs", .span = span } });
        try specifiers.append(alloc, .{
            .kind = .named,
            .local = local,
            .imported = imported,
            .is_type_only = false,
            .span = span,
        });
    }
    if (needs_fragment) {
        const local = try arena.push(.{ .ident = .{ .name = names.fragment, .span = span } });
        const imported = try arena.push(.{ .ident = .{ .name = "Fragment", .span = span } });
        try specifiers.append(alloc, .{
            .kind = .named,
            .local = local,
            .imported = imported,
            .is_type_only = false,
            .span = span,
        });
    }

    const source_val = try std.fmt.allocPrint(alloc, "{s}/jsx-runtime", .{cfg.import_source});
    var raw_buf = std.ArrayListUnmanaged(u8).empty;
    errdefer raw_buf.deinit(alloc);
    try raw_buf.append(alloc, '"');
    for (source_val) |ch| switch (ch) {
        '"' => try raw_buf.appendSlice(alloc, "\\\""),
        '\\' => try raw_buf.appendSlice(alloc, "\\\\"),
        '\n' => try raw_buf.appendSlice(alloc, "\\n"),
        '\r' => try raw_buf.appendSlice(alloc, "\\r"),
        else => try raw_buf.append(alloc, ch),
    };
    try raw_buf.append(alloc, '"');
    const source_raw = try raw_buf.toOwnedSlice(alloc);
    const source = try arena.pushStrLit(.{ .raw = source_raw, .value = source_val, .span = span });

    const import_id = try arena.pushImportDecl(.{
        .specifiers = try specifiers.toOwnedSlice(alloc),
        .source = source,
        .is_type_only = false,
        .attributes = &.{},
        .span = span,
    });

    const prog = arena.getMut(program_id).program;
    var insert_at: usize = 0;
    for (prog.body) |stmt_id| {
        switch (arena.get(stmt_id).*) {
            .expr_stmt => |e| switch (arena.get(e.expr).*) {
                .str_lit => {
                    insert_at += 1;
                },
                else => break,
            },
            else => break,
        }
    } else {}
    const new_body = try alloc.alloc(NodeId, prog.body.len + 1);
    @memcpy(new_body[0..insert_at], prog.body[0..insert_at]);
    new_body[insert_at] = import_id;
    @memcpy(new_body[insert_at + 1 ..], prog.body[insert_at..]);
    prog.body = new_body;
}
