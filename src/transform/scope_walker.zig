//! Visits a syntax tree in source order and reports its scopes, declarations and references.
const std = @import("std");
const ast = @import("parser").ast;
const bindings = @import("bindings.zig");
const NodeId = ast.NodeId;

pub const ScopeKind = enum {
    /// The parameters of a function and the name of a function expression. The body is a scope inside.
    function,
    body,
    block,
    /// The parameter of a `catch`. The block is a scope inside.
    catch_clause,
    /// Any name used inside can turn out to be a property.
    with,
};

pub const Declaration = enum {
    variable,
    /// `var`, which belongs to the closest body and not to the closest block.
    hoisted,
    /// A function, class or parameter property, where the name itself can be observed.
    name,
};

/// `Handler` has:
/// - `open(kind: ScopeKind, statements: []const NodeId) !void`
/// - `bind(id: NodeId) !void`, for every name of a scope right after it is opened
/// - `declares(id: NodeId, declaration: Declaration) !void`, where the declaration is
/// - `references(id: NodeId) !void`
/// - `close() void`
/// - optionally `skips(id: NodeId) bool`, to leave a node out
pub fn ScopeWalker(comptime Handler: type) type {
    return struct {
        const Self = @This();

        arena: *const ast.Arena,
        handler: *Handler,

        fn visitAll(self: Self, ids: []const NodeId) anyerror!void {
            for (ids) |id| try self.visit(id);
        }

        fn visitOptional(self: Self, id: ?NodeId) anyerror!void {
            if (id) |x| try self.visit(x);
        }

        /// A function body, class static block, namespace or program. Its `var` declarations stay inside.
        pub fn visitBody(self: Self, body: []const NodeId) anyerror!void {
            try self.handler.open(.body, body);
            try bindings.hoisted(self.arena, body, self.handler);
            try bindings.lexical(self.arena, body, self.handler);
            try self.visitAll(body);
            self.handler.close();
        }

        fn visitBlock(self: Self, body: []const NodeId) anyerror!void {
            try self.handler.open(.block, body);
            try bindings.lexical(self.arena, body, self.handler);
            try self.visitAll(body);
            self.handler.close();
        }

        const Function = struct {
            name: ?NodeId = null,
            params: []const NodeId,
            defaults: []const ?NodeId,
            access: []const ?ast.Accessibility = &.{},
            readonly: []const bool = &.{},
            body: NodeId,
        };

        fn visitFunction(self: Self, f: Function) anyerror!void {
            try self.handler.open(.function, &.{});
            if (f.name) |n| try self.handler.bind(n);
            for (f.params) |p| try bindings.inPattern(self.arena, p, self.handler);
            if (f.name) |n| try self.handler.declares(n, .name);
            for (f.params, 0..) |p, i| {
                const is_property = (i < f.access.len and f.access[i] != null) or (i < f.readonly.len and f.readonly[i]);
                try self.visitPattern(p, if (is_property) .name else .variable);
            }
            for (f.defaults) |d| try self.visitOptional(d);
            switch (self.arena.get(f.body).*) {
                .block => |b| try self.visitBody(b.body),
                else => try self.visit(f.body),
            }
            self.handler.close();
        }

        fn visitClass(self: Self, name: ?NodeId, super_class: ?NodeId, decorators: []const NodeId, body: []const ast.ClassMember) anyerror!void {
            try self.visitAll(decorators);
            try self.handler.open(.block, &.{});
            if (name) |n| {
                try self.handler.bind(n);
                try self.handler.declares(n, .name);
            }
            try self.visitOptional(super_class);
            for (body) |m| {
                try self.visitAll(m.decorators);
                if (m.is_computed) try self.visit(m.key);
                const value = m.value orelse continue;
                if (m.kind == .static_block and self.arena.get(value).* == .block) {
                    try self.visitBody(self.arena.get(value).block.body);
                } else try self.visit(value);
            }
            self.handler.close();
        }

        /// The default values and computed keys of a declared pattern. The names in it are not references.
        fn visitPattern(self: Self, id: NodeId, declaration: Declaration) anyerror!void {
            switch (self.arena.get(id).*) {
                .ident => try self.handler.declares(id, declaration),
                .assign_pat => |p| {
                    try self.visitPattern(p.left, declaration);
                    try self.visit(p.right);
                },
                .assign_expr => |p| {
                    try self.visitPattern(p.left, declaration);
                    try self.visit(p.right);
                },
                .rest_elem => |r| try self.visitPattern(r.argument, declaration),
                .spread_elem => |r| try self.visitPattern(r.argument, declaration),
                .object_pat => |p| {
                    for (p.props) |prop| switch (prop) {
                        .assign => |a| {
                            if (a.computed) try self.visit(a.key);
                            try self.visitPattern(a.value orelse a.key, declaration);
                        },
                        .rest => |x| try self.visitPattern(x, declaration),
                    };
                    if (p.rest) |x| try self.visitPattern(x, declaration);
                },
                .array_pat => |p| {
                    for (p.elements) |e| if (e) |x| try self.visitPattern(x, declaration);
                    if (p.rest) |r| try self.visitPattern(r, declaration);
                },
                .object_expr => |o| for (o.props) |prop| switch (prop) {
                    .kv => |kv| {
                        if (kv.computed) try self.visit(kv.key);
                        try self.visitPattern(kv.value, declaration);
                    },
                    .shorthand, .spread => |x| try self.visitPattern(x, declaration),
                    .method => |m| try self.visit(m.value),
                },
                .array_expr => |a| for (a.elements) |e| if (e) |x| try self.visitPattern(x, declaration),
                else => try self.visit(id),
            }
        }

        pub fn visit(self: Self, id: NodeId) anyerror!void {
            if (@hasDecl(Handler, "skips") and self.handler.skips(id)) return;
            switch (self.arena.get(id).*) {
                .ident => try self.handler.references(id),

                .program => |p| try self.visitBody(p.body),
                .block => |b| try self.visitBlock(b.body),
                .var_decl => |v| if (!v.is_import_alias) for (v.declarators) |d| {
                    try self.visitPattern(d.id, if (v.kind == .@"var") .hoisted else .variable);
                    try self.visitOptional(d.init);
                },
                .fn_decl => |f| {
                    for (f.param_decorators) |list| try self.visitAll(list);
                    if (f.id) |name| try self.handler.declares(name, .name);
                    try self.visitFunction(.{ .params = f.params, .defaults = f.param_defaults, .body = f.body });
                },
                .class_decl => |c| {
                    if (c.id) |name| try self.handler.declares(name, .name);
                    try self.visitClass(c.id, c.super_class, c.decorators, c.body);
                },
                .ts_namespace => |n| try self.visitBody(n.body),
                .ts_enum => |e| {
                    try self.handler.open(.block, &.{});
                    for (e.members) |m| try self.handler.bind(m.id);
                    for (e.members) |m| try self.visitOptional(m.init);
                    self.handler.close();
                },
                .export_decl => |e| switch (e.kind) {
                    .named => |n| if (n.source == null and !n.is_type_only) {
                        for (n.specifiers) |s| if (!s.is_type_only) try self.visit(s.local);
                    },
                    .default_expr, .default_decl => |x| try self.visit(x),
                    .decl => |x| {
                        const decl = self.arena.get(x).*;
                        if (decl == .var_decl and decl.var_decl.is_import_alias) try self.handler.references(decl.var_decl.declarators[0].id);
                        try self.visit(x);
                    },
                    .all => {},
                },

                .expr_stmt => |s| try self.visit(s.expr),
                .return_stmt => |s| try self.visitOptional(s.argument),
                .throw_stmt => |s| try self.visit(s.argument),
                .labeled_stmt => |s| try self.visit(s.body),
                .if_stmt => |s| {
                    try self.visit(s.cond);
                    try self.visit(s.consequent);
                    try self.visitOptional(s.alternate);
                },
                .for_stmt => |s| {
                    try self.handler.open(.block, &.{});
                    if (s.init) |init| try bindings.lexical(self.arena, &.{init}, self.handler);
                    try self.visitOptional(s.init);
                    try self.visitOptional(s.cond);
                    try self.visitOptional(s.update);
                    try self.visit(s.body);
                    self.handler.close();
                },
                .while_stmt => |s| {
                    try self.visit(s.cond);
                    try self.visit(s.body);
                },
                .with_stmt => |s| {
                    try self.visit(s.object);
                    try self.handler.open(.with, &.{});
                    try self.visit(s.body);
                    self.handler.close();
                },
                .switch_stmt => |s| {
                    try self.visit(s.disc);
                    try self.handler.open(.block, &.{});
                    for (s.cases) |c| try bindings.lexical(self.arena, c.body, self.handler);
                    for (s.cases) |c| {
                        try self.visitOptional(c.cond);
                        try self.visitAll(c.body);
                    }
                    self.handler.close();
                },
                .try_stmt => |s| {
                    try self.visit(s.block);
                    if (s.handler) |h| {
                        try self.handler.open(.catch_clause, &.{});
                        if (h.param) |p| {
                            try bindings.inPattern(self.arena, p, self.handler);
                            try self.visitPattern(p, .variable);
                        }
                        try self.visit(h.body);
                        self.handler.close();
                    }
                    try self.visitOptional(s.finalizer);
                },

                .binary_expr => |e| {
                    try self.visit(e.left);
                    try self.visit(e.right);
                },
                .unary_expr => |e| try self.visit(e.argument),
                .update_expr => |e| try self.visit(e.argument),
                .assign_expr => |e| {
                    try self.visit(e.left);
                    try self.visit(e.right);
                },
                .call_expr => |e| {
                    try self.visit(e.callee);
                    for (e.args) |a| try self.visit(a.expr);
                },
                .member_expr => |e| {
                    try self.visit(e.object);
                    if (e.computed) try self.visit(e.prop);
                },
                .new_expr => |e| {
                    try self.visit(e.callee);
                    for (e.args) |a| try self.visit(a.expr);
                },
                .seq_expr => |e| try self.visitAll(e.exprs),
                .cond_expr => |e| {
                    try self.visit(e.cond);
                    try self.visit(e.consequent);
                    try self.visit(e.alternate);
                },
                .arrow_fn => |f| try self.visitFunction(.{ .params = f.params, .defaults = f.param_defaults, .body = f.body }),
                .fn_expr => |f| {
                    for (f.param_decorators) |list| try self.visitAll(list);
                    try self.visitFunction(.{
                        .name = f.id,
                        .params = f.params,
                        .defaults = f.param_defaults,
                        .access = f.param_access,
                        .readonly = f.param_readonly,
                        .body = f.body,
                    });
                },
                .class_expr => |c| try self.visitClass(c.id, c.super_class, c.decorators, c.body),
                .object_expr => |o| for (o.props) |prop| switch (prop) {
                    .kv => |kv| {
                        if (kv.computed) try self.visit(kv.key);
                        try self.visit(kv.value);
                    },
                    .shorthand, .spread => |s| try self.visit(s),
                    .method => |m| {
                        if (m.computed) try self.visit(m.key);
                        try self.visit(m.value);
                    },
                },
                .array_expr => |a| for (a.elements) |e| try self.visitOptional(e),
                .template_lit => |t| try self.visitAll(t.exprs),
                .tagged_template => |t| {
                    try self.visit(t.tag);
                    try self.visit(t.quasi);
                },
                .spread_elem => |s| try self.visit(s.argument),
                .yield_expr => |e| try self.visitOptional(e.argument),
                .await_expr => |e| try self.visit(e.argument),
                .import_call => |c| {
                    try self.visit(c.source);
                    try self.visitOptional(c.options);
                },

                .assign_pat => |p| {
                    try self.visit(p.left);
                    try self.visit(p.right);
                },
                .rest_elem => |r| try self.visit(r.argument),
                .object_pat => |p| {
                    for (p.props) |prop| switch (prop) {
                        .assign => |a| {
                            if (a.computed) try self.visit(a.key);
                            try self.visit(a.value orelse a.key);
                        },
                        .rest => |r| try self.visit(r),
                    };
                    try self.visitOptional(p.rest);
                },
                .array_pat => |p| {
                    for (p.elements) |e| try self.visitOptional(e);
                    try self.visitOptional(p.rest);
                },

                .ts_as_expr => |e| try self.visit(e.expr),
                .ts_satisfies => |e| try self.visit(e.expr),
                .ts_instantiation => |e| try self.visit(e.expr),
                .ts_non_null => |e| try self.visit(e.expr),
                .ts_type_assert => |e| try self.visit(e.expr),
                .ts_type_annotation,
                .ts_type_ref,
                .ts_qualified_name,
                .ts_union,
                .ts_intersection,
                .ts_array_type,
                .ts_tuple,
                .ts_keyword,
                .ts_interface,
                .ts_type_alias,
                .raw_decl,
                => {},

                .jsx_element => |e| {
                    try self.visit(e.opening.name);
                    for (e.opening.attrs) |attr| switch (attr) {
                        .named => |kv| try self.visitOptional(kv.value),
                        .spread => |s| try self.visit(s),
                    };
                    try self.visitAll(e.children);
                },
                .jsx_fragment => |f| try self.visitAll(f.children),
                .jsx_expr_container => |c| try self.visitOptional(c.expr),
                .jsx_member_expr => |m| try self.visit(m.object),

                .import_decl,
                .break_continue,
                .debugger_stmt,
                .empty_stmt,
                .num_lit,
                .str_lit,
                .bool_lit,
                .null_lit,
                .undefined_ref,
                .new_target,
                .regex_lit,
                .import_meta,
                .jsx_text,
                .jsx_name,
                .raw_js,
                => {},
            }
        }
    };
}
