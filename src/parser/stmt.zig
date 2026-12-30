const std = @import("std");
const ast = @import("ast");
const lexer_mod = @import("lexer");
const diagnostics = @import("diagnostics");
const ops = @import("./ops.zig");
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
    if (self.cur.kind == .semicolon) {
        self.advance();
        return try self.arena.push(.{ .empty_stmt = .{ .span = .{ .start = start_pos, .end = self.cur.span.start } } });
    }
    if (self.cur.kind == .at) {
        const decorators = try self.parseDecoratorList();
        eatAbstractOfClass(self);
        if (self.cur.kind == .kw_class) return self.parseClassDeclStmtWithDecorators(decorators);
        if (self.cur.kind == .kw_export) {
            self.advance();
            const is_default = self.eat(.kw_default);
            eatAbstractOfClass(self);
            if (self.cur.kind == .kw_class) {
                const class_id = try self.parseClassDeclStmtWithDecorators(decorators);
                const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
                return try self.arena.pushExportDecl(.{
                    .kind = if (is_default) .{ .default_decl = class_id } else .{ .decl = class_id },
                    .span = sp,
                });
            }
        }
        return error.ParseError;
    }
    if (ops.isBindingNameKind(self.cur.kind)) {
        const nxt = self.lx.peek();
        if (nxt.kind == .colon) {
            const saved = self.cur;
            if (!self.opts.typescript) {
                var esc_buf: [32]u8 = undefined;
                const lname = lexer_mod.token.decodeEscapedIdent(saved.raw, &esc_buf) orelse saved.raw;
                if (lexer_mod.token.isEscapedReservedWord(saved.raw)) {
                    return self.reportError(saved.span, "Keyword must not contain escaped characters");
                }
                if ((self.in_async_fn or self.await_ctx) and std.mem.eql(u8, lname, "await")) {
                    return self.reportError(saved.span, "Cannot use 'await' as a label in an async context");
                }
                if (self.gen_ctx and std.mem.eql(u8, lname, "yield")) {
                    return self.reportError(saved.span, "Cannot use 'yield' as a label in a generator function");
                }
            }
            self.advance(); // consume ident
            self.advance(); // consume colon
            const label_id = try self.arena.push(.{ .ident = .{ .name = saved.raw, .span = saved.span } });
            const body = try self.parseStatement();
            const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
            return try self.arena.push(.{ .labeled_stmt = .{ .label = label_id, .body = body, .span = sp } });
        }
    }
    if (self.opts.typescript and self.cur.kind == .kw_const and self.lx.peek().kind == .kw_enum) {
        self.advance(); // const
        return self.parseEnumDeclStmt(true);
    }

    if (self.cur.kind == .kw_using and ops.isTypeNameKind(self.lx.peek().kind) and !lexer_mod.token.hasNewlineBetween(self.lx.src, self.cur.span.end, self.lx.peek().span.start)) {
        return self.parseVarDeclCore(.using, false);
    }
    if (self.cur.kind == .kw_await and
        self.lx.peek().kind == .kw_using and
        !lexer_mod.token.hasNewlineBetween(self.lx.src, self.cur.span.end, self.lx.peek().span.start))
    {
        var lk = self.lx;
        const using_tok = lk.next();
        const after_using = lk.next();
        if (ops.isTypeNameKind(after_using.kind) and
            !lexer_mod.token.hasNewlineBetween(self.lx.src, using_tok.span.end, after_using.span.start))
        {
            self.advance();
            return self.parseVarDeclCore(.using, true);
        }
    }
    const is_let_stmt = self.cur.kind == .kw_let and switch (self.lx.peek().kind) {
        .semicolon, .eq, .comma, .rparen, .rbrace, .dot, .lparen, .question_dot, .plus, .minus, .plus2, .minus2 => false,
        .lbracket => true,
        else => !lexer_mod.token.hasNewlineBetween(self.lx.src, self.cur.span.end, self.lx.peek().span.start),
    };
    if (self.cur.kind == .kw_var or is_let_stmt or self.cur.kind == .kw_const) {
        return self.parseVarDecl();
    }
    if (self.opts.typescript and self.cur.kind == .kw_enum) return self.parseEnumDeclStmt(false);
    if (self.opts.typescript and (self.cur.kind == .kw_namespace or self.cur.kind == .kw_module) and startsContextualDecl(self)) return self.parseNamespaceDeclStmt();
    if (self.opts.typescript and self.cur.kind == .kw_abstract and self.lx.peek().kind == .kw_class) {
        self.advance();
        return self.parseClassDeclStmt();
    }
    const is_raw_type_kw = ((self.cur.kind == .kw_interface or self.cur.kind == .kw_type) and startsContextualDecl(self)) or
        (self.cur.kind == .kw_declare and (self.lx.peek().kind == .kw_interface or self.lx.peek().kind == .kw_type));
    if (self.opts.typescript and is_raw_type_kw) {
        const raw_kind: @import("ast").RawDeclKind = if (self.cur.kind == .kw_interface or
            (self.cur.kind == .kw_declare and self.lx.peek().kind == .kw_interface)) .interface else .type_alias;
        if (self.cur.kind == .kw_declare) self.advance();
        const name = self.lx.peek().raw;
        self.skipTsConstruct();
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
        return try self.arena.push(.{ .raw_decl = .{ .kind = raw_kind, .name = name, .span = sp } });
    }
    const next = self.lx.peek();
    if (self.opts.typescript and next.kind == .lbrace and self.cur.kind == .ident and std.mem.eql(u8, self.cur.raw, "global") and
        !lexer_mod.token.hasNewlineBetween(self.lx.src, self.cur.span.end, next.span.start))
    {
        // `declare` can be left out inside `declare module "x" {}`.
        self.advance();
        _ = try self.parseBlock();
        return try self.arena.push(.{ .empty_stmt = .{ .span = .{ .start = start_pos, .end = self.cur.span.start } } });
    }
    if (self.opts.typescript and self.cur.kind == .kw_declare and startsContextualDecl(self)) {
        self.advance(); // declare
        if (self.cur.kind == .ident) {
            self.advance();
            _ = try self.parseBlock();
            const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
            return try self.arena.push(.{ .empty_stmt = .{ .span = sp } });
        }
        const saved_declare = self.in_declare;
        self.in_declare = true;
        defer self.in_declare = saved_declare;
        const inner = try self.parseStatement();
        const node = self.arena.getMut(inner);
        switch (node.*) {
            .var_decl => |v| {
                v.is_declare = true;
                for (v.declarators) |d| {
                    // `declare const x = 1` gives `x` the literal type 1.
                    if (d.init != null and (v.kind != .@"const" or d.type_ann != null)) {
                        return self.reportError(d.span, "Initializers are not allowed in ambient contexts.");
                    }
                }
            },
            .fn_decl => |f| f.is_declare = true,
            .class_decl => |c| c.is_declare = true,
            else => {
                const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
                return try self.arena.push(.{ .empty_stmt = .{ .span = sp } });
            },
        }
        return inner;
    }
    if (self.cur.kind == .kw_import and self.lx.peek().kind != .lparen and self.lx.peek().kind != .dot) {
        return try self.parseImportDecl();
    }
    if (self.cur.kind == .kw_export) {
        self.advance();
        if (self.opts.typescript and self.cur.kind == .eq) {
            self.advance();
            const esp = self.cur.span;
            const target = try self.parseAssign();
            _ = self.eat(.semicolon);
            if (!self.in_declare) {
                return self.reportError(.{ .start = start_pos, .end = esp.end }, "use `export default` instead of `export =` in ESM output");
            }
            const module_id = try self.arena.push(.{ .ident = .{ .name = "module", .span = esp } });
            const exports_id = try self.arena.push(.{ .ident = .{ .name = "exports", .span = esp } });
            const member = try self.arena.push(.{ .member_expr = .{ .object = module_id, .prop = exports_id, .computed = false, .optional = false, .span = esp } });
            const assignment = try self.arena.push(.{ .assign_expr = .{ .op = .eq, .left = member, .right = target, .span = esp } });
            return try self.arena.push(.{ .expr_stmt = .{ .expr = assignment, .span = esp } });
        }
        if (self.opts.typescript and self.cur.kind == .kw_as and self.lx.peek().kind == .kw_namespace) {
            // `export as namespace N;` only declares a global for type checking.
            self.advance();
            self.advance();
            _ = try self.parseIdentExpr();
            try self.eatSemicolonOrASI();
            return try self.arena.push(.{ .empty_stmt = .{ .span = .{ .start = start_pos, .end = self.cur.span.start } } });
        }
        if (self.opts.typescript and self.cur.kind == .kw_type and
            (ops.isBindingNameKind(self.lx.peek().kind) or self.lx.peek().kind == .lt))
        {
            const decl = try self.parseStatement();
            const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
            return try self.arena.pushExportDecl(.{ .kind = .{ .decl = decl }, .span = sp });
        }
        var is_type_only = false;
        if (self.cur.kind == .kw_type) {
            is_type_only = true;
            self.advance();
        }
        if (self.cur.kind == .kw_default) {
            self.advance();
            if (!self.opts.typescript) {
                switch (self.cur.kind) {
                    .kw_var, .kw_const, .kw_using => return self.reportError(self.cur.span, "Unexpected declaration after 'export default'"),
                    .kw_let => if (self.lx.peek().kind != .semicolon and self.lx.peek().kind != .eof) {
                        return self.reportError(self.cur.span, "Unexpected declaration after 'export default'");
                    },
                    else => {},
                }
            }
            const decl = if (self.cur.kind == .lbrace) blk: {
                const esp = self.cur.span;
                const expr = try self.parseAssign();
                _ = self.eat(.semicolon);
                break :blk try self.arena.push(.{ .expr_stmt = .{ .expr = expr, .span = esp } });
            } else try self.parseStatement();
            const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
            return try self.arena.pushExportDecl(.{ .kind = .{ .default_decl = decl }, .span = sp });
        }
        if (self.cur.kind == .star) {
            self.advance(); // *
            var exported: ?@import("ast").NodeId = null;
            if (self.eat(.kw_as)) {
                if (self.cur.kind == .string) {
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
                source_node = try self.arena.pushStrLit(.{ .raw = raw, .value = try self.stringValue(raw), .span = sp2 });
            } else {
                source_node = try self.arena.pushStrLit(.{ .raw = "\"\"", .value = "", .span = self.cur.span });
            }
            self.saw_module_specifier = true;
            const import_attributes = try self.parseImportAttributes();
            try self.eatSemicolonOrASI();
            const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
            return try self.arena.pushExportDecl(.{ .kind = .{ .all = .{ .exported = exported, .source = source_node, .is_type_only = is_type_only, .attributes = import_attributes.attributes, .attribute_syntax = import_attributes.syntax } }, .span = sp });
        }
        if (self.cur.kind == .lbrace) {
            self.advance(); // {
            var specifiers = std.ArrayListUnmanaged(@import("ast").ExportSpecifier).empty;
            while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
                var spec_type_only = false;
                if (self.cur.kind == .kw_type and typeModifiesSpecifier(self)) {
                    spec_type_only = true;
                    self.advance();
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
                    source = try self.arena.pushStrLit(.{ .raw = raw, .value = try self.stringValue(raw), .span = ssp });
                }
            }
            if (source != null) self.saw_module_specifier = true;
            const import_attributes = try self.parseImportAttributes();
            try self.eatSemicolonOrASI();
            const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
            return try self.arena.pushExportDecl(.{ .kind = .{ .named = .{ .specifiers = try specifiers.toOwnedSlice(self.alloc), .source = source, .is_type_only = is_type_only, .attributes = import_attributes.attributes, .attribute_syntax = import_attributes.syntax } }, .span = sp });
        }
        const decl = try self.parseStatement();
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
        return try self.arena.pushExportDecl(.{ .kind = .{ .decl = decl }, .span = sp });
    }
    if (self.cur.kind == .kw_function) return self.parseFnDeclStmt(false);
    if (self.cur.kind == .kw_async) {
        const saved_async_tok = self.cur;
        self.advance();
        if (self.cur.kind == .kw_function) {
            return self.parseFnDeclStmt(true);
        }
        if (!lexer_mod.token.hasNewlineBetween(self.lx.src, saved_async_tok.span.end, self.cur.span.start)) {
            switch (self.cur.kind) {
                .kw_class, .kw_enum, .kw_interface, .kw_namespace => {
                    return self.reportError(saved_async_tok.span, "'async' modifier cannot be used here.");
                },
                else => {},
            }
        }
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
        const kw_end = self.cur.span.end;
        self.advance();
        var arg: ?@import("ast").NodeId = null;
        if (self.cur.kind != .semicolon and self.cur.kind != .rbrace and self.cur.kind != .eof and
            !lexer_mod.token.hasNewlineBetween(self.lx.src, kw_end, self.cur.span.start))
        {
            arg = try self.parseExpr();
        }
        try self.eatSemicolonOrASI();
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
        return try self.arena.push(.{ .return_stmt = .{ .argument = arg, .span = sp } });
    }
    if (self.cur.kind == .kw_throw) {
        const kw_end = self.cur.span.end;
        self.advance();
        if (lexer_mod.token.hasNewlineBetween(self.lx.src, kw_end, self.cur.span.start)) {
            return self.reportError(.{ .start = start_pos, .end = kw_end }, "Illegal newline after throw");
        }
        const arg = try self.parseExpr();
        try self.eatSemicolonOrASI();
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
        return try self.arena.push(.{ .throw_stmt = .{ .argument = arg, .span = sp } });
    }
    if (self.cur.kind == .kw_break or self.cur.kind == .kw_continue) {
        const is_break = self.cur.kind == .kw_break;
        const kw_end = self.cur.span.end;
        self.advance();
        var label: ?@import("ast").NodeId = null;
        if (ops.isBindingNameKind(self.cur.kind) and
            !lexer_mod.token.hasNewlineBetween(self.lx.src, kw_end, self.cur.span.start))
        {
            label = try self.parseIdentExpr();
        }
        try self.eatSemicolonOrASI();
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
        return try self.arena.push(.{ .break_continue = .{ .is_break = is_break, .label = label, .span = sp } });
    }
    if (self.cur.kind == .kw_debugger) {
        self.advance();
        try self.eatSemicolonOrASI();
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
        return try self.arena.push(.{ .debugger_stmt = .{ .span = sp } });
    }
    if (self.cur.kind == .kw_with) {
        self.advance();
        try self.expect(.lparen);
        const obj = try self.parseExpr();
        try self.expect(.rparen);
        const body = try self.parseStatement();
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
        return try self.arena.push(.{ .with_stmt = .{ .object = obj, .body = body, .span = sp } });
    }
    if (self.cur.kind == .kw_try) return self.parseTryStmt();
    if (self.cur.kind == .kw_switch) return self.parseSwitchStmt();
    const expr = try self.parseExpr();
    try self.eatSemicolonOrASI();
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
    return try self.arena.push(.{ .expr_stmt = .{ .expr = expr, .span = sp } });
}

/// Whether `type`, `interface`, `namespace`, `module` or `declare` starts a declaration here
/// rather than being used as a plain name.
fn startsContextualDecl(self: *Parser) bool {
    const next = self.lx.peek();
    if (lexer_mod.token.hasNewlineBetween(self.lx.src, self.cur.span.end, next.span.start)) return false;
    return switch (self.cur.kind) {
        .kw_declare => switch (next.kind) {
            .kw_var, .kw_let, .kw_const, .kw_using, .kw_function, .kw_async, .kw_class, .kw_abstract, .kw_enum, .kw_interface, .kw_type, .kw_namespace, .kw_module, .kw_import, .kw_export => true,
            .ident => std.mem.eql(u8, next.raw, "global"),
            else => false,
        },
        .kw_module => next.kind == .string or ops.isBindingNameKind(next.kind),
        else => ops.isBindingNameKind(next.kind),
    };
}

fn eatAbstractOfClass(self: *Parser) void {
    if (self.opts.typescript and self.cur.kind == .kw_abstract and self.lx.peek().kind == .kw_class) self.advance();
}

/// Whether the `type` that starts an import or export specifier is a modifier:
/// `{ type T }` and `{ type as as T }` yes, `{ type }` and `{ type as T }` no.
fn typeModifiesSpecifier(self: *Parser) bool {
    var lx = self.lx;
    const next = lx.next().kind;
    if (next == .comma or next == .rbrace or next == .eof) return false;
    if (next != .kw_as) return true;
    return switch (lx.next().kind) {
        .comma, .rbrace => true,
        .kw_as => switch (lx.next().kind) {
            .comma, .rbrace => false,
            else => true,
        },
        else => false,
    };
}

pub fn parseVarDecl(self: *Parser) anyerror!@import("ast").NodeId {
    return self.parseVarDeclCore(null, false);
}

pub fn parseVarDeclCore(self: *Parser, forced_kind: ?@import("ast").VarKind, is_await: bool) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    const vkind: @import("ast").VarKind = forced_kind orelse switch (self.cur.kind) {
        .kw_var => .@"var",
        .kw_let => .let,
        .kw_const => .@"const",
        else => .let,
    };
    self.advance();
    var declarators: std.ArrayListUnmanaged(@import("ast").VarDeclarator) = .empty;
    while (true) {
        if (!self.opts.typescript and vkind == .using and (self.cur.kind == .lbrace or self.cur.kind == .lbracket)) {
            return self.reportError(self.cur.span, "'using' declaration cannot use a destructuring pattern");
        }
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
        } else if (!self.in_declare and (vkind == .using or vkind == .@"const")) {
            return self.reportError(self.cur.span, "Missing initializer in const/using declaration");
        }
        const dspan = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
        try declarators.append(self.alloc, .{ .id = id, .init = init_node, .type_ann = type_ann, .span = dspan });
        if (self.cur.kind != .comma) break;
        self.advance();
    }
    try self.eatSemicolonOrASI();
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
    return try self.arena.pushVarDecl(.{
        .kind = vkind,
        .declarators = try declarators.toOwnedSlice(self.alloc),
        .is_await = is_await,
        .span = sp,
    });
}

pub fn parseBindingPattern(self: *Parser) anyerror!@import("ast").NodeId {
    try self.enterExpr();
    defer self.leaveExpr();
    const saved_no_in = self.no_in_operator;
    if (self.cur.kind == .lbrace or self.cur.kind == .lbracket) self.no_in_operator = false;
    defer self.no_in_operator = saved_no_in;
    switch (self.cur.kind) {
        .ident, .kw_get, .kw_set, .kw_async, .kw_await, .kw_yield, .kw_type, .kw_interface, .kw_namespace, .kw_declare, .kw_abstract, .kw_override, .kw_implements, .kw_readonly, .kw_satisfies, .kw_keyof, .kw_infer, .kw_never, .kw_unknown, .kw_is, .kw_module, .kw_accessor, .kw_from, .kw_as, .kw_of, .kw_static, .kw_using => {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            if (!self.opts.typescript and self.cur.kind == .ident and lexer_mod.token.isEscapedReservedWord(raw)) {
                return self.reportError(sp, "Keyword must not contain escaped characters");
            }
            self.advance();
            return try self.arena.push(.{ .ident = .{ .name = raw, .span = sp } });
        },
        .lbrace => return self.parseObjectBindingPattern(),
        .lbracket => return self.parseArrayBindingPattern(),
        else => {
            if (!self.opts.typescript and self.cur.kind != .kw_let) {
                return self.reportError(self.cur.span, "Unexpected token");
            }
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
            if (self.cur.kind == .eq) {
                return self.reportError(self.cur.span, "Rest element may not have a default initializer");
            }
            if (self.cur.kind == .comma) {
                return self.reportError(self.cur.span, "Rest element must be last element");
            }
            break;
        }

        if (!self.opts.typescript and self.cur.kind == .private_name) {
            return self.reportError(self.cur.span, "Private identifier is not allowed in destructuring pattern");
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
    return try self.arena.pushObjectPat(.{
        .props = try props.toOwnedSlice(self.alloc),
        .rest = rest,
        .span = sp0,
    });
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
            if (self.cur.kind == .eq) {
                return self.reportError(self.cur.span, "Rest element may not have a default initializer");
            }
            if (self.cur.kind == .comma) {
                return self.reportError(self.cur.span, "Rest element must be last element");
            }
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
    return try self.arena.pushArrayPat(.{
        .elements = try elements.toOwnedSlice(self.alloc),
        .rest = rest,
        .span = sp0,
    });
}

pub fn expressionToBindingPattern(self: *Parser, node_id: @import("ast").NodeId) anyerror!@import("ast").NodeId {
    return switch (self.arena.get(node_id).*) {
        .ident => |id| blk: {
            if (!self.opts.typescript and lexer_mod.token.isEscapedReservedWord(id.name)) {
                return self.reportError(id.span, "Keyword must not contain escaped characters");
            }
            break :blk node_id;
        },
        .object_pat, .array_pat, .assign_pat, .rest_elem => node_id,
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
                    .key = try self.expressionToBindingPattern(key),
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
            const pat_id = try self.arena.pushObjectPat(.{
                .props = try props.toOwnedSlice(self.alloc),
                .rest = rest,
                .span = object.span,
            });
            // Overwrite the dead object_expr so early_errors won't treat it as an object literal.
            self.arena.getMut(node_id).* = self.arena.get(pat_id).*;
            break :blk pat_id;
        },
        .array_expr => |array| blk: {
            var elements = std.ArrayListUnmanaged(?@import("ast").NodeId).empty;
            var rest: ?@import("ast").NodeId = null;
            for (array.elements, 0..) |maybe_element, idx| {
                if (maybe_element) |element| {
                    if (self.arena.get(element).* == .spread_elem) {
                        if (idx + 1 != array.elements.len) {
                            return self.reportError(self.arena.get(element).span(), "Rest element must be last element");
                        }
                        const inner = self.arena.get(element).spread_elem.argument;
                        if (self.arena.get(inner).* == .assign_expr) {
                            return self.reportError(self.arena.get(inner).span(), "Rest element may not have a default initializer");
                        }
                        rest = try self.expressionToBindingPattern(inner);
                        break;
                    }
                    try elements.append(self.alloc, try self.expressionToBindingPattern(element));
                } else {
                    try elements.append(self.alloc, null);
                }
            }
            break :blk try self.arena.pushArrayPat(.{
                .elements = try elements.toOwnedSlice(self.alloc),
                .rest = rest,
                .span = array.span,
            });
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
        if (!self.opts.typescript) {
            for (attributes.items) |prev| {
                if (std.mem.eql(u8, prev.key, key)) {
                    return self.reportError(self.cur.span, "Duplicate import attribute key");
                }
            }
        }
        self.advance();
        try self.expect(.colon);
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

fn parseImportLocalIdent(self: *Parser) anyerror!@import("ast").NodeId {
    if (self.cur.kind == .lbrace or self.cur.kind == .lbracket) {
        return self.reportError(self.cur.span, "Unexpected destructuring pattern in import specifier");
    }
    return self.parseBindingPattern();
}

pub fn parseImportDecl(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    try self.expect(.kw_import);
    self.saw_imports = true;
    self.saw_module_specifier = true;

    var is_type_only = false;
    if (self.cur.kind == .kw_type) {
        var lx = self.lx;
        // `import type from "m"` and `import type, { a } from "m"` bind the name `type`.
        is_type_only = switch (lx.next().kind) {
            .kw_from => switch (lx.next().kind) {
                .kw_from, .eq => true,
                else => false,
            },
            .comma, .eq => false,
            else => true,
        };
        if (is_type_only) self.advance();
    }

    var equals_local: ?@import("ast").NodeId = null;

    var is_deferred = false;
    if (self.cur.kind == .ident and std.mem.eql(u8, self.cur.raw, "defer") and self.lx.peek().kind == .star) {
        is_deferred = true;
        self.advance();
    } else if (self.cur.kind == .ident and std.mem.eql(u8, self.cur.raw, "source") and
        ops.isBindingNameKind(self.lx.peek().kind) and self.lx.peek().kind != .kw_from)
    {
        self.advance();
    }

    var specifiers = std.ArrayListUnmanaged(@import("ast").ImportSpecifier).empty;
    defer specifiers.deinit(self.alloc);

    if (self.cur.kind != .string) {
        if (self.cur.kind == .star) {
            self.advance(); // *
            try self.expect(.kw_as);
            const local = try parseImportLocalIdent(self);
            try specifiers.append(self.alloc, .{
                .kind = .namespace,
                .local = local,
                .imported = null,
                .is_type_only = is_type_only,
                .span = self.arena.get(local).span(),
            });
        } else if (ops.isBindingNameKind(self.cur.kind) or self.cur.kind == .kw_default) {
            const local = try parseImportLocalIdent(self);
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
                    const ns_local = try parseImportLocalIdent(self);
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

        if (self.cur.kind == .lbrace) {
            self.advance();
            try self.parseImportNamedList(&specifiers, is_type_only);
            try self.expect(.rbrace);
        }
    }

    if (equals_local) |local| {
        try self.expect(.eq);
        const init_expr = try self.parseAssign();
        _ = self.eat(.semicolon);
        const sp2 = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
        if (is_type_only) {
            return try self.arena.push(.{ .empty_stmt = .{ .span = sp2 } });
        }
        const declarator = @import("ast").VarDeclarator{ .id = local, .init = init_expr, .type_ann = null, .span = sp2 };
        const declarators = try self.alloc.alloc(@import("ast").VarDeclarator, 1);
        declarators[0] = declarator;
        const is_require = self.arena.get(init_expr).* == .call_expr;
        if (is_require and !self.in_declare) {
            return self.reportError(sp2, "use `import` syntax instead of `import = require()` in ESM output");
        }
        return try self.arena.pushVarDecl(.{
            .kind = if (is_require) .@"const" else .@"var",
            .declarators = declarators,
            .is_import_alias = true,
            .span = sp2,
        });
    }

    if (self.cur.kind == .kw_from) self.advance();

    var source_node: @import("ast").NodeId = 0;
    if (self.cur.kind == .string) {
        const raw = self.cur.raw;
        const sp = self.cur.span;
        self.advance();
        source_node = try self.arena.pushStrLit(.{ .raw = raw, .value = try self.stringValue(raw), .span = sp });
    } else {
        const sp = self.cur.span;
        source_node = try self.arena.pushStrLit(.{ .raw = "\"\"", .value = "", .span = sp });
    }

    const import_attributes = try self.parseImportAttributes();

    _ = self.eat(.semicolon);

    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
    const node_id = try self.arena.pushImportDecl(.{
        .specifiers = try specifiers.toOwnedSlice(self.alloc),
        .source = source_node,
        .is_type_only = is_type_only,
        .is_deferred = is_deferred,
        .attributes = import_attributes.attributes,
        .attribute_syntax = import_attributes.syntax,
        .span = sp,
    });
    return node_id;
}

pub fn parseImportNamedList(self: *Parser, specifiers: *std.ArrayListUnmanaged(@import("ast").ImportSpecifier), base_type_only: bool) !void {
    while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
        var spec_type_only = base_type_only;
        if (self.cur.kind == .kw_type and typeModifiesSpecifier(self)) {
            spec_type_only = true;
            self.advance();
        }
        var imported: @import("ast").NodeId = 0;
        if (self.cur.kind == .ident or self.cur.kind == .string) {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            if (!self.opts.typescript and self.cur.kind == .ident and lexer_mod.token.isEscapedReservedWord(raw)) {
                return self.reportError(sp, "Keyword must not contain escaped characters");
            }
            self.advance();
            imported = try self.arena.push(.{ .ident = .{ .name = raw, .span = sp } });
        } else {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            if (!self.opts.typescript and self.cur.kind == .ident and lexer_mod.token.isEscapedReservedWord(raw)) {
                return self.reportError(sp, "Keyword must not contain escaped characters");
            }
            self.advance();
            imported = try self.arena.push(.{ .ident = .{ .name = raw, .span = sp } });
        }
        var local = imported;
        if (self.eat(.kw_as)) {
            local = try parseImportLocalIdent(self);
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
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
    return try self.arena.push(.{ .if_stmt = .{ .cond = cond, .consequent = cons, .alternate = alt, .span = sp } });
}
pub fn parseForStmt(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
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
        const is_let_decl = self.cur.kind == .kw_let and switch (self.lx.peek().kind) {
            .semicolon, .eq, .comma, .kw_in, .kw_of, .rparen, .dot, .lparen => false,
            else => true,
        };
        if (self.cur.kind == .kw_var or is_let_decl or self.cur.kind == .kw_const or
            (self.cur.kind == .kw_using and ops.isTypeNameKind(self.lx.peek().kind) and !lexer_mod.token.hasNewlineBetween(self.lx.src, self.cur.span.end, self.lx.peek().span.start)) or
            (self.cur.kind == .kw_await and self.lx.peek().kind == .kw_using and !lexer_mod.token.hasNewlineBetween(self.lx.src, self.cur.span.end, self.lx.peek().span.start)))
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
                const dspan = @import("ast").Span{ .start = 0, .end = 0 };
                try declarators.append(self.alloc, .{ .id = id, .init = initx, .type_ann = type_ann, .span = dspan });
                if (self.cur.kind != .comma) break;
                self.advance();
            }
            const sp = @import("ast").Span{ .start = 0, .end = 0 };
            init_node = try self.arena.pushVarDecl(.{ .kind = vkind, .declarators = try declarators.toOwnedSlice(self.alloc), .is_await = decl_is_await, .span = sp });
        } else {
            init_node = try self.parseExpr();
        }
        if (self.cur.kind == .kw_in or self.cur.kind == .kw_of) {
            if (init_node) |inode| {
                if (self.arena.get(inode).* == .var_decl) {
                    const vd = self.arena.get(inode).var_decl;
                    if (vd.declarators.len != 1) {
                        return self.reportError(self.cur.span, "for-in/for-of loop variable declaration may only have one binding");
                    }
                    if (vd.kind != .@"var" and vd.declarators[0].init != null) {
                        return self.reportError(self.cur.span, "for-in/for-of loop variable declaration may not have an initializer");
                    }
                } else if (!@import("./exp.zig").isValidAssignTarget(self.arena, inode, true, self.opts.typescript)) {
                    return self.reportError(expr_span(self.arena, inode), "Invalid left-hand side in for-in/for-of loop");
                }
            }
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
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
    return try self.arena.pushForStmt(.{ .kind = kind, .is_await = is_await, .init = init_node, .cond = cond, .update = update, .body = body, .span = sp });
}
pub fn parseWhileStmt(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    self.advance();
    try self.expect(.lparen);
    const cond = try self.parseExpr();
    try self.expect(.rparen);
    const body = try self.parseStatement();
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
    return try self.arena.push(.{ .while_stmt = .{ .cond = cond, .body = body, .is_do = false, .span = sp } });
}
pub fn parseDoWhileStmt(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    self.advance();
    const body = try self.parseStatement();
    if (self.cur.kind == .kw_while) self.advance();
    try self.expect(.lparen);
    const cond = try self.parseExpr();
    try self.expect(.rparen);
    _ = self.eat(.semicolon);
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
    return try self.arena.push(.{ .while_stmt = .{ .cond = cond, .body = body, .is_do = true, .span = sp } });
}

pub fn parseTryStmt(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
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
        handler = .{ .param = param, .body = body, .span = @import("ast").Span{ .start = 0, .end = 0 } };
    }
    var finalizer: ?@import("ast").NodeId = null;
    if (self.cur.kind == .kw_finally) {
        self.advance();
        finalizer = try self.parseBlock();
    }
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
    return try self.arena.pushTryStmt(.{ .block = block, .handler = handler, .finalizer = finalizer, .span = sp });
}
pub fn parseSwitchStmt(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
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
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start };
    return try self.arena.pushSwitchStmt(.{ .disc = disc, .cases = try cases.toOwnedSlice(self.alloc), .span = sp });
}
