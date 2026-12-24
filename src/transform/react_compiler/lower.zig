const std = @import("std");
const ast = @import("ast");
const analyze = @import("./analyze.zig");

const NodeId = ast.NodeId;
const ZERO_SPAN = ast.Span{ .start = 0, .end = 0, .line = 1, .col = 1 };

const CacheCtx = struct {
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    next_slot: u32 = 0,
    next_temp: u32 = 0,
    used: bool = false,
};

pub fn transformReact19(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    program_id: NodeId,
) !void {
    const program = arena.get(program_id);
    if (program.* != .program) return;

    var uses_cache_runtime = false;
    var removed_any_helper = false;
    var uses_react_use = false;

    const body = program.program.body;
    for (body) |stmt_id| {
        const res = try transformTopLevelStmt(arena, alloc, stmt_id);
        if (res.used_cache) uses_cache_runtime = true;
        if (res.unwrapped_helper) removed_any_helper = true;
        if (res.used_react_use) uses_react_use = true;
    }

    if (rewriteContextProviders(arena)) {
        // Rewritten in-place across reachable JSX / _jsx / createElement calls.
    }

    if (uses_react_use) {
        try ensureReactUseImport(arena, alloc, program_id);
    }
    if (uses_cache_runtime) {
        try injectCompilerRuntimeImport(arena, alloc, program_id);
    }
    if (removed_any_helper) {
        try pruneUnusedReactImports(arena, alloc, program_id);
    }
}

const TransformResult = struct {
    used_cache: bool = false,
    unwrapped_helper: bool = false,
    used_react_use: bool = false,
};

fn transformTopLevelStmt(arena: *ast.Arena, alloc: std.mem.Allocator, stmt_id: NodeId) anyerror!TransformResult {
    var out: TransformResult = .{};
    switch (arena.get(stmt_id).*) {
        .fn_decl => |f| {
            const name = if (f.id) |id| arena.get(id).ident.name else "";
            const r = try transformFunctionBody(arena, alloc, name, f.params, f.body);
            out.used_cache = r.used_cache;
            out.used_react_use = r.used_react_use;
            out.unwrapped_helper = r.used_react_use;
        },
        .var_decl => |vd| {
            for (vd.declarators) |*d| {
                const init_id = d.init orelse continue;
                const unwrapped = try unwrapMemoAndForwardRef(arena, alloc, init_id);
                if (unwrapped.changed) {
                    d.init = unwrapped.node_id;
                    out.unwrapped_helper = true;
                }
                const fn_info = getFnExprOrArrowInfo(arena, d.init.?);
                if (fn_info) |info| {
                    const name = if (arena.get(d.id).* == .ident) arena.get(d.id).ident.name else "";
                    const r = try transformFunctionBody(arena, alloc, name, info.params, info.body);
                    out.used_cache = out.used_cache or r.used_cache;
                    out.used_react_use = out.used_react_use or r.used_react_use;
                    out.unwrapped_helper = out.unwrapped_helper or r.used_react_use;
                }
            }
        },
        .export_decl => |exp| switch (exp.kind) {
            .decl => |inner| {
                const r = try transformTopLevelStmt(arena, alloc, inner);
                out.used_cache = out.used_cache or r.used_cache;
                out.unwrapped_helper = out.unwrapped_helper or r.unwrapped_helper;
                out.used_react_use = out.used_react_use or r.used_react_use;
            },
            .default_decl => |inner| {
                const r = try transformTopLevelStmt(arena, alloc, inner);
                out.used_cache = out.used_cache or r.used_cache;
                out.unwrapped_helper = out.unwrapped_helper or r.unwrapped_helper;
                out.used_react_use = out.used_react_use or r.used_react_use;
            },
            .default_expr => |expr_id| {
                const unwrapped = try unwrapMemoAndForwardRef(arena, alloc, expr_id);
                if (unwrapped.changed) {
                    exp.kind = .{ .default_expr = unwrapped.node_id };
                    out.unwrapped_helper = true;
                }
                if (getFnExprOrArrowInfo(arena, if (unwrapped.changed) unwrapped.node_id else expr_id)) |info| {
                    const r = try transformFunctionBody(arena, alloc, "", info.params, info.body);
                    out.used_cache = out.used_cache or r.used_cache;
                    out.used_react_use = out.used_react_use or r.used_react_use;
                    out.unwrapped_helper = out.unwrapped_helper or r.used_react_use;
                }
            },
            else => {},
        },
        else => {},
    }
    return out;
}

const UnwrapResult = struct {
    node_id: NodeId,
    changed: bool = false,
};

fn unwrapMemoAndForwardRef(arena: *ast.Arena, alloc: std.mem.Allocator, expr_id: NodeId) anyerror!UnwrapResult {
    var current = expr_id;
    var changed = false;

    while (true) {
        const node = arena.get(current);
        if (node.* != .call_expr) break;
        const call = node.call_expr;
        if (isReactHelperCall(arena, call.callee, "memo")) {
            // Preserve memo(Comp, customArePropsEqual) when a 2nd argument is supplied.
            if (call.args.len == 1 and !call.args[0].spread) {
                current = call.args[0].expr;
                changed = true;
                continue;
            }
            break;
        }
        if (isReactHelperCall(arena, call.callee, "forwardRef")) {
            if (call.args.len == 1 and !call.args[0].spread) {
                const inner = call.args[0].expr;
                if (try rewriteForwardRefFn(arena, alloc, inner)) {
                    current = inner;
                    changed = true;
                    continue;
                }
            }
            break;
        }
        break;
    }

    return .{ .node_id = current, .changed = changed };
}

fn rewriteForwardRefFn(arena: *ast.Arena, alloc: std.mem.Allocator, fn_id: NodeId) !bool {
    switch (arena.get(fn_id).*) {
        .arrow_fn => |a| {
            if (a.params.len == 2) {
                const new_param = try mergePropsAndRef(arena, alloc, a.params[0], a.params[1]);
                const params = try alloc.alloc(NodeId, 1);
                params[0] = new_param;
                a.params = params;
                if (a.param_types.len > 1) a.param_types = &.{};
                if (a.param_defaults.len > 1) a.param_defaults = &.{};
                return true;
            }
            if (a.params.len <= 1) return true;
            return false;
        },
        .fn_expr => |f| {
            if (f.params.len == 2) {
                const new_param = try mergePropsAndRef(arena, alloc, f.params[0], f.params[1]);
                const params = try alloc.alloc(NodeId, 1);
                params[0] = new_param;
                f.params = params;
                if (f.param_types.len > 1) f.param_types = &.{};
                if (f.param_defaults.len > 1) f.param_defaults = &.{};
                if (f.param_decorators.len > 1) f.param_decorators = &.{};
                if (f.param_access.len > 1) f.param_access = &.{};
                if (f.param_readonly.len > 1) f.param_readonly = &.{};
                return true;
            }
            if (f.params.len <= 1) return true;
            return false;
        },
        else => return false,
    }
}

fn mergePropsAndRef(arena: *ast.Arena, alloc: std.mem.Allocator, props_id: NodeId, ref_id: NodeId) !NodeId {
    const props_node = arena.get(props_id);
    const ref_prop: ast.ObjectPatProp = .{ .assign = .{
        .key = ref_id,
        .value = null,
        .computed = false,
        .span = arena.get(ref_id).span(),
    } };
    switch (props_node.*) {
        .object_pat => |pat| {
            const props = try alloc.alloc(ast.ObjectPatProp, pat.props.len + 1);
            @memcpy(props[0..pat.props.len], pat.props);
            props[pat.props.len] = ref_prop;
            return arena.push(.{ .object_pat = .{
                .props = props,
                .rest = pat.rest,
                .span = pat.span,
            } });
        },
        else => {
            const props = try alloc.alloc(ast.ObjectPatProp, 1);
            props[0] = ref_prop;
            return arena.push(.{ .object_pat = .{
                .props = props,
                .rest = props_id,
                .span = props_node.span(),
            } });
        },
    }
}

const FnInfo = struct {
    params: []const NodeId,
    body: NodeId,
};

fn getFnExprOrArrowInfo(arena: *const ast.Arena, id: NodeId) ?FnInfo {
    return switch (arena.get(id).*) {
        .arrow_fn => |a| if (arena.get(a.body).* == .block) .{ .params = a.params, .body = a.body } else null,
        .fn_expr => |f| .{ .params = f.params, .body = f.body },
        else => null,
    };
}

fn hasDirective(arena: *const ast.Arena, block_body: []const NodeId, directive: []const u8) bool {
    if (block_body.len == 0) return false;
    const first = arena.get(block_body[0]);
    if (first.* != .expr_stmt) return false;
    const expr = arena.get(first.expr_stmt.expr);
    if (expr.* != .str_lit) return false;
    return std.mem.eql(u8, expr.str_lit.value, directive);
}

const FnBodyResult = struct {
    used_cache: bool = false,
    used_react_use: bool = false,
};

fn transformFunctionBody(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    fn_name: []const u8,
    params: []const NodeId,
    block_id: NodeId,
) !FnBodyResult {
    const blk_node = arena.getMut(block_id);
    if (blk_node.* != .block) return .{};
    const old_body = blk_node.block.body;
    if (hasDirective(arena, old_body, "use no memo")) return .{};

    const force_memo = hasDirective(arena, old_body, "use memo");
    const auto_memo_enabled = force_memo or
        (analyze.isComponentName(fn_name) and analyze.bodyReturnsJsx(arena, old_body));

    var scope = analyze.Scope.init(alloc);
    defer scope.deinit();
    for (params) |p| try scope.addParamPattern(arena, p);
    try scope.scanMutations(arena, old_body);

    var ctx = CacheCtx{
        .arena = arena,
        .alloc = alloc,
    };
    var used_react_use = false;

    var new_body = std.ArrayListUnmanaged(NodeId).empty;
    var pending_scope = PendingReactiveScope{};
    defer pending_scope.deinit(alloc);

    for (old_body) |stmt_id| {
        const tag = std.meta.activeTag(arena.get(stmt_id).*);
        switch (tag) {
            .var_decl => {
                const vd_kind = arena.get(stmt_id).var_decl.kind;
                const decl_count = arena.get(stmt_id).var_decl.declarators.len;
                var flushed_before_decl = false;
                for (0..decl_count) |di| {
                    const init_opt = arena.get(stmt_id).var_decl.declarators[di].init;
                    const decl_id = arena.get(stmt_id).var_decl.declarators[di].id;
                    if (init_opt) |init_id| {
                        if (try tryLowerUseContext(arena, init_id)) |use_call| {
                            if (!flushed_before_decl) {
                                try pending_scope.flush(&ctx, &new_body);
                                flushed_before_decl = true;
                            }
                            arena.getMut(stmt_id).var_decl.declarators[di].init = use_call;
                            used_react_use = true;
                            try scope.addLocalPattern(arena, decl_id, true);
                            continue;
                        }
                        if (try tryLowerMemoOrCallback(&ctx, init_id, &new_body)) |temp_id| {
                            if (!flushed_before_decl) {
                                try pending_scope.flush(&ctx, &new_body);
                                flushed_before_decl = true;
                            }
                            arena.getMut(stmt_id).var_decl.declarators[di].init = temp_id;
                            try scope.addLocalPattern(arena, decl_id, true);
                            continue;
                        }
                        const decl_mutated = if (arena.get(decl_id).* == .ident) scope.mutated.contains(arena.get(decl_id).ident.name) else false;
                        if (auto_memo_enabled and vd_kind == .@"const" and decl_count == 1 and !decl_mutated) {
                            if (try tryStageAutoMemo(&ctx, &scope, &pending_scope, init_id, &new_body)) |temp_id| {
                                arena.getMut(stmt_id).var_decl.declarators[di].init = temp_id;
                                try scope.addLocalPattern(arena, decl_id, true);
                                continue;
                            }
                        }
                        try pending_scope.flush(&ctx, &new_body);
                        try scope.addLocalPattern(arena, decl_id, true);
                    } else {
                        try pending_scope.flush(&ctx, &new_body);
                        try scope.addLocalPattern(arena, decl_id, false);
                    }
                }
                if (pending_scope.entries.items.len > 0) {
                    try pending_scope.deferred_stmts.append(alloc, stmt_id);
                } else {
                    try new_body.append(alloc, stmt_id);
                }
            },
            .return_stmt => {
                if (arena.get(stmt_id).return_stmt.argument) |arg_id| {
                    if (try tryLowerUseContext(arena, arg_id)) |use_call| {
                        try pending_scope.flush(&ctx, &new_body);
                        arena.getMut(stmt_id).return_stmt.argument = use_call;
                        used_react_use = true;
                    } else if (try tryLowerMemoOrCallback(&ctx, arg_id, &new_body)) |temp_id| {
                        try pending_scope.flush(&ctx, &new_body);
                        arena.getMut(stmt_id).return_stmt.argument = temp_id;
                    } else if (auto_memo_enabled) {
                        if (try tryStageAutoMemo(&ctx, &scope, &pending_scope, arg_id, &new_body)) |temp_id| {
                            arena.getMut(stmt_id).return_stmt.argument = temp_id;
                        } else {
                            try pending_scope.flush(&ctx, &new_body);
                        }
                    } else {
                        try pending_scope.flush(&ctx, &new_body);
                    }
                } else {
                    try pending_scope.flush(&ctx, &new_body);
                }
                try pending_scope.flush(&ctx, &new_body);
                try new_body.append(alloc, stmt_id);
            },
            .if_stmt => {
                const cons_id = arena.get(stmt_id).if_stmt.consequent;
                const alt_id_opt = arena.get(stmt_id).if_stmt.alternate;
                try pending_scope.flush(&ctx, &new_body);
                if (auto_memo_enabled) {
                    try transformNestedBlock(&ctx, &scope, cons_id);
                    if (alt_id_opt) |alt_id| try transformNestedBlock(&ctx, &scope, alt_id);
                }
                try new_body.append(alloc, stmt_id);
            },
            .switch_stmt => {
                const case_count = arena.get(stmt_id).switch_stmt.cases.len;
                try pending_scope.flush(&ctx, &new_body);
                if (auto_memo_enabled) {
                    for (0..case_count) |ci| {
                        const case_body = arena.get(stmt_id).switch_stmt.cases[ci].body;
                        const updated = try transformNestedStmts(&ctx, &scope, case_body, false);
                        arena.getMut(stmt_id).switch_stmt.cases[ci].body = updated;
                    }
                }
                try new_body.append(alloc, stmt_id);
            },
            .try_stmt => {
                const try_blk = arena.get(stmt_id).try_stmt.block;
                const handler_blk = if (arena.get(stmt_id).try_stmt.handler) |h| h.body else null;
                const fin_blk = arena.get(stmt_id).try_stmt.finalizer;
                try pending_scope.flush(&ctx, &new_body);
                if (auto_memo_enabled) {
                    try transformNestedBlock(&ctx, &scope, try_blk);
                    if (handler_blk) |hb| try transformNestedBlock(&ctx, &scope, hb);
                    if (fin_blk) |fb| try transformNestedBlock(&ctx, &scope, fb);
                }
                try new_body.append(alloc, stmt_id);
            },
            .for_stmt => {
                const body_id = arena.get(stmt_id).for_stmt.body;
                try pending_scope.flush(&ctx, &new_body);
                if (auto_memo_enabled) {
                    try transformLoopBlock(&ctx, &scope, body_id);
                }
                try new_body.append(alloc, stmt_id);
            },
            .while_stmt => {
                const body_id = arena.get(stmt_id).while_stmt.body;
                try pending_scope.flush(&ctx, &new_body);
                if (auto_memo_enabled) {
                    try transformLoopBlock(&ctx, &scope, body_id);
                }
                try new_body.append(alloc, stmt_id);
            },
            else => {
                try pending_scope.flush(&ctx, &new_body);
                try new_body.append(alloc, stmt_id);
            },
        }
    }
    try pending_scope.flush(&ctx, &new_body);

    if (!ctx.used) return .{ .used_cache = false, .used_react_use = used_react_use };

    // Prepend `const $ = _c(N);` at the start of the function body.
    const cache_decl = try buildCacheInitStmt(arena, alloc, ctx.next_slot);
    var final_body = try alloc.alloc(NodeId, new_body.items.len + 1);
    final_body[0] = cache_decl;
    @memcpy(final_body[1..], new_body.items);
    new_body.deinit(alloc);
    arena.getMut(block_id).block.body = final_body;
    return .{ .used_cache = true, .used_react_use = used_react_use };
}

const MergedEntry = struct {
    temp_name: []const u8,
    value_expr: NodeId,
    span: ast.Span,
};

const PendingReactiveScope = struct {
    sig: []const u8 = "",
    deps: std.ArrayListUnmanaged(NodeId) = .empty,
    entries: std.ArrayListUnmanaged(MergedEntry) = .empty,
    deferred_stmts: std.ArrayListUnmanaged(NodeId) = .empty,

    fn deinit(self: *PendingReactiveScope, alloc: std.mem.Allocator) void {
        self.deps.deinit(alloc);
        self.entries.deinit(alloc);
        self.deferred_stmts.deinit(alloc);
    }

    fn flush(self: *PendingReactiveScope, ctx: *CacheCtx, out_stmts: *std.ArrayListUnmanaged(NodeId)) !void {
        if (self.entries.items.len == 0) return;

        ctx.used = true;
        const span = self.entries.items[0].span;

        // Declare all temp variables for the merged reactive scope.
        for (self.entries.items) |entry| {
            const temp_decl_id = try ctx.arena.push(.{ .ident = .{ .name = entry.temp_name, .span = entry.span } });
            const decls = try ctx.alloc.alloc(ast.VarDeclarator, 1);
            decls[0] = .{ .id = temp_decl_id, .init = null, .span = entry.span };
            try out_stmts.append(ctx.alloc, try ctx.arena.push(.{ .var_decl = .{ .kind = .let, .declarators = decls, .span = entry.span } }));
        }

        const n_deps = self.deps.items.len;
        const n_entries = self.entries.items.len;

        if (n_deps == 0) {
            const first_slot = ctx.next_slot;
            ctx.next_slot += @intCast(n_entries);

            const cache_read = try makeCacheSlot(ctx.arena, first_slot, span);
            const sym_for = try makeMemoSentinel(ctx.arena, ctx.alloc, span);
            const cond = try ctx.arena.push(.{ .binary_expr = .{ .op = .eq3, .left = cache_read, .right = sym_for, .span = span } });

            const cons_body = try ctx.alloc.alloc(NodeId, n_entries * 2);
            const alt_body = try ctx.alloc.alloc(NodeId, n_entries);
            for (self.entries.items, 0..) |entry, i| {
                const slot: u32 = first_slot + @as(u32, @intCast(i));
                cons_body[i * 2] = try makeAssignStmt(ctx.arena, try makeIdent(ctx.arena, entry.temp_name, entry.span), entry.value_expr, entry.span);
                cons_body[i * 2 + 1] = try makeAssignStmt(ctx.arena, try makeCacheSlot(ctx.arena, slot, entry.span), try makeIdent(ctx.arena, entry.temp_name, entry.span), entry.span);
                alt_body[i] = try makeAssignStmt(ctx.arena, try makeIdent(ctx.arena, entry.temp_name, entry.span), try makeCacheSlot(ctx.arena, slot, entry.span), entry.span);
            }

            const cons_blk = try ctx.arena.push(.{ .block = .{ .body = cons_body, .span = span } });
            const alt_blk = try ctx.arena.push(.{ .block = .{ .body = alt_body, .span = span } });
            try out_stmts.append(ctx.alloc, try ctx.arena.push(.{ .if_stmt = .{
                .cond = cond,
                .consequent = cons_blk,
                .alternate = alt_blk,
                .span = span,
            } }));
        } else {
            const first_slot = ctx.next_slot;
            ctx.next_slot += @intCast(n_deps + n_entries);
            const result_base: u32 = first_slot + @as(u32, @intCast(n_deps));

            var cond = try makeSlotNeq(ctx.arena, first_slot, self.deps.items[0], span);
            for (self.deps.items[1..], 1..) |dep, idx| {
                const next_cmp = try makeSlotNeq(ctx.arena, first_slot + @as(u32, @intCast(idx)), dep, span);
                cond = try ctx.arena.push(.{ .binary_expr = .{ .op = .pipe2, .left = cond, .right = next_cmp, .span = span } });
            }

            const cons_body = try ctx.alloc.alloc(NodeId, n_deps + n_entries * 2);
            const alt_body = try ctx.alloc.alloc(NodeId, n_entries);
            var ci: usize = 0;
            for (self.entries.items, 0..) |entry, i| {
                cons_body[ci] = try makeAssignStmt(ctx.arena, try makeIdent(ctx.arena, entry.temp_name, entry.span), entry.value_expr, entry.span);
                ci += 1;
                alt_body[i] = try makeAssignStmt(ctx.arena, try makeIdent(ctx.arena, entry.temp_name, entry.span), try makeCacheSlot(ctx.arena, result_base + @as(u32, @intCast(i)), entry.span), entry.span);
            }
            for (self.deps.items, 0..) |dep, idx| {
                cons_body[ci] = try makeAssignStmt(ctx.arena, try makeCacheSlot(ctx.arena, first_slot + @as(u32, @intCast(idx)), span), dep, span);
                ci += 1;
            }
            for (self.entries.items, 0..) |entry, i| {
                cons_body[ci] = try makeAssignStmt(ctx.arena, try makeCacheSlot(ctx.arena, result_base + @as(u32, @intCast(i)), entry.span), try makeIdent(ctx.arena, entry.temp_name, entry.span), entry.span);
                ci += 1;
            }

            const cons_blk = try ctx.arena.push(.{ .block = .{ .body = cons_body, .span = span } });
            const alt_blk = try ctx.arena.push(.{ .block = .{ .body = alt_body, .span = span } });
            try out_stmts.append(ctx.alloc, try ctx.arena.push(.{ .if_stmt = .{
                .cond = cond,
                .consequent = cons_blk,
                .alternate = alt_blk,
                .span = span,
            } }));
        }

        for (self.deferred_stmts.items) |sid| {
            try out_stmts.append(ctx.alloc, sid);
        }

        self.sig = "";
        self.deps.clearRetainingCapacity();
        self.entries.clearRetainingCapacity();
        self.deferred_stmts.clearRetainingCapacity();
    }
};

fn buildDepSignature(alloc: std.mem.Allocator, deps: []const analyze.ReactiveDep) ![]const u8 {
    if (deps.len == 0) return "";
    var buf = std.ArrayListUnmanaged(u8).empty;
    for (deps, 0..) |d, i| {
        if (i > 0) try buf.append(alloc, '|');
        try buf.appendSlice(alloc, d.key);
    }
    return buf.toOwnedSlice(alloc);
}

fn tryStageAutoMemo(
    ctx: *CacheCtx,
    scope: *const analyze.Scope,
    pending: *PendingReactiveScope,
    expr_id: NodeId,
    out_stmts: *std.ArrayListUnmanaged(NodeId),
) !?NodeId {
    if (!analyze.isWorthMemoizing(ctx.arena, expr_id)) return null;
    if (!analyze.isSafeToMemoize(ctx.arena, scope, expr_id)) return null;

    var deps = std.ArrayListUnmanaged(analyze.ReactiveDep).empty;
    defer deps.deinit(ctx.alloc);
    var seen = std.StringHashMapUnmanaged(void).empty;
    defer seen.deinit(ctx.alloc);

    try analyze.collectReactiveDeps(ctx.arena, scope, ctx.alloc, expr_id, &deps, &seen);
    const sig = try buildDepSignature(ctx.alloc, deps.items);

    if (pending.entries.items.len > 0 and !std.mem.eql(u8, pending.sig, sig)) {
        try pending.flush(ctx, out_stmts);
    }
    if (pending.entries.items.len == 0) {
        pending.sig = sig;
        for (deps.items) |dep| try pending.deps.append(ctx.alloc, dep.node_id);
    }

    const temp_name = try std.fmt.allocPrint(ctx.alloc, "t{d}", .{ctx.next_temp});
    ctx.next_temp += 1;
    const span = ctx.arena.get(expr_id).span();
    try pending.entries.append(ctx.alloc, .{
        .temp_name = temp_name,
        .value_expr = expr_id,
        .span = span,
    });
    return try makeIdent(ctx.arena, temp_name, span);
}

fn transformNestedBlock(ctx: *CacheCtx, outer_scope: *const analyze.Scope, block_id: NodeId) anyerror!void {
    const blk = ctx.arena.get(block_id);
    if (blk.* != .block) return;
    const updated = try transformNestedStmts(ctx, outer_scope, blk.block.body, false);
    ctx.arena.getMut(block_id).block.body = updated;
}

fn transformLoopBlock(ctx: *CacheCtx, outer_scope: *const analyze.Scope, block_id: NodeId) anyerror!void {
    const blk = ctx.arena.get(block_id);
    if (blk.* != .block) return;
    // Inside loops, only hoist/memoize constant (0-dep) expressions to avoid
    // overwriting a single cache slot with loop-variant values across iterations.
    const updated = try transformNestedStmts(ctx, outer_scope, blk.block.body, true);
    ctx.arena.getMut(block_id).block.body = updated;
}

fn transformNestedStmts(
    ctx: *CacheCtx,
    outer_scope: *const analyze.Scope,
    old_body: []const NodeId,
    constants_only: bool,
) anyerror![]NodeId {
    var local_scope = analyze.Scope.init(ctx.alloc);
    defer local_scope.deinit();
    var it = outer_scope.reactive_locals.keyIterator();
    while (it.next()) |k| try local_scope.reactive_locals.put(ctx.alloc, k.*, {});
    var mit = outer_scope.mutated.keyIterator();
    while (mit.next()) |k| try local_scope.mutated.put(ctx.alloc, k.*, {});

    var new_body = std.ArrayListUnmanaged(NodeId).empty;
    var pending = PendingReactiveScope{};
    defer pending.deinit(ctx.alloc);

    for (old_body) |stmt_id| {
        const tag = std.meta.activeTag(ctx.arena.get(stmt_id).*);
        switch (tag) {
            .var_decl => {
                const vd_kind = ctx.arena.get(stmt_id).var_decl.kind;
                const decl_count = ctx.arena.get(stmt_id).var_decl.declarators.len;
                if (vd_kind == .@"const" and decl_count == 1) {
                    if (ctx.arena.get(stmt_id).var_decl.declarators[0].init) |init_id| {
                        const allow = if (constants_only) try isConstantExpr(ctx, &local_scope, init_id) else true;
                        if (allow) {
                            if (try tryStageAutoMemo(ctx, &local_scope, &pending, init_id, &new_body)) |temp_id| {
                                ctx.arena.getMut(stmt_id).var_decl.declarators[0].init = temp_id;
                                const decl_id = ctx.arena.get(stmt_id).var_decl.declarators[0].id;
                                try local_scope.addLocalPattern(ctx.arena, decl_id, !constants_only);
                                try pending.deferred_stmts.append(ctx.alloc, stmt_id);
                                continue;
                            }
                        }
                    }
                }
                try pending.flush(ctx, &new_body);
                const dc = ctx.arena.get(stmt_id).var_decl.declarators.len;
                for (0..dc) |di| {
                    const decl = ctx.arena.get(stmt_id).var_decl.declarators[di];
                    try local_scope.addLocalPattern(ctx.arena, decl.id, decl.init != null and !constants_only);
                }
                try new_body.append(ctx.alloc, stmt_id);
            },
            .return_stmt => {
                if (ctx.arena.get(stmt_id).return_stmt.argument) |arg_id| {
                    const allow = if (constants_only) try isConstantExpr(ctx, &local_scope, arg_id) else true;
                    if (allow) {
                        if (try tryStageAutoMemo(ctx, &local_scope, &pending, arg_id, &new_body)) |temp_id| {
                            ctx.arena.getMut(stmt_id).return_stmt.argument = temp_id;
                        }
                    }
                }
                try pending.flush(ctx, &new_body);
                try new_body.append(ctx.alloc, stmt_id);
            },
            .if_stmt => {
                const cons_id = ctx.arena.get(stmt_id).if_stmt.consequent;
                const alt_id_opt = ctx.arena.get(stmt_id).if_stmt.alternate;
                try pending.flush(ctx, &new_body);
                if (constants_only) {
                    try transformLoopBlock(ctx, &local_scope, cons_id);
                    if (alt_id_opt) |alt_id| try transformLoopBlock(ctx, &local_scope, alt_id);
                } else {
                    try transformNestedBlock(ctx, &local_scope, cons_id);
                    if (alt_id_opt) |alt_id| try transformNestedBlock(ctx, &local_scope, alt_id);
                }
                try new_body.append(ctx.alloc, stmt_id);
            },
            .try_stmt => {
                const try_blk = ctx.arena.get(stmt_id).try_stmt.block;
                const handler_blk = if (ctx.arena.get(stmt_id).try_stmt.handler) |h| h.body else null;
                const fin_blk = ctx.arena.get(stmt_id).try_stmt.finalizer;
                try pending.flush(ctx, &new_body);
                if (constants_only) {
                    try transformLoopBlock(ctx, &local_scope, try_blk);
                    if (handler_blk) |hb| try transformLoopBlock(ctx, &local_scope, hb);
                    if (fin_blk) |fb| try transformLoopBlock(ctx, &local_scope, fb);
                } else {
                    try transformNestedBlock(ctx, &local_scope, try_blk);
                    if (handler_blk) |hb| try transformNestedBlock(ctx, &local_scope, hb);
                    if (fin_blk) |fb| try transformNestedBlock(ctx, &local_scope, fb);
                }
                try new_body.append(ctx.alloc, stmt_id);
            },
            .switch_stmt => {
                const case_count = ctx.arena.get(stmt_id).switch_stmt.cases.len;
                try pending.flush(ctx, &new_body);
                for (0..case_count) |ci| {
                    const case_body = ctx.arena.get(stmt_id).switch_stmt.cases[ci].body;
                    const updated = try transformNestedStmts(ctx, &local_scope, case_body, constants_only);
                    ctx.arena.getMut(stmt_id).switch_stmt.cases[ci].body = updated;
                }
                try new_body.append(ctx.alloc, stmt_id);
            },
            .for_stmt => {
                const body_id = ctx.arena.get(stmt_id).for_stmt.body;
                try pending.flush(ctx, &new_body);
                try transformLoopBlock(ctx, &local_scope, body_id);
                try new_body.append(ctx.alloc, stmt_id);
            },
            .while_stmt => {
                const body_id = ctx.arena.get(stmt_id).while_stmt.body;
                try pending.flush(ctx, &new_body);
                try transformLoopBlock(ctx, &local_scope, body_id);
                try new_body.append(ctx.alloc, stmt_id);
            },
            else => {
                try pending.flush(ctx, &new_body);
                try new_body.append(ctx.alloc, stmt_id);
            },
        }
    }
    try pending.flush(ctx, &new_body);
    return try new_body.toOwnedSlice(ctx.alloc);
}

fn isConstantExpr(ctx: *CacheCtx, scope: *const analyze.Scope, expr_id: NodeId) !bool {
    var deps = std.ArrayListUnmanaged(analyze.ReactiveDep).empty;
    defer deps.deinit(ctx.alloc);
    var seen = std.StringHashMapUnmanaged(void).empty;
    defer seen.deinit(ctx.alloc);
    try analyze.collectReactiveDeps(ctx.arena, scope, ctx.alloc, expr_id, &deps, &seen);
    return deps.items.len == 0;
}

fn tryLowerUseContext(arena: *ast.Arena, expr_id: NodeId) !?NodeId {
    const node = arena.get(expr_id);
    if (node.* != .call_expr) return null;
    const call = node.call_expr;
    if (!isReactHelperCall(arena, call.callee, "useContext")) return null;
    if (call.args.len != 1) return null;
    const use_callee = try makeIdent(arena, "use", call.span);
    return try arena.push(.{ .call_expr = .{
        .callee = use_callee,
                .args = call.args,
        .optional = call.optional,
        .span = call.span,
    } });
}

fn rewriteContextProviders(arena: *ast.Arena) bool {
    var changed = false;
    for (arena.nodes.items) |*node| {
        switch (node.*) {
            .call_expr => |*call| {
                if (call.args.len == 0 or !isJsxFactoryCall(arena, call.callee)) continue;
                const first_arg = arena.get(call.args[0].expr);
                if (first_arg.* == .member_expr) {
                    const m = first_arg.member_expr;
                    if (!m.computed and arena.get(m.prop).* == .ident and
                        std.mem.eql(u8, arena.get(m.prop).ident.name, "Provider"))
                    {
                        call.args[0].expr = m.object;
                        changed = true;
                    }
                }
            },
            .jsx_element => |el| {
                const open_name = arena.get(el.opening.name);
                if (open_name.* == .jsx_member_expr) {
                    const m = open_name.jsx_member_expr;
                    if (arena.get(m.prop).* == .jsx_name and
                        std.mem.eql(u8, arena.get(m.prop).jsx_name.name, "Provider"))
                    {
                        el.opening.name = m.object;
                        if (el.closing) |*cl| cl.name = m.object;
                        changed = true;
                    }
                }
            },
            else => {},
        }
    }
    return changed;
}

fn isJsxFactoryCall(arena: *const ast.Arena, callee_id: NodeId) bool {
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

fn ensureReactUseImport(arena: *ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) !void {
    const prog = arena.getMut(program_id);
    for (prog.program.body) |stmt_id| {
        const st = arena.getMut(stmt_id);
        if (st.* != .import_decl) continue;
        const src = arena.get(st.import_decl.source);
        if (src.* != .str_lit or !std.mem.eql(u8, src.str_lit.value, "react")) continue;

        const old_specs = st.import_decl.specifiers;
        for (old_specs) |spec| {
            if (spec.kind == .named and std.mem.eql(u8, arena.get(spec.local).ident.name, "use")) return;
        }
        const use_id = try makeIdent(arena, "use", ZERO_SPAN);
        const specs = try alloc.alloc(ast.ImportSpecifier, old_specs.len + 1);
        @memcpy(specs[0..old_specs.len], old_specs);
        specs[old_specs.len] = .{
            .kind = .named,
            .local = use_id,
            .imported = use_id,
            .is_type_only = false,
            .span = ZERO_SPAN,
        };
        arena.getMut(stmt_id).import_decl.specifiers = specs;
        return;
    }

    const use_id = try makeIdent(arena, "use", ZERO_SPAN);
    const specs = try alloc.alloc(ast.ImportSpecifier, 1);
    specs[0] = .{
        .kind = .named,
        .local = use_id,
        .imported = use_id,
        .is_type_only = false,
        .span = ZERO_SPAN,
    };
    const source = try arena.push(.{ .str_lit = .{
        .raw = "\"react\"",
        .value = "react",
        .span = ZERO_SPAN,
    } });
    const imp = try arena.pushImportDecl(.{
        .specifiers = specs,
        .source = source,
        .is_type_only = false,
        .attributes = &.{},
        .span = ZERO_SPAN,
    });
    const prog_after = arena.getMut(program_id);
    const new_body = try alloc.alloc(NodeId, prog_after.program.body.len + 1);
    new_body[0] = imp;
    @memcpy(new_body[1..], prog_after.program.body);
    prog_after.program.body = new_body;
}

fn tryLowerMemoOrCallback(
    ctx: *CacheCtx,
    expr_id: NodeId,
    out_stmts: *std.ArrayListUnmanaged(NodeId),
) !?NodeId {
    const node = ctx.arena.get(expr_id);
    if (node.* != .call_expr) return null;
    const call = node.call_expr;
    const is_use_memo = isReactHelperCall(ctx.arena, call.callee, "useMemo");
    const is_use_callback = !is_use_memo and isReactHelperCall(ctx.arena, call.callee, "useCallback");
    if (!is_use_memo and !is_use_callback) return null;
    if (call.args.len < 2 or call.args[0].spread or call.args[1].spread) return null;

    const deps_node = ctx.arena.get(call.args[1].expr);
    if (deps_node.* != .array_expr) return null;
    const raw_deps = deps_node.array_expr.elements;
    var deps = std.ArrayListUnmanaged(NodeId).empty;
    defer deps.deinit(ctx.alloc);
    for (raw_deps) |opt_dep| {
        const dep_id = opt_dep orelse return null;
        if (ctx.arena.get(dep_id).* == .spread_elem) return null;
        try deps.append(ctx.alloc, dep_id);
    }

    const value_expr = if (is_use_memo) blk: {
        const factory = ctx.arena.get(call.args[0].expr);
        if (factory.* == .arrow_fn and factory.arrow_fn.params.len == 0 and factory.arrow_fn.is_expr_body) {
            break :blk factory.arrow_fn.body;
        }
        break :blk try ctx.arena.push(.{ .call_expr = .{
            .callee = call.args[0].expr,
            .args = &.{},
            .optional = false,
            .span = call.span,
        } });
    } else call.args[0].expr;

    return try emitCacheBlock(ctx, value_expr, deps.items, call.span, out_stmts);
}

fn emitCacheBlock(
    ctx: *CacheCtx,
    value_expr: NodeId,
    deps: []const NodeId,
    span: ast.Span,
    out_stmts: *std.ArrayListUnmanaged(NodeId),
) !NodeId {
    ctx.used = true;
    const temp_name = try std.fmt.allocPrint(ctx.alloc, "t{d}", .{ctx.next_temp});
    ctx.next_temp += 1;

    const temp_decl_id = try ctx.arena.push(.{ .ident = .{ .name = temp_name, .span = span } });
    const decls = try ctx.alloc.alloc(ast.VarDeclarator, 1);
    decls[0] = .{ .id = temp_decl_id, .init = null, .span = span };
    const let_stmt = try ctx.arena.push(.{ .var_decl = .{ .kind = .let, .declarators = decls, .span = span } });
    try out_stmts.append(ctx.alloc, let_stmt);

    if (deps.len == 0) {
        const slot = ctx.next_slot;
        ctx.next_slot += 1;

        const cache_read = try makeCacheSlot(ctx.arena, slot, span);
        const sym_for = try makeMemoSentinel(ctx.arena, ctx.alloc, span);
        const cond = try ctx.arena.push(.{ .binary_expr = .{ .op = .eq3, .left = cache_read, .right = sym_for, .span = span } });

        const cons_body = try ctx.alloc.alloc(NodeId, 2);
        cons_body[0] = try makeAssignStmt(ctx.arena, try makeIdent(ctx.arena, temp_name, span), value_expr, span);
        cons_body[1] = try makeAssignStmt(ctx.arena, try makeCacheSlot(ctx.arena, slot, span), try makeIdent(ctx.arena, temp_name, span), span);
        const cons_blk = try ctx.arena.push(.{ .block = .{ .body = cons_body, .span = span } });

        const alt_body = try ctx.alloc.alloc(NodeId, 1);
        alt_body[0] = try makeAssignStmt(ctx.arena, try makeIdent(ctx.arena, temp_name, span), try makeCacheSlot(ctx.arena, slot, span), span);
        const alt_blk = try ctx.arena.push(.{ .block = .{ .body = alt_body, .span = span } });

        try out_stmts.append(ctx.alloc, try ctx.arena.push(.{ .if_stmt = .{
            .cond = cond,
            .consequent = cons_blk,
            .alternate = alt_blk,
            .span = span,
        } }));
    } else {
        const first_slot = ctx.next_slot;
        ctx.next_slot += @intCast(deps.len + 1);
        const result_slot = first_slot + @as(u32, @intCast(deps.len));

        var cond = try makeSlotNeq(ctx.arena, first_slot, deps[0], span);
        for (deps[1..], 1..) |dep, idx| {
            const next_cmp = try makeSlotNeq(ctx.arena, first_slot + @as(u32, @intCast(idx)), dep, span);
            cond = try ctx.arena.push(.{ .binary_expr = .{ .op = .pipe2, .left = cond, .right = next_cmp, .span = span } });
        }

        const cons_body = try ctx.alloc.alloc(NodeId, deps.len + 2);
        cons_body[0] = try makeAssignStmt(ctx.arena, try makeIdent(ctx.arena, temp_name, span), value_expr, span);
        for (deps, 0..) |dep, idx| {
            cons_body[idx + 1] = try makeAssignStmt(ctx.arena, try makeCacheSlot(ctx.arena, first_slot + @as(u32, @intCast(idx)), span), dep, span);
        }
        cons_body[deps.len + 1] = try makeAssignStmt(ctx.arena, try makeCacheSlot(ctx.arena, result_slot, span), try makeIdent(ctx.arena, temp_name, span), span);
        const cons_blk = try ctx.arena.push(.{ .block = .{ .body = cons_body, .span = span } });

        const alt_body = try ctx.alloc.alloc(NodeId, 1);
        alt_body[0] = try makeAssignStmt(ctx.arena, try makeIdent(ctx.arena, temp_name, span), try makeCacheSlot(ctx.arena, result_slot, span), span);
        const alt_blk = try ctx.arena.push(.{ .block = .{ .body = alt_body, .span = span } });

        try out_stmts.append(ctx.alloc, try ctx.arena.push(.{ .if_stmt = .{
            .cond = cond,
            .consequent = cons_blk,
            .alternate = alt_blk,
            .span = span,
        } }));
    }

    return try makeIdent(ctx.arena, temp_name, span);
}

fn buildCacheInitStmt(arena: *ast.Arena, alloc: std.mem.Allocator, slot_count: u32) !NodeId {
    const id_node = try makeIdent(arena, "$", ZERO_SPAN);
    const callee = try makeIdent(arena, "_c", ZERO_SPAN);
    const count_raw = try std.fmt.allocPrint(alloc, "{d}", .{slot_count});
    const count_lit = try arena.push(.{ .num_lit = .{ .raw = count_raw, .span = ZERO_SPAN } });
    const args = try alloc.alloc(ast.Argument, 1);
    args[0] = .{ .expr = count_lit, .spread = false };
    const call = try arena.push(.{ .call_expr = .{
        .callee = callee,
        .args = args,
        .optional = false,
        .span = ZERO_SPAN,
    } });
    const decls = try alloc.alloc(ast.VarDeclarator, 1);
    decls[0] = .{ .id = id_node, .init = call, .span = ZERO_SPAN };
    return arena.push(.{ .var_decl = .{ .kind = .@"const", .declarators = decls, .span = ZERO_SPAN } });
}

fn makeIdent(arena: *ast.Arena, name: []const u8, span: ast.Span) !NodeId {
    return arena.push(.{ .ident = .{ .name = name, .span = span } });
}

fn makeCacheSlot(arena: *ast.Arena, slot: u32, span: ast.Span) !NodeId {
    const obj = try makeIdent(arena, "$", span);
    const raw = try std.fmt.allocPrint(arena.alloc, "{d}", .{slot});
    const idx = try arena.push(.{ .num_lit = .{ .raw = raw, .span = span } });
    return arena.push(.{ .member_expr = .{
        .object = obj,
        .prop = idx,
        .computed = true,
        .optional = false,
        .span = span,
    } });
}

fn makeSlotNeq(arena: *ast.Arena, slot: u32, dep: NodeId, span: ast.Span) !NodeId {
    const read = try makeCacheSlot(arena, slot, span);
    return arena.push(.{ .binary_expr = .{ .op = .neq2, .left = read, .right = dep, .span = span } });
}

fn makeAssignStmt(arena: *ast.Arena, left: NodeId, right: NodeId, span: ast.Span) !NodeId {
    const assign = try arena.push(.{ .assign_expr = .{ .op = .eq, .left = left, .right = right, .span = span } });
    return arena.push(.{ .expr_stmt = .{ .expr = assign, .span = span } });
}

fn makeMemoSentinel(arena: *ast.Arena, alloc: std.mem.Allocator, span: ast.Span) !NodeId {
    const sym = try makeIdent(arena, "Symbol", span);
    const for_prop = try makeIdent(arena, "for", span);
    const callee = try arena.push(.{ .member_expr = .{
        .object = sym,
        .prop = for_prop,
        .computed = false,
        .optional = false,
        .span = span,
    } });
    const arg = try arena.push(.{ .str_lit = .{
        .raw = "\"react.memo_cache_sentinel\"",
        .value = "react.memo_cache_sentinel",
        .span = span,
    } });
    const args = try alloc.alloc(ast.Argument, 1);
    args[0] = .{ .expr = arg, .spread = false };
    return arena.push(.{ .call_expr = .{
        .callee = callee,
        .args = args,
        .optional = false,
        .span = span,
    } });
}

fn isReactHelperCall(arena: *const ast.Arena, callee_id: NodeId, name: []const u8) bool {
    return switch (arena.get(callee_id).*) {
        .ident => |id| std.mem.eql(u8, id.name, name),
        .member_expr => |m| !m.computed and
            arena.get(m.object).* == .ident and
            std.mem.eql(u8, arena.get(m.object).ident.name, "React") and
            arena.get(m.prop).* == .ident and
            std.mem.eql(u8, arena.get(m.prop).ident.name, name),
        else => false,
    };
}

fn injectCompilerRuntimeImport(arena: *ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) !void {
    const prog = arena.getMut(program_id);
    for (prog.program.body) |stmt_id| {
        const st = arena.get(stmt_id);
        if (st.* == .import_decl) {
            const src = arena.get(st.import_decl.source);
            if (src.* == .str_lit and std.mem.eql(u8, src.str_lit.value, "react/compiler-runtime")) return;
        }
    }

    const imported = try makeIdent(arena, "c", ZERO_SPAN);
    const local = try makeIdent(arena, "_c", ZERO_SPAN);
    const specs = try alloc.alloc(ast.ImportSpecifier, 1);
    specs[0] = .{
        .kind = .named,
        .local = local,
        .imported = imported,
        .is_type_only = false,
        .span = ZERO_SPAN,
    };
    const source = try arena.push(.{ .str_lit = .{
        .raw = "\"react/compiler-runtime\"",
        .value = "react/compiler-runtime",
        .span = ZERO_SPAN,
    } });
    const imp = try arena.pushImportDecl(.{
        .specifiers = specs,
        .source = source,
        .is_type_only = false,
        .attributes = &.{},
        .span = ZERO_SPAN,
    });

    const prog_after = arena.getMut(program_id);
    const new_body = try alloc.alloc(NodeId, prog_after.program.body.len + 1);
    new_body[0] = imp;
    @memcpy(new_body[1..], prog_after.program.body);
    prog_after.program.body = new_body;
}

fn pruneUnusedReactImports(arena: *ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) !void {
    const prog = arena.getMut(program_id);
    var new_body = std.ArrayListUnmanaged(NodeId).empty;
    for (prog.program.body) |stmt_id| {
        const st = arena.getMut(stmt_id);
        if (st.* == .import_decl) {
            const src = arena.get(st.import_decl.source);
            if (src.* == .str_lit and std.mem.eql(u8, src.str_lit.value, "react")) {
                var kept = std.ArrayListUnmanaged(ast.ImportSpecifier).empty;
                for (st.import_decl.specifiers) |spec| {
                    if (spec.kind == .named) {
                        const local_name = arena.get(spec.local).ident.name;
                        const is_target = std.mem.eql(u8, local_name, "memo") or
                            std.mem.eql(u8, local_name, "forwardRef") or
                            std.mem.eql(u8, local_name, "useMemo") or
                            std.mem.eql(u8, local_name, "useCallback") or
                            std.mem.eql(u8, local_name, "useContext");
                        if (is_target and !isIdentUsedOutsideImports(arena, prog.program.body, local_name)) {
                            continue;
                        }
                    }
                    try kept.append(alloc, spec);
                }
                if (kept.items.len == 0) {
                    kept.deinit(alloc);
                    continue;
                }
                st.import_decl.specifiers = try kept.toOwnedSlice(alloc);
            }
        }
        try new_body.append(alloc, stmt_id);
    }
    prog.program.body = try new_body.toOwnedSlice(alloc);
}

fn isIdentUsedOutsideImports(arena: *const ast.Arena, body: []const NodeId, name: []const u8) bool {
    for (body) |stmt_id| {
        const st = arena.get(stmt_id);
        if (st.* == .import_decl) continue;
        if (nodeReferencesIdent(arena, stmt_id, name)) return true;
    }
    return false;
}

fn nodeReferencesIdent(arena: *const ast.Arena, id: NodeId, name: []const u8) bool {
    return switch (arena.get(id).*) {
        .ident => |x| std.mem.eql(u8, x.name, name),
        .block => |b| sliceReferencesIdent(arena, b.body, name),
        .expr_stmt => |e| nodeReferencesIdent(arena, e.expr, name),
        .var_decl => |vd| blk: {
            for (vd.declarators) |d| {
                if (d.init) |init_id| if (nodeReferencesIdent(arena, init_id, name)) break :blk true;
            }
            break :blk false;
        },
        .fn_decl => |f| nodeReferencesIdent(arena, f.body, name),
        .fn_expr => |f| nodeReferencesIdent(arena, f.body, name),
        .arrow_fn => |a| nodeReferencesIdent(arena, a.body, name),
        .return_stmt => |r| if (r.argument) |a| nodeReferencesIdent(arena, a, name) else false,
        .if_stmt => |s| nodeReferencesIdent(arena, s.cond, name) or
            nodeReferencesIdent(arena, s.consequent, name) or
            (if (s.alternate) |alt| nodeReferencesIdent(arena, alt, name) else false),
        .call_expr => |c| blk: {
            if (nodeReferencesIdent(arena, c.callee, name)) break :blk true;
            for (c.args) |arg| if (nodeReferencesIdent(arena, arg.expr, name)) break :blk true;
            break :blk false;
        },
        .new_expr => |n| blk: {
            if (nodeReferencesIdent(arena, n.callee, name)) break :blk true;
            for (n.args) |arg| if (nodeReferencesIdent(arena, arg.expr, name)) break :blk true;
            break :blk false;
        },
        .member_expr => |m| nodeReferencesIdent(arena, m.object, name) or
            (m.computed and nodeReferencesIdent(arena, m.prop, name)),
        .binary_expr => |b| nodeReferencesIdent(arena, b.left, name) or nodeReferencesIdent(arena, b.right, name),
        .unary_expr => |u| nodeReferencesIdent(arena, u.argument, name),
        .assign_expr => |a| nodeReferencesIdent(arena, a.left, name) or nodeReferencesIdent(arena, a.right, name),
        .cond_expr => |c| nodeReferencesIdent(arena, c.cond, name) or
            nodeReferencesIdent(arena, c.consequent, name) or
            nodeReferencesIdent(arena, c.alternate, name),
        .seq_expr => |s| sliceReferencesIdent(arena, s.exprs, name),
        .array_expr => |a| blk: {
            for (a.elements) |el| if (el) |eid| if (nodeReferencesIdent(arena, eid, name)) break :blk true;
            break :blk false;
        },
        .object_expr => |o| blk: {
            for (o.props) |p| switch (p) {
                .kv => |kv| if (nodeReferencesIdent(arena, kv.value, name) or (kv.computed and nodeReferencesIdent(arena, kv.key, name))) break :blk true,
                .method => |m| if (nodeReferencesIdent(arena, m.value, name)) break :blk true,
                .shorthand => |sh| if (nodeReferencesIdent(arena, sh, name)) break :blk true,
                .spread => |sp| if (nodeReferencesIdent(arena, sp, name)) break :blk true,
            };
            break :blk false;
        },
        .export_decl => |exp| switch (exp.kind) {
            .decl => |inner| nodeReferencesIdent(arena, inner, name),
            .default_decl => |inner| nodeReferencesIdent(arena, inner, name),
            .default_expr => |inner| nodeReferencesIdent(arena, inner, name),
            else => false,
        },
        else => false,
    };
}

fn sliceReferencesIdent(arena: *const ast.Arena, items: []const NodeId, name: []const u8) bool {
    for (items) |id| if (nodeReferencesIdent(arena, id, name)) return true;
    return false;
}
