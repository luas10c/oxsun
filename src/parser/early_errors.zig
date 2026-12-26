const std = @import("std");
const ast = @import("ast");
const NodeId = ast.NodeId;
const Span = ast.Span;

const DeclKind = enum {
    let_decl,
    const_decl,
    class_decl,
    fn_decl,
    fn_special, // generator or async function
    var_decl,
    param,
};

const Scope = struct {
    is_fn_or_program: bool,
    lexical: std.StringHashMapUnmanaged(DeclKind) = .empty,
    vars: std.StringHashMapUnmanaged(void) = .empty,
    var_spans: std.ArrayListUnmanaged(VarEntry) = .empty,

    const VarEntry = struct {
        name: []const u8,
        span: Span,
    };

    fn deinit(self: *Scope, alloc: std.mem.Allocator) void {
        self.lexical.deinit(alloc);
        self.vars.deinit(alloc);
        self.var_spans.deinit(alloc);
    }
};

pub const Error = struct {
    span: Span,
    message: []const u8,
};

pub fn checkProgram(arena: *const ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) ?Error {
    const node = arena.get(program_id).*;
    if (node != .program) return null;
    var root = Scope{ .is_fn_or_program = true };
    defer root.deinit(alloc);
    var scopes = std.ArrayListUnmanaged(*Scope).empty;
    defer scopes.deinit(alloc);
    scopes.append(alloc, &root) catch return null;
    if (checkStmtList(arena, alloc, node.program.body, &scopes)) |err| return err;
    return checkStrictNonSimpleParams(arena, alloc);
}

fn checkStrictNonSimpleParams(arena: *const ast.Arena, alloc: std.mem.Allocator) ?Error {
    for (arena.nodes.items) |n| {
        switch (n) {
            .fn_decl => |f| {
                const non_simple = hasNonSimpleParams(arena, f.params, f.param_defaults);
                if (bodyHasUseStrict(arena, f.body) and non_simple) {
                    return .{ .span = f.span, .message = "Illegal 'use strict' directive in function with non-simple parameter list" };
                }
                if (non_simple or f.is_async or f.is_generator) {
                    if (checkDuplicateParams(arena, alloc, f.params)) |err| return err;
                }
            },
            .fn_expr => |f| {
                const non_simple = hasNonSimpleParams(arena, f.params, f.param_defaults);
                if (bodyHasUseStrict(arena, f.body) and non_simple) {
                    return .{ .span = f.span, .message = "Illegal 'use strict' directive in function with non-simple parameter list" };
                }
                if (non_simple or f.is_async or f.is_generator) {
                    if (checkDuplicateParams(arena, alloc, f.params)) |err| return err;
                }
                if (checkFunctionBody(arena, alloc, f.params, f.body)) |err| return err;
            },
            .arrow_fn => |f| {
                if (bodyHasUseStrict(arena, f.body) and hasNonSimpleParams(arena, f.params, f.param_defaults)) {
                    return .{ .span = f.span, .message = "Illegal 'use strict' directive in function with non-simple parameter list" };
                }
                if (checkDuplicateParams(arena, alloc, f.params)) |err| return err;
                if (checkFunctionBody(arena, alloc, f.params, f.body)) |err| return err;
            },
            else => {},
        }
    }
    return null;
}

fn checkDuplicateParams(arena: *const ast.Arena, alloc: std.mem.Allocator, params: []const NodeId) ?Error {
    if (params.len == 0) return null;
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
    for (body.block.body) |sid| {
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
                        if (declareLexical(alloc, cur, ident.name, .class_decl, ident.span)) |err| return err;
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

    // Pass 2: recurse into nested blocks and functions.
    for (stmts) |sid| {
        if (checkStmt(arena, alloc, sid, scopes)) |err| return err;
    }
    return null;
}

fn checkStmt(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    sid: NodeId,
    scopes: *std.ArrayListUnmanaged(*Scope),
) ?Error {
    switch (arena.get(sid).*) {
        .block => |b| {
            var block_scope = Scope{ .is_fn_or_program = false };
            defer block_scope.deinit(alloc);
            scopes.append(alloc, &block_scope) catch return null;
            const err = checkStmtList(arena, alloc, b.body, scopes);
            _ = scopes.pop();
            return err;
        },
        .if_stmt => |s| {
            if (checkStmt(arena, alloc, s.consequent, scopes)) |err| return err;
            if (s.alternate) |alt| return checkStmt(arena, alloc, alt, scopes);
        },
        .while_stmt => |s| return checkStmt(arena, alloc, s.body, scopes),
        .for_stmt => |s| {
            var for_scope = Scope{ .is_fn_or_program = false };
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
                }
            }
            if (err == null) err = checkStmt(arena, alloc, s.body, scopes);
            _ = scopes.pop();
            return err;
        },
        .try_stmt => |t| {
            if (checkStmt(arena, alloc, t.block, scopes)) |err| return err;
            if (t.handler) |h| {
                var catch_scope = Scope{ .is_fn_or_program = false };
                defer catch_scope.deinit(alloc);
                scopes.append(alloc, &catch_scope) catch return null;
                var err: ?Error = null;
                if (h.param) |p| {
                    err = checkPatBinding(arena, alloc, p, .let_decl, &catch_scope, scopes);
                }
                if (err == null) err = checkStmt(arena, alloc, h.body, scopes);
                _ = scopes.pop();
                if (err != null) return err;
            }
            if (t.finalizer) |f| return checkStmt(arena, alloc, f, scopes);
        },
        .labeled_stmt => |l| return checkStmt(arena, alloc, l.body, scopes),
        .switch_stmt => |sw| {
            var sw_scope = Scope{ .is_fn_or_program = false };
            defer sw_scope.deinit(alloc);
            scopes.append(alloc, &sw_scope) catch return null;
            for (sw.cases) |c| {
                if (checkStmtList(arena, alloc, c.body, scopes)) |err| {
                    _ = scopes.pop();
                    return err;
                }
            }
            _ = scopes.pop();
        },
        .fn_decl => |f| {
            return checkFunctionBody(arena, alloc, f.params, f.body);
        },
        else => {},
    }
    return null;
}

fn checkFunctionBody(arena: *const ast.Arena, alloc: std.mem.Allocator, params: []const NodeId, body_id: NodeId) ?Error {
    const body = arena.get(body_id).*;
    if (body != .block) return null;
    var fn_scope = Scope{ .is_fn_or_program = true };
    defer fn_scope.deinit(alloc);
    var scopes = std.ArrayListUnmanaged(*Scope).empty;
    defer scopes.deinit(alloc);
    scopes.append(alloc, &fn_scope) catch return null;
    for (params) |pid| {
        if (checkPatBinding(arena, alloc, pid, .param, &fn_scope, &scopes)) |_| {}
    }
    return checkStmtList(arena, alloc, body.block.body, &scopes);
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
        // Two plain function declarations may coexist in non-strict script mode.
        if (prev == .fn_decl and kind == .fn_decl) return null;
        // Function declaration may shadow a parameter in non-strict mode.
        if (prev == .param and kind == .fn_decl) return null;
        return .{ .span = span, .message = "Identifier has already been declared" };
    }
    if (scope.vars.contains(name)) {
        if (kind == .fn_decl) return null;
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
    // Hoist up to the enclosing function/program scope, checking every intermediate lexical scope.
    var idx = scopes.items.len;
    while (idx > 0) {
        idx -= 1;
        const s = scopes.items[idx];
        if (s.lexical.get(name)) |prev| {
            if (prev != .param and (prev != .fn_decl or !s.is_fn_or_program)) {
                return .{ .span = span, .message = "Identifier has already been declared" };
            }
        }
        s.vars.put(alloc, name, {}) catch return null;
        if (s.is_fn_or_program) break;
    }
    return null;
}
