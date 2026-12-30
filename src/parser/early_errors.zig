const std = @import("std");
const ast = @import("ast");
const token_mod = @import("lexer").token;
const NodeId = ast.NodeId;
const Span = ast.Span;

const DeclKind = enum {
    let_decl,
    const_decl,
    /// `e` of `catch (e)`, which `var e` can declare again.
    catch_param,
    class_decl,
    fn_decl,
    fn_special, // generator or async function
    var_decl,
    param,
};

const Scope = struct {
    is_fn_or_program: bool,
    is_strict: bool,
    in_async: bool = false,
    in_gen: bool = false,
    lexical: std.StringHashMapUnmanaged(DeclKind) = .empty,
    vars: std.StringHashMapUnmanaged(void) = .empty,

    fn deinit(self: *Scope, alloc: std.mem.Allocator) void {
        self.lexical.deinit(alloc);
        self.vars.deinit(alloc);
    }
};

pub const Error = struct {
    span: Span,
    message: []const u8,
};

const ArenaFlags = struct {
    has_fn: bool = false,
    has_class: bool = false,
    has_object: bool = false,
    has_super: bool = false,
    has_private: bool = false,
    has_new_target: bool = false,
    has_template: bool = false,
    has_tagged_template: bool = false,
    has_str_escape: bool = false,
    has_break_continue_or_label: bool = false,
    module_decl_count: u32 = 0,
};

fn scanArenaFlags(arena: *const ast.Arena) ArenaFlags {
    var flags = ArenaFlags{};
    for (arena.nodes.items) |n| {
        switch (n) {
            .fn_decl, .fn_expr, .arrow_fn => flags.has_fn = true,
            .class_decl, .class_expr => flags.has_class = true,
            .object_expr => flags.has_object = true,
            .new_target => flags.has_new_target = true,
            .template_lit => flags.has_template = true,
            .tagged_template => flags.has_tagged_template = true,
            .break_continue, .labeled_stmt => flags.has_break_continue_or_label = true,
            .import_decl, .export_decl => flags.module_decl_count += 1,
            .str_lit => |s| {
                if (!flags.has_str_escape and std.mem.indexOfScalar(u8, s.raw, '\\') != null) {
                    flags.has_str_escape = true;
                }
            },
            .ident => |id| {
                if (id.name.len > 0) {
                    if (id.name[0] == '#') {
                        flags.has_private = true;
                    } else if (!flags.has_super and id.name.len == 5 and std.mem.eql(u8, id.name, "super")) {
                        flags.has_super = true;
                    }
                }
            },
            else => {},
        }
    }
    return flags;
}

pub fn checkProgram(arena: *const ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) ?Error {
    const node = arena.get(program_id).*;
    if (node != .program) return null;
    const is_module = node.program.source_type == .module;
    const is_strict = is_module or stmtsHaveUseStrict(arena, node.program.body);
    var top_module_decls: u32 = 0;
    for (node.program.body) |sid| {
        switch (arena.get(sid).*) {
            .import_decl => |im| {
                if (!is_module) return .{ .span = im.span, .message = "Cannot use import statement outside a module" };
                top_module_decls += 1;
            },
            .export_decl => |ex| {
                if (!is_module) return .{ .span = ex.span, .message = "Cannot use export statement outside a module" };
                top_module_decls += 1;
            },
            else => {},
        }
    }

    var root = Scope{ .is_fn_or_program = true, .is_strict = is_strict };
    defer root.deinit(alloc);
    var scopes = std.ArrayListUnmanaged(*Scope).empty;
    defer scopes.deinit(alloc);
    scopes.append(alloc, &root) catch return null;

    if (checkStmtList(arena, alloc, node.program.body, &scopes, false)) |err| return err;

    const flags = scanArenaFlags(arena);
    if (flags.has_fn) {
        if (checkStrictNonSimpleParams(arena, alloc, is_strict)) |err| return err;
    }
    if (flags.has_class) {
        if (checkClasses(arena, alloc, is_module, is_strict)) |err| return err;
    }
    if (flags.has_object) {
        if (checkObjectAccessors(arena, alloc, is_strict)) |err| return err;
    }
    if (flags.has_super) {
        if (checkSuperUsage(arena, alloc, program_id)) |err| return err;
    }
    if (flags.has_private) {
        if (checkPrivateRefs(arena, alloc, program_id)) |err| return err;
    }
    if (flags.has_new_target) {
        if (checkNewTarget(arena, program_id, false)) |err| return err;
    }
    if (flags.has_template) {
        if (checkUntaggedTemplates(arena, alloc, flags.has_tagged_template)) |err| return err;
    }
    if (flags.has_str_escape) {
        if (checkStringEscapes(arena)) |err| return err;
    }
    if (flags.module_decl_count > top_module_decls) {
        if (checkNestedModuleDecls(arena, program_id, true)) |err| return err;
    }
    if (flags.has_break_continue_or_label) {
        if (checkBreakContinue(arena, alloc, program_id)) |err| return err;
    }
    if (top_module_decls > 0) {
        if (checkDuplicateExports(arena, alloc, node.program.body)) |err| return err;
    }
    if (!is_module) {
        for (node.program.body) |sid| {
            const sn = arena.get(sid).*;
            if (sn == .var_decl and sn.var_decl.is_await) {
                return .{ .span = sn.var_decl.span, .message = "'await using' is not allowed at the top level of a script" };
            }
        }
    } else if (top_module_decls > 0) {
        if (checkModuleLocalExports(arena, alloc, node.program.body)) |err| return err;
    }
    return null;
}

fn checkPrivateRefs(arena: *const ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) ?Error {
    var env = std.ArrayListUnmanaged(std.StringHashMapUnmanaged(void)).empty;
    defer {
        for (env.items) |*m| m.deinit(alloc);
        env.deinit(alloc);
    }
    return checkPrivateRefsNode(arena, alloc, program_id, &env);
}

fn privateEnvContains(env: *const std.ArrayListUnmanaged(std.StringHashMapUnmanaged(void)), name: []const u8) bool {
    var i = env.items.len;
    while (i > 0) {
        i -= 1;
        if (env.items[i].contains(name)) return true;
    }
    return false;
}

fn checkPrivateRefsNode(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    id: NodeId,
    env: *std.ArrayListUnmanaged(std.StringHashMapUnmanaged(void)),
) ?Error {
    switch (arena.get(id).*) {
        .program => |p| {
            for (p.body) |sid| if (checkPrivateRefsNode(arena, alloc, sid, env)) |err| return err;
        },
        .block => |b| {
            for (b.body) |sid| if (checkPrivateRefsNode(arena, alloc, sid, env)) |err| return err;
        },
        .expr_stmt => |e| return checkPrivateRefsNode(arena, alloc, e.expr, env),
        .return_stmt => |r| if (r.argument) |a| return checkPrivateRefsNode(arena, alloc, a, env),
        .throw_stmt => |t| return checkPrivateRefsNode(arena, alloc, t.argument, env),
        .if_stmt => |s| {
            if (checkPrivateRefsNode(arena, alloc, s.cond, env)) |err| return err;
            if (checkPrivateRefsNode(arena, alloc, s.consequent, env)) |err| return err;
            if (s.alternate) |a| return checkPrivateRefsNode(arena, alloc, a, env);
        },
        .while_stmt => |s| {
            if (checkPrivateRefsNode(arena, alloc, s.cond, env)) |err| return err;
            return checkPrivateRefsNode(arena, alloc, s.body, env);
        },
        .with_stmt => |s| {
            if (checkPrivateRefsNode(arena, alloc, s.object, env)) |err| return err;
            return checkPrivateRefsNode(arena, alloc, s.body, env);
        },
        .for_stmt => |s| {
            if (s.init) |i| if (checkPrivateRefsNode(arena, alloc, i, env)) |err| return err;
            if (s.cond) |c| if (checkPrivateRefsNode(arena, alloc, c, env)) |err| return err;
            if (s.update) |u| if (checkPrivateRefsNode(arena, alloc, u, env)) |err| return err;
            return checkPrivateRefsNode(arena, alloc, s.body, env);
        },
        .try_stmt => |t| {
            if (checkPrivateRefsNode(arena, alloc, t.block, env)) |err| return err;
            if (t.handler) |h| if (checkPrivateRefsNode(arena, alloc, h.body, env)) |err| return err;
            if (t.finalizer) |f| return checkPrivateRefsNode(arena, alloc, f, env);
        },
        .labeled_stmt => |l| return checkPrivateRefsNode(arena, alloc, l.body, env),
        .switch_stmt => |sw| {
            if (checkPrivateRefsNode(arena, alloc, sw.disc, env)) |err| return err;
            for (sw.cases) |c| {
                if (c.cond) |cond| if (checkPrivateRefsNode(arena, alloc, cond, env)) |err| return err;
                for (c.body) |sid| if (checkPrivateRefsNode(arena, alloc, sid, env)) |err| return err;
            }
        },
        .var_decl => |v| {
            for (v.declarators) |d| {
                if (d.init) |i| if (checkPrivateRefsNode(arena, alloc, i, env)) |err| return err;
            }
        },
        .export_decl => |e| switch (e.kind) {
            .decl => |d| return checkPrivateRefsNode(arena, alloc, d, env),
            .default_decl => |d| return checkPrivateRefsNode(arena, alloc, d, env),
            .default_expr => |d| return checkPrivateRefsNode(arena, alloc, d, env),
            else => {},
        },
        .fn_decl => |f| {
            for (f.param_defaults) |md| if (md) |d| if (checkPrivateRefsNode(arena, alloc, d, env)) |err| return err;
            return checkPrivateRefsNode(arena, alloc, f.body, env);
        },
        .fn_expr => |f| {
            for (f.param_defaults) |md| if (md) |d| if (checkPrivateRefsNode(arena, alloc, d, env)) |err| return err;
            return checkPrivateRefsNode(arena, alloc, f.body, env);
        },
        .arrow_fn => |a| {
            for (a.param_defaults) |md| if (md) |d| if (checkPrivateRefsNode(arena, alloc, d, env)) |err| return err;
            return checkPrivateRefsNode(arena, alloc, a.body, env);
        },
        .class_decl => |c| return checkPrivateRefsClass(arena, alloc, c.super_class, c.body, env),
        .class_expr => |c| return checkPrivateRefsClass(arena, alloc, c.super_class, c.body, env),
        .member_expr => |m| {
            if (!m.computed) {
                const pn = arena.get(m.prop).*;
                if (pn == .ident and pn.ident.name.len > 0 and pn.ident.name[0] == '#' and
                    std.mem.indexOfScalar(u8, pn.ident.name, '\\') == null)
                {
                    if (!privateEnvContains(env, pn.ident.name)) {
                        return .{ .span = pn.ident.span, .message = "Private field must be declared in an enclosing class" };
                    }
                }
            } else {
                if (checkPrivateRefsNode(arena, alloc, m.prop, env)) |err| return err;
            }
            return checkPrivateRefsNode(arena, alloc, m.object, env);
        },
        .call_expr => |c| {
            if (checkPrivateRefsNode(arena, alloc, c.callee, env)) |err| return err;
            for (c.args) |arg| if (checkPrivateRefsNode(arena, alloc, arg.expr, env)) |err| return err;
        },
        .new_expr => |n| {
            if (checkPrivateRefsNode(arena, alloc, n.callee, env)) |err| return err;
            for (n.args) |arg| if (checkPrivateRefsNode(arena, alloc, arg.expr, env)) |err| return err;
        },
        .binary_expr => |b| {
            if (b.op == .in) {
                const ln = arena.get(b.left).*;
                if (ln == .ident and ln.ident.name.len > 0 and ln.ident.name[0] == '#' and
                    std.mem.indexOfScalar(u8, ln.ident.name, '\\') == null)
                {
                    if (!privateEnvContains(env, ln.ident.name)) {
                        return .{ .span = ln.ident.span, .message = "Private field must be declared in an enclosing class" };
                    }
                }
            }
            if (checkPrivateRefsNode(arena, alloc, b.left, env)) |err| return err;
            return checkPrivateRefsNode(arena, alloc, b.right, env);
        },
        .unary_expr => |u| return checkPrivateRefsNode(arena, alloc, u.argument, env),
        .update_expr => |u| return checkPrivateRefsNode(arena, alloc, u.argument, env),
        .assign_expr => |a| {
            if (checkPrivateRefsNode(arena, alloc, a.left, env)) |err| return err;
            return checkPrivateRefsNode(arena, alloc, a.right, env);
        },
        .cond_expr => |c| {
            if (checkPrivateRefsNode(arena, alloc, c.cond, env)) |err| return err;
            if (checkPrivateRefsNode(arena, alloc, c.consequent, env)) |err| return err;
            return checkPrivateRefsNode(arena, alloc, c.alternate, env);
        },
        .array_expr => |a| {
            for (a.elements) |el| if (el) |eid| if (checkPrivateRefsNode(arena, alloc, eid, env)) |err| return err;
        },
        .object_expr => |o| {
            for (o.props) |p| switch (p) {
                .shorthand => |k| if (checkPrivateRefsNode(arena, alloc, k, env)) |err| return err,
                .kv => |kv| {
                    if (kv.computed) if (checkPrivateRefsNode(arena, alloc, kv.key, env)) |err| return err;
                    if (checkPrivateRefsNode(arena, alloc, kv.value, env)) |err| return err;
                },
                .spread => |v| if (checkPrivateRefsNode(arena, alloc, v, env)) |err| return err,
                .method => |m| {
                    if (m.computed) if (checkPrivateRefsNode(arena, alloc, m.key, env)) |err| return err;
                    if (checkPrivateRefsNode(arena, alloc, m.value, env)) |err| return err;
                },
            };
        },
        .seq_expr => |s| {
            for (s.exprs) |eid| if (checkPrivateRefsNode(arena, alloc, eid, env)) |err| return err;
        },
        .spread_elem => |s| return checkPrivateRefsNode(arena, alloc, s.argument, env),
        .await_expr => |a| return checkPrivateRefsNode(arena, alloc, a.argument, env),
        .yield_expr => |y| if (y.argument) |a| return checkPrivateRefsNode(arena, alloc, a, env),
        .template_lit => |t| {
            for (t.exprs) |eid| if (checkPrivateRefsNode(arena, alloc, eid, env)) |err| return err;
        },
        else => {},
    }
    return null;
}

fn checkPrivateRefsClass(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    super_class: ?NodeId,
    body: []const ast.ClassMember,
    env: *std.ArrayListUnmanaged(std.StringHashMapUnmanaged(void)),
) ?Error {
    // Heritage clause is evaluated in the OUTER private environment.
    if (super_class) |sc| {
        if (checkPrivateRefsNode(arena, alloc, sc, env)) |err| return err;
    }
    var declared = std.StringHashMapUnmanaged(void).empty;
    var has_escaped_private = false;
    for (body) |m| {
        if (m.kind == .static_block or m.is_computed) continue;
        const kn = arena.get(m.key).*;
        if (kn == .ident and kn.ident.name.len > 0 and kn.ident.name[0] == '#') {
            if (std.mem.indexOfScalar(u8, kn.ident.name, '\\') != null) {
                has_escaped_private = true;
            }
            declared.put(alloc, kn.ident.name, {}) catch {
                declared.deinit(alloc);
                return null;
            };
        }
    }
    if (has_escaped_private) {
        declared.deinit(alloc);
        return null;
    }
    env.append(alloc, declared) catch {
        declared.deinit(alloc);
        return null;
    };
    defer {
        var popped = env.pop().?;
        popped.deinit(alloc);
    }
    for (body) |m| {
        if (m.is_computed) {
            if (checkPrivateRefsNode(arena, alloc, m.key, env)) |err| return err;
        }
        if (m.value) |v| {
            if (checkPrivateRefsNode(arena, alloc, v, env)) |err| return err;
        }
    }
    return null;
}

fn checkSuperUsage(arena: *const ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) ?Error {
    // Track nodes that legally own `super.prop` / `super()` so we can check all others in O(N).
    var method_nodes = std.AutoHashMapUnmanaged(u32, void).empty;
    defer method_nodes.deinit(alloc);
    var derived_ctors = std.AutoHashMapUnmanaged(u32, void).empty;
    defer derived_ctors.deinit(alloc);

    for (arena.nodes.items) |n| {
        switch (n) {
            .class_decl => |c| {
                const has_super = c.super_class != null;
                for (c.body) |m| {
                    if (m.kind == .method or m.kind == .getter or m.kind == .setter or m.kind == .constructor) {
                        if (m.value) |vid| {
                            method_nodes.put(alloc, vid, {}) catch return null;
                            if (m.kind == .constructor and has_super) {
                                derived_ctors.put(alloc, vid, {}) catch return null;
                            }
                        }
                    } else if (m.kind == .static_block) {
                        if (m.value) |vid| method_nodes.put(alloc, vid, {}) catch return null;
                    }
                }
            },
            .class_expr => |c| {
                const has_super = c.super_class != null;
                for (c.body) |m| {
                    if (m.kind == .method or m.kind == .getter or m.kind == .setter or m.kind == .constructor) {
                        if (m.value) |vid| {
                            method_nodes.put(alloc, vid, {}) catch return null;
                            if (m.kind == .constructor and has_super) {
                                derived_ctors.put(alloc, vid, {}) catch return null;
                            }
                        }
                    } else if (m.kind == .static_block) {
                        if (m.value) |vid| method_nodes.put(alloc, vid, {}) catch return null;
                    }
                }
            },
            .object_expr => |o| {
                for (o.props) |p| switch (p) {
                    .method => |m| method_nodes.put(alloc, m.value, {}) catch return null,
                    else => {},
                };
            },
            else => {},
        }
    }

    return checkSuperNode(arena, program_id, &method_nodes, &derived_ctors, false, false);
}

fn checkSuperNode(
    arena: *const ast.Arena,
    id: NodeId,
    method_nodes: *const std.AutoHashMapUnmanaged(u32, void),
    derived_ctors: *const std.AutoHashMapUnmanaged(u32, void),
    allow_super_prop: bool,
    allow_super_call: bool,
) ?Error {
    switch (arena.get(id).*) {
        .program => |p| {
            for (p.body) |sid| {
                if (checkSuperNode(arena, sid, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            }
        },
        .block => |b| {
            for (b.body) |sid| {
                if (checkSuperNode(arena, sid, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            }
        },
        .expr_stmt => |e| return checkSuperNode(arena, e.expr, method_nodes, derived_ctors, allow_super_prop, allow_super_call),
        .return_stmt => |r| if (r.argument) |a| return checkSuperNode(arena, a, method_nodes, derived_ctors, allow_super_prop, allow_super_call),
        .throw_stmt => |t| return checkSuperNode(arena, t.argument, method_nodes, derived_ctors, allow_super_prop, allow_super_call),
        .if_stmt => |s| {
            if (checkSuperNode(arena, s.cond, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            if (checkSuperNode(arena, s.consequent, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            if (s.alternate) |a| return checkSuperNode(arena, a, method_nodes, derived_ctors, allow_super_prop, allow_super_call);
        },
        .while_stmt => |s| {
            if (checkSuperNode(arena, s.cond, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            return checkSuperNode(arena, s.body, method_nodes, derived_ctors, allow_super_prop, allow_super_call);
        },
        .with_stmt => |s| {
            if (checkSuperNode(arena, s.object, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            return checkSuperNode(arena, s.body, method_nodes, derived_ctors, allow_super_prop, allow_super_call);
        },
        .for_stmt => |s| {
            if (s.init) |i| if (checkSuperNode(arena, i, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            if (s.cond) |c| if (checkSuperNode(arena, c, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            if (s.update) |u| if (checkSuperNode(arena, u, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            return checkSuperNode(arena, s.body, method_nodes, derived_ctors, allow_super_prop, allow_super_call);
        },
        .try_stmt => |t| {
            if (checkSuperNode(arena, t.block, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            if (t.handler) |h| if (checkSuperNode(arena, h.body, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            if (t.finalizer) |f| return checkSuperNode(arena, f, method_nodes, derived_ctors, allow_super_prop, allow_super_call);
        },
        .labeled_stmt => |l| return checkSuperNode(arena, l.body, method_nodes, derived_ctors, allow_super_prop, allow_super_call),
        .switch_stmt => |sw| {
            if (checkSuperNode(arena, sw.disc, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            for (sw.cases) |c| {
                if (c.cond) |cond| if (checkSuperNode(arena, cond, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
                for (c.body) |sid| if (checkSuperNode(arena, sid, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            }
        },
        .var_decl => |v| {
            for (v.declarators) |d| {
                if (d.init) |i| if (checkSuperNode(arena, i, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            }
        },
        .export_decl => |e| switch (e.kind) {
            .decl => |d| return checkSuperNode(arena, d, method_nodes, derived_ctors, allow_super_prop, allow_super_call),
            .default_decl => |d| return checkSuperNode(arena, d, method_nodes, derived_ctors, allow_super_prop, allow_super_call),
            .default_expr => |d| return checkSuperNode(arena, d, method_nodes, derived_ctors, allow_super_prop, allow_super_call),
            else => {},
        },
        .fn_decl => |f| {
            // Regular function declaration always resets `super` permissions.
            for (f.params) |p| if (checkSuperNode(arena, p, method_nodes, derived_ctors, false, false)) |err| return err;
            for (f.param_defaults) |md| if (md) |d| if (checkSuperNode(arena, d, method_nodes, derived_ctors, false, false)) |err| return err;
            return checkSuperNode(arena, f.body, method_nodes, derived_ctors, false, false);
        },
        .fn_expr => |f| {
            const is_method = method_nodes.contains(id);
            const is_derived_ctor = derived_ctors.contains(id);
            const sp = is_method;
            const sc = is_derived_ctor;
            for (f.params) |p| if (checkSuperNode(arena, p, method_nodes, derived_ctors, sp, sc)) |err| return err;
            for (f.param_defaults) |md| if (md) |d| if (checkSuperNode(arena, d, method_nodes, derived_ctors, sp, sc)) |err| return err;
            return checkSuperNode(arena, f.body, method_nodes, derived_ctors, sp, sc);
        },
        .arrow_fn => |a| {
            // Arrow functions inherit `super` permissions from enclosing scope.
            for (a.params) |p| if (checkSuperNode(arena, p, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            for (a.param_defaults) |md| if (md) |d| if (checkSuperNode(arena, d, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            return checkSuperNode(arena, a.body, method_nodes, derived_ctors, allow_super_prop, allow_super_call);
        },
        .class_decl => |c| {
            if (c.super_class) |sc| if (checkSuperNode(arena, sc, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            for (c.body) |m| {
                if (m.is_computed) if (checkSuperNode(arena, m.key, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
                if (m.value) |v| {
                    const allow_sp = m.kind == .field or m.kind == .auto_accessor or m.kind == .static_block;
                    if (checkSuperNode(arena, v, method_nodes, derived_ctors, allow_sp, false)) |err| return err;
                }
            }
        },
        .class_expr => |c| {
            if (c.super_class) |sc| if (checkSuperNode(arena, sc, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            for (c.body) |m| {
                if (m.is_computed) if (checkSuperNode(arena, m.key, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
                if (m.value) |v| {
                    const allow_sp = m.kind == .field or m.kind == .auto_accessor or m.kind == .static_block;
                    if (checkSuperNode(arena, v, method_nodes, derived_ctors, allow_sp, false)) |err| return err;
                }
            }
        },
        .object_expr => |o| {
            for (o.props) |p| switch (p) {
                .shorthand => |k| if (checkSuperNode(arena, k, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err,
                .kv => |kv| {
                    if (kv.computed) if (checkSuperNode(arena, kv.key, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
                    if (checkSuperNode(arena, kv.value, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
                },
                .spread => |v| if (checkSuperNode(arena, v, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err,
                .method => |m| {
                    if (m.computed) if (checkSuperNode(arena, m.key, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
                    if (checkSuperNode(arena, m.value, method_nodes, derived_ctors, true, false)) |err| return err;
                },
            };
        },
        .call_expr => |c| {
            const callee = arena.get(c.callee).*;
            if (callee == .ident and std.mem.eql(u8, callee.ident.name, "super")) {
                if (!allow_super_call) {
                    return .{ .span = c.span, .message = "'super' call unexpected here" };
                }
            } else if (checkSuperNode(arena, c.callee, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            for (c.args) |arg| {
                if (checkSuperNode(arena, arg.expr, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            }
        },
        .member_expr => |m| {
            const obj = arena.get(m.object).*;
            if (obj == .ident and std.mem.eql(u8, obj.ident.name, "super")) {
                if (!allow_super_prop) {
                    return .{ .span = m.span, .message = "'super' keyword unexpected here" };
                }
                if (!m.computed) {
                    const pn = arena.get(m.prop).*;
                    if (pn == .ident and pn.ident.name.len > 0 and pn.ident.name[0] == '#') {
                        return .{ .span = pn.ident.span, .message = "Private fields cannot be accessed on 'super'" };
                    }
                }
            } else if (checkSuperNode(arena, m.object, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            if (m.computed) return checkSuperNode(arena, m.prop, method_nodes, derived_ctors, allow_super_prop, allow_super_call);
        },
        .binary_expr => |b| {
            if (checkSuperNode(arena, b.left, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            return checkSuperNode(arena, b.right, method_nodes, derived_ctors, allow_super_prop, allow_super_call);
        },
        .unary_expr => |u| return checkSuperNode(arena, u.argument, method_nodes, derived_ctors, allow_super_prop, allow_super_call),
        .update_expr => |u| return checkSuperNode(arena, u.argument, method_nodes, derived_ctors, allow_super_prop, allow_super_call),
        .assign_expr => |a| {
            if (checkSuperNode(arena, a.left, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            return checkSuperNode(arena, a.right, method_nodes, derived_ctors, allow_super_prop, allow_super_call);
        },
        .cond_expr => |c| {
            if (checkSuperNode(arena, c.cond, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            if (checkSuperNode(arena, c.consequent, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            return checkSuperNode(arena, c.alternate, method_nodes, derived_ctors, allow_super_prop, allow_super_call);
        },
        .array_expr => |a| {
            for (a.elements) |el| if (el) |eid| if (checkSuperNode(arena, eid, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
        },
        .seq_expr => |s| {
            for (s.exprs) |eid| if (checkSuperNode(arena, eid, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
        },
        .spread_elem => |s| return checkSuperNode(arena, s.argument, method_nodes, derived_ctors, allow_super_prop, allow_super_call),
        .await_expr => |a| return checkSuperNode(arena, a.argument, method_nodes, derived_ctors, allow_super_prop, allow_super_call),
        .yield_expr => |y| if (y.argument) |a| return checkSuperNode(arena, a, method_nodes, derived_ctors, allow_super_prop, allow_super_call),
        .template_lit => |t| {
            for (t.exprs) |eid| if (checkSuperNode(arena, eid, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
        },
        .new_expr => |n| {
            if (checkSuperNode(arena, n.callee, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
            for (n.args) |arg| if (checkSuperNode(arena, arg.expr, method_nodes, derived_ctors, allow_super_prop, allow_super_call)) |err| return err;
        },
        else => {},
    }
    return null;
}

fn checkClasses(arena: *const ast.Arena, alloc: std.mem.Allocator, is_module: bool, root_strict: bool) ?Error {
    for (arena.nodes.items) |n| {
        const class_id_opt: ?NodeId = switch (n) {
            .class_decl => |c| c.id,
            .class_expr => |c| c.id,
            else => continue,
        };
        const body: []const ast.ClassMember = switch (n) {
            .class_decl => |c| c.body,
            .class_expr => |c| c.body,
            else => unreachable,
        };
        if (class_id_opt) |cid| {
            if (arena.get(cid).* == .ident) {
                const ident = arena.get(cid).ident;
                if (checkStrictBindingName(ident.name, ident.span)) |err| return err;
                if (is_module) {
                    var buf: [32]u8 = undefined;
                    const name = token_mod.decodeEscapedIdent(ident.name, &buf) orelse ident.name;
                    if (std.mem.eql(u8, name, "await")) {
                        return .{ .span = ident.span, .message = "Cannot use 'await' as a class name in a module" };
                    }
                }
            }
        }
        if (checkClassPrivateMembers(arena, alloc, body)) |err| return err;
        var has_ctor = false;
        for (body) |m| {
            if (m.kind == .constructor) {
                if (has_ctor) {
                    return .{ .span = m.span, .message = "A class may only have one constructor" };
                }
                has_ctor = true;
            }
            if (!m.is_computed and m.kind != .static_block) {
                const kn = arena.get(m.key).*;
                const key_name: ?[]const u8 = switch (kn) {
                    .ident => |id| id.name,
                    .str_lit => |s| s.value,
                    else => null,
                };
                const key_span: Span = kn.span();
                if (key_name) |kname| {
                    if (m.is_static and std.mem.eql(u8, kname, "prototype")) {
                        return .{ .span = key_span, .message = "Classes may not have a static property named 'prototype'" };
                    }
                    if ((m.kind == .field or m.kind == .auto_accessor) and std.mem.eql(u8, kname, "constructor")) {
                        return .{ .span = key_span, .message = "Classes may not have a field named 'constructor'" };
                    }
                    if (!m.is_static and (m.kind == .getter or m.kind == .setter) and std.mem.eql(u8, kname, "constructor")) {
                        return .{ .span = key_span, .message = "Class constructor may not be an accessor" };
                    }
                    if (!m.is_static and (m.kind == .method or m.kind == .constructor) and std.mem.eql(u8, kname, "constructor")) {
                        if (m.value) |vid| {
                            if (arena.get(vid).* == .fn_expr) {
                                const f = arena.get(vid).fn_expr;
                                if (f.is_generator or f.is_async) {
                                    return .{ .span = key_span, .message = "Class constructor may not be a generator or async method" };
                                }
                            }
                        }
                    }
                }
            }
            if (m.kind == .getter or m.kind == .setter) {
                if (m.value) |vid| {
                    if (arena.get(vid).* == .fn_expr) {
                        const f = arena.get(vid).fn_expr;
                        if (m.kind == .getter and f.params.len != 0) {
                            return .{ .span = m.span, .message = "Getter must not have any formal parameters" };
                        }
                        if (m.kind == .setter) {
                            if (f.params.len != 1 or arena.get(f.params[0]).* == .rest_elem) {
                                return .{ .span = m.span, .message = "Setter must have exactly one formal parameter" };
                            }
                        }
                    }
                }
            }
            if (m.kind == .field or m.kind == .auto_accessor or m.kind == .static_block) {
                if (m.value) |vid| {
                    if (checkFieldInitNoArgumentsOrSuperCall(arena, vid)) |err| return err;
                }
            } else if (!root_strict) {
                if (m.value) |vid| {
                    if (arena.get(vid).* == .fn_expr) {
                        const f = arena.get(vid).fn_expr;
                        if (checkDuplicateParams(arena, alloc, f.params)) |err| return err;
                        for (f.params) |pid| {
                            if (checkStrictBindingPat(arena, pid)) |err| return err;
                            if (checkContextBindingPat(arena, pid, f.is_async, f.is_generator)) |err| return err;
                        }
                        for (f.param_defaults) |md| {
                            if (md) |d| {
                                if (checkParamNoYieldAwait(arena, d, f.is_generator, f.is_async)) |err| return err;
                            }
                        }
                        if (checkFunctionBody(arena, alloc, f.params, f.body, true, f.is_async, f.is_generator)) |err| return err;
                    }
                }
            }
        }
    }
    return null;
}

fn containsAsPattern(arena: *const ast.Arena, root: NodeId, target: NodeId) bool {
    if (root == target) return true;
    return switch (arena.get(root).*) {
        .array_expr => |a| blk: {
            for (a.elements) |el| {
                if (el) |x| if (containsAsPattern(arena, x, target)) break :blk true;
            }
            break :blk false;
        },
        .object_expr => |o| blk: {
            for (o.props) |p| switch (p) {
                .kv => |kv| if (containsAsPattern(arena, kv.value, target)) break :blk true,
                .spread => |s| if (containsAsPattern(arena, s, target)) break :blk true,
                else => {},
            };
            break :blk false;
        },
        .spread_elem => |s| containsAsPattern(arena, s.argument, target),
        .assign_expr => |a| a.op == .eq and containsAsPattern(arena, a.left, target),
        else => false,
    };
}

/// Scans every node, so only call it once a duplicate `__proto__` has been found.
fn isAssignTarget(arena: *const ast.Arena, id: NodeId) bool {
    for (arena.nodes.items) |n| {
        switch (n) {
            .assign_expr => |a| if (a.op == .eq and containsAsPattern(arena, a.left, id)) return true,
            .for_stmt => |f| if (f.kind != .plain) {
                if (f.init) |init_id| if (containsAsPattern(arena, init_id, id)) return true;
            },
            else => {},
        }
    }
    return false;
}

fn checkObjectAccessors(arena: *const ast.Arena, alloc: std.mem.Allocator, root_strict: bool) ?Error {
    for (arena.nodes.items, 0..) |n, idx| {
        if (n != .object_expr) continue;
        var has_proto_kv = false;
        for (n.object_expr.props) |p| switch (p) {
            .kv => |kv| {
                if (!kv.computed) {
                    const kn = arena.get(kv.key).*;
                    const is_proto = switch (kn) {
                        .ident => |id| std.mem.eql(u8, id.name, "__proto__"),
                        .str_lit => |s| std.mem.eql(u8, s.value, "__proto__"),
                        else => false,
                    };
                    if (is_proto) {
                        if (has_proto_kv and !isAssignTarget(arena, @intCast(idx))) {
                            return .{ .span = kn.span(), .message = "Duplicate __proto__ fields are not allowed in object literals" };
                        }
                        has_proto_kv = true;
                    }
                }
            },
            .method => |m| {
                const fn_node = arena.get(m.value).*;
                if (fn_node != .fn_expr) continue;
                const f = fn_node.fn_expr;
                if (m.kind == .getter and f.params.len != 0) {
                    return .{ .span = f.span, .message = "Getter must not have any formal parameters" };
                }
                if (m.kind == .setter) {
                    if (f.params.len != 1 or arena.get(f.params[0]).* == .rest_elem) {
                        return .{ .span = f.span, .message = "Setter must have exactly one formal parameter" };
                    }
                }
                // Strict methods were already validated by checkStrictNonSimpleParams.
                if (!root_strict and !bodyHasUseStrict(arena, f.body)) {
                    if (checkDuplicateParams(arena, alloc, f.params)) |err| return err;
                }
            },
            else => {},
        };
    }
    return null;
}

fn checkNewTarget(arena: *const ast.Arena, id: NodeId, allow: bool) ?Error {
    switch (arena.get(id).*) {
        .new_target => |nt| if (!allow) return .{ .span = nt.span, .message = "new.target expression is not allowed here" },
        .program => |p| for (p.body) |sid| if (checkNewTarget(arena, sid, false)) |err| return err,
        .block => |b| for (b.body) |sid| if (checkNewTarget(arena, sid, allow)) |err| return err,
        .expr_stmt => |e| return checkNewTarget(arena, e.expr, allow),
        .return_stmt => |r| if (r.argument) |a| return checkNewTarget(arena, a, allow),
        .throw_stmt => |t| return checkNewTarget(arena, t.argument, allow),
        .if_stmt => |s| {
            if (checkNewTarget(arena, s.cond, allow)) |err| return err;
            if (checkNewTarget(arena, s.consequent, allow)) |err| return err;
            if (s.alternate) |a| return checkNewTarget(arena, a, allow);
        },
        .while_stmt => |s| {
            if (checkNewTarget(arena, s.cond, allow)) |err| return err;
            return checkNewTarget(arena, s.body, allow);
        },
        .with_stmt => |s| {
            if (checkNewTarget(arena, s.object, allow)) |err| return err;
            return checkNewTarget(arena, s.body, allow);
        },
        .for_stmt => |s| {
            if (s.init) |i| if (checkNewTarget(arena, i, allow)) |err| return err;
            if (s.cond) |c| if (checkNewTarget(arena, c, allow)) |err| return err;
            if (s.update) |u| if (checkNewTarget(arena, u, allow)) |err| return err;
            return checkNewTarget(arena, s.body, allow);
        },
        .try_stmt => |t| {
            if (checkNewTarget(arena, t.block, allow)) |err| return err;
            if (t.handler) |h| if (checkNewTarget(arena, h.body, allow)) |err| return err;
            if (t.finalizer) |f| return checkNewTarget(arena, f, allow);
        },
        .labeled_stmt => |l| return checkNewTarget(arena, l.body, allow),
        .switch_stmt => |sw| {
            if (checkNewTarget(arena, sw.disc, allow)) |err| return err;
            for (sw.cases) |c| {
                if (c.cond) |cond| if (checkNewTarget(arena, cond, allow)) |err| return err;
                for (c.body) |sid| if (checkNewTarget(arena, sid, allow)) |err| return err;
            }
        },
        .var_decl => |v| for (v.declarators) |d| if (d.init) |i| if (checkNewTarget(arena, i, allow)) |err| return err,
        .export_decl => |e| switch (e.kind) {
            .decl => |d| return checkNewTarget(arena, d, allow),
            .default_decl => |d| return checkNewTarget(arena, d, allow),
            .default_expr => |d| return checkNewTarget(arena, d, allow),
            else => {},
        },
        .fn_decl, .fn_expr => return null, // creates new function scope where new.target is valid
        .arrow_fn => |a| {
            for (a.param_defaults) |md| if (md) |d| if (checkNewTarget(arena, d, allow)) |err| return err;
            return checkNewTarget(arena, a.body, allow);
        },
        .class_decl => |c| {
            if (c.super_class) |sc| if (checkNewTarget(arena, sc, allow)) |err| return err;
            for (c.body) |m| if (m.is_computed) if (checkNewTarget(arena, m.key, allow)) |err| return err;
        },
        .class_expr => |c| {
            if (c.super_class) |sc| if (checkNewTarget(arena, sc, allow)) |err| return err;
            for (c.body) |m| if (m.is_computed) if (checkNewTarget(arena, m.key, allow)) |err| return err;
        },
        .call_expr => |c| {
            if (checkNewTarget(arena, c.callee, allow)) |err| return err;
            for (c.args) |arg| if (checkNewTarget(arena, arg.expr, allow)) |err| return err;
        },
        .new_expr => |n| {
            if (checkNewTarget(arena, n.callee, allow)) |err| return err;
            for (n.args) |arg| if (checkNewTarget(arena, arg.expr, allow)) |err| return err;
        },
        .member_expr => |m| {
            if (checkNewTarget(arena, m.object, allow)) |err| return err;
            if (m.computed) return checkNewTarget(arena, m.prop, allow);
        },
        .binary_expr => |b| {
            if (checkNewTarget(arena, b.left, allow)) |err| return err;
            return checkNewTarget(arena, b.right, allow);
        },
        .unary_expr => |u| return checkNewTarget(arena, u.argument, allow),
        .update_expr => |u| return checkNewTarget(arena, u.argument, allow),
        .assign_expr => |a| {
            if (checkNewTarget(arena, a.left, allow)) |err| return err;
            return checkNewTarget(arena, a.right, allow);
        },
        .cond_expr => |c| {
            if (checkNewTarget(arena, c.cond, allow)) |err| return err;
            if (checkNewTarget(arena, c.consequent, allow)) |err| return err;
            return checkNewTarget(arena, c.alternate, allow);
        },
        .array_expr => |a| for (a.elements) |el| if (el) |eid| if (checkNewTarget(arena, eid, allow)) |err| return err,
        .object_expr => |o| for (o.props) |p| switch (p) {
            .shorthand => |k| if (checkNewTarget(arena, k, allow)) |err| return err,
            .kv => |kv| {
                if (kv.computed) if (checkNewTarget(arena, kv.key, allow)) |err| return err;
                if (checkNewTarget(arena, kv.value, allow)) |err| return err;
            },
            .spread => |v| if (checkNewTarget(arena, v, allow)) |err| return err,
            .method => |m| if (m.computed) if (checkNewTarget(arena, m.key, allow)) |err| return err,
        },
        .seq_expr => |s| for (s.exprs) |eid| if (checkNewTarget(arena, eid, allow)) |err| return err,
        .spread_elem => |s| return checkNewTarget(arena, s.argument, allow),
        .await_expr => |a| return checkNewTarget(arena, a.argument, allow),
        .yield_expr => |y| if (y.argument) |a| return checkNewTarget(arena, a, allow),
        .template_lit => |t| for (t.exprs) |eid| if (checkNewTarget(arena, eid, allow)) |err| return err,
        else => {},
    }
    return null;
}

fn checkFieldInitNoArgumentsOrSuperCall(arena: *const ast.Arena, id: NodeId) ?Error {
    switch (arena.get(id).*) {
        .ident => |ident| {
            var buf: [32]u8 = undefined;
            const name = token_mod.decodeEscapedIdent(ident.name, &buf) orelse ident.name;
            if (std.mem.eql(u8, name, "arguments")) {
                return .{ .span = ident.span, .message = "'arguments' is not allowed in class field initializer" };
            }
        },
        .fn_expr, .class_expr, .fn_decl, .class_decl => return null, // creates new scope
        .arrow_fn => |a| {
            for (a.params) |pid| {
                if (checkFieldInitNoArgumentsOrSuperCall(arena, pid)) |err| return err;
            }
            for (a.param_defaults) |md| {
                if (md) |did| {
                    if (checkFieldInitNoArgumentsOrSuperCall(arena, did)) |err| return err;
                }
            }
            return checkFieldInitNoArgumentsOrSuperCall(arena, a.body);
        },
        .block => |b| {
            for (b.body) |sid| {
                if (checkFieldInitNoArgumentsOrSuperCall(arena, sid)) |err| return err;
            }
        },
        .expr_stmt => |e| return checkFieldInitNoArgumentsOrSuperCall(arena, e.expr),
        .return_stmt => |r| if (r.argument) |arg| return checkFieldInitNoArgumentsOrSuperCall(arena, arg),
        .binary_expr => |b| {
            if (checkFieldInitNoArgumentsOrSuperCall(arena, b.left)) |err| return err;
            return checkFieldInitNoArgumentsOrSuperCall(arena, b.right);
        },
        .unary_expr => |u| return checkFieldInitNoArgumentsOrSuperCall(arena, u.argument),
        .update_expr => |u| return checkFieldInitNoArgumentsOrSuperCall(arena, u.argument),
        .assign_expr => |a| {
            if (checkFieldInitNoArgumentsOrSuperCall(arena, a.left)) |err| return err;
            return checkFieldInitNoArgumentsOrSuperCall(arena, a.right);
        },
        .cond_expr => |c| {
            if (checkFieldInitNoArgumentsOrSuperCall(arena, c.cond)) |err| return err;
            if (checkFieldInitNoArgumentsOrSuperCall(arena, c.consequent)) |err| return err;
            return checkFieldInitNoArgumentsOrSuperCall(arena, c.alternate);
        },
        .call_expr => |c| {
            const callee = arena.get(c.callee).*;
            if (callee == .ident and std.mem.eql(u8, callee.ident.name, "super")) {
                return .{ .span = c.span, .message = "'super()' is not allowed in class field initializer" };
            }
            if (checkFieldInitNoArgumentsOrSuperCall(arena, c.callee)) |err| return err;
            for (c.args) |arg| {
                if (checkFieldInitNoArgumentsOrSuperCall(arena, arg.expr)) |err| return err;
            }
        },
        .member_expr => |m| {
            if (checkFieldInitNoArgumentsOrSuperCall(arena, m.object)) |err| return err;
            if (m.computed) return checkFieldInitNoArgumentsOrSuperCall(arena, m.prop);
        },
        .array_expr => |a| {
            for (a.elements) |el| {
                if (el) |eid| {
                    if (checkFieldInitNoArgumentsOrSuperCall(arena, eid)) |err| return err;
                }
            }
        },
        .object_expr => |o| {
            for (o.props) |p| switch (p) {
                .shorthand => |k| if (checkFieldInitNoArgumentsOrSuperCall(arena, k)) |err| return err,
                .kv => |kv| {
                    if (kv.computed) {
                        if (checkFieldInitNoArgumentsOrSuperCall(arena, kv.key)) |err| return err;
                    }
                    if (checkFieldInitNoArgumentsOrSuperCall(arena, kv.value)) |err| return err;
                },
                .spread => |v| if (checkFieldInitNoArgumentsOrSuperCall(arena, v)) |err| return err,
                .method => {},
            };
        },
        .template_lit => |t| {
            for (t.exprs) |eid| {
                if (checkFieldInitNoArgumentsOrSuperCall(arena, eid)) |err| return err;
            }
        },
        .new_expr => |n| {
            if (checkFieldInitNoArgumentsOrSuperCall(arena, n.callee)) |err| return err;
            for (n.args) |arg| {
                if (checkFieldInitNoArgumentsOrSuperCall(arena, arg.expr)) |err| return err;
            }
        },
        .await_expr => |a| return checkFieldInitNoArgumentsOrSuperCall(arena, a.argument),
        .yield_expr => |y| if (y.argument) |a| return checkFieldInitNoArgumentsOrSuperCall(arena, a),
        .spread_elem => |s| return checkFieldInitNoArgumentsOrSuperCall(arena, s.argument),
        .seq_expr => |s| {
            for (s.exprs) |eid| {
                if (checkFieldInitNoArgumentsOrSuperCall(arena, eid)) |err| return err;
            }
        },
        else => {},
    }
    return null;
}

const PrivateSlot = packed struct(u8) {
    has_getter: bool = false,
    has_setter: bool = false,
    has_other: bool = false,
    is_static: bool = false,
    _pad: u4 = 0,
};

fn checkClassPrivateMembers(arena: *const ast.Arena, alloc: std.mem.Allocator, body: []const ast.ClassMember) ?Error {
    var seen = std.StringHashMapUnmanaged(PrivateSlot).empty;
    defer seen.deinit(alloc);

    for (body) |m| {
        if (m.kind == .static_block) continue;
        if (m.is_computed) continue;
        const kn = arena.get(m.key).*;
        if (kn != .ident) continue;
        const name = kn.ident.name;
        if (name.len == 0 or name[0] != '#') continue;
        if (std.mem.eql(u8, name, "#constructor")) {
            return .{ .span = kn.ident.span, .message = "Classes may not have a private element named '#constructor'" };
        }

        if (seen.get(name)) |prev| {
            if (prev.is_static != m.is_static) {
                return .{ .span = kn.ident.span, .message = "Private identifier has already been declared" };
            }
            var slot = prev;
            switch (m.kind) {
                .getter => {
                    if (slot.has_getter or slot.has_other) {
                        return .{ .span = kn.ident.span, .message = "Private identifier has already been declared" };
                    }
                    slot.has_getter = true;
                },
                .setter => {
                    if (slot.has_setter or slot.has_other) {
                        return .{ .span = kn.ident.span, .message = "Private identifier has already been declared" };
                    }
                    slot.has_setter = true;
                },
                else => {
                    return .{ .span = kn.ident.span, .message = "Private identifier has already been declared" };
                },
            }
            seen.put(alloc, name, slot) catch return null;
        } else {
            const slot = PrivateSlot{
                .has_getter = m.kind == .getter,
                .has_setter = m.kind == .setter,
                .has_other = m.kind != .getter and m.kind != .setter,
                .is_static = m.is_static,
            };
            seen.put(alloc, name, slot) catch return null;
        }
    }
    return null;
}

fn checkParamNoYieldAwait(arena: *const ast.Arena, id: NodeId, forbid_yield: bool, forbid_await: bool) ?Error {
    if (!forbid_yield and !forbid_await) return null;
    switch (arena.get(id).*) {
        .yield_expr => |y| if (forbid_yield) return .{ .span = y.span, .message = "Yield expression not allowed in formal parameter" },
        .await_expr => |a| if (forbid_await) return .{ .span = a.span, .message = "Await expression not allowed in formal parameter" },
        .fn_decl, .fn_expr, .arrow_fn, .class_decl, .class_expr => return null,
        .binary_expr => |b| {
            if (checkParamNoYieldAwait(arena, b.left, forbid_yield, forbid_await)) |err| return err;
            return checkParamNoYieldAwait(arena, b.right, forbid_yield, forbid_await);
        },
        .unary_expr => |u| return checkParamNoYieldAwait(arena, u.argument, forbid_yield, forbid_await),
        .assign_expr => |a| {
            if (checkParamNoYieldAwait(arena, a.left, forbid_yield, forbid_await)) |err| return err;
            return checkParamNoYieldAwait(arena, a.right, forbid_yield, forbid_await);
        },
        .cond_expr => |c| {
            if (checkParamNoYieldAwait(arena, c.cond, forbid_yield, forbid_await)) |err| return err;
            if (checkParamNoYieldAwait(arena, c.consequent, forbid_yield, forbid_await)) |err| return err;
            return checkParamNoYieldAwait(arena, c.alternate, forbid_yield, forbid_await);
        },
        .call_expr => |c| {
            if (checkParamNoYieldAwait(arena, c.callee, forbid_yield, forbid_await)) |err| return err;
            for (c.args) |arg| if (checkParamNoYieldAwait(arena, arg.expr, forbid_yield, forbid_await)) |err| return err;
        },
        .member_expr => |m| {
            if (checkParamNoYieldAwait(arena, m.object, forbid_yield, forbid_await)) |err| return err;
            if (m.computed) return checkParamNoYieldAwait(arena, m.prop, forbid_yield, forbid_await);
        },
        .array_expr => |a| for (a.elements) |el| if (el) |eid| if (checkParamNoYieldAwait(arena, eid, forbid_yield, forbid_await)) |err| return err,
        .object_expr => |o| for (o.props) |p| switch (p) {
            .shorthand => |k| if (checkParamNoYieldAwait(arena, k, forbid_yield, forbid_await)) |err| return err,
            .kv => |kv| {
                if (kv.computed) if (checkParamNoYieldAwait(arena, kv.key, forbid_yield, forbid_await)) |err| return err;
                if (checkParamNoYieldAwait(arena, kv.value, forbid_yield, forbid_await)) |err| return err;
            },
            .spread => |v| if (checkParamNoYieldAwait(arena, v, forbid_yield, forbid_await)) |err| return err,
            .method => |m| if (m.computed) if (checkParamNoYieldAwait(arena, m.key, forbid_yield, forbid_await)) |err| return err,
        },
        .seq_expr => |s| for (s.exprs) |eid| if (checkParamNoYieldAwait(arena, eid, forbid_yield, forbid_await)) |err| return err,
        .spread_elem => |s| return checkParamNoYieldAwait(arena, s.argument, forbid_yield, forbid_await),
        .template_lit => |t| for (t.exprs) |eid| if (checkParamNoYieldAwait(arena, eid, forbid_yield, forbid_await)) |err| return err,
        else => {},
    }
    return null;
}

fn checkContextBindingPat(arena: *const ast.Arena, pat_id: NodeId, is_async: bool, is_gen: bool) ?Error {
    if (!is_async and !is_gen) return null;
    switch (arena.get(pat_id).*) {
        .ident => |id| {
            var buf: [32]u8 = undefined;
            const name = token_mod.decodeEscapedIdent(id.name, &buf) orelse id.name;
            if (is_async and std.mem.eql(u8, name, "await")) {
                return .{ .span = id.span, .message = "Cannot use 'await' as a binding identifier in an async function" };
            }
            if (is_gen and std.mem.eql(u8, name, "yield")) {
                return .{ .span = id.span, .message = "Cannot use 'yield' as a binding identifier in a generator function" };
            }
        },
        .assign_pat => |ap| return checkContextBindingPat(arena, ap.left, is_async, is_gen),
        .rest_elem => |r| return checkContextBindingPat(arena, r.argument, is_async, is_gen),
        .array_pat => |ap| {
            for (ap.elements) |el| {
                if (el) |eid| {
                    if (checkContextBindingPat(arena, eid, is_async, is_gen)) |err| return err;
                }
            }
            if (ap.rest) |r| return checkContextBindingPat(arena, r, is_async, is_gen);
        },
        .object_pat => |op| {
            for (op.props) |p| switch (p) {
                .assign => |a| {
                    const target = a.value orelse a.key;
                    if (checkContextBindingPat(arena, target, is_async, is_gen)) |err| return err;
                },
                .rest => |r| {
                    if (checkContextBindingPat(arena, r, is_async, is_gen)) |err| return err;
                },
            };
            if (op.rest) |r| return checkContextBindingPat(arena, r, is_async, is_gen);
        },
        else => {},
    }
    return null;
}

fn checkStrictNonSimpleParams(arena: *const ast.Arena, alloc: std.mem.Allocator, root_strict: bool) ?Error {
    for (arena.nodes.items) |n| {
        switch (n) {
            .fn_decl => |f| {
                const non_simple = hasNonSimpleParams(arena, f.params, f.param_defaults);
                const strict_body = bodyHasUseStrict(arena, f.body);
                if (strict_body and non_simple) {
                    return .{ .span = f.span, .message = "Illegal 'use strict' directive in function with non-simple parameter list" };
                }
                const fn_strict = root_strict or strict_body;
                if (non_simple or f.is_async or f.is_generator or fn_strict) {
                    if (checkDuplicateParams(arena, alloc, f.params)) |err| return err;
                }
                for (f.params) |pid| {
                    if (checkContextBindingPat(arena, pid, f.is_async, f.is_generator)) |err| return err;
                }
                for (f.param_defaults) |md| {
                    if (md) |d| {
                        if (checkParamNoYieldAwait(arena, d, f.is_generator, f.is_async)) |err| return err;
                    }
                }
                if (fn_strict) {
                    for (f.params) |pid| {
                        if (checkStrictBindingPat(arena, pid)) |err| return err;
                    }
                    if (f.id) |id| {
                        if (arena.get(id).* == .ident) {
                            if (checkStrictBindingName(arena.get(id).ident.name, arena.get(id).ident.span)) |err| return err;
                        }
                    }
                }
            },
            .fn_expr => |f| {
                const non_simple = hasNonSimpleParams(arena, f.params, f.param_defaults);
                const strict_body = bodyHasUseStrict(arena, f.body);
                if (strict_body and non_simple) {
                    return .{ .span = f.span, .message = "Illegal 'use strict' directive in function with non-simple parameter list" };
                }
                const fn_strict = root_strict or strict_body;
                if (non_simple or f.is_async or f.is_generator or fn_strict) {
                    if (checkDuplicateParams(arena, alloc, f.params)) |err| return err;
                }
                for (f.params) |pid| {
                    if (checkContextBindingPat(arena, pid, f.is_async, f.is_generator)) |err| return err;
                }
                for (f.param_defaults) |md| {
                    if (md) |d| {
                        if (checkParamNoYieldAwait(arena, d, f.is_generator, f.is_async)) |err| return err;
                    }
                }
                if (f.id) |id| {
                    if (checkContextBindingPat(arena, id, f.is_async, f.is_generator)) |err| return err;
                }
                if (fn_strict) {
                    for (f.params) |pid| {
                        if (checkStrictBindingPat(arena, pid)) |err| return err;
                    }
                    if (f.id) |id| {
                        if (arena.get(id).* == .ident) {
                            if (checkStrictBindingName(arena.get(id).ident.name, arena.get(id).ident.span)) |err| return err;
                        }
                    }
                }
                if (checkFunctionBody(arena, alloc, f.params, f.body, fn_strict, f.is_async, f.is_generator)) |err| return err;
            },
            .arrow_fn => |f| {
                const strict_body = bodyHasUseStrict(arena, f.body);
                if (strict_body and hasNonSimpleParams(arena, f.params, f.param_defaults)) {
                    return .{ .span = f.span, .message = "Illegal 'use strict' directive in function with non-simple parameter list" };
                }
                if (checkDuplicateParams(arena, alloc, f.params)) |err| return err;
                for (f.params) |pid| {
                    if (checkContextBindingPat(arena, pid, f.is_async, false)) |err| return err;
                }
                const fn_strict = root_strict or strict_body;
                if (fn_strict) {
                    for (f.params) |pid| {
                        if (checkStrictBindingPat(arena, pid)) |err| return err;
                    }
                }
                if (checkFunctionBody(arena, alloc, f.params, f.body, fn_strict, f.is_async, false)) |err| return err;
            },
            else => {},
        }
    }
    return null;
}

fn checkStrictBindingName(raw: []const u8, span: Span) ?Error {
    var buf: [32]u8 = undefined;
    const name = token_mod.decodeEscapedIdent(raw, &buf) orelse raw;
    if (std.mem.eql(u8, name, "eval") or std.mem.eql(u8, name, "arguments")) {
        return .{ .span = span, .message = "Unexpected eval or arguments in strict mode" };
    }
    if (isStrictFutureReserved(name)) {
        return .{ .span = span, .message = "Unexpected strict mode reserved word" };
    }
    return null;
}

fn isStrictFutureReserved(name: []const u8) bool {
    return switch (name.len) {
        3 => std.mem.eql(u8, name, "let"),
        5 => std.mem.eql(u8, name, "yield"),
        6 => std.mem.eql(u8, name, "public") or std.mem.eql(u8, name, "static"),
        7 => std.mem.eql(u8, name, "package") or std.mem.eql(u8, name, "private"),
        9 => std.mem.eql(u8, name, "interface") or std.mem.eql(u8, name, "protected"),
        10 => std.mem.eql(u8, name, "implements"),
        else => false,
    };
}

fn checkStrictBindingPat(arena: *const ast.Arena, pat_id: NodeId) ?Error {
    switch (arena.get(pat_id).*) {
        .ident => |id| return checkStrictBindingName(id.name, id.span),
        .assign_pat => |ap| return checkStrictBindingPat(arena, ap.left),
        .rest_elem => |r| return checkStrictBindingPat(arena, r.argument),
        .array_pat => |ap| {
            for (ap.elements) |el| {
                if (el) |eid| {
                    if (checkStrictBindingPat(arena, eid)) |err| return err;
                }
            }
            if (ap.rest) |r| return checkStrictBindingPat(arena, r);
        },
        .object_pat => |op| {
            for (op.props) |p| switch (p) {
                .assign => |a| {
                    const target = a.value orelse a.key;
                    if (checkStrictBindingPat(arena, target)) |err| return err;
                },
                .rest => |r| {
                    if (checkStrictBindingPat(arena, r)) |err| return err;
                },
            };
            if (op.rest) |r| return checkStrictBindingPat(arena, r);
        },
        else => {},
    }
    return null;
}

fn checkDuplicateParams(arena: *const ast.Arena, alloc: std.mem.Allocator, params: []const NodeId) ?Error {
    if (params.len == 0) return null;
    if (params.len <= 6) {
        var names: [6][]const u8 = undefined;
        var count: usize = 0;
        var all_simple = true;
        for (params) |pid| {
            const node = arena.get(pid).*;
            if (node != .ident) {
                all_simple = false;
                break;
            }
            const name = node.ident.name;
            for (names[0..count]) |prev| {
                if (std.mem.eql(u8, prev, name)) {
                    return .{ .span = node.ident.span, .message = "Duplicate parameter name not allowed in this context" };
                }
            }
            names[count] = name;
            count += 1;
        }
        if (all_simple) return null;
    }
    var seen = std.StringHashMapUnmanaged(void).empty;
    defer seen.deinit(alloc);
    for (params) |pid| {
        if (checkDupPat(arena, alloc, pid, &seen)) |err| return err;
    }
    return null;
}

fn checkDupPat(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    pat_id: NodeId,
    seen: *std.StringHashMapUnmanaged(void),
) ?Error {
    switch (arena.get(pat_id).*) {
        .ident => |id| {
            if (seen.contains(id.name)) {
                return .{ .span = id.span, .message = "Duplicate parameter name not allowed in this context" };
            }
            seen.put(alloc, id.name, {}) catch return null;
        },
        .assign_pat => |ap| return checkDupPat(arena, alloc, ap.left, seen),
        .rest_elem => |r| return checkDupPat(arena, alloc, r.argument, seen),
        .array_pat => |ap| {
            for (ap.elements) |el| {
                if (el) |eid| {
                    if (checkDupPat(arena, alloc, eid, seen)) |err| return err;
                }
            }
            if (ap.rest) |r| return checkDupPat(arena, alloc, r, seen);
        },
        .object_pat => |op| {
            for (op.props) |p| switch (p) {
                .assign => |a| {
                    const target = a.value orelse a.key;
                    if (checkDupPat(arena, alloc, target, seen)) |err| return err;
                },
                .rest => |r| {
                    if (checkDupPat(arena, alloc, r, seen)) |err| return err;
                },
            };
            if (op.rest) |r| return checkDupPat(arena, alloc, r, seen);
        },
        else => {},
    }
    return null;
}

fn hasNonSimpleParams(arena: *const ast.Arena, params: []const NodeId, defaults: []const ?NodeId) bool {
    for (defaults) |d| {
        if (d != null) return true;
    }
    for (params) |pid| {
        switch (arena.get(pid).*) {
            .ident => {},
            else => return true,
        }
    }
    return false;
}

fn bodyHasUseStrict(arena: *const ast.Arena, body_id: NodeId) bool {
    const body = arena.get(body_id).*;
    if (body != .block) return false;
    return stmtsHaveUseStrict(arena, body.block.body);
}

fn stmtsHaveUseStrict(arena: *const ast.Arena, stmts: []const NodeId) bool {
    for (stmts) |sid| {
        const stmt = arena.get(sid).*;
        if (stmt != .expr_stmt) return false;
        const expr = arena.get(stmt.expr_stmt.expr).*;
        if (expr != .str_lit) return false;
        if (std.mem.eql(u8, expr.str_lit.value, "use strict")) {
            return true;
        }
    }
    return false;
}

fn checkStmtList(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    stmts: []const NodeId,
    scopes: *std.ArrayListUnmanaged(*Scope),
    in_fn: bool,
) ?Error {
    const cur = scopes.items[scopes.items.len - 1];

    // Pass 1: register top-level declarations in this block/program/function.
    for (stmts) |sid| {
        const node = arena.get(sid).*;
        switch (node) {
            .var_decl => |v| {
                const kind: DeclKind = switch (v.kind) {
                    .@"var" => .var_decl,
                    .let => .let_decl,
                    .@"const", .using => .const_decl,
                };
                for (v.declarators) |d| {
                    if (checkPatBinding(arena, alloc, d.id, kind, cur, scopes)) |err| return err;
                }
            },
            .class_decl => |c| {
                if (c.id) |id| {
                    if (arena.get(id).* == .ident) {
                        const ident = arena.get(id).ident;
                        if (cur.is_strict) {
                            if (checkStrictBindingName(ident.name, ident.span)) |err| return err;
                        }
                        if (declareLexical(alloc, cur, ident.name, .class_decl, ident.span)) |err| return err;
                    }
                }
            },
            .export_decl => |ex| {
                if (ex.kind == .default_decl) {
                    const dn = arena.get(ex.kind.default_decl).*;
                    if (dn == .fn_decl) {
                        if (dn.fn_decl.id) |id| {
                            if (arena.get(id).* == .ident) {
                                const ident = arena.get(id).ident;
                                const kind: DeclKind = if (dn.fn_decl.is_async or dn.fn_decl.is_generator) .fn_special else .fn_decl;
                                if (declareLexical(alloc, cur, ident.name, kind, ident.span)) |err| return err;
                            }
                        }
                    } else if (dn == .class_decl) {
                        if (dn.class_decl.id) |id| {
                            if (arena.get(id).* == .ident) {
                                const ident = arena.get(id).ident;
                                if (declareLexical(alloc, cur, ident.name, .class_decl, ident.span)) |err| return err;
                            }
                        }
                    }
                }
            },
            .import_decl => |im| {
                for (im.specifiers) |sp| {
                    if (arena.get(sp.local).* == .ident) {
                        const ident = arena.get(sp.local).ident;
                        if (cur.is_strict) {
                            if (checkStrictBindingName(ident.name, ident.span)) |err| return err;
                        }
                        if (declareLexical(alloc, cur, ident.name, .const_decl, ident.span)) |err| return err;
                    }
                }
            },
            .fn_decl => |f| {
                if (f.id) |id| {
                    if (arena.get(id).* == .ident) {
                        const ident = arena.get(id).ident;
                        const kind: DeclKind = if (f.is_async or f.is_generator) .fn_special else .fn_decl;
                        if (declareLexical(alloc, cur, ident.name, kind, ident.span)) |err| return err;
                    }
                }
            },
            else => {},
        }
    }

    // Pass 2: recurse into nested blocks, statements, and expressions.
    for (stmts) |sid| {
        if (checkStmt(arena, alloc, sid, scopes, in_fn)) |err| return err;
    }
    return null;
}

fn checkStmt(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    sid: NodeId,
    scopes: *std.ArrayListUnmanaged(*Scope),
    in_fn: bool,
) ?Error {
    const cur = scopes.items[scopes.items.len - 1];
    switch (arena.get(sid).*) {
        .return_stmt => |r| {
            if (!in_fn) return .{ .span = r.span, .message = "Illegal return statement" };
            if (cur.is_strict) {
                if (r.argument) |arg| return checkStrictExpr(arena, arg, cur.in_gen);
            }
        },
        .expr_stmt => |e| {
            if (cur.is_strict) return checkStrictExpr(arena, e.expr, cur.in_gen);
        },
        .var_decl => |v| {
            if (cur.is_strict) {
                for (v.declarators) |d| {
                    if (d.init) |init_id| {
                        if (checkStrictExpr(arena, init_id, cur.in_gen)) |err| return err;
                    }
                }
            }
        },
        .block => |b| {
            var block_scope = Scope{ .is_fn_or_program = false, .is_strict = cur.is_strict, .in_async = cur.in_async, .in_gen = cur.in_gen };
            defer block_scope.deinit(alloc);
            scopes.append(alloc, &block_scope) catch return null;
            const err = checkStmtList(arena, alloc, b.body, scopes, in_fn);
            _ = scopes.pop();
            return err;
        },
        .if_stmt => |s| {
            if (cur.is_strict) {
                if (checkStrictExpr(arena, s.cond, cur.in_gen)) |err| return err;
            }
            if (checkSingleStmtDecl(arena, s.consequent, cur.is_strict, true)) |err| return err;
            if (checkStmt(arena, alloc, s.consequent, scopes, in_fn)) |err| return err;
            if (s.alternate) |alt| {
                if (checkSingleStmtDecl(arena, alt, cur.is_strict, true)) |err| return err;
                return checkStmt(arena, alloc, alt, scopes, in_fn);
            }
        },
        .while_stmt => |s| {
            if (cur.is_strict) {
                if (checkStrictExpr(arena, s.cond, cur.in_gen)) |err| return err;
            }
            if (checkSingleStmtDecl(arena, s.body, cur.is_strict, false)) |err| return err;
            return checkStmt(arena, alloc, s.body, scopes, in_fn);
        },
        .with_stmt => |s| {
            if (cur.is_strict) return .{ .span = s.span, .message = "'with' statement is not allowed in strict mode" };
            if (checkSingleStmtDecl(arena, s.body, cur.is_strict, false)) |err| return err;
            return checkStmt(arena, alloc, s.body, scopes, in_fn);
        },
        .throw_stmt => |t| {
            if (cur.is_strict) return checkStrictExpr(arena, t.argument, cur.in_gen);
        },
        .export_decl => |e| if (cur.is_strict) switch (e.kind) {
            .default_expr => |d| return checkStrictExpr(arena, d, cur.in_gen),
            .decl => |d| return checkStmt(arena, alloc, d, scopes, in_fn),
            .default_decl => |d| return checkStmt(arena, alloc, d, scopes, in_fn),
            else => {},
        },
        .for_stmt => |s| {
            if (checkSingleStmtDecl(arena, s.body, cur.is_strict, false)) |err| return err;
            var for_scope = Scope{ .is_fn_or_program = false, .is_strict = cur.is_strict, .in_async = cur.in_async, .in_gen = cur.in_gen };
            defer for_scope.deinit(alloc);
            scopes.append(alloc, &for_scope) catch return null;
            var err: ?Error = null;
            if (s.init) |init_id| {
                const init_node = arena.get(init_id).*;
                if (init_node == .var_decl) {
                    const v = init_node.var_decl;
                    const kind: DeclKind = switch (v.kind) {
                        .@"var" => .var_decl,
                        .let => .let_decl,
                        .@"const", .using => .const_decl,
                    };
                    for (v.declarators) |d| {
                        err = checkPatBinding(arena, alloc, d.id, kind, &for_scope, scopes);
                        if (err != null) break;
                    }
                } else if (cur.is_strict) {
                    err = checkStrictExpr(arena, init_id, cur.in_gen);
                }
            }
            if (err == null and cur.is_strict) {
                if (s.cond) |c| err = checkStrictExpr(arena, c, cur.in_gen);
                if (err == null) {
                    if (s.update) |u| err = checkStrictExpr(arena, u, cur.in_gen);
                }
            }
            if (err == null) err = checkStmt(arena, alloc, s.body, scopes, in_fn);
            _ = scopes.pop();
            return err;
        },
        .try_stmt => |t| {
            if (checkStmt(arena, alloc, t.block, scopes, in_fn)) |err| return err;
            if (t.handler) |h| {
                var catch_scope = Scope{ .is_fn_or_program = false, .is_strict = cur.is_strict, .in_async = cur.in_async, .in_gen = cur.in_gen };
                defer catch_scope.deinit(alloc);
                scopes.append(alloc, &catch_scope) catch return null;
                var err: ?Error = null;
                if (h.param) |p| {
                    const kind: DeclKind = if (arena.get(p).* == .ident) .catch_param else .let_decl;
                    err = checkPatBinding(arena, alloc, p, kind, &catch_scope, scopes);
                }
                if (err == null) err = checkStmt(arena, alloc, h.body, scopes, in_fn);
                _ = scopes.pop();
                if (err != null) return err;
            }
            if (t.finalizer) |f| return checkStmt(arena, alloc, f, scopes, in_fn);
        },
        .labeled_stmt => |l| {
            const lb = arena.get(l.body).*;
            if (lb == .class_decl) {
                return .{ .span = lb.class_decl.span, .message = "Lexical declaration cannot appear in a labeled statement" };
            }
            if (lb == .var_decl and lb.var_decl.kind != .@"var") {
                return .{ .span = lb.var_decl.span, .message = "Lexical declaration cannot appear in a labeled statement" };
            }
            if (lb == .fn_decl) {
                const f = lb.fn_decl;
                if (cur.is_strict or f.is_async or f.is_generator) {
                    return .{ .span = f.span, .message = "Function declaration cannot be labeled" };
                }
            }
            return checkStmt(arena, alloc, l.body, scopes, in_fn);
        },
        .switch_stmt => |sw| {
            var sw_scope = Scope{ .is_fn_or_program = false, .is_strict = cur.is_strict, .in_async = cur.in_async, .in_gen = cur.in_gen };
            defer sw_scope.deinit(alloc);
            scopes.append(alloc, &sw_scope) catch return null;
            for (sw.cases) |c| {
                if (checkStmtList(arena, alloc, c.body, scopes, in_fn)) |err| {
                    _ = scopes.pop();
                    return err;
                }
            }
            _ = scopes.pop();
        },
        .fn_decl => |f| {
            const fn_strict = cur.is_strict or bodyHasUseStrict(arena, f.body);
            if (fn_strict) {
                for (f.params) |pid| {
                    if (checkStrictBindingPat(arena, pid)) |err| return err;
                }
                if (f.id) |id| {
                    if (arena.get(id).* == .ident) {
                        if (checkStrictBindingName(arena.get(id).ident.name, arena.get(id).ident.span)) |err| return err;
                    }
                }
            }
            return checkFunctionBody(arena, alloc, f.params, f.body, fn_strict, f.is_async, f.is_generator);
        },
        else => {},
    }
    return null;
}

fn checkSingleStmtDecl(arena: *const ast.Arena, sid: NodeId, is_strict: bool, allow_annex_b_fn: bool) ?Error {
    return switch (arena.get(sid).*) {
        .class_decl => |c| .{ .span = c.span, .message = "Lexical declaration cannot appear in a single-statement context" },
        .var_decl => |v| if (v.kind != .@"var")
            .{ .span = v.span, .message = "Lexical declaration cannot appear in a single-statement context" }
        else
            null,
        .fn_decl => |f| if (is_strict or f.is_async or f.is_generator or !allow_annex_b_fn)
            .{ .span = f.span, .message = "Function declaration cannot appear in a single-statement context" }
        else
            null,
        else => null,
    };
}

fn hasInvalidStringEscape(raw: []const u8) bool {
    var pos: usize = 0;
    while (std.mem.indexOfScalarPos(u8, raw, pos, '\\')) |bs| {
        var i = bs + 1;
        if (i >= raw.len) return true;
        const c = raw[i];
        switch (c) {
            'x' => {
                if (i + 2 >= raw.len or !std.ascii.isHex(raw[i + 1]) or !std.ascii.isHex(raw[i + 2])) return true;
                i += 2;
            },
            'u' => {
                if (i + 1 < raw.len and raw[i + 1] == '{') {
                    var j = i + 2;
                    var val: u64 = 0;
                    var digits: usize = 0;
                    while (j < raw.len and raw[j] != '}') : (j += 1) {
                        const h = std.fmt.charToDigit(raw[j], 16) catch return true;
                        if (val <= 0x10FFFF) val = val * 16 + h;
                        digits += 1;
                    }
                    if (digits == 0 or j >= raw.len or raw[j] != '}' or val > 0x10FFFF) return true;
                    i = j;
                } else {
                    if (i + 4 >= raw.len) return true;
                    for (raw[i + 1 .. i + 5]) |h| {
                        if (!std.ascii.isHex(h)) return true;
                    }
                    i += 4;
                }
            },
            else => {},
        }
        pos = i + 1;
    }
    return false;
}

fn collectDeclNames(arena: *const ast.Arena, alloc: std.mem.Allocator, pat_id: NodeId, out: *std.StringHashMapUnmanaged(void)) void {
    switch (arena.get(pat_id).*) {
        .ident => |id| out.put(alloc, id.name, {}) catch {},
        .assign_pat => |ap| collectDeclNames(arena, alloc, ap.left, out),
        .rest_elem => |r| collectDeclNames(arena, alloc, r.argument, out),
        .array_pat => |ap| {
            for (ap.elements) |el| if (el) |eid| collectDeclNames(arena, alloc, eid, out);
            if (ap.rest) |r| collectDeclNames(arena, alloc, r, out);
        },
        .object_pat => |op| {
            for (op.props) |p| switch (p) {
                .assign => |a| collectDeclNames(arena, alloc, a.value orelse a.key, out),
                .rest => |r| collectDeclNames(arena, alloc, r, out),
            };
            if (op.rest) |r| collectDeclNames(arena, alloc, r, out);
        },
        else => {},
    }
}

fn checkModuleLocalExports(arena: *const ast.Arena, alloc: std.mem.Allocator, body: []const NodeId) ?Error {
    var declared = std.StringHashMapUnmanaged(void).empty;
    defer declared.deinit(alloc);
    for (body) |sid| {
        switch (arena.get(sid).*) {
            .var_decl => |v| for (v.declarators) |d| collectDeclNames(arena, alloc, d.id, &declared),
            .fn_decl => |f| if (f.id) |id| collectDeclNames(arena, alloc, id, &declared),
            .class_decl => |c| if (c.id) |id| collectDeclNames(arena, alloc, id, &declared),
            .import_decl => |im| for (im.specifiers) |sp| collectDeclNames(arena, alloc, sp.local, &declared),
            .export_decl => |ex| switch (ex.kind) {
                .decl => |d| switch (arena.get(d).*) {
                    .var_decl => |v| for (v.declarators) |decl| collectDeclNames(arena, alloc, decl.id, &declared),
                    .fn_decl => |f| if (f.id) |id| collectDeclNames(arena, alloc, id, &declared),
                    .class_decl => |c| if (c.id) |id| collectDeclNames(arena, alloc, id, &declared),
                    else => {},
                },
                .default_decl => |d| switch (arena.get(d).*) {
                    .fn_decl => |f| if (f.id) |id| collectDeclNames(arena, alloc, id, &declared),
                    .class_decl => |c| if (c.id) |id| collectDeclNames(arena, alloc, id, &declared),
                    else => {},
                },
                else => {},
            },
            else => {},
        }
    }
    for (body) |sid| {
        const sn = arena.get(sid).*;
        if (sn != .export_decl) continue;
        if (sn.export_decl.kind == .named) {
            const n = sn.export_decl.kind.named;
            if (n.source != null) continue;
            for (n.specifiers) |sp| {
                const ln = arena.get(sp.local).*;
                if (ln == .ident and !declared.contains(ln.ident.name)) {
                    return .{ .span = ln.ident.span, .message = "Exported binding is not declared in this module" };
                }
            }
        }
    }
    return null;
}

fn checkDuplicateExports(arena: *const ast.Arena, alloc: std.mem.Allocator, body: []const NodeId) ?Error {
    var seen = std.StringHashMapUnmanaged(void).empty;
    defer seen.deinit(alloc);
    for (body) |sid| {
        const sn = arena.get(sid).*;
        if (sn != .export_decl) continue;
        switch (sn.export_decl.kind) {
            .decl => |d| {
                const dn = arena.get(d).*;
                switch (dn) {
                    .var_decl => |v| {
                        for (v.declarators) |decl| {
                            if (arena.get(decl.id).* == .ident) {
                                const ident = arena.get(decl.id).ident;
                                if (seen.contains(ident.name)) return .{ .span = ident.span, .message = "Duplicate export" };
                                seen.put(alloc, ident.name, {}) catch return null;
                            }
                        }
                    },
                    .fn_decl => |f| {
                        if (f.id) |id| if (arena.get(id).* == .ident) {
                            const ident = arena.get(id).ident;
                            if (seen.contains(ident.name)) return .{ .span = ident.span, .message = "Duplicate export" };
                            seen.put(alloc, ident.name, {}) catch return null;
                        };
                    },
                    .class_decl => |c| {
                        if (c.id) |id| if (arena.get(id).* == .ident) {
                            const ident = arena.get(id).ident;
                            if (seen.contains(ident.name)) return .{ .span = ident.span, .message = "Duplicate export" };
                            seen.put(alloc, ident.name, {}) catch return null;
                        };
                    },
                    else => {},
                }
            },
            .named => |n| {
                for (n.specifiers) |sp| {
                    const en = arena.get(sp.exported).*;
                    const name: ?[]const u8 = switch (en) {
                        .ident => |id| id.name,
                        .str_lit => |s| s.value,
                        else => null,
                    };
                    if (name) |nm| {
                        if (seen.contains(nm)) return .{ .span = en.span(), .message = "Duplicate export" };
                        seen.put(alloc, nm, {}) catch return null;
                    }
                }
            },
            .all => |a| {
                if (a.exported) |exp_id| {
                    const en = arena.get(exp_id).*;
                    const name: ?[]const u8 = switch (en) {
                        .ident => |id| id.name,
                        .str_lit => |s| s.value,
                        else => null,
                    };
                    if (name) |nm| {
                        if (seen.contains(nm)) return .{ .span = en.span(), .message = "Duplicate export" };
                        seen.put(alloc, nm, {}) catch return null;
                    }
                }
            },
            .default_decl, .default_expr => {
                if (seen.contains("default")) return .{ .span = sn.export_decl.span, .message = "Duplicate export 'default'" };
                seen.put(alloc, "default", {}) catch return null;
            },
        }
    }
    return null;
}

const LabelInfo = struct {
    name: []const u8,
    is_loop: bool,
};

fn checkBreakContinue(arena: *const ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) ?Error {
    var labels = std.ArrayListUnmanaged(LabelInfo).empty;
    defer labels.deinit(alloc);
    return checkBreakContinueNode(arena, alloc, program_id, 0, 0, &labels);
}

fn checkBreakContinueNode(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    id: NodeId,
    loop_depth: u32,
    switch_depth: u32,
    labels: *std.ArrayListUnmanaged(LabelInfo),
) ?Error {
    switch (arena.get(id).*) {
        .program => |p| for (p.body) |sid| if (checkBreakContinueNode(arena, alloc, sid, 0, 0, labels)) |err| return err,
        .block => |b| for (b.body) |sid| if (checkBreakContinueNode(arena, alloc, sid, loop_depth, switch_depth, labels)) |err| return err,
        .if_stmt => |s| {
            if (checkBreakContinueNode(arena, alloc, s.consequent, loop_depth, switch_depth, labels)) |err| return err;
            if (s.alternate) |a| return checkBreakContinueNode(arena, alloc, a, loop_depth, switch_depth, labels);
        },
        .while_stmt => |s| return checkBreakContinueNode(arena, alloc, s.body, loop_depth + 1, switch_depth, labels),
        .with_stmt => |s| return checkBreakContinueNode(arena, alloc, s.body, loop_depth, switch_depth, labels),
        .for_stmt => |s| return checkBreakContinueNode(arena, alloc, s.body, loop_depth + 1, switch_depth, labels),
        .switch_stmt => |sw| {
            for (sw.cases) |c| {
                for (c.body) |sid| if (checkBreakContinueNode(arena, alloc, sid, loop_depth, switch_depth + 1, labels)) |err| return err;
            }
        },
        .try_stmt => |t| {
            if (checkBreakContinueNode(arena, alloc, t.block, loop_depth, switch_depth, labels)) |err| return err;
            if (t.handler) |h| if (checkBreakContinueNode(arena, alloc, h.body, loop_depth, switch_depth, labels)) |err| return err;
            if (t.finalizer) |f| return checkBreakContinueNode(arena, alloc, f, loop_depth, switch_depth, labels);
        },
        .labeled_stmt => |l| {
            const lname = arena.get(l.label).ident.name;
            for (labels.items) |prev| {
                if (std.mem.eql(u8, prev.name, lname)) {
                    return .{ .span = l.span, .message = "Duplicate label" };
                }
            }
            const body_node = arena.get(l.body).*;
            const is_loop = body_node == .while_stmt or body_node == .for_stmt;
            labels.append(alloc, .{ .name = lname, .is_loop = is_loop }) catch return null;
            const err = checkBreakContinueNode(arena, alloc, l.body, loop_depth, switch_depth, labels);
            _ = labels.pop();
            return err;
        },
        .break_continue => |bc| {
            if (bc.label) |lid| {
                const lname = arena.get(lid).ident.name;
                var found = false;
                var is_loop = false;
                var i = labels.items.len;
                while (i > 0) {
                    i -= 1;
                    if (std.mem.eql(u8, labels.items[i].name, lname)) {
                        found = true;
                        is_loop = labels.items[i].is_loop;
                        break;
                    }
                }
                if (!found) {
                    return .{ .span = bc.span, .message = "Undefined label" };
                }
                if (!bc.is_break and !is_loop) {
                    return .{ .span = bc.span, .message = "Illegal continue statement: label does not denote an iteration statement" };
                }
            } else {
                if (bc.is_break) {
                    if (loop_depth == 0 and switch_depth == 0) {
                        return .{ .span = bc.span, .message = "Illegal break statement" };
                    }
                } else {
                    if (loop_depth == 0) {
                        return .{ .span = bc.span, .message = "Illegal continue statement: no surrounding iteration statement" };
                    }
                }
            }
        },
        .class_decl => |c| for (c.body) |m| {
            if (m.kind == .static_block) {
                if (m.value) |v| {
                    var sb_labels = std.ArrayListUnmanaged(LabelInfo).empty;
                    defer sb_labels.deinit(alloc);
                    if (checkBreakContinueNode(arena, alloc, v, 0, 0, &sb_labels)) |err| return err;
                }
            }
        },
        .class_expr => |c| for (c.body) |m| {
            if (m.kind == .static_block) {
                if (m.value) |v| {
                    var sb_labels = std.ArrayListUnmanaged(LabelInfo).empty;
                    defer sb_labels.deinit(alloc);
                    if (checkBreakContinueNode(arena, alloc, v, 0, 0, &sb_labels)) |err| return err;
                }
            }
        },
        .fn_decl => |f| {
            var fn_labels = std.ArrayListUnmanaged(LabelInfo).empty;
            defer fn_labels.deinit(alloc);
            return checkBreakContinueNode(arena, alloc, f.body, 0, 0, &fn_labels);
        },
        .fn_expr => |f| {
            var fn_labels = std.ArrayListUnmanaged(LabelInfo).empty;
            defer fn_labels.deinit(alloc);
            return checkBreakContinueNode(arena, alloc, f.body, 0, 0, &fn_labels);
        },
        .arrow_fn => |a| {
            var fn_labels = std.ArrayListUnmanaged(LabelInfo).empty;
            defer fn_labels.deinit(alloc);
            return checkBreakContinueNode(arena, alloc, a.body, 0, 0, &fn_labels);
        },
        else => {},
    }
    return null;
}

fn checkNestedModuleDecls(arena: *const ast.Arena, id: NodeId, is_top_level: bool) ?Error {
    switch (arena.get(id).*) {
        .program => |p| for (p.body) |sid| if (checkNestedModuleDecls(arena, sid, true)) |err| return err,
        .import_decl => |im| if (!is_top_level) return .{ .span = im.span, .message = "import declaration may only appear at top level of a module" },
        .export_decl => |ex| if (!is_top_level) return .{ .span = ex.span, .message = "export declaration may only appear at top level of a module" },
        .block => |b| for (b.body) |sid| if (checkNestedModuleDecls(arena, sid, false)) |err| return err,
        .if_stmt => |s| {
            if (checkNestedModuleDecls(arena, s.consequent, false)) |err| return err;
            if (s.alternate) |a| return checkNestedModuleDecls(arena, a, false);
        },
        .while_stmt => |s| return checkNestedModuleDecls(arena, s.body, false),
        .with_stmt => |s| return checkNestedModuleDecls(arena, s.body, false),
        .for_stmt => |s| return checkNestedModuleDecls(arena, s.body, false),
        .try_stmt => |t| {
            if (checkNestedModuleDecls(arena, t.block, false)) |err| return err;
            if (t.handler) |h| if (checkNestedModuleDecls(arena, h.body, false)) |err| return err;
            if (t.finalizer) |f| return checkNestedModuleDecls(arena, f, false);
        },
        .labeled_stmt => |l| return checkNestedModuleDecls(arena, l.body, false),
        .switch_stmt => |sw| for (sw.cases) |c| for (c.body) |sid| if (checkNestedModuleDecls(arena, sid, false)) |err| return err,
        .fn_decl => |f| return checkNestedModuleDecls(arena, f.body, false),
        .fn_expr => |f| return checkNestedModuleDecls(arena, f.body, false),
        .arrow_fn => |a| return checkNestedModuleDecls(arena, a.body, false),
        .class_decl => |c| for (c.body) |m| if (m.value) |v| if (checkNestedModuleDecls(arena, v, false)) |err| return err,
        .class_expr => |c| for (c.body) |m| if (m.value) |v| if (checkNestedModuleDecls(arena, v, false)) |err| return err,
        .expr_stmt => |e| return checkNestedModuleDecls(arena, e.expr, false),
        .var_decl => |v| for (v.declarators) |d| if (d.init) |i| if (checkNestedModuleDecls(arena, i, false)) |err| return err,
        .return_stmt => |r| if (r.argument) |a| return checkNestedModuleDecls(arena, a, false),
        .object_expr => |o| for (o.props) |p| switch (p) {
            .method => |m| if (checkNestedModuleDecls(arena, m.value, false)) |err| return err,
            .kv => |kv| if (checkNestedModuleDecls(arena, kv.value, false)) |err| return err,
            else => {},
        },
        .call_expr => |c| {
            if (checkNestedModuleDecls(arena, c.callee, false)) |err| return err;
            for (c.args) |arg| if (checkNestedModuleDecls(arena, arg.expr, false)) |err| return err;
        },
        else => {},
    }
    return null;
}

fn checkStringEscapes(arena: *const ast.Arena) ?Error {
    for (arena.nodes.items) |n| {
        if (n != .str_lit) continue;
        const raw = n.str_lit.raw;
        const inner = if (raw.len >= 2) raw[1 .. raw.len - 1] else "";
        if (hasInvalidStringEscape(inner)) {
            return .{ .span = n.str_lit.span, .message = "Invalid escape sequence in string literal" };
        }
    }
    return null;
}

fn hasInvalidTemplateEscape(raw: []const u8) bool {
    var pos: usize = 0;
    while (std.mem.indexOfScalarPos(u8, raw, pos, '\\')) |bs| {
        var i = bs + 1;
        if (i >= raw.len) return true;
        const c = raw[i];
        switch (c) {
            'x' => {
                if (i + 2 >= raw.len or !std.ascii.isHex(raw[i + 1]) or !std.ascii.isHex(raw[i + 2])) return true;
                i += 2;
            },
            'u' => {
                if (i + 1 < raw.len and raw[i + 1] == '{') {
                    var j = i + 2;
                    var val: u64 = 0;
                    var digits: usize = 0;
                    while (j < raw.len and raw[j] != '}') : (j += 1) {
                        const h = std.fmt.charToDigit(raw[j], 16) catch return true;
                        if (val <= 0x10FFFF) val = val * 16 + h;
                        digits += 1;
                    }
                    if (digits == 0 or j >= raw.len or raw[j] != '}' or val > 0x10FFFF) return true;
                    i = j;
                } else {
                    if (i + 4 >= raw.len) return true;
                    for (raw[i + 1 .. i + 5]) |h| {
                        if (!std.ascii.isHex(h)) return true;
                    }
                    i += 4;
                }
            },
            '0' => {
                if (i + 1 < raw.len and std.ascii.isDigit(raw[i + 1])) return true;
            },
            '1'...'9' => return true,
            else => {},
        }
        pos = i + 1;
    }
    return false;
}

fn checkUntaggedTemplates(arena: *const ast.Arena, alloc: std.mem.Allocator, has_tagged: bool) ?Error {
    var tagged_quasis = std.AutoHashMapUnmanaged(u32, void).empty;
    defer tagged_quasis.deinit(alloc);
    if (has_tagged) {
        for (arena.nodes.items) |n| {
            if (n == .tagged_template) {
                tagged_quasis.put(alloc, n.tagged_template.quasi, {}) catch return null;
            }
        }
    }
    for (arena.nodes.items, 0..) |n, idx| {
        if (n != .template_lit) continue;
        if (has_tagged and tagged_quasis.contains(@intCast(idx))) continue;
        for (n.template_lit.quasis) |q| {
            const inner = if (q.raw.len > 0 and (q.raw[0] == '`' or q.raw[0] == '}')) q.raw[1..] else q.raw;
            const trimmed = if (inner.len > 0 and inner[inner.len - 1] == '`') inner[0 .. inner.len - 1] else if (inner.len >= 2 and inner[inner.len - 2] == '$' and inner[inner.len - 1] == '{') inner[0 .. inner.len - 2] else inner;
            if (hasInvalidTemplateEscape(trimmed)) {
                return .{ .span = q.span, .message = "Invalid escape sequence in template literal" };
            }
        }
    }
    return null;
}

fn checkStrictExpr(arena: *const ast.Arena, id: NodeId, in_gen: bool) ?Error {
    switch (arena.get(id).*) {
        .str_lit => |sl| {
            const inner = if (sl.raw.len >= 2) sl.raw[1 .. sl.raw.len - 1] else "";
            if (hasInvalidTemplateEscape(inner)) {
                return .{ .span = sl.span, .message = "Octal escape sequences are not allowed in strict mode" };
            }
        },
        .num_lit => |nl| {
            if (nl.raw.len >= 2 and nl.raw[0] == '0' and std.ascii.isDigit(nl.raw[1])) {
                return .{ .span = nl.span, .message = "Octal literals are not allowed in strict mode" };
            }
        },
        .ident => |ident| {
            var buf: [32]u8 = undefined;
            const name = token_mod.decodeEscapedIdent(ident.name, &buf) orelse ident.name;
            if ((!in_gen or !std.mem.eql(u8, name, "yield")) and isStrictFutureReserved(name)) {
                return .{ .span = ident.span, .message = "Unexpected strict mode reserved word" };
            }
        },
        .assign_expr => |a| {
            if (checkStrictAssignTarget(arena, a.left, in_gen)) |err| return err;
            return checkStrictExpr(arena, a.right, in_gen);
        },
        .update_expr => |u| return checkStrictAssignTarget(arena, u.argument, in_gen),
        .seq_expr => |s| {
            for (s.exprs) |eid| {
                if (checkStrictExpr(arena, eid, in_gen)) |err| return err;
            }
        },
        .binary_expr => |b| {
            if (checkStrictExpr(arena, b.left, in_gen)) |err| return err;
            return checkStrictExpr(arena, b.right, in_gen);
        },
        .unary_expr => |u| {
            if (u.op == .delete and arena.get(u.argument).* == .ident and
                !std.mem.eql(u8, arena.get(u.argument).ident.name, "this"))
            {
                return .{ .span = u.span, .message = "Delete of an unqualified identifier in strict mode" };
            }
            return checkStrictExpr(arena, u.argument, in_gen);
        },
        .cond_expr => |c| {
            if (checkStrictExpr(arena, c.cond, in_gen)) |err| return err;
            if (checkStrictExpr(arena, c.consequent, in_gen)) |err| return err;
            return checkStrictExpr(arena, c.alternate, in_gen);
        },
        .call_expr => |c| {
            if (checkStrictExpr(arena, c.callee, in_gen)) |err| return err;
            for (c.args) |arg| {
                if (checkStrictExpr(arena, arg.expr, in_gen)) |err| return err;
            }
        },
        .array_expr => |a| {
            for (a.elements) |el| {
                if (el) |eid| {
                    if (checkStrictExpr(arena, eid, in_gen)) |err| return err;
                }
            }
        },
        .object_expr => |o| {
            for (o.props) |p| switch (p) {
                .shorthand => |k| {
                    if (arena.get(k).* == .ident) {
                        const ident = arena.get(k).ident;
                        var buf: [32]u8 = undefined;
                        const name = token_mod.decodeEscapedIdent(ident.name, &buf) orelse ident.name;
                        if (isStrictFutureReserved(name)) {
                            return .{ .span = ident.span, .message = "Unexpected strict mode reserved word" };
                        }
                    }
                },
                .kv => |kv| if (checkStrictExpr(arena, kv.value, in_gen)) |err| return err,
                .spread => |v| if (checkStrictExpr(arena, v, in_gen)) |err| return err,
                else => {},
            };
        },
        else => {},
    }
    return null;
}

fn checkStrictAssignTarget(arena: *const ast.Arena, id: NodeId, in_gen: bool) ?Error {
    switch (arena.get(id).*) {
        .ident => |ident| {
            var buf: [32]u8 = undefined;
            const name = token_mod.decodeEscapedIdent(ident.name, &buf) orelse ident.name;
            if (std.mem.eql(u8, name, "eval") or std.mem.eql(u8, name, "arguments")) {
                return .{ .span = ident.span, .message = "Unexpected eval or arguments in strict mode" };
            }
        },
        .object_expr => |o| {
            for (o.props) |p| switch (p) {
                .shorthand => |k| if (checkStrictAssignTarget(arena, k, in_gen)) |err| return err,
                .kv => |kv| if (checkStrictAssignTarget(arena, kv.value, in_gen)) |err| return err,
                .spread => |v| if (checkStrictAssignTarget(arena, v, in_gen)) |err| return err,
                .method => {},
            };
        },
        .array_expr => |a| {
            for (a.elements) |el| {
                if (el) |eid| {
                    if (checkStrictAssignTarget(arena, eid, in_gen)) |err| return err;
                }
            }
        },
        .spread_elem => |s| return checkStrictAssignTarget(arena, s.argument, in_gen),
        .assign_expr => |ae| {
            if (checkStrictAssignTarget(arena, ae.left, in_gen)) |err| return err;
            return checkStrictExpr(arena, ae.right, in_gen);
        },
        else => {},
    }
    return null;
}

fn checkFunctionBody(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    params: []const NodeId,
    body_id: NodeId,
    is_strict: bool,
    in_async: bool,
    in_gen: bool,
) ?Error {
    const body = arena.get(body_id).*;
    if (body != .block) return null;
    var fn_scope = Scope{ .is_fn_or_program = true, .is_strict = is_strict, .in_async = in_async, .in_gen = in_gen };
    defer fn_scope.deinit(alloc);
    var scopes = std.ArrayListUnmanaged(*Scope).empty;
    defer scopes.deinit(alloc);
    scopes.append(alloc, &fn_scope) catch return null;
    for (params) |pid| {
        if (checkPatBinding(arena, alloc, pid, .param, &fn_scope, &scopes)) |_| {}
    }
    return checkStmtList(arena, alloc, body.block.body, &scopes, true);
}

fn checkPatBinding(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    pat_id: NodeId,
    kind: DeclKind,
    cur: *Scope,
    scopes: *std.ArrayListUnmanaged(*Scope),
) ?Error {
    switch (arena.get(pat_id).*) {
        .ident => |id| {
            if (cur.is_strict and kind != .param) {
                if (checkStrictBindingName(id.name, id.span)) |err| return err;
            }
            if ((cur.in_async or cur.in_gen) and kind != .param) {
                if (checkContextBindingPat(arena, pat_id, cur.in_async, cur.in_gen)) |err| return err;
            }
            if (kind == .var_decl) {
                return declareVar(alloc, scopes, id.name, id.span);
            }
            if (kind == .param) {
                cur.lexical.put(alloc, id.name, .param) catch return null;
                return null;
            }
            return declareLexical(alloc, cur, id.name, kind, id.span);
        },
        .assign_pat => |ap| return checkPatBinding(arena, alloc, ap.left, kind, cur, scopes),
        .rest_elem => |r| return checkPatBinding(arena, alloc, r.argument, kind, cur, scopes),
        .array_pat => |ap| {
            for (ap.elements) |el| {
                if (el) |eid| {
                    if (checkPatBinding(arena, alloc, eid, kind, cur, scopes)) |err| return err;
                }
            }
            if (ap.rest) |r| return checkPatBinding(arena, alloc, r, kind, cur, scopes);
        },
        .object_pat => |op| {
            for (op.props) |p| switch (p) {
                .assign => |a| {
                    const target = a.value orelse a.key;
                    if (checkPatBinding(arena, alloc, target, kind, cur, scopes)) |err| return err;
                },
                .rest => |r| {
                    if (checkPatBinding(arena, alloc, r, kind, cur, scopes)) |err| return err;
                },
            };
            if (op.rest) |r| return checkPatBinding(arena, alloc, r, kind, cur, scopes);
        },
        else => {},
    }
    return null;
}

fn declareLexical(
    alloc: std.mem.Allocator,
    scope: *Scope,
    name: []const u8,
    kind: DeclKind,
    span: Span,
) ?Error {
    if (scope.lexical.get(name)) |prev| {
        // Two plain function declarations may coexist only in non-strict script mode.
        if (!scope.is_strict and prev == .fn_decl and kind == .fn_decl) return null;
        // Function declaration may shadow a parameter in non-strict mode.
        if (!scope.is_strict and prev == .param and kind == .fn_decl) return null;
        return .{ .span = span, .message = "Identifier has already been declared" };
    }
    if (scope.vars.contains(name)) {
        if (!scope.is_strict and kind == .fn_decl) return null;
        return .{ .span = span, .message = "Identifier has already been declared" };
    }
    scope.lexical.put(alloc, name, kind) catch return null;
    return null;
}

fn declareVar(
    alloc: std.mem.Allocator,
    scopes: *std.ArrayListUnmanaged(*Scope),
    name: []const u8,
    span: Span,
) ?Error {
    var idx = scopes.items.len;
    while (idx > 0) {
        idx -= 1;
        const s = scopes.items[idx];
        if (s.lexical.get(name)) |prev| {
            if (prev == .catch_param) continue;
            if (prev != .param and (prev != .fn_decl or !s.is_fn_or_program)) {
                return .{ .span = span, .message = "Identifier has already been declared" };
            }
        }
        s.vars.put(alloc, name, {}) catch return null;
        if (s.is_fn_or_program) break;
    }
    return null;
}
