const std = @import("std");

const ast = @import("ast");
const lexer = @import("lexer");

const NodeId = ast.NodeId;

pub const DecoratorConfig = struct {
    legacy: bool = false,
    emit_metadata: bool = false,
    /// Set when stage-3 lowering handled at least one class (the
    /// __esDecorate helpers must be prepended).
    stage3_needed: ?*bool = null,
};

const ZERO_SPAN = lexer.token.Span{ .start = 0, .end = 0, .line = 1, .col = 1 };

// TypeScript-compatible __decorate: handles both class (2 args) and member (4 args).
const DECORATE_HELPER: []const u8 =
    "var __decorate = function(decorators, target, key, desc) { var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d; for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r; return c > 3 && r && Object.defineProperty(target, key, r), r; };";

const METADATA_HELPER: []const u8 =
    "var __metadata = function(k, v) { if (typeof Reflect === \"object\" && typeof Reflect.metadata === \"function\") return Reflect.metadata(k, v); };";

const PARAM_HELPER: []const u8 =
    "var __param = function(paramIndex, decorator) { return function(target, key) { decorator(target, key, paramIndex); }; };";

// Stage 3 decorator helpers (mirroring tsc's emit semantics):
// __esDecorate resolves the target from ctor+static, fetches/updates
// the property descriptor, and installs replacements; class
// decorators operate on a {value} descriptor threaded by the caller.
const ES_DECORATE_HELPERS: []const u8 =
    "var __runInitializers = function (thisArg, initializers, value) { var useValue = arguments.length > 2; for (var i = 0; i < initializers.length; i++) { value = useValue ? initializers[i].call(thisArg, value) : initializers[i].call(thisArg); } return useValue ? value : void 0; };\n" ++
    "var __esDecorate = function (ctor, descriptorIn, decorators, contextIn, initializers, extraInitializers) { function accept(f) { if (f !== void 0 && typeof f !== \"function\") throw new TypeError(\"Function expected\"); return f; } var kind = contextIn.kind, key = kind === \"getter\" ? \"get\" : kind === \"setter\" ? \"set\" : \"value\", target = !descriptorIn && ctor ? contextIn[\"static\"] ? ctor : ctor.prototype : null, descriptor = descriptorIn || (target ? Object.getOwnPropertyDescriptor(target, contextIn.name) : {}), _, done = false; for (var i = decorators.length - 1; i >= 0; i--) { var context = {}; for (var p in contextIn) context[p] = p === \"access\" ? {} : contextIn[p]; for (var p in contextIn.access) context.access[p] = contextIn.access[p]; context.addInitializer = function (f) { if (done) throw new TypeError(\"Cannot add initializers after decoration has completed\"); extraInitializers.push(accept(f || null)); }; var result = (0, decorators[i])(kind === \"accessor\" ? { get: descriptor.get, set: descriptor.set } : descriptor[key], context); if (kind === \"accessor\") { if (result === void 0) continue; if (result === null || typeof result !== \"object\") throw new TypeError(\"Object expected\"); if (_ = accept(result.get)) descriptor.get = _; if (_ = accept(result.set)) descriptor.set = _; if (_ = accept(result.init)) initializers.unshift(_); } else if (_ = accept(result)) { if (kind === \"field\") initializers.unshift(_); else descriptor[key] = _; } } if (target) Object.defineProperty(target, contextIn.name, descriptor); done = true; };\n" ++
    "var __propKey = function (x) { return typeof x === \"symbol\" ? x : \"\".concat(x); };\n";

const MemberInfo = struct {
    decorators: []const NodeId,
    param_decorators: []const []const NodeId,
    param_types: []const ?NodeId,
    return_type: ?NodeId,
    key_id: NodeId,
    kind: ast.ClassMemberKind,
    is_static: bool,
    is_computed: bool,
    is_async: bool,
    is_readonly: bool = false,
    is_private: bool = false,
};

/// Main entry point for decorator transformation
pub fn transformDecorators(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    program_id: NodeId,
) !void {
    const original_body = arena.get(program_id).program.body;

    var new_body = std.ArrayListUnmanaged(NodeId).empty;
    defer new_body.deinit(alloc);

    var needs_decorate_helper = false;
    var needs_metadata_helper = false;
    var needs_param_helper = false;
    var needs_stage3_helpers = false;

    if (cfg.legacy) {
        // Legacy decorator handling
        try transformLegacyDecorators(arena, alloc, cfg, original_body, &new_body, &needs_decorate_helper, &needs_metadata_helper, &needs_param_helper);
    } else {
        // Stage 3 lowering (subset): decorated methods/accessors and
        // class decorators are lowered via __esDecorate; unsupported
        // shapes (decorated fields/accessors/private members, param
        // decorators) are preserved as-is.
        var cfg3 = cfg;
        cfg3.stage3_needed = &needs_stage3_helpers;
        try transformStage3Decorators(arena, alloc, cfg3, original_body, &new_body);
    }

    // Prepend helpers.
    var final_body = std.ArrayListUnmanaged(NodeId).empty;
    defer final_body.deinit(alloc);

    if (needs_stage3_helpers) {
        const h = try arena.push(.{ .raw_js = .{ .code = ES_DECORATE_HELPERS, .span = ZERO_SPAN } });
        try final_body.append(alloc, h);
    }
    if (needs_decorate_helper) {
        const h = try arena.push(.{ .raw_js = .{ .code = DECORATE_HELPER, .span = ZERO_SPAN } });
        try final_body.append(alloc, h);
    }
    if (needs_metadata_helper and cfg.emit_metadata) {
        const h = try arena.push(.{ .raw_js = .{ .code = METADATA_HELPER, .span = ZERO_SPAN } });
        try final_body.append(alloc, h);
    }
    if (needs_param_helper and cfg.legacy) {
        const h = try arena.push(.{ .raw_js = .{ .code = PARAM_HELPER, .span = ZERO_SPAN } });
        try final_body.append(alloc, h);
    }
    try final_body.appendSlice(alloc, new_body.items);
    arena.getMut(program_id).program.body = try final_body.toOwnedSlice(alloc);
}

fn transformStage3Decorators(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    original_body: []const NodeId,
    new_body: *std.ArrayListUnmanaged(NodeId),
) !void {
    var dummy1 = false;
    var dummy2 = false;
    var dummy3 = false;
    const lowered = try transformLegacyBody(arena, alloc, cfg, original_body, &dummy1, &dummy2, &dummy3);
    defer alloc.free(lowered);
    try new_body.appendSlice(alloc, lowered);
}

fn transformLegacyDecorators(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    original_body: []const NodeId,
    new_body: *std.ArrayListUnmanaged(NodeId),
    needs_decorate_helper: *bool,
    needs_metadata_helper: *bool,
    needs_param_helper: *bool,
) anyerror!void {
    const lowered = try transformLegacyBody(arena, alloc, cfg, original_body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
    defer alloc.free(lowered);
    try new_body.appendSlice(alloc, lowered);
}

/// Lower decorated classes in one statement list, recursing into nested
/// statement containers first so decorated classes inside blocks,
/// functions, methods and namespaces are lowered too (previously only
/// top-level classes were handled).
fn transformLegacyBody(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    body: []const NodeId,
    needs_decorate_helper: *bool,
    needs_metadata_helper: *bool,
    needs_param_helper: *bool,
) anyerror![]NodeId {
    if (!cfg.legacy) {
        return transformStage3Body(arena, alloc, cfg, body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
    }
    var out = std.ArrayListUnmanaged(NodeId).empty;
    errdefer out.deinit(alloc);
    for (body) |stmt_id| {
        try transformNestedInStmt(arena, alloc, cfg, stmt_id, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        const n = arena.get(stmt_id);

        // --- export class X {} with decorators ---
        if (n.* == .export_decl) {
            switch (n.export_decl.kind) {
                .decl => |inner_id| {
                    const inner = arena.get(inner_id);
                    if (inner.* == .class_decl and
                        (classHasDecoratorsOrMembersWithDecorators(arena, inner.class_decl) or classHasConstructorParamDecoratorsArena(arena, inner.class_decl)))
                    {
                        try handleDecoratedExportClass(
                            arena,
                            alloc,
                            cfg,
                            inner_id,
                            inner.class_decl,
                            &out,
                            needs_decorate_helper,
                            needs_metadata_helper,
                            needs_param_helper,
                        );
                        continue;
                    }
                },
                .default_decl => |inner_id| {
                    const inner = arena.get(inner_id);
                    if (inner.* == .class_decl and
                        (classHasDecoratorsOrMembersWithDecorators(arena, inner.class_decl) or classHasConstructorParamDecoratorsArena(arena, inner.class_decl)))
                    {
                        try handleDecoratedExportDefaultClass(
                            arena,
                            alloc,
                            cfg,
                            inner_id,
                            inner.class_decl,
                            &out,
                            needs_decorate_helper,
                            needs_metadata_helper,
                            needs_param_helper,
                        );
                        continue;
                    }
                },
                else => {},
            }
        }

        // --- const C = class {} whose class/members carry decorators ---
        if (n.* == .var_decl) {
            if (try handleDecoratedVarClassExpr(arena, alloc, cfg, stmt_id, false, &out, needs_decorate_helper, needs_metadata_helper, needs_param_helper)) continue;
        }
        if (n.* == .export_decl) {
            switch (n.export_decl.kind) {
                .decl => |inner_id| {
                    if (arena.get(inner_id).* == .var_decl) {
                        if (try handleDecoratedVarClassExpr(arena, alloc, cfg, inner_id, true, &out, needs_decorate_helper, needs_metadata_helper, needs_param_helper)) continue;
                    }
                },
                else => {},
            }
        }

        // --- class X {} with decorators (no export) ---
        if (n.* == .class_decl and
            (classHasDecoratorsOrMembersWithDecorators(arena, n.class_decl) or classHasConstructorParamDecoratorsArena(arena, n.class_decl)))
        {
            try handleDecoratedClass(
                arena,
                alloc,
                cfg,
                stmt_id,
                n.class_decl,
                &out,
                needs_decorate_helper,
                needs_metadata_helper,
                needs_param_helper,
            );
            continue;
        }

        try out.append(alloc, stmt_id);
    }
    return out.toOwnedSlice(alloc);
}

/// Transform a single statement occupying a body-less slot (e.g. an
/// if-consequent). If lowering expands it to multiple statements, wrap
/// the result in a block so the slot still holds one statement.
fn transformStmtSlot(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    stmt_id: NodeId,
    needs_decorate_helper: *bool,
    needs_metadata_helper: *bool,
    needs_param_helper: *bool,
) anyerror!NodeId {
    const out = try transformLegacyBody(arena, alloc, cfg, &.{stmt_id}, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
    if (out.len == 1 and out[0] == stmt_id) {
        alloc.free(out);
        return stmt_id;
    }
    const span = arena.get(stmt_id).span();
    return arena.push(.{ .block = .{ .body = out, .span = span } });
}

fn transformClassMemberBodies(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    members: []const ast.ClassMember,
    needs_decorate_helper: *bool,
    needs_metadata_helper: *bool,
    needs_param_helper: *bool,
) anyerror!void {
    for (members) |m| {
        if (m.value) |v| {
            if (arena.get(v).* == .fn_expr) {
                try transformNestedInStmt(arena, alloc, cfg, arena.get(v).fn_expr.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            } else {
                try transformExprContainers(arena, alloc, cfg, v, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            }
        }
    }
}

/// Recurse into statement containers nested inside `stmt_id`, lowering
/// decorated classes found there. Node pointers are never held across
/// calls that may push nodes (arena reallocation); always re-acquire
/// by id after recursing.
fn transformNestedInStmt(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    stmt_id: NodeId,
    needs_decorate_helper: *bool,
    needs_metadata_helper: *bool,
    needs_param_helper: *bool,
) anyerror!void {
    switch (arena.get(stmt_id).*) {
        .block => |b| {
            const new_body = try transformLegacyBody(arena, alloc, cfg, b.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            arena.getMut(stmt_id).block.body = new_body;
        },
        .program => |p| {
            const new_body = try transformLegacyBody(arena, alloc, cfg, p.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            arena.getMut(stmt_id).program.body = new_body;
        },
        .if_stmt => |s| {
            const cons = try transformStmtSlot(arena, alloc, cfg, s.consequent, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            arena.getMut(stmt_id).if_stmt.consequent = cons;
            if (s.alternate) |alt| {
                const new_alt = try transformStmtSlot(arena, alloc, cfg, alt, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
                arena.getMut(stmt_id).if_stmt.alternate = new_alt;
            }
            try transformExprContainers(arena, alloc, cfg, s.cond, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .for_stmt => |s| {
            if (s.init) |init| try transformNestedInStmt(arena, alloc, cfg, init, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            if (s.cond) |c| try transformExprContainers(arena, alloc, cfg, c, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            if (s.update) |u| try transformExprContainers(arena, alloc, cfg, u, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            const body = try transformStmtSlot(arena, alloc, cfg, s.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            arena.getMut(stmt_id).for_stmt.body = body;
        },
        .while_stmt => |s| {
            try transformExprContainers(arena, alloc, cfg, s.cond, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            const body = try transformStmtSlot(arena, alloc, cfg, s.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            arena.getMut(stmt_id).while_stmt.body = body;
        },
        .labeled_stmt => |s| {
            const body = try transformStmtSlot(arena, alloc, cfg, s.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            arena.getMut(stmt_id).labeled_stmt.body = body;
        },
        .try_stmt => |s| {
            try transformNestedInStmt(arena, alloc, cfg, s.block, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            if (s.handler) |h| try transformNestedInStmt(arena, alloc, cfg, h.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            if (s.finalizer) |f| {
                const new_f = try transformStmtSlot(arena, alloc, cfg, f, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
                arena.getMut(stmt_id).try_stmt.finalizer = new_f;
            }
        },
        .switch_stmt => |s| {
            try transformExprContainers(arena, alloc, cfg, s.disc, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            for (0..s.cases.len) |ci| {
                const case_body = arena.get(stmt_id).switch_stmt.cases[ci].body;
                if (arena.get(stmt_id).switch_stmt.cases[ci].cond) |c| {
                    try transformExprContainers(arena, alloc, cfg, c, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
                }
                const new_body = try transformLegacyBody(arena, alloc, cfg, case_body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
                arena.getMut(stmt_id).switch_stmt.cases[ci].body = new_body;
            }
        },
        .fn_decl => |f| try transformNestedInStmt(arena, alloc, cfg, f.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .export_decl => |e| switch (e.kind) {
            .decl => |d| try transformNestedInStmt(arena, alloc, cfg, d, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
            .default_decl => |d| try transformNestedInStmt(arena, alloc, cfg, d, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
            .default_expr => |x| try transformExprContainers(arena, alloc, cfg, x, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
            else => {},
        },
        .class_decl => |c| try transformClassMemberBodies(arena, alloc, cfg, c.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .class_expr => |c| try transformClassMemberBodies(arena, alloc, cfg, c.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .ts_namespace => |ns| {
            const new_body = try transformLegacyBody(arena, alloc, cfg, ns.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            arena.getMut(stmt_id).ts_namespace.body = new_body;
        },
        .var_decl => |v| {
            for (v.declarators) |d| {
                if (d.init) |init| try transformExprContainers(arena, alloc, cfg, init, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            }
        },
        .return_stmt => |s| {
            if (s.argument) |a| try transformExprContainers(arena, alloc, cfg, a, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .throw_stmt => |s| try transformExprContainers(arena, alloc, cfg, s.argument, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .expr_stmt => |s| try transformExprContainers(arena, alloc, cfg, s.expr, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        else => {},
    }
}

/// Recurse into expression-position containers (function/arrow bodies,
/// class expressions) looking for nested decorated classes.
fn transformExprContainers(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    expr_id: NodeId,
    needs_decorate_helper: *bool,
    needs_metadata_helper: *bool,
    needs_param_helper: *bool,
) anyerror!void {
    switch (arena.get(expr_id).*) {
        .fn_expr => |f| try transformNestedInStmt(arena, alloc, cfg, f.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .arrow_fn => |f| try transformNestedInStmt(arena, alloc, cfg, f.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .class_expr => |c| try transformClassMemberBodies(arena, alloc, cfg, c.body, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .call_expr => |c| {
            try transformExprContainers(arena, alloc, cfg, c.callee, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            for (c.args) |a| try transformExprContainers(arena, alloc, cfg, a.expr, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .new_expr => |c| {
            try transformExprContainers(arena, alloc, cfg, c.callee, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            for (c.args) |a| try transformExprContainers(arena, alloc, cfg, a.expr, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .binary_expr => |b| {
            try transformExprContainers(arena, alloc, cfg, b.left, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            try transformExprContainers(arena, alloc, cfg, b.right, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .unary_expr => |u| try transformExprContainers(arena, alloc, cfg, u.argument, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .update_expr => |u| try transformExprContainers(arena, alloc, cfg, u.argument, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .assign_expr => |a| {
            try transformExprContainers(arena, alloc, cfg, a.left, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            try transformExprContainers(arena, alloc, cfg, a.right, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .cond_expr => |c| {
            try transformExprContainers(arena, alloc, cfg, c.cond, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            try transformExprContainers(arena, alloc, cfg, c.consequent, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            try transformExprContainers(arena, alloc, cfg, c.alternate, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .seq_expr => |s| {
            for (s.exprs) |e| try transformExprContainers(arena, alloc, cfg, e, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .member_expr => |m| {
            try transformExprContainers(arena, alloc, cfg, m.object, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            if (m.computed) try transformExprContainers(arena, alloc, cfg, m.prop, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .object_expr => |o| {
            for (o.props) |prop| {
                switch (prop) {
                    .kv => |kv| try transformExprContainers(arena, alloc, cfg, kv.value, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
                    .shorthand => |s| try transformExprContainers(arena, alloc, cfg, s, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
                    .spread => |s| try transformExprContainers(arena, alloc, cfg, s, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
                    .method => |m| try transformExprContainers(arena, alloc, cfg, m.value, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
                }
            }
        },
        .array_expr => |a| {
            for (a.elements) |el| {
                if (el) |e| try transformExprContainers(arena, alloc, cfg, e, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            }
        },
        .template_lit => |t| {
            for (t.exprs) |e| try transformExprContainers(arena, alloc, cfg, e, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .tagged_template => |t| {
            try transformExprContainers(arena, alloc, cfg, t.tag, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            try transformExprContainers(arena, alloc, cfg, t.quasi, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .spread_elem => |s| try transformExprContainers(arena, alloc, cfg, s.argument, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .yield_expr => |y| {
            if (y.argument) |a| try transformExprContainers(arena, alloc, cfg, a, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .await_expr => |a| try transformExprContainers(arena, alloc, cfg, a.argument, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .ts_as_expr => |e| try transformExprContainers(arena, alloc, cfg, e.expr, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .ts_satisfies => |e| try transformExprContainers(arena, alloc, cfg, e.expr, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .ts_non_null => |e| try transformExprContainers(arena, alloc, cfg, e.expr, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .ts_instantiation => |e| try transformExprContainers(arena, alloc, cfg, e.expr, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .ts_type_assert => |e| try transformExprContainers(arena, alloc, cfg, e.expr, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .assign_pat => |p| {
            try transformExprContainers(arena, alloc, cfg, p.left, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
            try transformExprContainers(arena, alloc, cfg, p.right, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .rest_elem => |r| try transformExprContainers(arena, alloc, cfg, r.argument, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
        .jsx_element => |e| {
            for (e.opening.attrs) |attr| switch (attr) {
                .named => |kv| {
                    if (kv.value) |v| try transformExprContainers(arena, alloc, cfg, v, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
                },
                .spread => |sv| try transformExprContainers(arena, alloc, cfg, sv, needs_decorate_helper, needs_metadata_helper, needs_param_helper),
            };
            for (e.children) |child| try transformExprContainers(arena, alloc, cfg, child, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .jsx_fragment => |f| {
            for (f.children) |child| try transformExprContainers(arena, alloc, cfg, child, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        .jsx_expr_container => |c| {
            if (c.expr) |e| try transformExprContainers(arena, alloc, cfg, e, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        },
        else => {},
    }
}

/// Check if class has decorators or members with decorators
fn classHasDecoratorsOrMembersWithDecorators(arena: *const ast.Arena, class: *const ast.ClassDecl) bool {
    if (class.decorators.len > 0) return true;
    for (class.body) |member| {
        if (member.decorators.len > 0) return true;
        // Only callable members store an fn_expr in `value`; fields now keep
        // their initializer expression there instead.
        switch (member.kind) {
            .method, .getter, .setter, .constructor => {
                if (member.value) |v| {
                    const f = arena.get(v).fn_expr;
                    for (f.param_decorators) |decs| if (decs.len > 0) return true;
                }
            },
            else => {},
        }
    }
    return false;
}

/// Check if class has constructor parameter decorators
fn classHasConstructorParamDecoratorsArena(arena: *const ast.Arena, class: *const ast.ClassDecl) bool {
    for (class.body) |member| {
        if (member.kind != .constructor) continue;
        const v = member.value orelse continue;
        const f = arena.get(v).fn_expr;
        for (f.param_decorators) |decs| if (decs.len > 0) return true;
    }
    return false;
}

fn makeIdent(arena: *ast.Arena, name: []const u8) !NodeId {
    return arena.push(.{ .ident = .{ .name = name, .span = ZERO_SPAN } });
}

fn makeVarDecl(arena: *ast.Arena, alloc: std.mem.Allocator, name: []const u8, init: NodeId) !NodeId {
    const id = try makeIdent(arena, name);
    const declarator = try alloc.alloc(ast.VarDeclarator, 1);
    declarator[0] = .{ .id = id, .init = init, .type_ann = null, .span = ZERO_SPAN };
    return arena.push(.{ .var_decl = .{ .kind = .@"var", .declarators = declarator, .span = ZERO_SPAN } });
}

// ---- Stage 3 lowering (subset) ----

fn s3StrLit(arena: *ast.Arena, alloc: std.mem.Allocator, text: []const u8) !NodeId {
    var raw = std.ArrayListUnmanaged(u8).empty;
    defer raw.deinit(alloc);
    try raw.append(alloc, '"');
    for (text) |c| {
        if (c == '"' or c == '\\') try raw.append(alloc, '\\');
        try raw.append(alloc, c);
    }
    try raw.append(alloc, '"');
    return arena.push(.{ .str_lit = .{ .raw = try raw.toOwnedSlice(alloc), .value = text, .span = ZERO_SPAN } });
}

fn s3Null(arena: *ast.Arena) !NodeId {
    return arena.push(.{ .null_lit = .{ .span = ZERO_SPAN } });
}

fn s3Call(arena: *ast.Arena, alloc: std.mem.Allocator, callee: NodeId, args: []const NodeId) !NodeId {
    const argobjs = try alloc.alloc(ast.Argument, args.len);
    for (args, 0..) |a, i| argobjs[i] = .{ .expr = a, .spread = false };
    return arena.push(.{ .call_expr = .{ .callee = callee, .type_args = &.{}, .args = argobjs, .optional = false, .span = ZERO_SPAN } });
}

fn s3Member(arena: *ast.Arena, obj: NodeId, prop: NodeId, computed: bool) !NodeId {
    return arena.push(.{ .member_expr = .{ .object = obj, .prop = prop, .computed = computed, .optional = false, .span = ZERO_SPAN } });
}

fn s3Array(arena: *ast.Arena, alloc: std.mem.Allocator, elems: []const NodeId) !NodeId {
    const arr = try alloc.alloc(?NodeId, elems.len);
    for (elems, 0..) |e, i| arr[i] = e;
    return arena.push(.{ .array_expr = .{ .elements = arr, .span = ZERO_SPAN } });
}

fn s3Object(arena: *ast.Arena, alloc: std.mem.Allocator, pairs: []const [2]NodeId) !NodeId {
    const props = try alloc.alloc(ast.ObjectProp, pairs.len);
    for (pairs, 0..) |p, i| props[i] = .{ .kv = .{ .key = p[0], .value = p[1], .computed = false, .span = ZERO_SPAN } };
    return arena.push(.{ .object_expr = .{ .props = props, .span = ZERO_SPAN } });
}

fn s3Arrow(arena: *ast.Arena, alloc: std.mem.Allocator, param_names: []const []const u8, body: NodeId) !NodeId {
    const ids = try alloc.alloc(NodeId, param_names.len);
    for (param_names, 0..) |n, i| ids[i] = try makeIdent(arena, n);
    const nulls = try alloc.alloc(?NodeId, param_names.len);
    for (nulls) |*v| v.* = null;
    const p = try alloc.create(ast.ArrowFn);
    p.* = .{
        .type_params = &.{},
        .params = ids,
        .param_types = nulls,
        .param_defaults = nulls,
        .body = body,
        .is_async = false,
        .is_expr_body = arena.get(body).* != .block,
        .span = ZERO_SPAN,
    };
    return arena.push(.{ .arrow_fn = p });
}

fn s3ExprStmt(arena: *ast.Arena, expr: NodeId) !NodeId {
    return arena.push(.{ .expr_stmt = .{ .expr = expr, .span = ZERO_SPAN } });
}

fn s3Eligible(arena: *ast.Arena, body: []const ast.ClassMember) bool {
    for (body) |m| {
        if (m.value) |v| {
            if (arena.get(v).* == .fn_expr) {
                for (arena.get(v).fn_expr.param_decorators) |decs| {
                    if (decs.len > 0) return false;
                }
            }
        }
        if (m.decorators.len == 0) continue;
        if (m.kind != .method and m.kind != .getter and m.kind != .setter and m.kind != .field and m.kind != .auto_accessor) return false;
    }
    return true;
}

fn s3PrivateKeyName(arena: *const ast.Arena, key_id: NodeId) ?[]const u8 {
    const kn = arena.get(key_id);
    if (kn.* == .ident and std.mem.startsWith(u8, kn.ident.name, "#")) return kn.ident.name;
    return null;
}

fn s3NameExpr(arena: *ast.Arena, alloc: std.mem.Allocator, info: MemberInfo) !NodeId {
    if (info.is_computed) {
        const callee = try makeIdent(arena, "__propKey");
        return s3Call(arena, alloc, callee, &.{info.key_id});
    }
    const kn = arena.get(info.key_id);
    switch (kn.*) {
        .str_lit, .num_lit => return info.key_id,
        .ident => return s3StrLit(arena, alloc, kn.ident.name),
        else => {
            const callee = try makeIdent(arena, "__propKey");
            return s3Call(arena, alloc, callee, &.{info.key_id});
        },
    }
}

fn s3Access(arena: *ast.Arena, alloc: std.mem.Allocator, info: MemberInfo, name_expr: NodeId) !NodeId {
    var pairs = std.ArrayListUnmanaged([2]NodeId).empty;
    defer pairs.deinit(alloc);
    const target = try makeIdent(arena, "target");
    // has: (target) => <name> in target
    const has_key = try s3StrLit(arena, alloc, "has");
    const in_expr = try arena.push(.{ .binary_expr = .{ .op = .in, .left = name_expr, .right = target, .span = ZERO_SPAN } });
    const has_arrow = try s3Arrow(arena, alloc, &.{"target"}, in_expr);
    try pairs.append(alloc, .{ has_key, has_arrow });
    if (info.kind == .method or info.kind == .getter or info.kind == .field or info.kind == .auto_accessor) {
        const get_key = try s3StrLit(arena, alloc, "get");
        const t2 = try makeIdent(arena, "target");
        const mem = try s3Member(arena, t2, name_expr, true);
        const get_arrow = try s3Arrow(arena, alloc, &.{"target"}, mem);
        try pairs.append(alloc, .{ get_key, get_arrow });
    }
    if (info.kind == .setter or info.kind == .field or info.kind == .auto_accessor) {
        const set_key = try s3StrLit(arena, alloc, "set");
        const t3 = try makeIdent(arena, "target");
        const value_id = try makeIdent(arena, "value");
        const mem = try s3Member(arena, t3, name_expr, true);
        const assign = try arena.push(.{ .assign_expr = .{ .op = .eq, .left = mem, .right = value_id, .span = ZERO_SPAN } });
        const stmt = try s3ExprStmt(arena, assign);
        const blk = try arena.push(.{ .block = .{ .body = try alloc.dupe(NodeId, &.{stmt}), .span = ZERO_SPAN } });
        const set_arrow = try s3Arrow(arena, alloc, &.{ "target", "value" }, blk);
        try pairs.append(alloc, .{ set_key, set_arrow });
    }
    return s3Object(arena, alloc, pairs.items);
}

fn s3RunInitializersStmt(arena: *ast.Arena, alloc: std.mem.Allocator, extra_name: []const u8) !NodeId {
    const callee = try makeIdent(arena, "__runInitializers");
    const this_id = try makeIdent(arena, "this");
    const extra_id = try makeIdent(arena, extra_name);
    const call = try s3Call(arena, alloc, callee, &.{ this_id, extra_id });
    return s3ExprStmt(arena, call);
}

fn s3InjectCtor(arena: *ast.Arena, alloc: std.mem.Allocator, body_owner: *[]ast.ClassMember, extra_name: []const u8, is_derived: bool) !void {
    const run_stmt = try s3RunInitializersStmt(arena, alloc, extra_name);
    for (body_owner.*) |*m| {
        if (m.kind != .constructor) continue;
        const v = m.value orelse continue;
        if (arena.get(v).* != .fn_expr) continue;
        const body_node = arena.get(v).fn_expr.body;
        if (arena.get(body_node).* != .block) continue;
        const old = arena.get(body_node).block.body;
        var insert_at: usize = 0;
        if (is_derived and old.len > 0 and arena.get(old[0]).* == .expr_stmt) {
            const e = arena.get(old[0]).expr_stmt.expr;
            if (arena.get(e).* == .call_expr) {
                const callee = arena.get(e).call_expr.callee;
                if (arena.get(callee).* == .ident and std.mem.eql(u8, arena.get(callee).ident.name, "super")) insert_at = 1;
            }
        }
        const new_body = try alloc.alloc(NodeId, old.len + 1);
        for (old[0..insert_at], 0..) |s, i| new_body[i] = s;
        new_body[insert_at] = run_stmt;
        for (old[insert_at..], 0..) |s, i| new_body[insert_at + 1 + i] = s;
        arena.getMut(body_node).block.body = new_body;
        return;
    }
    // Synthesize a constructor.
    const fn_p = try alloc.create(ast.FnExpr);
    var stmts = std.ArrayListUnmanaged(NodeId).empty;
    defer stmts.deinit(alloc);
    var param_ids = std.ArrayListUnmanaged(NodeId).empty;
    defer param_ids.deinit(alloc);
    if (is_derived) {
        const args_id = try makeIdent(arena, "args");
        const rest_id = try arena.push(.{ .rest_elem = .{ .argument = args_id, .span = ZERO_SPAN } });
        try param_ids.append(alloc, rest_id);
        const super_id = try makeIdent(arena, "super");
        const spread_arg = try alloc.alloc(ast.Argument, 1);
        spread_arg[0] = .{ .expr = args_id, .spread = true };
        const super_call = try arena.push(.{ .call_expr = .{ .callee = super_id, .type_args = &.{}, .args = spread_arg, .optional = false, .span = ZERO_SPAN } });
        try stmts.append(alloc, try s3ExprStmt(arena, super_call));
    }
    try stmts.append(alloc, run_stmt);
    const blk = try arena.push(.{ .block = .{ .body = try stmts.toOwnedSlice(alloc), .span = ZERO_SPAN } });
    const nulls = try alloc.alloc(?NodeId, param_ids.items.len);
    for (nulls) |*x| x.* = null;
    fn_p.* = .{
        .id = null,
        .type_params = &.{},
        .params = try param_ids.toOwnedSlice(alloc),
        .param_decorators = &.{},
        .param_types = nulls,
        .param_defaults = &.{},
        .param_access = &.{},
        .param_readonly = &.{},
        .body = blk,
        .return_type = null,
        .is_async = false,
        .is_generator = false,
        .span = ZERO_SPAN,
    };
    const fn_id = try arena.push(.{ .fn_expr = fn_p });
    const key_id = try makeIdent(arena, "constructor");
    const new_members = try alloc.alloc(ast.ClassMember, body_owner.*.len + 1);
    for (body_owner.*, 0..) |mm, i| new_members[i] = mm;
    new_members[new_members.len - 1] = .{
        .kind = .constructor,
        .key = key_id,
        .value = fn_id,
        .type_ann = null,
        .is_declare = false,
        .is_static = false,
        .is_computed = false,
        .accessibility = null,
        .is_abstract = false,
        .is_readonly = false,
        .decorators = &.{},
        .span = ZERO_SPAN,
    };
    body_owner.* = new_members;
}

const S3FieldInit = struct {
    member_info_idx: usize,
    init_var_name: []const u8,
    static_acc_var: ?[]const u8 = null,
    orig_init: ?NodeId = null,
    is_static: bool = false,
    is_accessor: bool = false,
};

const S3PrivateInfo = struct {
    member_info_idx: usize,
    access_var: []const u8,
    desc_var: ?[]const u8 = null,
    static_init_var: ?[]const u8 = null,
};

fn makeUninitializedVarDecl(arena: *ast.Arena, alloc: std.mem.Allocator, name: []const u8) !NodeId {
    const id = try makeIdent(arena, name);
    const declarator = try alloc.alloc(ast.VarDeclarator, 1);
    declarator[0] = .{ .id = id, .init = null, .type_ann = null, .span = ZERO_SPAN };
    return arena.push(.{ .var_decl = .{ .kind = .@"var", .declarators = declarator, .span = ZERO_SPAN } });
}

fn s3PrivateAccessObj(arena: *ast.Arena, alloc: std.mem.Allocator, kind: ast.ClassMemberKind, priv_name: []const u8) !NodeId {
    var pairs = std.ArrayListUnmanaged([2]NodeId).empty;
    defer pairs.deinit(alloc);
    const has_key = try s3StrLit(arena, alloc, "has");
    const in_expr = try arena.push(.{ .binary_expr = .{
        .op = .in,
        .left = try makeIdent(arena, priv_name),
        .right = try makeIdent(arena, "target"),
        .span = ZERO_SPAN,
    } });
    try pairs.append(alloc, .{ has_key, try s3Arrow(arena, alloc, &.{"target"}, in_expr) });
    if (kind == .method or kind == .getter or kind == .field or kind == .auto_accessor) {
        const get_key = try s3StrLit(arena, alloc, "get");
        const mem = try s3Member(arena, try makeIdent(arena, "target"), try makeIdent(arena, priv_name), false);
        try pairs.append(alloc, .{ get_key, try s3Arrow(arena, alloc, &.{"target"}, mem) });
    }
    if (kind == .setter or kind == .field or kind == .auto_accessor) {
        const set_key = try s3StrLit(arena, alloc, "set");
        const mem = try s3Member(arena, try makeIdent(arena, "target"), try makeIdent(arena, priv_name), false);
        const assign = try arena.push(.{ .assign_expr = .{ .op = .eq, .left = mem, .right = try makeIdent(arena, "value"), .span = ZERO_SPAN } });
        const stmt = try s3ExprStmt(arena, assign);
        const blk = try arena.push(.{ .block = .{ .body = try alloc.dupe(NodeId, &.{stmt}), .span = ZERO_SPAN } });
        try pairs.append(alloc, .{ set_key, try s3Arrow(arena, alloc, &.{ "target", "value" }, blk) });
    }
    return s3Object(arena, alloc, pairs.items);
}

fn s3MakePrivateDelegateFn(arena: *ast.Arena, alloc: std.mem.Allocator, desc_var: []const u8, kind: ast.ClassMemberKind) !NodeId {
    var stmts = std.ArrayListUnmanaged(NodeId).empty;
    var params = std.ArrayListUnmanaged(NodeId).empty;
    const desc_id = try makeIdent(arena, desc_var);
    const this_id = try makeIdent(arena, "this");
    switch (kind) {
        .method => {
            const args_id = try makeIdent(arena, "args");
            const rest_id = try arena.push(.{ .rest_elem = .{ .argument = args_id, .span = ZERO_SPAN } });
            try params.append(alloc, rest_id);
            const val_mem = try s3Member(arena, desc_id, try makeIdent(arena, "value"), false);
            const apply_mem = try s3Member(arena, val_mem, try makeIdent(arena, "apply"), false);
            const call = try s3Call(arena, alloc, apply_mem, &.{ this_id, args_id });
            try stmts.append(alloc, try arena.push(.{ .return_stmt = .{ .argument = call, .span = ZERO_SPAN } }));
        },
        .getter => {
            const get_mem = try s3Member(arena, desc_id, try makeIdent(arena, "get"), false);
            const call_mem = try s3Member(arena, get_mem, try makeIdent(arena, "call"), false);
            const call = try s3Call(arena, alloc, call_mem, &.{this_id});
            try stmts.append(alloc, try arena.push(.{ .return_stmt = .{ .argument = call, .span = ZERO_SPAN } }));
        },
        .setter => {
            const val_id = try makeIdent(arena, "value");
            try params.append(alloc, val_id);
            const set_mem = try s3Member(arena, desc_id, try makeIdent(arena, "set"), false);
            const call_mem = try s3Member(arena, set_mem, try makeIdent(arena, "call"), false);
            const call = try s3Call(arena, alloc, call_mem, &.{ this_id, val_id });
            try stmts.append(alloc, try s3ExprStmt(arena, call));
        },
        else => unreachable,
    }
    const blk = try arena.push(.{ .block = .{ .body = try stmts.toOwnedSlice(alloc), .span = ZERO_SPAN } });
    const param_slice = try params.toOwnedSlice(alloc);
    const nulls = try alloc.alloc(?NodeId, param_slice.len);
    for (nulls) |*x| x.* = null;
    const fn_p = try alloc.create(ast.FnExpr);
    fn_p.* = .{
        .id = null,
        .type_params = &.{},
        .params = param_slice,
        .param_decorators = &.{},
        .param_types = nulls,
        .param_defaults = &.{},
        .param_access = &.{},
        .param_readonly = &.{},
        .body = blk,
        .return_type = null,
        .is_async = false,
        .is_generator = false,
        .span = ZERO_SPAN,
    };
    return arena.push(.{ .fn_expr = fn_p });
}

fn s3FindPrivateInfo(priv_infos: []const S3PrivateInfo, info_idx: usize) ?S3PrivateInfo {
    for (priv_infos) |pi| {
        if (pi.member_info_idx == info_idx) return pi;
    }
    return null;
}

fn s3VoidZero(arena: *ast.Arena) !NodeId {
    const zero_lit = try arena.push(.{ .num_lit = .{ .raw = "0", .span = ZERO_SPAN } });
    return arena.push(.{ .unary_expr = .{ .op = .void, .prefix = true, .argument = zero_lit, .span = ZERO_SPAN } });
}

fn s3RunInitExpr(arena: *ast.Arena, alloc: std.mem.Allocator, receiver: NodeId, init_var_name: []const u8, orig_init: ?NodeId) !NodeId {
    const callee = try makeIdent(arena, "__runInitializers");
    const init_id = try makeIdent(arena, init_var_name);
    const val = orig_init orelse try s3VoidZero(arena);
    return s3Call(arena, alloc, callee, &.{ receiver, init_id, val });
}

fn s3MakeGetterSetterFn(arena: *ast.Arena, alloc: std.mem.Allocator, is_setter: bool, storage_expr: NodeId) !NodeId {
    var stmts = std.ArrayListUnmanaged(NodeId).empty;
    var params = std.ArrayListUnmanaged(NodeId).empty;
    if (is_setter) {
        const val_id = try makeIdent(arena, "value");
        try params.append(alloc, val_id);
        const assign = try arena.push(.{ .assign_expr = .{ .op = .eq, .left = storage_expr, .right = val_id, .span = ZERO_SPAN } });
        try stmts.append(alloc, try s3ExprStmt(arena, assign));
    } else {
        try stmts.append(alloc, try arena.push(.{ .return_stmt = .{ .argument = storage_expr, .span = ZERO_SPAN } }));
    }
    const blk = try arena.push(.{ .block = .{ .body = try stmts.toOwnedSlice(alloc), .span = ZERO_SPAN } });
    const param_slice = try params.toOwnedSlice(alloc);
    const nulls = try alloc.alloc(?NodeId, param_slice.len);
    for (nulls) |*x| x.* = null;
    const fn_p = try alloc.create(ast.FnExpr);
    fn_p.* = .{
        .id = null,
        .type_params = &.{},
        .params = param_slice,
        .param_decorators = &.{},
        .param_types = nulls,
        .param_defaults = &.{},
        .param_access = &.{},
        .param_readonly = &.{},
        .body = blk,
        .return_type = null,
        .is_async = false,
        .is_generator = false,
        .span = ZERO_SPAN,
    };
    return arena.push(.{ .fn_expr = fn_p });
}

/// Rewrite decorated fields and auto_accessors in a Stage 3 class body:
/// - Strips all member decorators.
/// - Instance decorated fields: `x = __runInitializers(this, _fieldInit_C_i, init);`
/// - Static decorated fields: `static s;` (init deferred until after __esDecorate).
/// - Instance decorated auto_accessors: `#_acc_i = __runInitializers(this, ...); get x()...; set x(v)...;`
/// - Static decorated auto_accessors: `static get x() { return _staticAcc_C_i; } static set x(v) { _staticAcc_C_i = v; }`
fn s3RewriteMembers(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    body_owner: *[]ast.ClassMember,
    class_name: []const u8,
    field_inits: *std.ArrayListUnmanaged(S3FieldInit),
    priv_infos: *std.ArrayListUnmanaged(S3PrivateInfo),
) !void {
    var new_members = std.ArrayListUnmanaged(ast.ClassMember).empty;
    var static_block_stmts = std.ArrayListUnmanaged(NodeId).empty;
    defer static_block_stmts.deinit(alloc);
    var info_idx: usize = 0;

    for (body_owner.*) |orig_m| {
        var m = orig_m;
        const had_decs = m.decorators.len > 0;
        m.decorators = &.{};

        if (!had_decs) {
            try new_members.append(alloc, m);
            continue;
        }

        const this_idx = info_idx;
        info_idx += 1;
        const priv_name_opt = s3PrivateKeyName(arena, m.key);

        if (priv_name_opt) |priv_name| {
            const access_var = try std.fmt.allocPrint(alloc, "_privAccess_{s}_{d}", .{ class_name, this_idx });
            const access_obj = try s3PrivateAccessObj(arena, alloc, m.kind, priv_name);
            const access_assign = try arena.push(.{ .assign_expr = .{
                .op = .eq,
                .left = try makeIdent(arena, access_var),
                .right = access_obj,
                .span = ZERO_SPAN,
            } });
            try static_block_stmts.append(alloc, try s3ExprStmt(arena, access_assign));

            if (m.kind == .method or m.kind == .getter or m.kind == .setter) {
                const desc_var = try std.fmt.allocPrint(alloc, "_privDesc_{s}_{d}", .{ class_name, this_idx });
                const prop_key: []const u8 = switch (m.kind) {
                    .getter => "get",
                    .setter => "set",
                    else => "value",
                };
                const orig_fn = m.value orelse try s3VoidZero(arena);
                const desc_obj = try s3Object(arena, alloc, &.{.{ try s3StrLit(arena, alloc, prop_key), orig_fn }});
                const desc_assign = try arena.push(.{ .assign_expr = .{
                    .op = .eq,
                    .left = try makeIdent(arena, desc_var),
                    .right = desc_obj,
                    .span = ZERO_SPAN,
                } });
                try static_block_stmts.append(alloc, try s3ExprStmt(arena, desc_assign));
                try priv_infos.append(alloc, .{
                    .member_info_idx = this_idx,
                    .access_var = access_var,
                    .desc_var = desc_var,
                });
                m.value = try s3MakePrivateDelegateFn(arena, alloc, desc_var, m.kind);
                try new_members.append(alloc, m);
                continue;
            }

            if (m.kind == .field) {
                const init_var = try std.fmt.allocPrint(alloc, "_fieldInit_{s}_{d}", .{ class_name, this_idx });
                try field_inits.append(alloc, .{
                    .member_info_idx = this_idx,
                    .init_var_name = init_var,
                    .orig_init = m.value,
                    .is_static = m.is_static,
                    .is_accessor = false,
                });
                if (m.is_static) {
                    const static_init_var = try std.fmt.allocPrint(alloc, "_privInit_{s}_{d}", .{ class_name, this_idx });
                    const mem = try s3Member(arena, try makeIdent(arena, "this"), try makeIdent(arena, priv_name), false);
                    const assign = try arena.push(.{ .assign_expr = .{ .op = .eq, .left = mem, .right = try makeIdent(arena, "v"), .span = ZERO_SPAN } });
                    const blk = try arena.push(.{ .block = .{ .body = try alloc.dupe(NodeId, &.{try s3ExprStmt(arena, assign)}), .span = ZERO_SPAN } });
                    const setter_arrow = try s3Arrow(arena, alloc, &.{"v"}, blk);
                    const init_assign = try arena.push(.{ .assign_expr = .{ .op = .eq, .left = try makeIdent(arena, static_init_var), .right = setter_arrow, .span = ZERO_SPAN } });
                    try static_block_stmts.append(alloc, try s3ExprStmt(arena, init_assign));
                    try priv_infos.append(alloc, .{
                        .member_info_idx = this_idx,
                        .access_var = access_var,
                        .static_init_var = static_init_var,
                    });
                    m.value = null;
                } else {
                    try priv_infos.append(alloc, .{
                        .member_info_idx = this_idx,
                        .access_var = access_var,
                    });
                    const this_id = try makeIdent(arena, "this");
                    m.value = try s3RunInitExpr(arena, alloc, this_id, init_var, m.value);
                }
                try new_members.append(alloc, m);
                continue;
            }

            if (m.kind == .auto_accessor) {
                const init_var = try std.fmt.allocPrint(alloc, "_fieldInit_{s}_{d}", .{ class_name, this_idx });
                const desc_var = try std.fmt.allocPrint(alloc, "_privDesc_{s}_{d}", .{ class_name, this_idx });
                try priv_infos.append(alloc, .{
                    .member_info_idx = this_idx,
                    .access_var = access_var,
                    .desc_var = desc_var,
                });
                var raw_getter: NodeId = undefined;
                var raw_setter: NodeId = undefined;
                if (m.is_static) {
                    const acc_var = try std.fmt.allocPrint(alloc, "_staticAcc_{s}_{d}", .{ class_name, this_idx });
                    try field_inits.append(alloc, .{
                        .member_info_idx = this_idx,
                        .init_var_name = init_var,
                        .static_acc_var = acc_var,
                        .orig_init = m.value,
                        .is_static = true,
                        .is_accessor = true,
                    });
                    raw_getter = try s3MakeGetterSetterFn(arena, alloc, false, try makeIdent(arena, acc_var));
                    raw_setter = try s3MakeGetterSetterFn(arena, alloc, true, try makeIdent(arena, acc_var));
                } else {
                    try field_inits.append(alloc, .{
                        .member_info_idx = this_idx,
                        .init_var_name = init_var,
                        .orig_init = m.value,
                        .is_static = false,
                        .is_accessor = true,
                    });
                    const backing_name = try std.fmt.allocPrint(alloc, "#_acc_{d}", .{this_idx});
                    const backing_key = try makeIdent(arena, backing_name);
                    const init_expr = try s3RunInitExpr(arena, alloc, try makeIdent(arena, "this"), init_var, m.value);
                    try new_members.append(alloc, .{
                        .kind = .field,
                        .key = backing_key,
                        .value = init_expr,
                        .type_ann = null,
                        .is_declare = false,
                        .is_static = false,
                        .is_computed = false,
                        .accessibility = null,
                        .is_abstract = false,
                        .is_readonly = false,
                        .decorators = &.{},
                        .span = m.span,
                    });
                    raw_getter = try s3MakeGetterSetterFn(arena, alloc, false, try s3Member(arena, try makeIdent(arena, "this"), try makeIdent(arena, backing_name), false));
                    raw_setter = try s3MakeGetterSetterFn(arena, alloc, true, try s3Member(arena, try makeIdent(arena, "this"), try makeIdent(arena, backing_name), false));
                }
                const desc_obj = try s3Object(arena, alloc, &.{
                    .{ try s3StrLit(arena, alloc, "get"), raw_getter },
                    .{ try s3StrLit(arena, alloc, "set"), raw_setter },
                });
                const desc_assign = try arena.push(.{ .assign_expr = .{
                    .op = .eq,
                    .left = try makeIdent(arena, desc_var),
                    .right = desc_obj,
                    .span = ZERO_SPAN,
                } });
                try static_block_stmts.append(alloc, try s3ExprStmt(arena, desc_assign));
                var gm = m;
                gm.kind = .getter;
                gm.value = try s3MakePrivateDelegateFn(arena, alloc, desc_var, .getter);
                var sm = m;
                sm.kind = .setter;
                sm.value = try s3MakePrivateDelegateFn(arena, alloc, desc_var, .setter);
                try new_members.append(alloc, gm);
                try new_members.append(alloc, sm);
                continue;
            }
        }

        if (m.kind == .field) {
            const init_var = try std.fmt.allocPrint(alloc, "_fieldInit_{s}_{d}", .{ class_name, this_idx });
            try field_inits.append(alloc, .{
                .member_info_idx = this_idx,
                .init_var_name = init_var,
                .orig_init = m.value,
                .is_static = m.is_static,
                .is_accessor = false,
            });
            if (m.is_static) {
                m.value = null;
            } else {
                const this_id = try makeIdent(arena, "this");
                m.value = try s3RunInitExpr(arena, alloc, this_id, init_var, m.value);
            }
            try new_members.append(alloc, m);
            continue;
        }

        if (m.kind == .auto_accessor) {
            const init_var = try std.fmt.allocPrint(alloc, "_fieldInit_{s}_{d}", .{ class_name, this_idx });
            if (m.is_static) {
                const acc_var = try std.fmt.allocPrint(alloc, "_staticAcc_{s}_{d}", .{ class_name, this_idx });
                try field_inits.append(alloc, .{
                    .member_info_idx = this_idx,
                    .init_var_name = init_var,
                    .static_acc_var = acc_var,
                    .orig_init = m.value,
                    .is_static = true,
                    .is_accessor = true,
                });
                const get_storage = try makeIdent(arena, acc_var);
                const set_storage = try makeIdent(arena, acc_var);
                const getter_fn = try s3MakeGetterSetterFn(arena, alloc, false, get_storage);
                const setter_fn = try s3MakeGetterSetterFn(arena, alloc, true, set_storage);
                var gm = m;
                gm.kind = .getter;
                gm.value = getter_fn;
                var sm = m;
                sm.kind = .setter;
                sm.value = setter_fn;
                try new_members.append(alloc, gm);
                try new_members.append(alloc, sm);
            } else {
                try field_inits.append(alloc, .{
                    .member_info_idx = this_idx,
                    .init_var_name = init_var,
                    .orig_init = m.value,
                    .is_static = false,
                    .is_accessor = true,
                });
                const priv_name = try std.fmt.allocPrint(alloc, "#_acc_{d}", .{this_idx});
                const priv_key = try makeIdent(arena, priv_name);
                const this_id = try makeIdent(arena, "this");
                const init_expr = try s3RunInitExpr(arena, alloc, this_id, init_var, m.value);
                try new_members.append(alloc, .{
                    .kind = .field,
                    .key = priv_key,
                    .value = init_expr,
                    .type_ann = null,
                    .is_declare = false,
                    .is_static = false,
                    .is_computed = false,
                    .accessibility = null,
                    .is_abstract = false,
                    .is_readonly = false,
                    .decorators = &.{},
                    .span = m.span,
                });
                const get_storage = try s3Member(arena, try makeIdent(arena, "this"), try makeIdent(arena, priv_name), false);
                const set_storage = try s3Member(arena, try makeIdent(arena, "this"), try makeIdent(arena, priv_name), false);
                const getter_fn = try s3MakeGetterSetterFn(arena, alloc, false, get_storage);
                const setter_fn = try s3MakeGetterSetterFn(arena, alloc, true, set_storage);
                var gm = m;
                gm.kind = .getter;
                gm.value = getter_fn;
                var sm = m;
                sm.kind = .setter;
                sm.value = setter_fn;
                try new_members.append(alloc, gm);
                try new_members.append(alloc, sm);
            }
            continue;
        }

        try new_members.append(alloc, m);
    }

    if (static_block_stmts.items.len > 0) {
        const blk = try arena.push(.{ .block = .{
            .body = try static_block_stmts.toOwnedSlice(alloc),
            .span = ZERO_SPAN,
        } });
        try new_members.append(alloc, .{
            .kind = .static_block,
            .key = try makeIdent(arena, ""),
            .value = blk,
            .type_ann = null,
            .is_declare = false,
            .is_static = true,
            .is_computed = false,
            .accessibility = null,
            .is_abstract = false,
            .is_readonly = false,
            .decorators = &.{},
            .span = ZERO_SPAN,
        });
    }

    body_owner.* = try new_members.toOwnedSlice(alloc);
}

fn s3FindFieldInit(field_inits: []const S3FieldInit, info_idx: usize) ?S3FieldInit {
    for (field_inits) |fi| {
        if (fi.member_info_idx == info_idx) return fi;
    }
    return null;
}

fn emitStage3PrivateDecls(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    priv_infos: []const S3PrivateInfo,
    out: *std.ArrayListUnmanaged(NodeId),
) !void {
    for (priv_infos) |pi| {
        try out.append(alloc, try makeUninitializedVarDecl(arena, alloc, pi.access_var));
        if (pi.desc_var) |dv| try out.append(alloc, try makeUninitializedVarDecl(arena, alloc, dv));
        if (pi.static_init_var) |iv| try out.append(alloc, try makeUninitializedVarDecl(arena, alloc, iv));
    }
}

fn emitStage3Calls(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    class_name_id: NodeId,
    class_name: []const u8,
    member_infos: []const MemberInfo,
    field_inits: []const S3FieldInit,
    priv_infos: []const S3PrivateInfo,
    saved_class_decs: []const NodeId,
    out: *std.ArrayListUnmanaged(NodeId),
) !void {
    const meta_name = try std.fmt.allocPrint(alloc, "_metadata_{s}", .{class_name});
    const inst_extra = try std.fmt.allocPrint(alloc, "_instanceExtraInitializers_{s}", .{class_name});
    const stat_extra = try std.fmt.allocPrint(alloc, "_staticExtraInitializers_{s}", .{class_name});
    const class_extra = try std.fmt.allocPrint(alloc, "_classExtraInitializers_{s}", .{class_name});

    var has_inst = false;
    var has_stat = false;
    for (member_infos) |info| {
        if (info.decorators.len == 0) continue;
        if (info.is_static) {
            has_stat = true;
        } else {
            has_inst = true;
        }
    }

    for (field_inits) |fi| {
        const empty_arr = try arena.push(.{ .array_expr = .{ .elements = &.{}, .span = ZERO_SPAN } });
        try out.append(alloc, try makeVarDecl(arena, alloc, fi.init_var_name, empty_arr));
        if (fi.static_acc_var) |acc_var| {
            const void0 = try s3VoidZero(arena);
            try out.append(alloc, try makeVarDecl(arena, alloc, acc_var, void0));
        }
    }
    if (has_inst) {
        const empty_arr = try arena.push(.{ .array_expr = .{ .elements = &.{}, .span = ZERO_SPAN } });
        try out.append(alloc, try makeVarDecl(arena, alloc, inst_extra, empty_arr));
    }
    if (has_stat) {
        const empty_arr = try arena.push(.{ .array_expr = .{ .elements = &.{}, .span = ZERO_SPAN } });
        try out.append(alloc, try makeVarDecl(arena, alloc, stat_extra, empty_arr));
    }
    if (saved_class_decs.len > 0) {
        const empty_arr = try arena.push(.{ .array_expr = .{ .elements = &.{}, .span = ZERO_SPAN } });
        try out.append(alloc, try makeVarDecl(arena, alloc, class_extra, empty_arr));
    }

    // var _metadata_X = typeof Symbol === "function" && Symbol.metadata ? Object.create(null) : void 0;
    {
        const sym1 = try makeIdent(arena, "Symbol");
        const typeof_expr = try arena.push(.{ .unary_expr = .{ .op = .typeof, .prefix = true, .argument = sym1, .span = ZERO_SPAN } });
        const fn_str = try s3StrLit(arena, alloc, "function");
        const eq_expr = try arena.push(.{ .binary_expr = .{ .op = .eq3, .left = typeof_expr, .right = fn_str, .span = ZERO_SPAN } });
        const sym2 = try makeIdent(arena, "Symbol");
        const meta_prop = try makeIdent(arena, "metadata");
        const sym_meta = try s3Member(arena, sym2, meta_prop, false);
        const cond = try arena.push(.{ .binary_expr = .{ .op = .amp2, .left = eq_expr, .right = sym_meta, .span = ZERO_SPAN } });
        const obj_id = try makeIdent(arena, "Object");
        const create_id = try makeIdent(arena, "create");
        const create_mem = try s3Member(arena, obj_id, create_id, false);
        const null_lit = try s3Null(arena);
        const create_call = try s3Call(arena, alloc, create_mem, &.{null_lit});
        const void_expr = try s3VoidZero(arena);
        const cond_expr = try arena.push(.{ .cond_expr = .{ .cond = cond, .consequent = create_call, .alternate = void_expr, .span = ZERO_SPAN } });
        try out.append(alloc, try makeVarDecl(arena, alloc, meta_name, cond_expr));
    }

    // Stage 3 order: static non-fields, instance non-fields, static fields, instance fields.
    for ([_]bool{ false, true }) |want_field| {
        for ([_]bool{ true, false }) |want_static| {
            for (member_infos, 0..) |info, info_idx| {
                if (info.decorators.len == 0 or info.is_static != want_static) continue;
                const is_field = info.kind == .field;
                if (is_field != want_field) continue;
                const kind_name: []const u8 = switch (info.kind) {
                    .getter => "getter",
                    .setter => "setter",
                    .field => "field",
                    .auto_accessor => "accessor",
                    else => "method",
                };
                const priv_info = s3FindPrivateInfo(priv_infos, info_idx);
                const is_priv = priv_info != null;
                const name_expr = try s3NameExpr(arena, alloc, info);
                const access = if (priv_info) |pi|
                    try makeIdent(arena, pi.access_var)
                else
                    try s3Access(arena, alloc, info, name_expr);
                const callee = try makeIdent(arena, "__esDecorate");
                const decs_arr = try s3Array(arena, alloc, info.decorators);
                const meta_id = try makeIdent(arena, meta_name);
                const kind_key = try s3StrLit(arena, alloc, "kind");
                const kind_val = try s3StrLit(arena, alloc, kind_name);
                const name_key = try s3StrLit(arena, alloc, "name");
                const static_key = try s3StrLit(arena, alloc, "static");
                const static_val = try arena.push(.{ .bool_lit = .{ .value = info.is_static, .span = ZERO_SPAN } });
                const priv_key = try s3StrLit(arena, alloc, "private");
                const priv_val = try arena.push(.{ .bool_lit = .{ .value = is_priv, .span = ZERO_SPAN } });
                const access_key = try s3StrLit(arena, alloc, "access");
                const meta_key = try s3StrLit(arena, alloc, "metadata");
                const ctx = try s3Object(arena, alloc, &.{
                    .{ kind_key, kind_val },
                    .{ name_key, name_expr },
                    .{ static_key, static_val },
                    .{ priv_key, priv_val },
                    .{ access_key, access },
                    .{ meta_key, meta_id },
                });
                const ctor_arg = if (is_field or is_priv) try s3Null(arena) else class_name_id;
                const desc_arg = if (priv_info) |pi|
                    if (pi.desc_var) |dv| try makeIdent(arena, dv) else try s3Null(arena)
                else
                    try s3Null(arena);
                const init_arg = if (s3FindFieldInit(field_inits, info_idx)) |fi|
                    try makeIdent(arena, fi.init_var_name)
                else
                    try s3Null(arena);
                const extra_id = try makeIdent(arena, if (info.is_static) stat_extra else inst_extra);
                const call = try s3Call(arena, alloc, callee, &.{ ctor_arg, desc_arg, decs_arr, ctx, init_arg, extra_id });
                try out.append(alloc, try s3ExprStmt(arena, call));
            }
        }
    }

    // if (_metadata_X) Object.defineProperty(C, Symbol.metadata, {...});
    {
        const meta_id2 = try makeIdent(arena, meta_name);
        const obj_id = try makeIdent(arena, "Object");
        const def_id = try makeIdent(arena, "defineProperty");
        const def_mem = try s3Member(arena, obj_id, def_id, false);
        const sym_id = try makeIdent(arena, "Symbol");
        const meta_prop2 = try makeIdent(arena, "metadata");
        const sym_meta = try s3Member(arena, sym_id, meta_prop2, false);
        const t_key = try s3StrLit(arena, alloc, "enumerable");
        const t_val = try arena.push(.{ .bool_lit = .{ .value = true, .span = ZERO_SPAN } });
        const c_key = try s3StrLit(arena, alloc, "configurable");
        const w_key = try s3StrLit(arena, alloc, "writable");
        const v_key = try s3StrLit(arena, alloc, "value");
        const meta_id3 = try makeIdent(arena, meta_name);
        const opts = try s3Object(arena, alloc, &.{
            .{ t_key, t_val },
            .{ c_key, t_val },
            .{ w_key, t_val },
            .{ v_key, meta_id3 },
        });
        const call = try s3Call(arena, alloc, def_mem, &.{ class_name_id, sym_meta, opts });
        const stmt = try s3ExprStmt(arena, call);
        const if_node = try arena.push(.{ .if_stmt = .{ .cond = meta_id2, .consequent = stmt, .alternate = null, .span = ZERO_SPAN } });
        try out.append(alloc, if_node);
    }

    // Initialize static decorated fields and static decorated auto-accessors.
    for (field_inits) |fi| {
        if (!fi.is_static) continue;
        const init_call = try s3RunInitExpr(arena, alloc, class_name_id, fi.init_var_name, fi.orig_init);
        if (fi.static_acc_var) |acc_var| {
            const target = try makeIdent(arena, acc_var);
            const assign = try arena.push(.{ .assign_expr = .{ .op = .eq, .left = target, .right = init_call, .span = ZERO_SPAN } });
            try out.append(alloc, try s3ExprStmt(arena, assign));
        } else if (s3FindPrivateInfo(priv_infos, fi.member_info_idx)) |pi| {
            if (pi.static_init_var) |siv| {
                const call = try s3Call(arena, alloc, try makeIdent(arena, siv), &.{init_call});
                try out.append(alloc, try s3ExprStmt(arena, call));
            }
        } else {
            const info = member_infos[fi.member_info_idx];
            const name_expr = try s3NameExpr(arena, alloc, info);
            const target = try s3Member(arena, class_name_id, name_expr, true);
            const assign = try arena.push(.{ .assign_expr = .{ .op = .eq, .left = target, .right = init_call, .span = ZERO_SPAN } });
            try out.append(alloc, try s3ExprStmt(arena, assign));
        }
    }

    if (has_stat) {
        const callee = try makeIdent(arena, "__runInitializers");
        const extra_id = try makeIdent(arena, stat_extra);
        const call = try s3Call(arena, alloc, callee, &.{ class_name_id, extra_id });
        try out.append(alloc, try s3ExprStmt(arena, call));
    }

    if (saved_class_decs.len > 0) {
        const callee = try makeIdent(arena, "__esDecorate");
        const desc_name = try std.fmt.allocPrint(alloc, "_classDescriptor_{s}", .{class_name});
        const value_key = try s3StrLit(arena, alloc, "value");
        const desc_obj = try s3Object(arena, alloc, &.{.{ value_key, class_name_id }});
        try out.append(alloc, try makeVarDecl(arena, alloc, desc_name, desc_obj));
        const kind_key = try s3StrLit(arena, alloc, "kind");
        const kind_val = try s3StrLit(arena, alloc, "class");
        const name_key = try s3StrLit(arena, alloc, "name");
        const name_val = try s3StrLit(arena, alloc, class_name);
        const meta_key = try s3StrLit(arena, alloc, "metadata");
        const meta_id = try makeIdent(arena, meta_name);
        const ctx = try s3Object(arena, alloc, &.{
            .{ kind_key, kind_val },
            .{ name_key, name_val },
            .{ meta_key, meta_id },
        });
        const decs_arr = try s3Array(arena, alloc, saved_class_decs);
        const null1 = try s3Null(arena);
        const null2 = try s3Null(arena);
        const extra_id = try makeIdent(arena, class_extra);
        const desc_id = try makeIdent(arena, desc_name);
        const call = try s3Call(arena, alloc, callee, &.{ null1, desc_id, decs_arr, ctx, null2, extra_id });
        try out.append(alloc, try s3ExprStmt(arena, call));
        const new_val = try s3Member(arena, desc_id, try makeIdent(arena, "value"), false);
        const assign = try arena.push(.{ .assign_expr = .{ .op = .eq, .left = class_name_id, .right = new_val, .span = ZERO_SPAN } });
        try out.append(alloc, try s3ExprStmt(arena, assign));
        const run_callee = try makeIdent(arena, "__runInitializers");
        const run_extra = try makeIdent(arena, class_extra);
        const run_call = try s3Call(arena, alloc, run_callee, &.{ class_name_id, run_extra });
        try out.append(alloc, try s3ExprStmt(arena, run_call));
    }

    if (cfg.stage3_needed) |p| p.* = true;
}

fn handleStage3ClassDecl(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    stmt_id: NodeId,
    class_node_id: NodeId,
    class: *const ast.ClassDecl,
    is_default_export: bool,
    out: *std.ArrayListUnmanaged(NodeId),
) !bool {
    if (!classHasDecoratorsOrMembersWithDecorators(arena, class)) return false;
    if (!s3Eligible(arena, class.body)) return false;

    const is_anon_default = class.id == null and is_default_export;
    if (class.id == null and !is_anon_default) return false;

    const class_name_id = class.id orelse try makeIdent(arena, "_default");
    const class_name = arena.get(class_name_id).ident.name;

    var member_infos = try captureMemberInfos(arena, alloc, class);
    defer member_infos.deinit(alloc);
    const saved_class_decs = class.decorators;

    var field_inits = std.ArrayListUnmanaged(S3FieldInit).empty;
    defer field_inits.deinit(alloc);
    var priv_infos = std.ArrayListUnmanaged(S3PrivateInfo).empty;
    defer priv_infos.deinit(alloc);

    {
        const node = arena.getMut(class_node_id);
        node.class_decl.decorators = &.{};
        if (is_anon_default) node.class_decl.id = class_name_id;
        try s3RewriteMembers(arena, alloc, &node.class_decl.body, class_name, &field_inits, &priv_infos);
    }

    var has_inst = false;
    for (member_infos.items) |info| {
        if (info.decorators.len > 0 and !info.is_static) has_inst = true;
    }
    if (has_inst) {
        const extra_name = try std.fmt.allocPrint(alloc, "_instanceExtraInitializers_{s}", .{class_name});
        try s3InjectCtor(arena, alloc, &arena.getMut(class_node_id).class_decl.body, extra_name, class.super_class != null);
    }

    try emitStage3PrivateDecls(arena, alloc, priv_infos.items, out);
    if (is_anon_default) {
        // `export default @Dec class {}` -> `class _default {} ... export default _default;`
        try out.append(alloc, class_node_id);
        try emitStage3Calls(arena, alloc, cfg, class_name_id, class_name, member_infos.items, field_inits.items, priv_infos.items, saved_class_decs, out);
        const ref = try makeIdent(arena, class_name);
        const exp = try arena.push(.{ .export_decl = .{ .kind = .{ .default_expr = ref }, .span = ZERO_SPAN } });
        try out.append(alloc, exp);
    } else {
        try out.append(alloc, stmt_id);
        try emitStage3Calls(arena, alloc, cfg, class_name_id, class_name, member_infos.items, field_inits.items, priv_infos.items, saved_class_decs, out);
    }
    return true;
}

fn handleStage3VarClassExpr(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    append_id: NodeId,
    var_stmt_id: NodeId,
    out: *std.ArrayListUnmanaged(NodeId),
) !bool {
    const vd = arena.get(var_stmt_id).var_decl;
    if (vd.kind == .using or vd.declarators.len != 1) return false;
    const d = vd.declarators[0];
    const init_id = d.init orelse return false;
    if (arena.get(init_id).* != .class_expr) return false;
    if (arena.get(d.id).* != .ident) return false;
    const cx = arena.get(init_id).class_expr;
    if (!s3Eligible(arena, cx.body)) return false;
    var any_decs = cx.decorators.len > 0;
    for (cx.body) |m| {
        if (m.decorators.len > 0) any_decs = true;
    }
    if (!any_decs) return false;

    const shim = ast.ClassDecl{
        .id = cx.id,
        .type_params = cx.type_params,
        .super_class = cx.super_class,
        .body = cx.body,
        .decorators = try alloc.dupe(NodeId, cx.decorators),
        .span = cx.span,
    };
    var member_infos = try captureMemberInfos(arena, alloc, &shim);
    defer member_infos.deinit(alloc);
    const saved_class_decs = shim.decorators;
    const class_name = arena.get(d.id).ident.name;

    var field_inits = std.ArrayListUnmanaged(S3FieldInit).empty;
    defer field_inits.deinit(alloc);
    var priv_infos = std.ArrayListUnmanaged(S3PrivateInfo).empty;
    defer priv_infos.deinit(alloc);

    {
        const node = arena.getMut(init_id);
        node.class_expr.decorators = &.{};
        try s3RewriteMembers(arena, alloc, &node.class_expr.body, class_name, &field_inits, &priv_infos);
    }
    if (saved_class_decs.len > 0 and arena.get(var_stmt_id).var_decl.kind == .@"const") {
        arena.getMut(var_stmt_id).var_decl.kind = .let;
    }
    var has_inst = false;
    for (member_infos.items) |info| {
        if (info.decorators.len > 0 and !info.is_static) has_inst = true;
    }
    if (has_inst) {
        const extra_name = try std.fmt.allocPrint(alloc, "_instanceExtraInitializers_{s}", .{class_name});
        try s3InjectCtor(arena, alloc, &arena.getMut(init_id).class_expr.body, extra_name, cx.super_class != null);
    }
    try emitStage3PrivateDecls(arena, alloc, priv_infos.items, out);
    try out.append(alloc, append_id);
    try emitStage3Calls(arena, alloc, cfg, d.id, class_name, member_infos.items, field_inits.items, priv_infos.items, saved_class_decs, out);
    return true;
}

fn transformStage3Body(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    body: []const NodeId,
    needs_decorate_helper: *bool,
    needs_metadata_helper: *bool,
    needs_param_helper: *bool,
) anyerror![]NodeId {
    var out = std.ArrayListUnmanaged(NodeId).empty;
    errdefer out.deinit(alloc);
    for (body) |stmt_id| {
        try transformNestedInStmt(arena, alloc, cfg, stmt_id, needs_decorate_helper, needs_metadata_helper, needs_param_helper);
        const n = arena.get(stmt_id);

        if (n.* == .export_decl) {
            switch (n.export_decl.kind) {
                .decl => |inner_id| {
                    const inner = arena.get(inner_id);
                    if (inner.* == .class_decl) {
                        if (try handleStage3ClassDecl(arena, alloc, cfg, stmt_id, inner_id, inner.class_decl, false, &out)) continue;
                    } else if (inner.* == .var_decl) {
                        if (try handleStage3VarClassExpr(arena, alloc, cfg, stmt_id, inner_id, &out)) continue;
                    }
                },
                .default_decl => |inner_id| {
                    const inner = arena.get(inner_id);
                    if (inner.* == .class_decl) {
                        if (try handleStage3ClassDecl(arena, alloc, cfg, stmt_id, inner_id, inner.class_decl, true, &out)) continue;
                    }
                },
                else => {},
            }
        }

        if (n.* == .var_decl) {
            if (try handleStage3VarClassExpr(arena, alloc, cfg, stmt_id, stmt_id, &out)) continue;
        }

        if (n.* == .class_decl) {
            if (try handleStage3ClassDecl(arena, alloc, cfg, stmt_id, stmt_id, n.class_decl, false, &out)) continue;
        }

        try out.append(alloc, stmt_id);
    }
    return out.toOwnedSlice(alloc);
}

fn classExprNeedsLowering(arena: *ast.Arena, c: *const ast.ClassExpr) bool {
    if (c.decorators.len > 0) return true;
    for (c.body) |m| {
        if (m.decorators.len > 0) return true;
        if (m.value) |v| {
            if (arena.get(v).* == .fn_expr) {
                for (arena.get(v).fn_expr.param_decorators) |decs| {
                    if (decs.len > 0) return true;
                }
            }
        }
    }
    return false;
}

/// `const C = class { @dec m() {} }` (optionally under `export`): the
/// class expression moves to a mutable `let _class` binding so member
/// and class __decorate calls can run against it, then the original
/// binding is initialized from the temp.
fn handleDecoratedVarClassExpr(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    var_stmt_id: NodeId,
    exported: bool,
    out: *std.ArrayListUnmanaged(NodeId),
    needs_decorate_helper: *bool,
    needs_metadata_helper: *bool,
    needs_param_helper: *bool,
) anyerror!bool {
    const vd = arena.get(var_stmt_id).var_decl;
    if (vd.kind == .using or vd.declarators.len != 1) return false;
    const d = vd.declarators[0];
    const init_id = d.init orelse return false;
    if (arena.get(init_id).* != .class_expr) return false;
    if (arena.get(d.id).* != .ident) return false;
    const cx = arena.get(init_id).class_expr;
    if (!classExprNeedsLowering(arena, cx)) return false;

    const shim = ast.ClassDecl{
        .id = cx.id,
        .type_params = cx.type_params,
        .super_class = cx.super_class,
        .body = cx.body,
        .decorators = try alloc.dupe(NodeId, cx.decorators),
        .span = cx.span,
    };
    var member_infos = try captureMemberInfos(arena, alloc, &shim);
    defer member_infos.deinit(alloc);

    // Strip decorators from the class expression.
    {
        const node = arena.getMut(init_id);
        node.class_expr.decorators = &.{};
        for (node.class_expr.body) |*m| m.decorators = &.{};
    }

    const temp_id = try arena.push(.{ .ident = .{ .name = "_class", .span = cx.span } });

    // Rewrite the original declaration into `let _class = class {...}`.
    const temp_decls = try alloc.alloc(ast.VarDeclarator, 1);
    temp_decls[0] = .{ .id = temp_id, .init = init_id, .type_ann = null, .span = d.span };
    {
        const vnode = arena.getMut(var_stmt_id);
        vnode.var_decl.kind = .let;
        vnode.var_decl.declarators = temp_decls;
    }
    try out.append(alloc, var_stmt_id);

    try emitMemberDecorateStmts(arena, alloc, cfg, temp_id, member_infos.items, out, needs_decorate_helper, needs_metadata_helper, needs_param_helper);

    const ctor_params = try buildConstructorParamDecoratorCalls(arena, alloc, &shim, needs_param_helper);
    defer alloc.free(ctor_params);
    if (shim.decorators.len > 0 or ctor_params.len > 0) {
        const metadata = try buildClassMetadata(arena, alloc, &shim, cfg, needs_metadata_helper);
        defer alloc.free(metadata);
        try emitClassDecorateStmt(arena, alloc, temp_id, shim.decorators, ctor_params, metadata, out);
        needs_decorate_helper.* = true;
    }

    // Final binding: `const C = _class;` (wrapped in export when needed).
    const ref = try arena.push(.{ .ident = .{ .name = "_class", .span = cx.span } });
    const final_decls = try alloc.alloc(ast.VarDeclarator, 1);
    final_decls[0] = .{ .id = d.id, .init = ref, .type_ann = null, .span = d.span };
    const final_var = try arena.push(.{ .var_decl = .{ .kind = vd.kind, .declarators = final_decls, .is_await = vd.is_await, .span = vd.span } });
    if (exported) {
        const exp = try arena.push(.{ .export_decl = .{ .kind = .{ .decl = final_var }, .span = vd.span } });
        try out.append(alloc, exp);
    } else {
        try out.append(alloc, final_var);
    }
    return true;
}

// @Dec class X {} → let X = class X {}; X = __decorate([Dec], X);
fn handleDecoratedClass(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    class_node_id: NodeId,
    class: *const ast.ClassDecl,
    new_body: *std.ArrayListUnmanaged(NodeId),
    needs_decorate_helper: *bool,
    needs_metadata_helper: *bool,
    needs_param_helper: *bool,
) anyerror!void {
    var member_infos = try captureMemberInfos(arena, alloc, class);
    defer member_infos.deinit(alloc);

    const class_name_id = class.id orelse {
        try new_body.append(alloc, class_node_id);
        return;
    };
    const class_name = arena.get(class_name_id).ident.name;

    const saved_decorators = class.decorators;
    // Strip decorators.
    {
        const node = arena.getMut(class_node_id);
        node.class_decl.decorators = &.{};
        for (node.class_decl.body) |*m| m.decorators = &.{};
    }

    // Convert class_decl → let X = class X {}
    const var_id = try classToLetExpr(arena, alloc, class_node_id, class, class_name);
    try new_body.append(alloc, var_id);

    // Member __decorate calls.
    try emitMemberDecorateStmts(arena, alloc, cfg, class_name_id, member_infos.items, new_body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);

    // Class __decorate call (also fires for constructor param decorators).
    const ctor_params = try buildConstructorParamDecoratorCalls(arena, alloc, class, needs_param_helper);
    defer alloc.free(ctor_params);
    if (saved_decorators.len > 0 or ctor_params.len > 0) {
        const metadata = try buildClassMetadata(arena, alloc, class, cfg, needs_metadata_helper);
        defer alloc.free(metadata);
        try emitClassDecorateStmt(arena, alloc, class_name_id, saved_decorators, ctor_params, metadata, new_body);
        needs_decorate_helper.* = true;
    }
}

// @Dec export class X {} → let X = class X {}; X = __decorate([Dec], X); export { X };
fn handleDecoratedExportClass(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    class_node_id: NodeId,
    class: *const ast.ClassDecl,
    new_body: *std.ArrayListUnmanaged(NodeId),
    needs_decorate_helper: *bool,
    needs_metadata_helper: *bool,
    needs_param_helper: *bool,
) anyerror!void {
    var member_infos = try captureMemberInfos(arena, alloc, class);
    defer member_infos.deinit(alloc);

    const class_name_id = class.id orelse return;
    const class_name = arena.get(class_name_id).ident.name;

    const saved_decorators = class.decorators;
    // Strip decorators.
    {
        const node = arena.getMut(class_node_id);
        node.class_decl.decorators = &.{};
        for (node.class_decl.body) |*m| m.decorators = &.{};
    }

    // Match TypeScript's legacy decorator lowering for exported classes:
    // let X = class X {}; X = __decorate([Dec], X); export { X };
    const var_id = try classToLetExpr(arena, alloc, class_node_id, class, class_name);
    try new_body.append(alloc, var_id);

    // Member __decorate calls.
    try emitMemberDecorateStmts(arena, alloc, cfg, class_name_id, member_infos.items, new_body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);

    // Class __decorate call (also fires for constructor param decorators).
    const ctor_params = try buildConstructorParamDecoratorCalls(arena, alloc, class, needs_param_helper);
    defer alloc.free(ctor_params);
    if (saved_decorators.len > 0 or ctor_params.len > 0) {
        const metadata = try buildClassMetadata(arena, alloc, class, cfg, needs_metadata_helper);
        defer alloc.free(metadata);
        try emitClassDecorateStmt(arena, alloc, class_name_id, saved_decorators, ctor_params, metadata, new_body);
        needs_decorate_helper.* = true;
    }

    try emitNamedExport(arena, alloc, class_name, new_body);
}

// @Dec export default class X {} → let X = class X {}; X = __decorate([Dec], X); export default X;
fn handleDecoratedExportDefaultClass(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    class_node_id: NodeId,
    class: *const ast.ClassDecl,
    new_body: *std.ArrayListUnmanaged(NodeId),
    needs_decorate_helper: *bool,
    needs_metadata_helper: *bool,
    needs_param_helper: *bool,
) anyerror!void {
    var member_infos = try captureMemberInfos(arena, alloc, class);
    defer member_infos.deinit(alloc);

    const saved_decorators = class.decorators;
    // Strip decorators.
    {
        const node = arena.getMut(class_node_id);
        node.class_decl.decorators = &.{};
        for (node.class_decl.body) |*m| m.decorators = &.{};
    }

    if (class.id == null) {
        // Anonymous default class — can't assign back; just emit as-is.
        try new_body.append(alloc, class_node_id);
        return;
    }

    const class_name_id = class.id.?;
    const class_name = arena.get(class_name_id).ident.name;

    // let X = class X {}
    const var_id = try classToLetExpr(arena, alloc, class_node_id, class, class_name);
    try new_body.append(alloc, var_id);

    try emitMemberDecorateStmts(arena, alloc, cfg, class_name_id, member_infos.items, new_body, needs_decorate_helper, needs_metadata_helper, needs_param_helper);

    // Class __decorate call (also fires for constructor param decorators).
    const ctor_params = try buildConstructorParamDecoratorCalls(arena, alloc, class, needs_param_helper);
    defer alloc.free(ctor_params);
    if (saved_decorators.len > 0 or ctor_params.len > 0) {
        const metadata = try buildClassMetadata(arena, alloc, class, cfg, needs_metadata_helper);
        defer alloc.free(metadata);
        try emitClassDecorateStmt(arena, alloc, class_name_id, saved_decorators, ctor_params, metadata, new_body);
        needs_decorate_helper.* = true;
    }

    // export default X;
    const ref = try arena.push(.{ .ident = .{ .name = class_name, .span = ZERO_SPAN } });
    const exp = try arena.push(.{ .export_decl = .{
        .kind = .{ .default_expr = ref },
        .span = ZERO_SPAN,
    } });
    try new_body.append(alloc, exp);
}

/// Capture member information for decorator processing
fn captureMemberInfos(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    class: *const ast.ClassDecl,
) !std.ArrayListUnmanaged(MemberInfo) {
    var list = std.ArrayListUnmanaged(MemberInfo).empty;
    for (class.body) |member| {
        const fn_param_decorators: []const []const NodeId = switch (member.kind) {
            .method, .getter, .setter, .constructor => blk: {
                if (member.value) |v| break :blk arena.get(v).fn_expr.param_decorators;
                break :blk &.{};
            },
            else => &.{},
        };
        const fn_param_types: []const ?NodeId = switch (member.kind) {
            .method, .getter, .setter, .constructor => blk: {
                if (member.value) |v| break :blk arena.get(v).fn_expr.param_types;
                break :blk &.{};
            },
            else => &.{},
        };
        const fn_return_type: ?NodeId = switch (member.kind) {
            .method, .getter, .setter, .constructor => blk: {
                if (member.value) |v| break :blk arena.get(v).fn_expr.return_type;
                break :blk null;
            },
            else => null,
        };
        const has_param_decorators = blk: {
            for (fn_param_decorators) |decs| if (decs.len > 0) break :blk true;
            break :blk false;
        };
        if (member.decorators.len == 0 and !has_param_decorators) continue;

        try list.append(alloc, .{
            .decorators = member.decorators,
            .param_decorators = fn_param_decorators,
            .param_types = fn_param_types,
            .return_type = fn_return_type,
            .key_id = member.key,
            .kind = member.kind,
            .is_static = member.is_static,
            .is_computed = member.is_computed,
            .is_async = switch (member.kind) {
                .method, .getter, .setter, .constructor => if (member.value) |v| arena.get(v).fn_expr.is_async else false,
                else => false,
            },
            .is_readonly = member.is_readonly,
            .is_private = isPrivateField(arena, member),
        });
    }
    return list;
}

/// Check if a field is private (starts with #)
fn isPrivateField(arena: *const ast.Arena, member: ast.ClassMember) bool {
    if (member.kind != .field) return false;
    // Check if the key is a private field identifier
    if (arena.get(member.key).* == .ident) {
        const name = arena.get(member.key).ident.name;
        return name.len > 0 and name[0] == '#';
    }
    return false;
}

fn buildClassMetadata(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    class: *const ast.ClassDecl,
    cfg: DecoratorConfig,
    needs_metadata_helper: *bool,
) ![]NodeId {
    if (!cfg.emit_metadata) return &.{};
    needs_metadata_helper.* = true;
    const mc = try buildConstructorParamTypesMetadata(arena, alloc, class, needs_metadata_helper);
    const out = try alloc.alloc(NodeId, 1);
    out[0] = mc;
    return out;
}

fn emitNamedExport(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    class_name: []const u8,
    new_body: *std.ArrayListUnmanaged(NodeId),
) !void {
    const local = try arena.push(.{ .ident = .{ .name = class_name, .span = ZERO_SPAN } });
    const exported = try arena.push(.{ .ident = .{ .name = class_name, .span = ZERO_SPAN } });
    const specs = try alloc.alloc(ast.ExportSpecifier, 1);
    specs[0] = .{ .local = local, .exported = exported, .is_type_only = false, .span = ZERO_SPAN };
    const exp = try arena.push(.{ .export_decl = .{
        .kind = .{ .named = .{ .specifiers = specs, .source = null, .is_type_only = false } },
        .span = ZERO_SPAN,
    } });
    try new_body.append(alloc, exp);
}

fn emitMemberDecorateStmts(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    cfg: DecoratorConfig,
    class_name_id: NodeId,
    member_infos: []const MemberInfo,
    new_body: *std.ArrayListUnmanaged(NodeId),
    needs_decorate_helper: *bool,
    needs_metadata_helper: *bool,
    needs_param_helper: *bool,
) anyerror!void {
    if (!cfg.legacy) return;

    for (member_infos) |info| {
        var elems = std.ArrayListUnmanaged(?NodeId).empty;
        defer elems.deinit(alloc);
        for (info.decorators) |d| try elems.append(alloc, d);
        for (info.param_decorators, 0..) |param_decs, index| {
            for (param_decs) |d| {
                const pc = try buildParamCall(arena, alloc, @intCast(index), d);
                try elems.append(alloc, pc);
                needs_param_helper.* = true;
            }
        }
        if (cfg.emit_metadata) {
            // Field metadata: use the correct type, not just "Function"
            const mc = try buildMetadataCall(arena, alloc, "design:type", info);
            try elems.append(alloc, mc);
            const pm = try buildParamTypesMetadata(arena, alloc, info.param_types, needs_metadata_helper);
            if (pm) |m| try elems.append(alloc, m);
            const rm = try buildReturnTypeMetadata(arena, alloc, info, needs_metadata_helper);
            if (rm) |m| try elems.append(alloc, m);
            needs_metadata_helper.* = true;
        }
        const dec_array = try arena.push(.{ .array_expr = .{
            .elements = try elems.toOwnedSlice(alloc),
            .span = ZERO_SPAN,
        } });

        const target_id = if (info.is_static)
            class_name_id
        else blk: {
            const proto = try arena.push(.{ .ident = .{ .name = "prototype", .span = ZERO_SPAN } });
            break :blk try arena.push(.{ .member_expr = .{
                .object = class_name_id,
                .prop = proto,
                .computed = false,
                .optional = false,
                .span = ZERO_SPAN,
            } });
        };

        const key_id = if (info.is_computed)
            info.key_id
        else blk: {
            const key_name = getKeyName(arena, info.key_id) orelse continue;
            const key_raw = try std.fmt.allocPrint(alloc, "\"{s}\"", .{key_name});
            break :blk try arena.push(.{ .str_lit = .{ .raw = key_raw, .value = key_name, .span = ZERO_SPAN } });
        };

        const desc_id = switch (info.kind) {
            .method, .getter, .setter => try arena.push(.{ .null_lit = .{ .span = ZERO_SPAN } }),
            .field => blk: {
                const zero = try arena.push(.{ .num_lit = .{ .raw = "0", .span = ZERO_SPAN } });
                break :blk try arena.push(.{ .unary_expr = .{
                    .op = .void,
                    .prefix = true,
                    .argument = zero,
                    .span = ZERO_SPAN,
                } });
            },
            else => continue,
        };

        const decorate_ident = try arena.push(.{ .ident = .{ .name = "__decorate", .span = ZERO_SPAN } });
        const args = try alloc.alloc(ast.Argument, 4);
        args[0] = .{ .expr = dec_array, .spread = false };
        args[1] = .{ .expr = target_id, .spread = false };
        args[2] = .{ .expr = key_id, .spread = false };
        args[3] = .{ .expr = desc_id, .spread = false };
        const call_id = try arena.push(.{ .call_expr = .{
            .callee = decorate_ident,
            .type_args = &.{},
            .args = args,
            .optional = false,
            .span = ZERO_SPAN,
        } });
        const s = try arena.push(.{ .expr_stmt = .{ .expr = call_id, .span = ZERO_SPAN } });
        try new_body.append(alloc, s);
        needs_decorate_helper.* = true;
    }
}

fn buildConstructorParamDecoratorCalls(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    class: *const ast.ClassDecl,
    needs_param_helper: *bool,
) anyerror![]NodeId {
    for (class.body) |member| {
        if (member.kind != .constructor) continue;
        const v = member.value orelse continue;
        const f = arena.get(v).fn_expr;
        var calls = std.ArrayListUnmanaged(NodeId).empty;
        for (f.param_decorators, 0..) |param_decs, index| {
            for (param_decs) |d| {
                const pc = try buildParamCall(arena, alloc, @intCast(index), d);
                try calls.append(alloc, pc);
                needs_param_helper.* = true;
            }
        }
        return calls.toOwnedSlice(alloc);
    }
    return &.{};
}

// Convert class_decl node in-place to class_expr, wrap in let VarDecl.
// Returns the VarDecl node id.
fn classToLetExpr(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    class_node_id: NodeId,
    class: *const ast.ClassDecl,
    class_name: []const u8,
) !NodeId {
    // Read fields before mutating.
    const body = arena.get(class_node_id).class_decl.body;
    const super_class = arena.get(class_node_id).class_decl.super_class;
    const span = arena.get(class_node_id).class_decl.span;

    // Convert node to class_expr in-place.
    const expr_p = try alloc.create(ast.ClassExpr);
    expr_p.* = .{
        .id = class.id,
        .type_params = class.type_params,
        .super_class = super_class,
        .body = body,
        .span = span,
    };
    arena.getMut(class_node_id).* = .{ .class_expr = expr_p };

    // let ClassName = <class_expr>
    const decl_name = try arena.push(.{ .ident = .{ .name = class_name, .span = ZERO_SPAN } });
    const declarators = try alloc.alloc(ast.VarDeclarator, 1);
    declarators[0] = .{ .id = decl_name, .init = class_node_id, .type_ann = null, .span = ZERO_SPAN };
    return arena.push(.{ .var_decl = .{
        .kind = .let,
        .declarators = declarators,
        .span = ZERO_SPAN,
    } });
}

fn emitClassDecorateStmt(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    class_name_id: NodeId,
    decorators: []const NodeId,
    ctor_params: []const NodeId,
    metadata: []const NodeId,
    new_body: *std.ArrayListUnmanaged(NodeId),
) !void {
    var elems = std.ArrayListUnmanaged(?NodeId).empty;
    defer elems.deinit(alloc);
    for (decorators) |d| try elems.append(alloc, d);
    for (ctor_params) |p| try elems.append(alloc, p);
    for (metadata) |m| try elems.append(alloc, m);

    const dec_array = try arena.push(.{ .array_expr = .{
        .elements = try elems.toOwnedSlice(alloc),
        .span = ZERO_SPAN,
    } });

    const decorate_ident = try arena.push(.{ .ident = .{ .name = "__decorate", .span = ZERO_SPAN } });
    const call_args = try alloc.alloc(ast.Argument, 2);
    call_args[0] = .{ .expr = dec_array, .spread = false };
    call_args[1] = .{ .expr = class_name_id, .spread = false };
    const call_id = try arena.push(.{ .call_expr = .{
        .callee = decorate_ident,
        .type_args = &.{},
        .args = call_args,
        .optional = false,
        .span = ZERO_SPAN,
    } });

    const assign_id = try arena.push(.{ .assign_expr = .{
        .op = .eq,
        .left = class_name_id,
        .right = call_id,
        .span = ZERO_SPAN,
    } });
    const stmt = try arena.push(.{ .expr_stmt = .{ .expr = assign_id, .span = ZERO_SPAN } });
    try new_body.append(alloc, stmt);
}

fn getKeyName(arena: *const ast.Arena, key_id: NodeId) ?[]const u8 {
    return switch (arena.get(key_id).*) {
        .ident => |i| i.name,
        .str_lit => |s| s.value,
        else => null,
    };
}

fn buildMetadataCall(arena: *ast.Arena, alloc: std.mem.Allocator, key: []const u8, info: anytype) !NodeId {
    const meta_ident = try arena.push(.{ .ident = .{ .name = "__metadata", .span = ZERO_SPAN } });
    const key_raw = try std.fmt.allocPrint(alloc, "\"{s}\"", .{key});
    const key_node = try arena.push(.{ .str_lit = .{ .raw = key_raw, .value = key, .span = ZERO_SPAN } });
    // For fields, use the field's type if available; otherwise use "Object" as default
    const val_node = if (info.return_type) |ty|
        try mapTypeToRuntimeExpr(arena, alloc, ty)
    else
        try arena.push(.{ .ident = .{ .name = "Object", .span = ZERO_SPAN } });
    const args = try alloc.alloc(ast.Argument, 2);
    args[0] = .{ .expr = key_node, .spread = false };
    args[1] = .{ .expr = val_node, .spread = false };
    const call = try arena.push(.{ .call_expr = .{
        .callee = meta_ident,
        .type_args = &.{},
        .args = args,
        .optional = false,
        .span = ZERO_SPAN,
    } });
    return call;
}

fn buildReturnTypeMetadata(arena: *ast.Arena, alloc: std.mem.Allocator, info: MemberInfo, needs_metadata_helper: *bool) !?NodeId {
    if (info.kind != .method and info.kind != .getter and info.kind != .setter) return null;
    needs_metadata_helper.* = true;
    const runtime_type = if (info.return_type) |ty|
        try mapTypeToRuntimeExpr(arena, alloc, ty)
    else if (info.is_async)
        try arena.push(.{ .ident = .{ .name = "Promise", .span = ZERO_SPAN } })
    else
        try arena.push(.{ .undefined_ref = .{ .span = ZERO_SPAN } });
    const call = try buildMetadataCallExpr(arena, alloc, "design:returntype", runtime_type);
    return call;
}

fn buildParamTypesMetadata(arena: *ast.Arena, alloc: std.mem.Allocator, param_types: []const ?NodeId, needs_metadata_helper: *bool) !?NodeId {
    if (param_types.len == 0) return null;
    needs_metadata_helper.* = true;
    const elems = try alloc.alloc(?NodeId, param_types.len);
    for (param_types, 0..) |param_type, i| {
        elems[i] = if (param_type) |ty|
            try mapTypeToRuntimeExpr(arena, alloc, ty)
        else
            try arena.push(.{ .ident = .{ .name = "Object", .span = ZERO_SPAN } });
    }
    const arr = try arena.push(.{ .array_expr = .{ .elements = elems, .span = ZERO_SPAN } });
    const call = try buildMetadataCallExpr(arena, alloc, "design:paramtypes", arr);
    return call;
}

fn buildConstructorParamTypesMetadata(arena: *ast.Arena, alloc: std.mem.Allocator, class: *const ast.ClassDecl, needs_metadata_helper: *bool) !NodeId {
    for (class.body) |member| {
        if (member.kind != .constructor) continue;
        if (member.value) |v| {
            if (try buildParamTypesMetadata(arena, alloc, arena.get(v).fn_expr.param_types, needs_metadata_helper)) |metadata| {
                return metadata;
            }
            break;
        }
    }
    needs_metadata_helper.* = true;
    const empty = try arena.push(.{ .array_expr = .{ .elements = &.{}, .span = ZERO_SPAN } });
    return buildMetadataCallExpr(arena, alloc, "design:paramtypes", empty);
}

fn buildMetadataCallExpr(arena: *ast.Arena, alloc: std.mem.Allocator, key: []const u8, value_expr: NodeId) !NodeId {
    const meta_ident = try arena.push(.{ .ident = .{ .name = "__metadata", .span = ZERO_SPAN } });
    const key_raw = try std.fmt.allocPrint(alloc, "\"{s}\"", .{key});
    const key_node = try arena.push(.{ .str_lit = .{ .raw = key_raw, .value = key, .span = ZERO_SPAN } });
    const args = try alloc.alloc(ast.Argument, 2);
    args[0] = .{ .expr = key_node, .spread = false };
    args[1] = .{ .expr = value_expr, .spread = false };
    return arena.push(.{ .call_expr = .{ .callee = meta_ident, .type_args = &.{}, .args = args, .optional = false, .span = ZERO_SPAN } });
}

/// Map type node to runtime expression for metadata emit
fn mapTypeToRuntimeExpr(arena: *ast.Arena, alloc: std.mem.Allocator, type_id: NodeId) !NodeId {
    return switch (arena.get(type_id).*) {
        .ts_keyword => |kw| switch (kw.keyword) {
            .string => try arena.push(.{ .ident = .{ .name = "String", .span = ZERO_SPAN } }),
            .number => try arena.push(.{ .ident = .{ .name = "Number", .span = ZERO_SPAN } }),
            .boolean => try arena.push(.{ .ident = .{ .name = "Boolean", .span = ZERO_SPAN } }),
            .bigint => try arena.push(.{ .ident = .{ .name = "BigInt", .span = ZERO_SPAN } }),
            else => try arena.push(.{ .ident = .{ .name = "Object", .span = ZERO_SPAN } }),
        },
        .ts_array_type, .ts_tuple => try arena.push(.{ .ident = .{ .name = "Array", .span = ZERO_SPAN } }),
        .ts_type_ref => |tr| try buildTypeRefRuntimeExpr(arena, alloc, tr.name),
        else => try arena.push(.{ .ident = .{ .name = "Object", .span = ZERO_SPAN } }),
    };
}

fn buildTypeRefRuntimeExpr(arena: *ast.Arena, alloc: std.mem.Allocator, name_id: NodeId) !NodeId {
    const root_id = qualifiedNameRoot(arena, name_id);
    const name = arena.get(root_id).ident.name;
    if (std.mem.eql(u8, name, "Promise")) return arena.push(.{ .ident = .{ .name = "Promise", .span = ZERO_SPAN } });
    const runtime_expr = try qualifiedNameToRuntimeExpr(arena, alloc, name_id);
    const typeof_expr = try arena.push(.{ .unary_expr = .{ .op = .typeof, .prefix = true, .argument = root_id, .span = ZERO_SPAN } });
    const undefined_str = try arena.push(.{ .str_lit = .{ .raw = "\"undefined\"", .value = "undefined", .span = ZERO_SPAN } });
    const cond = try arena.push(.{ .binary_expr = .{ .op = .eq3, .left = typeof_expr, .right = undefined_str, .span = ZERO_SPAN } });
    const object_ident = try arena.push(.{ .ident = .{ .name = "Object", .span = ZERO_SPAN } });
    return arena.push(.{ .cond_expr = .{ .cond = cond, .consequent = object_ident, .alternate = runtime_expr, .span = ZERO_SPAN } });
}

fn qualifiedNameRoot(arena: *ast.Arena, name_id: NodeId) NodeId {
    return switch (arena.get(name_id).*) {
        .ts_qualified_name => |q| qualifiedNameRoot(arena, q.left),
        else => name_id,
    };
}

fn qualifiedNameToRuntimeExpr(arena: *ast.Arena, alloc: std.mem.Allocator, name_id: NodeId) !NodeId {
    return switch (arena.get(name_id).*) {
        .ident => name_id,
        .ts_qualified_name => |q| blk: {
            const object = try qualifiedNameToRuntimeExpr(arena, alloc, q.left);
            break :blk try arena.push(.{ .member_expr = .{
                .object = object,
                .prop = q.right,
                .computed = false,
                .optional = false,
                .span = q.span,
            } });
        },
        else => try arena.push(.{ .ident = .{ .name = "Object", .span = ZERO_SPAN } }),
    };
}

fn buildParamCall(arena: *ast.Arena, alloc: std.mem.Allocator, index: u32, decorator: NodeId) !NodeId {
    const param_ident = try arena.push(.{ .ident = .{ .name = "__param", .span = ZERO_SPAN } });
    const index_raw = try std.fmt.allocPrint(alloc, "{d}", .{index});
    const index_node = try arena.push(.{ .num_lit = .{ .raw = index_raw, .span = ZERO_SPAN } });
    const args = try alloc.alloc(ast.Argument, 2);
    args[0] = .{ .expr = index_node, .spread = false };
    args[1] = .{ .expr = decorator, .spread = false };
    return arena.push(.{ .call_expr = .{
        .callee = param_ident,
        .type_args = &.{},
        .args = args,
        .optional = false,
        .span = ZERO_SPAN,
    } });
}
