const std = @import("std");
const ast = @import("ast");
const lexer_mod = @import("lexer");
const diagnostics = @import("diagnostics");
const ops = @import("./ops.zig");
const jsx_helpers = @import("./jsx.zig");
const Parser = @import("./state.zig").Parser;

fn expr_span(arena: *ast.Arena, id: ast.NodeId) ast.Span {
    return arena.get(id).span();
}
fn left_span(arena: *ast.Arena, id: ast.NodeId) ast.Span {
    return expr_span(arena, id);
}
pub fn parseStatement(self: *Parser) anyerror!@import("ast").NodeId {
    try self.enterStmt();
    defer self.leaveStmt();
    return self.parseStatementInner();
}

pub fn parseStatementInner(self: *Parser) anyerror!@import("ast").NodeId {
    if (self.cur.kind == .lbrace) return self.parseBlock();
    const start_pos = self.cur.span.start;
    const start_line = self.cur.span.line;
    const start_col = self.cur.span.col;
    if (self.opts.decorators and self.cur.kind == .at) {
        const decorators = try self.parseDecoratorList();
        if (self.cur.kind == .kw_class) return self.parseClassDeclStmtWithDecorators(decorators);
        if (self.cur.kind == .kw_export) {
            self.advance();
            const is_default = self.eat(.kw_default);
            if (self.cur.kind == .kw_class) {
                const class_id = try self.parseClassDeclStmtWithDecorators(decorators);
                const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
                return try self.arena.push(.{ .export_decl = .{
                    .kind = if (is_default) .{ .default_decl = class_id } else .{ .decl = class_id },
                    .span = sp,
                } });
            }
        }
        return error.ParseError;
    }
    // labeled statement
    if (self.cur.kind == .ident or self.cur.kind == .kw_await or self.cur.kind == .kw_yield) {
        const nxt = self.lx.peek();
        if (nxt.kind == .colon) {
            const saved = self.cur;
            self.advance(); // consume ident
            self.advance(); // consume colon
            const label_id = try self.arena.push(.{ .ident = .{ .name = saved.raw, .span = saved.span } });
            const body = try self.parseStatement();
            const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
            return try self.arena.push(.{ .labeled_stmt = .{ .label = label_id, .body = body, .span = sp } });
        }
    }
    // const enum
    if (self.opts.typescript and self.cur.kind == .kw_const and self.lx.peek().kind == .kw_enum) {
        self.advance(); // const
        return self.parseEnumDeclStmt(true);
    }

    // using / await using declarations
    if (self.opts.typescript and self.cur.kind == .kw_using) {
        return self.parseVarDeclCore(.using, false);
    }
    if (self.opts.typescript and self.cur.kind == .kw_await and self.lx.peek().kind == .kw_using) {
        self.advance();
        return self.parseVarDeclCore(.using, true);
    }
    // var/let/const
    if (self.cur.kind == .kw_var or self.cur.kind == .kw_let or self.cur.kind == .kw_const) {
        return self.parseVarDecl();
    }
    // skip TS constructs
    if (self.opts.typescript and self.cur.kind == .kw_enum) return self.parseEnumDeclStmt(false);
    if (self.opts.typescript and (self.cur.kind == .kw_namespace or self.cur.kind == .kw_module)) return self.parseNamespaceDeclStmt();
    if (self.opts.typescript and self.cur.kind == .kw_abstract and self.lx.peek().kind == .kw_class) {
        self.advance();
        return self.parseClassDeclStmt();
    }
    const is_raw_type_kw = self.cur.kind == .kw_interface or self.cur.kind == .kw_type or
        (self.cur.kind == .kw_declare and (self.lx.peek().kind == .kw_interface or self.lx.peek().kind == .kw_type));
    if (self.opts.typescript and is_raw_type_kw) {
        const raw_kind: @import("ast").RawDeclKind = if (self.cur.kind == .kw_interface or
            (self.cur.kind == .kw_declare and self.lx.peek().kind == .kw_interface)) .interface else .type_alias;
        if (self.cur.kind == .kw_declare) self.advance();
        self.skipTsConstruct();
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
        return try self.arena.push(.{ .raw_decl = .{ .kind = raw_kind, .span = sp } });
    }
    if (self.opts.typescript and self.cur.kind == .kw_declare) {
        self.advance(); // declare
        const inner = try self.parseStatement();
        const node = self.arena.getMut(inner);
        switch (node.*) {
            .var_decl => |*v| v.is_declare = true,
            .fn_decl => |f| f.is_declare = true,
            .class_decl => |c| c.is_declare = true,
            else => {
                const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
                return try self.arena.push(.{ .empty_stmt = .{ .span = sp } });
            },
        }
        return inner;
    }
    if (self.cur.kind == .kw_import and self.lx.peek().kind != .lparen) {
        return try self.parseImportDecl();
    }
    if (self.cur.kind == .kw_export) {
        self.advance();
        // Export-assignment: `export = A;` lowers to a
        // `module.exports = A;` assignment statement.
        if (self.opts.typescript and self.cur.kind == .eq) {
            self.advance();
            const esp = self.cur.span;
            const target = try self.parseAssign();
            _ = self.eat(.semicolon);
            const module_id = try self.arena.push(.{ .ident = .{ .name = "module", .span = esp } });
            const exports_id = try self.arena.push(.{ .ident = .{ .name = "exports", .span = esp } });
            const member = try self.arena.push(.{ .member_expr = .{ .object = module_id, .prop = exports_id, .computed = false, .optional = false, .span = esp } });
            return try self.arena.push(.{ .assign_expr = .{ .op = .eq, .left = member, .right = target, .span = esp } });
        }
        // `export type X = ...` / `export type X<T> = ...` declares a type
        // alias — not a type-only re-export. `export type { ... }` and
        // `export type *` are re-export syntax and keep the is_type_only
        // path below.
        if (self.opts.typescript and self.cur.kind == .kw_type and
            (self.lx.peek().kind == .ident or self.lx.peek().kind == .lt))
        {
            const decl = try self.parseStatement();
            const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
            return try self.arena.push(.{ .export_decl = .{ .kind = .{ .decl = decl }, .span = sp } });
        }
        var is_type_only = false;
        if (self.cur.kind == .kw_type) {
            is_type_only = true;
            self.advance();
        }
        if (self.cur.kind == .kw_default) {
            self.advance();
            // `export default { ... }` is an object literal, not a
            // block: parse it as an expression statement.
            const decl = if (self.cur.kind == .lbrace) blk: {
                const esp = self.cur.span;
                const expr = try self.parseAssign();
                _ = self.eat(.semicolon);
                break :blk try self.arena.push(.{ .expr_stmt = .{ .expr = expr, .span = esp } });
            } else try self.parseStatement();
            const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
            return try self.arena.push(.{ .export_decl = .{ .kind = .{ .default_decl = decl }, .span = sp } });
        }
        if (self.cur.kind == .star) {
            self.advance(); // *
            var exported: ?@import("ast").NodeId = null;
            if (self.eat(.kw_as)) {
                if (self.cur.kind == .string) {
                    // Arbitrary module namespace identifier: `export * as "<Z>"`.
                    const raw = self.cur.raw;
                    const ssp = self.cur.span;
                    self.advance();
                    exported = try self.arena.push(.{ .ident = .{ .name = raw, .span = ssp } });
                } else {
                    exported = try self.parseIdentExpr();
                }
            }
            if (self.cur.kind == .kw_from) self.advance();
            var source_node: @import("ast").NodeId = 0;
            if (self.cur.kind == .string) {
                const raw = self.cur.raw;
                const sp2 = self.cur.span;
                self.advance();
                source_node = try self.arena.push(.{ .str_lit = .{ .raw = raw, .value = try self.stringValue(raw), .span = sp2 } });
            } else {
                source_node = try self.arena.push(.{ .str_lit = .{ .raw = "\"\"", .value = "", .span = self.cur.span } });
            }
            self.saw_module_specifier = true;
            const import_attributes = try self.parseImportAttributes();
            _ = self.eat(.semicolon);
            const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
            return try self.arena.push(.{ .export_decl = .{ .kind = .{ .all = .{ .exported = exported, .source = source_node, .is_type_only = is_type_only, .attributes = import_attributes.attributes, .attribute_syntax = import_attributes.syntax } }, .span = sp } });
        }
        if (self.cur.kind == .lbrace) {
            self.advance(); // {
            var specifiers = std.ArrayListUnmanaged(@import("ast").ExportSpecifier).empty;
            while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
                var spec_type_only = false;
                if (self.cur.kind == .kw_type) {
                    const next = self.lx.peek().kind;
                    if (next != .comma and next != .rbrace and next != .kw_as and next != .eof) {
                        spec_type_only = true;
                        self.advance();
                    }
                }
                var local: @import("ast").NodeId = 0;
                if (self.cur.kind == .ident or self.cur.kind == .string) {
                    const raw = self.cur.raw;
                    const ssp = self.cur.span;
                    self.advance();
                    local = try self.arena.push(.{ .ident = .{ .name = raw, .span = ssp } });
                } else {
                    const raw = self.cur.raw;
                    const ssp = self.cur.span;
                    self.advance();
                    local = try self.arena.push(.{ .ident = .{ .name = raw, .span = ssp } });
                }
                var exported: ?@import("ast").NodeId = null;
                if (self.eat(.kw_as)) {
                    if (self.cur.kind == .ident or self.cur.kind == .string or self.cur.kind == .kw_default or ops.keywordName(self.cur.kind).len > 0) {
                        const raw = self.cur.raw;
                        const ssp = self.cur.span;
                        self.advance();
                        exported = try self.arena.push(.{ .ident = .{ .name = raw, .span = ssp } });
                    }
                }
                try specifiers.append(self.alloc, .{ .local = local, .exported = exported orelse local, .is_type_only = spec_type_only or is_type_only, .span = self.arena.get(local).span() });
                if (!self.eat(.comma)) break;
            }
            try self.expect(.rbrace);
            var source: ?@import("ast").NodeId = null;
            if (self.cur.kind == .kw_from) {
                self.advance();
                if (self.cur.kind == .string) {
                    const raw = self.cur.raw;
                    const ssp = self.cur.span;
                    self.advance();
                    source = try self.arena.push(.{ .str_lit = .{ .raw = raw, .value = try self.stringValue(raw), .span = ssp } });
                }
            }
            if (source != null) self.saw_module_specifier = true;
            const import_attributes = try self.parseImportAttributes();
            _ = self.eat(.semicolon);
            const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
            return try self.arena.push(.{ .export_decl = .{ .kind = .{ .named = .{ .specifiers = try specifiers.toOwnedSlice(self.alloc), .source = source, .is_type_only = is_type_only, .attributes = import_attributes.attributes, .attribute_syntax = import_attributes.syntax } }, .span = sp } });
        }
        const decl = try self.parseStatement();
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
        return try self.arena.push(.{ .export_decl = .{ .kind = .{ .decl = decl }, .span = sp } });
    }
    if (self.cur.kind == .kw_function) return self.parseFnDeclStmt(false);
    if (self.cur.kind == .kw_async) {
        const saved_async_tok = self.cur;
        self.advance();
        if (self.cur.kind == .kw_function) {
            self.advance();
            // generator star
            // handled inside by re-entering? parseFnDeclStmt expects function already consumed.
            // Instead call a helper: set a flag via global? Simpler: handle star here.
            var is_gen = false;
            if (self.cur.kind == .star) {
                is_gen = true;
                self.advance();
            }
            // now parse like fn decl with is_async=true, is_generator=is_gen
            var id2: ?@import("ast").NodeId = null;
            if (ops.isBindingNameKind(self.cur.kind)) id2 = try self.parseIdentExpr();
            if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
            try self.expect(.lparen);
            const params2 = try self.parseFnParams();
            try self.expect(.rparen);
            var rt2: ?@import("ast").NodeId = null;
            if (self.opts.typescript and self.cur.kind == .colon) {
                self.advance();
                rt2 = try self.parseTsType();
            }
            var is_ambient2 = false;
            const body2: @import("ast").NodeId = blk: {
                if (self.opts.typescript and self.cur.kind != .lbrace) {
                    if (self.cur.kind == .semicolon) self.advance();
                    is_ambient2 = true;
                    break :blk try self.arena.push(.{ .block = .{ .body = &.{}, .span = self.cur.span } });
                }
                break :blk try self.parseBlock();
            };
            const sp2 = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
            return try self.pushFnDecl(.{
                .id = id2,
                .type_params = &.{},
                .params = params2.ids,
                .param_decorators = params2.decorators,
                .param_types = params2.types,
                .param_defaults = params2.defaults,
                .param_access = params2.access,
                .param_readonly = params2.readonly,
                .body = body2,
                .return_type = rt2,
                .is_async = true,
                .is_generator = is_gen,
                .is_declare = is_ambient2,
                .span = sp2,
            });
        }
        // Not a declaration: restore the async token (pushing back
        // the lookahead token) and let expression-statement
        // handling below parse it (async calls, generic calls,
        // async arrows all go through parsePrimary's kw_async).
        const after_async = self.cur;
        self.cur = saved_async_tok;
        self.lx.peeked = after_async;
    }
    if (self.cur.kind == .kw_class) return self.parseClassDeclStmt();
    if (self.cur.kind == .kw_if) return self.parseIfStmt();
    if (self.cur.kind == .kw_for) return self.parseForStmt();
    if (self.cur.kind == .kw_while) return self.parseWhileStmt();
    if (self.cur.kind == .kw_do) return self.parseDoWhileStmt();
    if (self.cur.kind == .kw_return) {
        self.advance();
        var arg: ?@import("ast").NodeId = null;
        if (self.cur.kind != .semicolon and self.cur.kind != .rbrace and self.cur.kind != .eof) arg = try self.parseExpr();
        _ = self.eat(.semicolon);
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
        return try self.arena.push(.{ .return_stmt = .{ .argument = arg, .span = sp } });
    }
    if (self.cur.kind == .kw_throw) {
        self.advance();
        const arg = try self.parseExpr();
        _ = self.eat(.semicolon);
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
        return try self.arena.push(.{ .throw_stmt = .{ .argument = arg, .span = sp } });
    }
    if (self.cur.kind == .kw_break or self.cur.kind == .kw_continue) {
        const is_break = self.cur.kind == .kw_break;
        self.advance();
        var label: ?@import("ast").NodeId = null;
        if (ops.isBindingNameKind(self.cur.kind)) label = try self.parseIdentExpr();
        _ = self.eat(.semicolon);
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
        return try self.arena.push(.{ .break_continue = .{ .is_break = is_break, .label = label, .span = sp } });
    }
    if (self.cur.kind == .kw_debugger) {
        self.advance();
        _ = self.eat(.semicolon);
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
        return try self.arena.push(.{ .debugger_stmt = .{ .span = sp } });
    }
    if (self.cur.kind == .kw_try) return self.parseTryStmt();
    if (self.cur.kind == .kw_switch) return self.parseSwitchStmt();
    // expression statement
    const expr = try self.parseExpr();
    _ = self.eat(.semicolon);
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
    return try self.arena.push(.{ .expr_stmt = .{ .expr = expr, .span = sp } });
}


pub fn parseVarDecl(self: *Parser) anyerror!@import("ast").NodeId {
    return self.parseVarDeclCore(null, false);
}

pub fn parseVarDeclCore(self: *Parser, forced_kind: ?@import("ast").VarKind, is_await: bool) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    const start_line = self.cur.span.line;
    const start_col = self.cur.span.col;
    const vkind: @import("ast").VarKind = forced_kind orelse switch (self.cur.kind) {
        .kw_var => .@"var",
        .kw_let => .let,
        .kw_const => .@"const",
        else => .let,
    };
    self.advance();
    var declarators: std.ArrayListUnmanaged(@import("ast").VarDeclarator) = .empty;
    while (true) {
        const id = try self.parseBindingPattern();
        var type_ann: ?@import("ast").NodeId = null;
        if (self.opts.typescript and self.cur.kind == .bang) self.advance();
        if (self.opts.typescript and self.cur.kind == .colon) {
            self.advance();
            type_ann = try self.parseTsType();
        }
        var init_node: ?@import("ast").NodeId = null;
        if (self.cur.kind == .eq) {
            self.advance();
            init_node = try self.parseAssign();
        }
        const dspan = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
        try declarators.append(self.alloc, .{ .id = id, .init = init_node, .type_ann = type_ann, .span = dspan });
        if (self.cur.kind != .comma) break;
        self.advance();
    }
    _ = self.eat(.semicolon);
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
    return try self.arena.push(.{ .var_decl = .{
        .kind = vkind,
        .declarators = try declarators.toOwnedSlice(self.alloc),
        .is_await = is_await,
        .span = sp,
    } });
}

pub fn parseBindingPattern(self: *Parser) anyerror!@import("ast").NodeId {
    switch (self.cur.kind) {
        .ident, .kw_get, .kw_set, .kw_async, .kw_await, .kw_yield, .kw_type, .kw_interface, .kw_namespace, .kw_declare, .kw_abstract, .kw_override, .kw_implements, .kw_readonly, .kw_satisfies, .kw_keyof, .kw_infer, .kw_never, .kw_unknown, .kw_is, .kw_module, .kw_accessor, .kw_from, .kw_as, .kw_of, .kw_static => {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            self.advance();
            return try self.arena.push(.{ .ident = .{ .name = raw, .span = sp } });
        },
        .lbrace => return self.parseObjectBindingPattern(),
        .lbracket => return self.parseArrayBindingPattern(),
        else => {
            // Any keyword name is accepted as a binding identifier
            // (`var let`, `{ while: while }`): this function is only
            // reached where a binding name is required, and TS
            // grammars admit keyword identifiers in patterns.
            const name = ops.keywordName(self.cur.kind);
            if (name.len == 0) return error.ParseError;
            const sp = self.cur.span;
            self.advance();
            return try self.arena.push(.{ .ident = .{ .name = name, .span = sp } });
        },
    }
}

pub fn parseObjectBindingPattern(self: *Parser) anyerror!@import("ast").NodeId {
    const sp0 = self.cur.span;
    try self.expect(.lbrace);
    var props = std.ArrayListUnmanaged(@import("ast").ObjectPatProp).empty;
    var rest: ?@import("ast").NodeId = null;

    while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
        if (self.eat(.dotdotdot)) {
            rest = try self.parseBindingPattern();
            _ = self.eat(.comma);
            break;
        }

        const key = try self.parsePropKey();
        const computed = self.last_prop_key_computed;
        var value: ?@import("ast").NodeId = null;
        if (self.eat(.colon)) value = try self.parseBindingPattern();
        if (self.eat(.eq)) {
            const default_value = try self.parseAssign();
            const left = value orelse key;
            value = try self.arena.push(.{ .assign_pat = .{
                .left = left,
                .right = default_value,
                .span = self.arena.get(left).span(),
            } });
        }
        try props.append(self.alloc, .{ .assign = .{
            .key = key,
            .value = value,
            .computed = computed,
            .span = self.arena.get(key).span(),
        } });
        if (!self.eat(.comma)) break;
    }
    try self.expect(.rbrace);
    return try self.arena.push(.{ .object_pat = .{
        .props = try props.toOwnedSlice(self.alloc),
        .rest = rest,
        .span = sp0,
    } });
}

pub fn parseArrayBindingPattern(self: *Parser) anyerror!@import("ast").NodeId {
    const sp0 = self.cur.span;
    try self.expect(.lbracket);
    var elements = std.ArrayListUnmanaged(?@import("ast").NodeId).empty;
    var rest: ?@import("ast").NodeId = null;

    while (self.cur.kind != .rbracket and self.cur.kind != .eof) {
        if (self.eat(.comma)) {
            try elements.append(self.alloc, null);
            continue;
        }
        if (self.eat(.dotdotdot)) {
            rest = try self.parseBindingPattern();
            _ = self.eat(.comma);
            break;
        }
        var element = try self.parseBindingPattern();
        if (self.eat(.eq)) {
            const default_value = try self.parseAssign();
            element = try self.arena.push(.{ .assign_pat = .{
                .left = element,
                .right = default_value,
                .span = self.arena.get(element).span(),
            } });
        }
        try elements.append(self.alloc, element);
        if (!self.eat(.comma)) break;
    }
    try self.expect(.rbracket);
    return try self.arena.push(.{ .array_pat = .{
        .elements = try elements.toOwnedSlice(self.alloc),
        .rest = rest,
        .span = sp0,
    } });
}

/// Convert an expression parsed inside arrow parentheses into the
/// equivalent binding pattern. Object/array literals and patterns share
/// most of their grammar, but produce different AST nodes.
pub fn expressionToBindingPattern(self: *Parser, node_id: @import("ast").NodeId) anyerror!@import("ast").NodeId {
    return switch (self.arena.get(node_id).*) {
        .ident, .object_pat, .array_pat, .assign_pat, .rest_elem => node_id,
        .assign_expr => |assign| blk: {
            if (assign.op != .eq) return error.ParseError;
            const left = try self.expressionToBindingPattern(assign.left);
            break :blk try self.arena.push(.{ .assign_pat = .{
                .left = left,
                .right = assign.right,
                .span = assign.span,
            } });
        },
        .object_expr => |object| blk: {
            var props = std.ArrayListUnmanaged(@import("ast").ObjectPatProp).empty;
            var rest: ?@import("ast").NodeId = null;
            for (object.props) |prop| switch (prop) {
                .shorthand => |key| try props.append(self.alloc, .{ .assign = .{
                    .key = key,
                    .value = null,
                    .computed = false,
                    .span = self.arena.get(key).span(),
                } }),
                .kv => |kv| try props.append(self.alloc, .{ .assign = .{
                    .key = kv.key,
                    .value = try self.expressionToBindingPattern(kv.value),
                    .computed = kv.computed,
                    .span = kv.span,
                } }),
                .spread => |value| rest = value,
                .method => return error.ParseError,
            };
            break :blk try self.arena.push(.{ .object_pat = .{
                .props = try props.toOwnedSlice(self.alloc),
                .rest = rest,
                .span = object.span,
            } });
        },
        .array_expr => |array| blk: {
            var elements = std.ArrayListUnmanaged(?@import("ast").NodeId).empty;
            var rest: ?@import("ast").NodeId = null;
            for (array.elements) |maybe_element| {
                if (maybe_element) |element| {
                    if (self.arena.get(element).* == .spread_elem) {
                        rest = self.arena.get(element).spread_elem.argument;
                        break;
                    }
                    try elements.append(self.alloc, try self.expressionToBindingPattern(element));
                } else {
                    try elements.append(self.alloc, null);
                }
            }
            break :blk try self.arena.push(.{ .array_pat = .{
                .elements = try elements.toOwnedSlice(self.alloc),
                .rest = rest,
                .span = array.span,
            } });
        },
        else => error.ParseError,
    };
}

pub const ParsedImportAttributes = struct {
    attributes: []@import("ast").ImportAttribute = &.{},
    syntax: @import("ast").ImportAttributeSyntax = .none,
};

pub fn parseImportAttributes(self: *Parser) anyerror!ParsedImportAttributes {
    const is_with = self.cur.kind == .kw_with;
    const is_assert = self.cur.kind == .ident and std.mem.eql(u8, self.cur.raw, "assert");
    if (!is_with and !is_assert) return .{};

    const syntax: @import("ast").ImportAttributeSyntax = if (is_with) .with else .assert;
    self.advance();
    try self.expect(.lbrace);
    var attributes = std.ArrayListUnmanaged(@import("ast").ImportAttribute).empty;
    while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
        var key: []const u8 = "";
        if (self.cur.kind == .string) {
            key = try self.stringValue(self.cur.raw);
        } else if (self.cur.kind == .ident or ops.keywordName(self.cur.kind).len > 0) {
            key = self.cur.raw;
        } else {
            return error.ParseError;
        }
        self.advance();
        try self.expect(.colon);
        // Attribute values must be strings in valid code; accept
        // any literal/expression token run leniently (error-recovery
        // input), capturing raw source text as the value.
        const value: []const u8 = if (self.cur.kind == .string) blk: {
            const v = try self.stringValue(self.cur.raw);
            self.advance();
            break :blk v;
        } else blk: {
            const vstart = self.cur.span.start;
            var vend = self.cur.span.end;
            var depth: u32 = 0;
            while (self.cur.kind != .eof and !self.step_budget_exceeded) {
                switch (self.cur.kind) {
                    .lparen, .lbracket, .lbrace, .lt => depth += 1,
                    .rparen, .rbracket, .rbrace, .gt => {
                        if (depth == 0) break;
                        depth -= 1;
                    },
                    .comma => if (depth == 0) break,
                    else => {},
                }
                vend = self.cur.span.end;
                self.advance();
                if (depth == 0 and (self.cur.kind == .comma or self.cur.kind == .rbrace)) break;
            }
            break :blk self.src[vstart..vend];
        };
        try attributes.append(self.alloc, .{ .key = key, .value = value });
        if (!self.eat(.comma)) break;
    }
    try self.expect(.rbrace);
    return .{
        .attributes = try attributes.toOwnedSlice(self.alloc),
        .syntax = syntax,
    };
}

pub fn parseImportDecl(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    const start_line = self.cur.span.line;
    const start_col = self.cur.span.col;
    try self.expect(.kw_import);
    self.saw_imports = true;
    self.saw_module_specifier = true;

    var is_type_only = false;
    if (self.cur.kind == .kw_type) {
        is_type_only = true;
        self.advance();
    }

    // Import-assignment target once parsed (`import A = require(..)`,
    // or `import type = require(..)` where the local name is `type`).
    var equals_local: ?@import("ast").NodeId = null;
    if (is_type_only and self.cur.kind == .eq) {
        equals_local = try self.arena.push(.{ .ident = .{ .name = "type", .span = self.cur.span } });
    }

    const is_deferred = false;
    // `defer` keyword not in lexer; ignore.

    var specifiers = std.ArrayListUnmanaged(@import("ast").ImportSpecifier).empty;
    defer specifiers.deinit(self.alloc);

    // side-effect import: import "mod";
    if (self.cur.kind != .string) {
        // Optional default/namespace binding.
        if (self.cur.kind == .star) {
            self.advance(); // *
            try self.expect(.kw_as);
            const local = try self.parseBindingPattern();
            try specifiers.append(self.alloc, .{
                .kind = .namespace,
                .local = local,
                .imported = null,
                .is_type_only = is_type_only,
                .span = self.arena.get(local).span(),
            });
        } else if (self.cur.kind == .ident or self.cur.kind == .kw_default) {
            const local = try self.parseBindingPattern();
            try specifiers.append(self.alloc, .{
                .kind = .default,
                .local = local,
                .imported = null,
                .is_type_only = is_type_only,
                .span = self.arena.get(local).span(),
            });
            if (self.cur.kind == .eq) equals_local = local;
            if (self.eat(.comma)) {
                if (self.cur.kind == .star) {
                    self.advance();
                    try self.expect(.kw_as);
                    const ns_local = try self.parseBindingPattern();
                    try specifiers.append(self.alloc, .{
                        .kind = .namespace,
                        .local = ns_local,
                        .imported = null,
                        .is_type_only = is_type_only,
                        .span = self.arena.get(ns_local).span(),
                    });
                } else if (self.cur.kind == .lbrace) {
                    self.advance();
                    try self.parseImportNamedList(&specifiers, is_type_only);
                    try self.expect(.rbrace);
                }
            }
        }

        // Named imports: import { a, b as c }
        if (self.cur.kind == .lbrace) {
            self.advance();
            try self.parseImportNamedList(&specifiers, is_type_only);
            try self.expect(.rbrace);
        }
    }

    if (equals_local) |local| {
        // Import-assignment: value form lowers to
        // `const A = require("m");`, type-only form is erased.
        try self.expect(.eq);
        const init_expr = try self.parseAssign();
        _ = self.eat(.semicolon);
        const sp2 = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
        if (is_type_only) {
            return try self.arena.push(.{ .block = .{ .body = &.{}, .span = sp2 } });
        }
        const declarator = @import("ast").VarDeclarator{ .id = local, .init = init_expr, .type_ann = null, .span = sp2 };
        const declarators = try self.alloc.alloc(@import("ast").VarDeclarator, 1);
        declarators[0] = declarator;
        return try self.arena.push(.{ .var_decl = .{ .kind = .@"const", .declarators = declarators, .is_await = false, .span = sp2 } });
    }

    if (self.cur.kind == .kw_from) self.advance();

    // Source string.
    var source_node: @import("ast").NodeId = 0;
    if (self.cur.kind == .string) {
        const raw = self.cur.raw;
        const sp = self.cur.span;
        self.advance();
        source_node = try self.arena.push(.{ .str_lit = .{ .raw = raw, .value = try self.stringValue(raw), .span = sp } });
    } else {
        const sp = self.cur.span;
        source_node = try self.arena.push(.{ .str_lit = .{ .raw = "\"\"", .value = "", .span = sp } });
    }

    const import_attributes = try self.parseImportAttributes();

    _ = self.eat(.semicolon);

    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
    const node_id = try self.arena.push(.{ .import_decl = .{
        .specifiers = try specifiers.toOwnedSlice(self.alloc),
        .source = source_node,
        .is_type_only = is_type_only,
        .is_deferred = is_deferred,
        .attributes = import_attributes.attributes,
        .attribute_syntax = import_attributes.syntax,
        .span = sp,
    } });
    return node_id;
}

pub fn parseImportNamedList(self: *Parser, specifiers: *std.ArrayListUnmanaged(@import("ast").ImportSpecifier), base_type_only: bool) !void {
    while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
        var spec_type_only = base_type_only;
        if (self.cur.kind == .kw_type) {
            // `type` is the inline type-only modifier only when a
            // specifier name follows; `{ type }` / `{ type as X }`
            // import the binding literally named `type`.
            const next = self.lx.peek().kind;
            if (next != .comma and next != .rbrace and next != .kw_as and next != .eof) {
                spec_type_only = true;
                self.advance();
            }
        }
        // imported name
        var imported: @import("ast").NodeId = 0;
        if (self.cur.kind == .ident or self.cur.kind == .string) {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            self.advance();
            imported = try self.arena.push(.{ .ident = .{ .name = raw, .span = sp } });
        } else {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            self.advance();
            imported = try self.arena.push(.{ .ident = .{ .name = raw, .span = sp } });
        }
        var local = imported;
        if (self.eat(.kw_as)) {
            local = try self.parseBindingPattern();
        }
        try specifiers.append(self.alloc, .{
            .kind = .named,
            .local = local,
            .imported = imported,
            .is_type_only = spec_type_only,
            .span = self.arena.get(imported).span(),
        });
        if (!self.eat(.comma)) break;
    }
}

// ---- expressions ----

pub fn parseBlock(self: *Parser) anyerror!@import("ast").NodeId {
    const sp0 = self.cur.span;
    try self.expect(.lbrace);
    var body: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
    while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
        const s = try self.parseStatement();
        try body.append(self.alloc, s);
    }
    try self.expect(.rbrace);
    return try self.arena.push(.{ .block = .{ .body = try body.toOwnedSlice(self.alloc), .span = sp0 } });
}


pub fn parseIfStmt(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    const start_line = self.cur.span.line;
    const start_col = self.cur.span.col;
    self.advance(); // if
    try self.expect(.lparen);
    const cond = try self.parseExpr();
    try self.expect(.rparen);
    const cons = try self.parseStatement();
    var alt: ?@import("ast").NodeId = null;
    if (self.cur.kind == .kw_else) {
        self.advance();
        alt = try self.parseStatement();
    }
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
    return try self.arena.push(.{ .if_stmt = .{ .cond = cond, .consequent = cons, .alternate = alt, .span = sp } });
}
pub fn parseForStmt(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    const start_line = self.cur.span.line;
    const start_col = self.cur.span.col;
    self.advance(); // for
    var is_await = false;
    if (self.cur.kind == .kw_await) {
        is_await = true;
        self.advance();
    }
    try self.expect(.lparen);
    var init_node: ?@import("ast").NodeId = null;
    var cond: ?@import("ast").NodeId = null;
    var update: ?@import("ast").NodeId = null;
    var kind: @import("ast").ForKind = .plain;
    if (self.cur.kind != .semicolon) {
        const saved_no_in = self.no_in_operator;
        self.no_in_operator = true;
        defer self.no_in_operator = saved_no_in;
        if (self.cur.kind == .kw_var or self.cur.kind == .kw_let or self.cur.kind == .kw_const or
            self.cur.kind == .kw_using or
            (self.cur.kind == .kw_await and self.lx.peek().kind == .kw_using))
        {
            const vkind: @import("ast").VarKind = switch (self.cur.kind) {
                .kw_var => .@"var",
                .kw_let => .let,
                .kw_const => .@"const",
                .kw_using, .kw_await => .using,
                else => .let,
            };
            var decl_is_await = false;
            if (self.cur.kind == .kw_await) {
                decl_is_await = true;
                self.advance();
            }
            self.advance();
            var declarators: std.ArrayListUnmanaged(@import("ast").VarDeclarator) = .empty;
            while (true) {
                const id = try self.parseBindingPattern();
                var type_ann: ?@import("ast").NodeId = null;
                if (self.opts.typescript and self.cur.kind == .bang) self.advance();
                if (self.opts.typescript and self.cur.kind == .colon) {
                    self.advance();
                    type_ann = try self.parseTsType();
                }
                var initx: ?@import("ast").NodeId = null;
                if (self.cur.kind == .eq) {
                    self.advance();
                    initx = try self.parseAssign();
                }
                const dspan = @import("ast").Span{ .start = 0, .end = 0, .line = 1, .col = 1 };
                try declarators.append(self.alloc, .{ .id = id, .init = initx, .type_ann = type_ann, .span = dspan });
                if (self.cur.kind != .comma) break;
                self.advance();
            }
            const sp = @import("ast").Span{ .start = 0, .end = 0, .line = 1, .col = 1 };
            init_node = try self.arena.push(.{ .var_decl = .{ .kind = vkind, .declarators = try declarators.toOwnedSlice(self.alloc), .is_await = decl_is_await, .span = sp } });
        } else {
            init_node = try self.parseExpr();
        }
        if (self.cur.kind == .kw_in) {
            kind = .in;
            self.advance();
            self.no_in_operator = false;
            cond = try self.parseExpr();
        } else if (self.cur.kind == .kw_of) {
            kind = .of;
            self.advance();
            self.no_in_operator = false;
            cond = try self.parseExpr();
        } else if (self.cur.kind == .semicolon) {
            self.advance();
            if (self.cur.kind != .semicolon) cond = try self.parseExpr();
            _ = self.eat(.semicolon);
            if (self.cur.kind != .rparen) update = try self.parseExpr();
        }
    } else {
        self.advance();
        if (self.cur.kind != .semicolon) cond = try self.parseExpr();
        _ = self.eat(.semicolon);
        if (self.cur.kind != .rparen) update = try self.parseExpr();
    }
    try self.expect(.rparen);
    const body = try self.parseStatement();
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
    return try self.arena.push(.{ .for_stmt = .{ .kind = kind, .is_await = is_await, .init = init_node, .cond = cond, .update = update, .body = body, .span = sp } });
}
pub fn parseWhileStmt(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    const start_line = self.cur.span.line;
    const start_col = self.cur.span.col;
    self.advance();
    try self.expect(.lparen);
    const cond = try self.parseExpr();
    try self.expect(.rparen);
    const body = try self.parseStatement();
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
    return try self.arena.push(.{ .while_stmt = .{ .cond = cond, .body = body, .is_do = false, .span = sp } });
}
pub fn parseDoWhileStmt(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    const start_line = self.cur.span.line;
    const start_col = self.cur.span.col;
    self.advance();
    const body = try self.parseStatement();
    if (self.cur.kind == .kw_while) self.advance();
    try self.expect(.lparen);
    const cond = try self.parseExpr();
    try self.expect(.rparen);
    _ = self.eat(.semicolon);
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
    return try self.arena.push(.{ .while_stmt = .{ .cond = cond, .body = body, .is_do = true, .span = sp } });
}

pub fn parseTryStmt(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    const start_line = self.cur.span.line;
    const start_col = self.cur.span.col;
    self.advance(); // try
    const block = try self.parseBlock();
    var handler: ?@import("ast").CatchClause = null;
    if (self.cur.kind == .kw_catch) {
        self.advance();
        var param: ?@import("ast").NodeId = null;
        if (self.cur.kind == .lparen) {
            self.advance();
            if (self.cur.kind != .rparen) param = try self.parseBindingPattern();
            if (self.opts.typescript and self.cur.kind == .colon) {
                self.advance();
                _ = try self.parseTsType();
            }
            try self.expect(.rparen);
        } else if (self.cur.kind == .ident) {
            param = try self.parseIdentExpr();
        }
        const body = try self.parseBlock();
        handler = .{ .param = param, .body = body, .span = @import("ast").Span{ .start = 0, .end = 0, .line = 1, .col = 1 } };
    }
    var finalizer: ?@import("ast").NodeId = null;
    if (self.cur.kind == .kw_finally) {
        self.advance();
        finalizer = try self.parseBlock();
    }
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
    return try self.arena.push(.{ .try_stmt = .{ .block = block, .handler = handler, .finalizer = finalizer, .span = sp } });
}
pub fn parseSwitchStmt(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    const start_line = self.cur.span.line;
    const start_col = self.cur.span.col;
    self.advance(); // switch
    try self.expect(.lparen);
    const disc = try self.parseExpr();
    try self.expect(.rparen);
    try self.expect(.lbrace);
    var cases: std.ArrayListUnmanaged(@import("ast").SwitchCase) = .empty;
    while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
        if (self.cur.kind == .kw_case) {
            self.advance();
            const cond = try self.parseExpr();
            try self.expect(.colon);
            var stmts: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
            while (self.cur.kind != .kw_case and self.cur.kind != .kw_default and self.cur.kind != .rbrace and self.cur.kind != .eof) {
                try stmts.append(self.alloc, try self.parseStatement());
            }
            try cases.append(self.alloc, .{ .cond = cond, .body = try stmts.toOwnedSlice(self.alloc), .span = self.cur.span });
        } else if (self.cur.kind == .kw_default) {
            self.advance();
            try self.expect(.colon);
            var stmts: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
            while (self.cur.kind != .kw_case and self.cur.kind != .kw_default and self.cur.kind != .rbrace and self.cur.kind != .eof) {
                try stmts.append(self.alloc, try self.parseStatement());
            }
            try cases.append(self.alloc, .{ .cond = null, .body = try stmts.toOwnedSlice(self.alloc), .span = self.cur.span });
        } else {
            self.advance();
        }
    }
    try self.expect(.rbrace);
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
    return try self.arena.push(.{ .switch_stmt = .{ .disc = disc, .cases = try cases.toOwnedSlice(self.alloc), .span = sp } });
}

