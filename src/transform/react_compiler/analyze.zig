//! Reactive dependency, mutation, and purity analysis for React 19+ auto-memoization.
const std = @import("std");
const ast = @import("ast");

const NodeId = ast.NodeId;

pub const Scope = struct {
    /// Local bindings introduced by parameters or declarations in this component.
    locals: std.StringHashMapUnmanaged(void) = .empty,
    /// Locals that are reassigned or mutated (`x = ...`, `x++`, `x.foo = ...`, `x.push(...)`).
    mutated: std.StringHashMapUnmanaged(void) = .empty,
    /// Bindings whose values are already computed inside this function via hooks or params.
    reactive_locals: std.StringHashMapUnmanaged(void) = .empty,
    alloc: std.mem.Allocator,

    pub fn init(alloc: std.mem.Allocator) Scope {
        return .{ .alloc = alloc };
    }

    pub fn deinit(self: *Scope) void {
        self.locals.deinit(self.alloc);
        self.mutated.deinit(self.alloc);
        self.reactive_locals.deinit(self.alloc);
    }

    pub fn addParamPattern(self: *Scope, arena: *const ast.Arena, id: NodeId) !void {
        switch (arena.get(id).*) {
            .ident => |x| {
                if (x.name.len > 0) {
                    try self.locals.put(self.alloc, x.name, {});
                    try self.reactive_locals.put(self.alloc, x.name, {});
                }
            },
            .assign_pat => |p| try self.addParamPattern(arena, p.left),
            .rest_elem => |r| try self.addParamPattern(arena, r.argument),
            .object_pat => |op| {
                for (op.props) |prop| switch (prop) {
                    .assign => |a| try self.addParamPattern(arena, a.value orelse a.key),
                    .rest => |r| try self.addParamPattern(arena, r),
                };
                if (op.rest) |r| try self.addParamPattern(arena, r);
            },
            .array_pat => |ap| {
                for (ap.elements) |el| if (el) |eid| try self.addParamPattern(arena, eid);
                if (ap.rest) |r| try self.addParamPattern(arena, r);
            },
            else => {},
        }
    }

    pub fn addLocalPattern(self: *Scope, arena: *const ast.Arena, id: NodeId, reactive: bool) !void {
        switch (arena.get(id).*) {
            .ident => |x| {
                if (x.name.len > 0) {
                    try self.locals.put(self.alloc, x.name, {});
                    if (reactive) try self.reactive_locals.put(self.alloc, x.name, {});
                }
            },
            .assign_pat => |p| try self.addLocalPattern(arena, p.left, reactive),
            .rest_elem => |r| try self.addLocalPattern(arena, r.argument, reactive),
            .object_pat => |op| {
                for (op.props) |prop| switch (prop) {
                    .assign => |a| try self.addLocalPattern(arena, a.value orelse a.key, reactive),
                    .rest => |r| try self.addLocalPattern(arena, r, reactive),
                };
                if (op.rest) |r| try self.addLocalPattern(arena, r, reactive);
            },
            .array_pat => |ap| {
                for (ap.elements) |el| if (el) |eid| try self.addLocalPattern(arena, eid, reactive);
                if (ap.rest) |r| try self.addLocalPattern(arena, r, reactive);
            },
            else => {},
        }
    }

    pub fn scanMutations(self: *Scope, arena: *const ast.Arena, stmts: []const NodeId) !void {
        for (stmts) |stmt_id| {
            try self.scanMutationsNode(arena, stmt_id);
        }
    }

    fn scanMutationsNode(self: *Scope, arena: *const ast.Arena, id: NodeId) anyerror!void {
        switch (arena.get(id).*) {
            .block => |b| try self.scanMutations(arena, b.body),
            .expr_stmt => |e| try self.scanMutationsNode(arena, e.expr),
            .var_decl => |vd| {
                for (vd.declarators) |d| {
                    if (d.init) |init_id| try self.scanMutationsNode(arena, init_id);
                }
            },
            .return_stmt => |r| if (r.argument) |a| try self.scanMutationsNode(arena, a),
            .if_stmt => |s| {
                try self.scanMutationsNode(arena, s.cond);
                try self.scanMutationsNode(arena, s.consequent);
                if (s.alternate) |alt| try self.scanMutationsNode(arena, alt);
            },
            .for_stmt => |f| {
                if (f.init) |i| try self.scanMutationsNode(arena, i);
                if (f.cond) |c| try self.scanMutationsNode(arena, c);
                if (f.update) |u| try self.scanMutationsNode(arena, u);
                try self.scanMutationsNode(arena, f.body);
            },
            .while_stmt => |w| {
                try self.scanMutationsNode(arena, w.cond);
                try self.scanMutationsNode(arena, w.body);
            },
            .switch_stmt => |sw| {
                try self.scanMutationsNode(arena, sw.disc);
                for (sw.cases) |cs| {
                    if (cs.cond) |c| try self.scanMutationsNode(arena, c);
                    try self.scanMutations(arena, cs.body);
                }
            },
            .try_stmt => |tr| {
                try self.scanMutationsNode(arena, tr.block);
                if (tr.handler) |h| try self.scanMutationsNode(arena, h.body);
                if (tr.finalizer) |fin| try self.scanMutationsNode(arena, fin);
            },
            .labeled_stmt => |lb| try self.scanMutationsNode(arena, lb.body),
            .assign_expr => |a| {
                if (rootIdentName(arena, a.left)) |name| {
                    try self.mutated.put(self.alloc, name, {});
                }
                try self.scanMutationsNode(arena, a.right);
            },
            .update_expr => |u| {
                if (rootIdentName(arena, u.argument)) |name| {
                    try self.mutated.put(self.alloc, name, {});
                }
            },
            .call_expr => |c| {
                if (arena.get(c.callee).* == .member_expr) {
                    const m = arena.get(c.callee).member_expr;
                    if (!m.computed and arena.get(m.prop).* == .ident and
                        isMutatingMethod(arena.get(m.prop).ident.name))
                    {
                        if (rootIdentName(arena, m.object)) |name| {
                            try self.mutated.put(self.alloc, name, {});
                        }
                    }
                }
                for (c.args) |arg| try self.scanMutationsNode(arena, arg.expr);
            },
            else => {},
        }
    }
};

pub const ReactiveDep = struct {
    node_id: NodeId,
    key: []const u8,
};

pub fn isComponentName(name: []const u8) bool {
    if (name.len == 0) return false;
    return name[0] >= 'A' and name[0] <= 'Z';
}

pub fn bodyReturnsJsx(arena: *const ast.Arena, stmts: []const NodeId) bool {
    for (stmts) |stmt_id| {
        switch (arena.get(stmt_id).*) {
            .return_stmt => |r| if (r.argument) |arg_id| {
                if (exprContainsJsx(arena, arg_id)) return true;
            },
            .if_stmt => |s| {
                if (stmtReturnsJsx(arena, s.consequent)) return true;
                if (s.alternate) |alt| if (stmtReturnsJsx(arena, alt)) return true;
            },
            .switch_stmt => |sw| {
                for (sw.cases) |cs| if (bodyReturnsJsx(arena, cs.body)) return true;
            },
            .try_stmt => |tr| {
                if (stmtReturnsJsx(arena, tr.block)) return true;
                if (tr.handler) |h| if (stmtReturnsJsx(arena, h.body)) return true;
                if (tr.finalizer) |fin| if (stmtReturnsJsx(arena, fin)) return true;
            },
            .for_stmt => |f| if (stmtReturnsJsx(arena, f.body)) return true,
            .while_stmt => |w| if (stmtReturnsJsx(arena, w.body)) return true,
            else => {},
        }
    }
    return false;
}

fn stmtReturnsJsx(arena: *const ast.Arena, stmt_id: NodeId) bool {
    return switch (arena.get(stmt_id).*) {
        .block => |b| bodyReturnsJsx(arena, b.body),
        .return_stmt => |r| if (r.argument) |a| exprContainsJsx(arena, a) else false,
        else => false,
    };
}

pub fn exprContainsJsx(arena: *const ast.Arena, id: NodeId) bool {
    return switch (arena.get(id).*) {
        .jsx_element, .jsx_fragment => true,
        .call_expr => |c| isJsxCall(arena, c.callee),
        .cond_expr => |c| exprContainsJsx(arena, c.consequent) or exprContainsJsx(arena, c.alternate),
        .binary_expr => |b| exprContainsJsx(arena, b.left) or exprContainsJsx(arena, b.right),
        else => false,
    };
}

pub fn isJsxCall(arena: *const ast.Arena, callee_id: NodeId) bool {
    return switch (arena.get(callee_id).*) {
        .ident => |id| std.mem.eql(u8, id.name, "_jsx") or
            std.mem.eql(u8, id.name, "_jsxs") or
            std.mem.eql(u8, id.name, "_jsxDEV"),
        .member_expr => |m| !m.computed and
            arena.get(m.object).* == .ident and
            std.mem.eql(u8, arena.get(m.object).ident.name, "React") and
            arena.get(m.prop).* == .ident and
            std.mem.eql(u8, arena.get(m.prop).ident.name, "createElement"),
        else => false,
    };
}

pub fn isHookCall(arena: *const ast.Arena, callee_id: NodeId) bool {
    const name = switch (arena.get(callee_id).*) {
        .ident => |id| id.name,
        .member_expr => |m| if (!m.computed and
            arena.get(m.object).* == .ident and
            std.mem.eql(u8, arena.get(m.object).ident.name, "React") and
            arena.get(m.prop).* == .ident)
            arena.get(m.prop).ident.name
        else
            return false,
        else => return false,
    };
    if (std.mem.eql(u8, name, "use")) return true;
    return name.len > 3 and std.mem.startsWith(u8, name, "use") and name[3] >= 'A' and name[3] <= 'Z';
}

pub fn isSafeToMemoize(arena: *const ast.Arena, scope: *const Scope, id: NodeId) bool {
    return switch (arena.get(id).*) {
        .num_lit, .str_lit, .bool_lit, .null_lit, .undefined_ref, .regex_lit => true,
        .ident => |x| !scope.mutated.contains(x.name),
        .member_expr => |m| isSafeToMemoize(arena, scope, m.object) and
            (!m.computed or isSafeToMemoize(arena, scope, m.prop)),
        .unary_expr => |u| switch (u.op) {
            .plus, .minus, .bang, .tilde, .typeof => isSafeToMemoize(arena, scope, u.argument),
            .void, .delete => false,
        },
        .binary_expr => |b| isSafeToMemoize(arena, scope, b.left) and isSafeToMemoize(arena, scope, b.right),
        .cond_expr => |c| isSafeToMemoize(arena, scope, c.cond) and
            isSafeToMemoize(arena, scope, c.consequent) and
            isSafeToMemoize(arena, scope, c.alternate),
        .template_lit => |t| blk: {
            for (t.exprs) |e| if (!isSafeToMemoize(arena, scope, e)) break :blk false;
            break :blk true;
        },
        .array_expr => |a| blk: {
            for (a.elements) |el| if (el) |eid| if (!isSafeToMemoize(arena, scope, eid)) break :blk false;
            break :blk true;
        },
        .spread_elem => |s| isSafeToMemoize(arena, scope, s.argument),
        .object_expr => |o| blk: {
            for (o.props) |p| switch (p) {
                .kv => |kv| {
                    if (kv.computed and !isSafeToMemoize(arena, scope, kv.key)) break :blk false;
                    if (!isSafeToMemoize(arena, scope, kv.value)) break :blk false;
                },
                .method => |m| if (!isSafeToMemoize(arena, scope, m.value)) break :blk false,
                .shorthand => |sh| if (!isSafeToMemoize(arena, scope, sh)) break :blk false,
                .spread => |sp| if (!isSafeToMemoize(arena, scope, sp)) break :blk false,
            };
            break :blk true;
        },
        .arrow_fn => |a| !a.is_async,
        .fn_expr => |f| !f.is_async and !f.is_generator,
        .jsx_element => |el| blk: {
            for (el.opening.attrs) |attr| switch (attr) {
                .named => |na| if (na.value) |v| if (!isSafeToMemoize(arena, scope, v)) break :blk false,
                .spread => |sp| if (!isSafeToMemoize(arena, scope, sp)) break :blk false,
            };
            for (el.children) |ch| if (!isSafeToMemoize(arena, scope, ch)) break :blk false;
            break :blk true;
        },
        .jsx_fragment => |f| blk: {
            for (f.children) |ch| if (!isSafeToMemoize(arena, scope, ch)) break :blk false;
            break :blk true;
        },
        .jsx_expr_container => |c| if (c.expr) |e| isSafeToMemoize(arena, scope, e) else true,
        .jsx_text => true,
        .call_expr => |c| blk: {
            if (isHookCall(arena, c.callee)) break :blk false;
            if (!isPureCallTarget(arena, c.callee)) break :blk false;
            for (c.args) |arg| {
                if (!isSafeToMemoize(arena, scope, arg.expr)) break :blk false;
            }
            break :blk true;
        },
        // Reject assignments, updates, await, yield, new, etc.
        else => false,
    };
}

/// Only memoize expressions whose recomputation or identity matters
/// (JSX elements, objects, arrays, closures, template literals, and pure calls).
/// Skip trivial primitives and bare identifier / member reads.
pub fn isWorthMemoizing(arena: *const ast.Arena, id: NodeId) bool {
    return switch (arena.get(id).*) {
        .jsx_element,
        .jsx_fragment,
        .object_expr,
        .array_expr,
        .arrow_fn,
        .fn_expr,
        .call_expr,
        => true,
        .cond_expr => |c| isWorthMemoizing(arena, c.consequent) or isWorthMemoizing(arena, c.alternate),
        else => false,
    };
}

pub fn collectReactiveDeps(
    arena: *const ast.Arena,
    scope: *const Scope,
    alloc: std.mem.Allocator,
    id: NodeId,
    deps: *std.ArrayListUnmanaged(ReactiveDep),
    seen: *std.StringHashMapUnmanaged(void),
) !void {
    switch (arena.get(id).*) {
        .ident => |x| {
            if (!scope.reactive_locals.contains(x.name)) return;
            if (seen.contains(x.name)) return;
            try seen.put(alloc, x.name, {});
            try deps.append(alloc, .{ .node_id = id, .key = x.name });
        },
        .member_expr => |m| {
            if (!m.computed) {
                if (memberPathKey(arena, alloc, id)) |path_key| {
                    if (rootIdentName(arena, id)) |root| {
                        if (scope.reactive_locals.contains(root)) {
                            if (!seen.contains(path_key)) {
                                try seen.put(alloc, path_key, {});
                                try deps.append(alloc, .{ .node_id = id, .key = path_key });
                            }
                            return;
                        }
                    }
                    alloc.free(path_key);
                }
            }
            try collectReactiveDeps(arena, scope, alloc, m.object, deps, seen);
            if (m.computed) try collectReactiveDeps(arena, scope, alloc, m.prop, deps, seen);
        },
        .unary_expr => |u| try collectReactiveDeps(arena, scope, alloc, u.argument, deps, seen),
        .binary_expr => |b| {
            try collectReactiveDeps(arena, scope, alloc, b.left, deps, seen);
            try collectReactiveDeps(arena, scope, alloc, b.right, deps, seen);
        },
        .cond_expr => |c| {
            try collectReactiveDeps(arena, scope, alloc, c.cond, deps, seen);
            try collectReactiveDeps(arena, scope, alloc, c.consequent, deps, seen);
            try collectReactiveDeps(arena, scope, alloc, c.alternate, deps, seen);
        },
        .template_lit => |t| {
            for (t.exprs) |e| try collectReactiveDeps(arena, scope, alloc, e, deps, seen);
        },
        .array_expr => |a| {
            for (a.elements) |el| if (el) |eid| try collectReactiveDeps(arena, scope, alloc, eid, deps, seen);
        },
        .spread_elem => |s| try collectReactiveDeps(arena, scope, alloc, s.argument, deps, seen),
        .object_expr => |o| {
            for (o.props) |p| switch (p) {
                .kv => |kv| {
                    if (kv.computed) try collectReactiveDeps(arena, scope, alloc, kv.key, deps, seen);
                    try collectReactiveDeps(arena, scope, alloc, kv.value, deps, seen);
                },
                .method => |m| try collectReactiveDeps(arena, scope, alloc, m.value, deps, seen),
                .shorthand => |sh| try collectReactiveDeps(arena, scope, alloc, sh, deps, seen),
                .spread => |sp| try collectReactiveDeps(arena, scope, alloc, sp, deps, seen),
            };
        },
        .call_expr => |c| {
            // Do not record `_jsx` / `React.createElement` callee itself as a dep.
            if (!isJsxCall(arena, c.callee)) {
                if (arena.get(c.callee).* == .member_expr) {
                    const m = arena.get(c.callee).member_expr;
                    try collectReactiveDeps(arena, scope, alloc, m.object, deps, seen);
                    if (m.computed) try collectReactiveDeps(arena, scope, alloc, m.prop, deps, seen);
                } else {
                    try collectReactiveDeps(arena, scope, alloc, c.callee, deps, seen);
                }
            }
            for (c.args) |arg| try collectReactiveDeps(arena, scope, alloc, arg.expr, deps, seen);
        },
        .arrow_fn => |a| {
            // Collect free reactive vars captured by the closure (skip its own params).
            var inner = Scope.init(alloc);
            defer inner.deinit();
            var it = scope.reactive_locals.keyIterator();
            while (it.next()) |k| try inner.reactive_locals.put(alloc, k.*, {});
            for (a.params) |p| removePatternNames(arena, &inner.reactive_locals, p);
            try collectReactiveDeps(arena, &inner, alloc, a.body, deps, seen);
        },
        .block => |b| {
            for (b.body) |stmt_id| {
                switch (arena.get(stmt_id).*) {
                    .expr_stmt => |e| try collectReactiveDeps(arena, scope, alloc, e.expr, deps, seen),
                    .return_stmt => |r| if (r.argument) |arg| try collectReactiveDeps(arena, scope, alloc, arg, deps, seen),
                    .var_decl => |vd| for (vd.declarators) |d| {
                        if (d.init) |init_id| try collectReactiveDeps(arena, scope, alloc, init_id, deps, seen);
                    },
                    else => {},
                }
            }
        },
        .jsx_element => |el| {
            for (el.opening.attrs) |attr| switch (attr) {
                .named => |na| if (na.value) |v| try collectReactiveDeps(arena, scope, alloc, v, deps, seen),
                .spread => |sp| try collectReactiveDeps(arena, scope, alloc, sp, deps, seen),
            };
            for (el.children) |ch| try collectReactiveDeps(arena, scope, alloc, ch, deps, seen);
        },
        .jsx_fragment => |f| {
            for (f.children) |ch| try collectReactiveDeps(arena, scope, alloc, ch, deps, seen);
        },
        .jsx_expr_container => |c| if (c.expr) |e| try collectReactiveDeps(arena, scope, alloc, e, deps, seen),
        else => {},
    }
}

fn removePatternNames(arena: *const ast.Arena, map: *std.StringHashMapUnmanaged(void), id: NodeId) void {
    switch (arena.get(id).*) {
        .ident => |x| _ = map.remove(x.name),
        .assign_pat => |p| removePatternNames(arena, map, p.left),
        .rest_elem => |r| removePatternNames(arena, map, r.argument),
        .object_pat => |op| {
            for (op.props) |prop| switch (prop) {
                .assign => |a| removePatternNames(arena, map, a.value orelse a.key),
                .rest => |r| removePatternNames(arena, map, r),
            };
            if (op.rest) |r| removePatternNames(arena, map, r);
        },
        .array_pat => |ap| {
            for (ap.elements) |el| if (el) |eid| removePatternNames(arena, map, eid);
            if (ap.rest) |r| removePatternNames(arena, map, r);
        },
        else => {},
    }
}

pub fn rootIdentName(arena: *const ast.Arena, id: NodeId) ?[]const u8 {
    return switch (arena.get(id).*) {
        .ident => |x| x.name,
        .member_expr => |m| rootIdentName(arena, m.object),
        else => null,
    };
}

fn memberPathKey(arena: *const ast.Arena, alloc: std.mem.Allocator, id: NodeId) ?[]const u8 {
    var parts = std.ArrayListUnmanaged([]const u8).empty;
    defer parts.deinit(alloc);
    var cur = id;
    while (true) {
        switch (arena.get(cur).*) {
            .ident => |x| {
                parts.append(alloc, x.name) catch return null;
                break;
            },
            .member_expr => |m| {
                if (m.computed or arena.get(m.prop).* != .ident) return null;
                parts.append(alloc, arena.get(m.prop).ident.name) catch return null;
                cur = m.object;
            },
            else => return null,
        }
    }
    var buf = std.ArrayListUnmanaged(u8).empty;
    var i = parts.items.len;
    while (i > 0) {
        i -= 1;
        if (buf.items.len > 0) buf.append(alloc, '.') catch return null;
        buf.appendSlice(alloc, parts.items[i]) catch return null;
    }
    return buf.toOwnedSlice(alloc) catch null;
}

fn isMutatingMethod(name: []const u8) bool {
    const methods = [_][]const u8{
        "push", "pop", "shift", "unshift", "splice", "sort", "reverse", "fill", "copyWithin",
        "set",  "add", "delete", "clear",
    };
    for (methods) |m| if (std.mem.eql(u8, name, m)) return true;
    return false;
}

fn isPureCallTarget(arena: *const ast.Arena, callee_id: NodeId) bool {
    if (isJsxCall(arena, callee_id)) return true;
    return switch (arena.get(callee_id).*) {
        .ident => |id| !isImpureGlobal(id.name),
        .member_expr => |m| {
            if (m.computed) return false;
            const prop = if (arena.get(m.prop).* == .ident) arena.get(m.prop).ident.name else return false;
            if (arena.get(m.object).* == .ident) {
                const obj = arena.get(m.object).ident.name;
                if (std.mem.eql(u8, obj, "console") or std.mem.eql(u8, obj, "crypto")) return false;
                if (std.mem.eql(u8, obj, "Math") and std.mem.eql(u8, prop, "random")) return false;
                if (std.mem.eql(u8, obj, "Date") and std.mem.eql(u8, prop, "now")) return false;
                if (std.mem.eql(u8, obj, "performance") and std.mem.eql(u8, prop, "now")) return false;
            }
            return isPureMethod(prop);
        },
        else => false,
    };
}

fn isImpureGlobal(name: []const u8) bool {
    const bad = [_][]const u8{ "fetch", "alert", "confirm", "prompt", "setTimeout", "setInterval", "requestAnimationFrame" };
    for (bad) |b| if (std.mem.eql(u8, name, b)) return true;
    return false;
}

fn isPureMethod(name: []const u8) bool {
    const good = [_][]const u8{
        "map",     "filter",      "reduce",   "reduceRight", "slice",   "concat",
        "join",    "flat",        "flatMap",  "find",        "findIndex", "some",
        "every",   "includes",    "indexOf",  "lastIndexOf", "toUpperCase", "toLowerCase",
        "trim",    "trimStart",   "trimEnd",  "split",       "replace", "replaceAll",
        "keys",    "values",      "entries",  "fromEntries", "stringify",
        "min",     "max",         "abs",      "floor",       "ceil",    "round",
        "isArray",
    };
    for (good) |g| if (std.mem.eql(u8, name, g)) return true;
    return false;
}
