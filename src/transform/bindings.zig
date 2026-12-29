//! Enumerates the names a pattern, statement list or function body declares.
//!
//! `import x = N.y` is left out, because whether it declares a value depends on its uses.
//!
//! `visitor` is a pointer to anything with `fn bind(self, id: NodeId) !void`, called with the identifier.
const std = @import("std");
const ast = @import("parser").ast;
const NodeId = ast.NodeId;

/// Names bound by a parameter, catch clause or declarator.
pub fn inPattern(arena: *const ast.Arena, id: NodeId, visitor: anytype) anyerror!void {
    switch (arena.get(id).*) {
        .ident => try visitor.bind(id),
        .assign_pat => |p| try inPattern(arena, p.left, visitor),
        .assign_expr => |p| try inPattern(arena, p.left, visitor),
        .rest_elem => |r| try inPattern(arena, r.argument, visitor),
        .spread_elem => |r| try inPattern(arena, r.argument, visitor),
        .object_pat => |p| {
            for (p.props) |prop| switch (prop) {
                .assign => |a| try inPattern(arena, a.value orelse a.key, visitor),
                .rest => |r| try inPattern(arena, r, visitor),
            };
            if (p.rest) |r| try inPattern(arena, r, visitor);
        },
        .array_pat => |p| {
            for (p.elements) |e| if (e) |x| try inPattern(arena, x, visitor);
            if (p.rest) |r| try inPattern(arena, r, visitor);
        },
        .object_expr => |o| for (o.props) |prop| switch (prop) {
            .kv => |kv| try inPattern(arena, kv.value, visitor),
            .shorthand, .spread => |s| try inPattern(arena, s, visitor),
            .method => {},
        },
        .array_expr => |a| for (a.elements) |e| if (e) |x| try inPattern(arena, x, visitor),
        else => {},
    }
}

/// Names of every `var` that is hoisted out of these statements.
pub fn hoisted(arena: *const ast.Arena, body: []const NodeId, visitor: anytype) anyerror!void {
    for (body) |id| try hoistedFrom(arena, id, visitor);
}

pub fn hoistedFrom(arena: *const ast.Arena, id: NodeId, visitor: anytype) anyerror!void {
    switch (arena.get(id).*) {
        .var_decl => |v| if (v.kind == .@"var" and !v.is_import_alias) {
            for (v.declarators) |d| try inPattern(arena, d.id, visitor);
        },
        .export_decl => |e| if (e.kind == .decl) try hoistedFrom(arena, e.kind.decl, visitor),
        .block => |b| try hoisted(arena, b.body, visitor),
        .if_stmt => |s| {
            try hoistedFrom(arena, s.consequent, visitor);
            if (s.alternate) |a| try hoistedFrom(arena, a, visitor);
        },
        .for_stmt => |s| {
            if (s.init) |i| try hoistedFrom(arena, i, visitor);
            try hoistedFrom(arena, s.body, visitor);
        },
        .while_stmt => |s| try hoistedFrom(arena, s.body, visitor),
        .with_stmt => |s| try hoistedFrom(arena, s.body, visitor),
        .labeled_stmt => |s| try hoistedFrom(arena, s.body, visitor),
        .switch_stmt => |s| for (s.cases) |c| try hoisted(arena, c.body, visitor),
        .try_stmt => |s| {
            try hoistedFrom(arena, s.block, visitor);
            if (s.handler) |h| try hoistedFrom(arena, h.body, visitor);
            if (s.finalizer) |f| try hoistedFrom(arena, f, visitor);
        },
        else => {},
    }
}

/// Unwraps `export <declaration>`.
pub fn declarationOf(arena: *const ast.Arena, id: NodeId) NodeId {
    var decl = id;
    while (true) switch (arena.get(decl).*) {
        .export_decl => |e| switch (e.kind) {
            .decl, .default_decl => |d| decl = d,
            else => return decl,
        },
        else => return decl,
    };
}

/// Names that `let`, `const`, functions, classes, enums and namespaces declare directly in this list.
pub fn lexical(arena: *const ast.Arena, body: []const NodeId, visitor: anytype) anyerror!void {
    for (body) |stmt| switch (arena.get(declarationOf(arena, stmt)).*) {
        .var_decl => |v| if (v.kind != .@"var" and !v.is_declare and !v.is_import_alias) {
            for (v.declarators) |d| try inPattern(arena, d.id, visitor);
        },
        .fn_decl => |f| if (!f.is_declare) if (f.id) |id| try visitor.bind(id),
        .class_decl => |c| if (!c.is_declare) if (c.id) |id| try visitor.bind(id),
        .ts_enum => |e| try visitor.bind(e.id),
        .ts_namespace => |n| try visitor.bind(n.id),
        else => {},
    };
}
