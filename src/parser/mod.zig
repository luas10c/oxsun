//! Parser (reimplementation, focused subset).
//!
//! Supports: var/let/const declarations with optional TS type annotations
//! and initializers, expression statements, and TS type/value skipping.
//! Other constructs are consumed (skipped) so files still parse.
//! Not a full TS parser; goal: produce real JS for common simple files.
const std = @import("std");
const _ast = @import("ast");
const lexer_mod = @import("lexer");
const diagnostics = @import("diagnostics");

pub const ast = @import("ast");

pub const SourceType = @import("ast").SourceType;

pub const ParseOptions = struct {
    typescript: bool = true,
    jsx: bool = false,
    decorators: bool = false,
    source_type: SourceType = .module,
    check: bool = false,
    is_strict: bool = false,
    /// Classic-runtime JSX factory/fragment expressions (e.g.
    /// "React.createElement" / "React.Fragment" or "h" / "Fragment").
    jsx_factory: []const u8 = "React.createElement",
    jsx_fragment: []const u8 = "React.Fragment",
    /// Automatic runtime: emit _jsx/_jsxs calls and inject the runtime
    /// import (`jsx_import_source ++ "/jsx-runtime"`).
    jsx_automatic: bool = false,
    jsx_import_source: []const u8 = "react",
};

pub const Parser = struct {
    src: []const u8,
    filename: []const u8,
    arena: *@import("ast").Arena,
    alloc: std.mem.Allocator,
    diags: *diagnostics.DiagnosticList,
    opts: ParseOptions,
    lx: lexer_mod.Lexer,
    cur: lexer_mod.Token,
    comments: std.ArrayListUnmanaged(lexer_mod.Lexer.Comment) = .empty,
    last_prop_key_computed: bool = false,
    expr_depth: u32 = 0,
    stmt_depth: u32 = 0,
    depth_error_reported: bool = false,
    parse_error_count: u32 = 0,
    jsx_uses_jsx: bool = false,
    jsx_uses_jsxs: bool = false,
    jsx_uses_fragment: bool = false,
    /// Whether `await` is the await operator in the current scope (async
    /// function body, or module top level). Outside such scopes `await`
    /// may be an ordinary identifier reference.
    await_ctx: bool = false,
    /// Whether `yield` is the yield operator in the current scope
    /// (generator function body). Outside, `yield` is an identifier.
    gen_ctx: bool = false,
    /// Presence flags so later passes can skip whole-program scans when
    /// the feature never appears in this source.
    saw_decorators: bool = false,
    /// True while parsing an arrow return-type annotation: a `=>`
    /// after a fully parenthesized type belongs to the arrow function.
    in_return_type: bool = false,
    /// While parsing class-member decorators, a `[` that starts a
    /// computed member name (followed by `(`, `=`, `:`, `;` or `{`
    /// after its `]`) must not be eaten as index access on the
    /// decorator expression: `@dec(2) ["m"]() {}`.
    decorator_stop_at_computed: bool = false,
    /// While parsing a for-loop init expression, `in` terminates the
    /// init (for-in) instead of acting as the binary operator.
    no_in_operator: bool = false,
    saw_imports: bool = false,
    saw_module_specifier: bool = false,

    pub fn init(src: []const u8, filename: []const u8, node_arena: *@import("ast").Arena, alloc: std.mem.Allocator, diags: *diagnostics.DiagnosticList, opts: ParseOptions) Parser {
        var p = Parser{
            .src = src,
            .filename = filename,
            .arena = node_arena,
            .alloc = alloc,
            .diags = diags,
            .opts = opts,
            .lx = lexer_mod.Lexer.init(src),
            .cur = undefined,
        };
        p.cur = p.lx.next();
        p.await_ctx = opts.source_type == .module;
        return p;
    }

    fn A() type {
        return @import("ast");
    }

    fn peek(self: *Parser) lexer_mod.TokenKind {
        return self.cur.kind;
    }
    const SavedFunctionCtx = struct { await_ctx: bool, gen_ctx: bool };
    fn enterFunctionCtx(self: *Parser, is_async: bool, is_generator: bool) SavedFunctionCtx {
        const saved = SavedFunctionCtx{ .await_ctx = self.await_ctx, .gen_ctx = self.gen_ctx };
        self.await_ctx = is_async;
        self.gen_ctx = is_generator;
        return saved;
    }
    fn restoreFunctionCtx(self: *Parser, saved: SavedFunctionCtx) void {
        self.await_ctx = saved.await_ctx;
        self.gen_ctx = saved.gen_ctx;
    }
    // FnDecl/FnExpr/ArrowFn payloads are boxed (pointer in the union)
    // to keep Node small; allocations come from the parser arena.
    fn pushFnDecl(self: *Parser, v: @import("ast").FnDecl) !@import("ast").NodeId {
        const p = try self.alloc.create(@import("ast").FnDecl);
        p.* = v;
        return self.arena.push(.{ .fn_decl = p });
    }
    fn pushFnExpr(self: *Parser, v: @import("ast").FnExpr) !@import("ast").NodeId {
        const p = try self.alloc.create(@import("ast").FnExpr);
        p.* = v;
        return self.arena.push(.{ .fn_expr = p });
    }
    fn pushArrowFn(self: *Parser, v: @import("ast").ArrowFn) !@import("ast").NodeId {
        const p = try self.alloc.create(@import("ast").ArrowFn);
        p.* = v;
        return self.arena.push(.{ .arrow_fn = p });
    }
    fn pushClassDecl(self: *Parser, v: @import("ast").ClassDecl) !@import("ast").NodeId {
        const p = try self.alloc.create(@import("ast").ClassDecl);
        p.* = v;
        return self.arena.push(.{ .class_decl = p });
    }
    fn pushClassExpr(self: *Parser, v: @import("ast").ClassExpr) !@import("ast").NodeId {
        const p = try self.alloc.create(@import("ast").ClassExpr);
        p.* = v;
        return self.arena.push(.{ .class_expr = p });
    }
    /// Mirror of awaitIsOperator for `yield`: operator when the next
    /// token can start its operand (or `*` delegates inside a
    /// generator); an identifier reference otherwise, so `yield()` and
    /// `yield.x` call/access the identifier outside generators while
    /// `yield (x)` and `yield* it` stay operators inside one.
    fn yieldIsOperator(self: *Parser) bool {
        return switch (self.lx.peek().kind) {
            .star => self.gen_ctx,
            .lparen, .lbracket, .dot, .question_dot, .template_no_sub, .template_head => self.gen_ctx,
            .ident, .number, .string, .regex, .lbrace, .bang, .tilde, .plus, .minus, .plus2, .minus2, .kw_get, .kw_set, .kw_async, .kw_await, .kw_yield, .kw_this, .kw_super, .kw_null, .kw_true, .kw_false, .kw_function, .kw_class, .kw_new, .kw_delete, .kw_typeof, .kw_void, .kw_import, .kw_static, .kw_type, .kw_interface, .kw_namespace, .kw_declare, .kw_abstract, .kw_override, .kw_implements, .kw_readonly, .kw_satisfies, .kw_keyof, .kw_infer, .kw_never, .kw_unknown, .kw_is, .kw_module, .kw_accessor, .kw_from, .kw_as, .kw_of, .kw_using => true,
            else => false,
        };
    }
    /// Decide whether the current `await` token is the await operator.
    /// It is an operator when the next token can start its operand; when
    /// the next token would instead continue an identifier reference
    /// (call/member/index/tagged template) it is an operator only inside
    /// an async scope, so `await(x)` there stays await-of-parenthesized
    /// while `await()` in plain code is a call of the identifier `await`.
    fn awaitIsOperator(self: *Parser) bool {
        return switch (self.lx.peek().kind) {
            .lparen, .lbracket, .dot, .question_dot, .template_no_sub, .template_head => self.await_ctx,
            .ident, .number, .string, .regex, .lbrace, .bang, .tilde, .plus, .minus, .plus2, .minus2, .kw_get, .kw_set, .kw_async, .kw_await, .kw_yield, .kw_this, .kw_super, .kw_null, .kw_true, .kw_false, .kw_function, .kw_class, .kw_new, .kw_delete, .kw_typeof, .kw_void, .kw_import, .kw_static, .kw_type, .kw_interface, .kw_namespace, .kw_declare, .kw_abstract, .kw_override, .kw_implements, .kw_readonly, .kw_satisfies, .kw_keyof, .kw_infer, .kw_never, .kw_unknown, .kw_is, .kw_module, .kw_accessor, .kw_from, .kw_as, .kw_of, .kw_using => true,
            else => false,
        };
    }
    fn stringValue(self: *Parser, raw: []const u8) ![]const u8 {
        return lexer_mod.token.decodeStringValue(self.alloc, raw);
    }
    fn advance(self: *Parser) void {
        self.cur = self.lx.next();
    }
    fn eat(self: *Parser, k: lexer_mod.TokenKind) bool {
        if (self.cur.kind == k) {
            self.advance();
            return true;
        }
        return false;
    }
    fn expect(self: *Parser, k: lexer_mod.TokenKind) !void {
        if (self.cur.kind != k) return error.ParseError;
        self.advance();
    }

    const MAX_EXPR_DEPTH: u32 = 1024;
    const MAX_STMT_DEPTH: u32 = 512;

    fn depthError(self: *Parser) void {
        if (self.depth_error_reported) return;
        self.depth_error_reported = true;
        self.diags.add(self.alloc, .{
            .severity = .err,
            .message = "maximum nesting depth exceeded",
            .filename = self.filename,
            .line = self.cur.span.line,
            .col = self.cur.span.col,
            .source_line = null,
            .len = 1,
        }) catch {};
    }

    fn enterExpr(self: *Parser) !void {
        if (self.expr_depth >= MAX_EXPR_DEPTH) {
            self.depthError();
            return error.ParseError;
        }
        self.expr_depth += 1;
    }
    fn leaveExpr(self: *Parser) void {
        self.expr_depth -= 1;
    }
    fn enterStmt(self: *Parser) !void {
        if (self.stmt_depth >= MAX_STMT_DEPTH) {
            self.depthError();
            return error.ParseError;
        }
        self.stmt_depth += 1;
    }
    fn leaveStmt(self: *Parser) void {
        self.stmt_depth -= 1;
    }

    pub fn parseProgram(self: *Parser) anyerror!@import("ast").NodeId {
        var body: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
        while (self.cur.kind != .eof) {
            const stmt = self.parseStatement() catch |err| {
                if (err == error.OutOfMemory) return err;
                // Recovery must not be silent: emit a diagnostic so callers
                // can fail instead of emitting truncated output.
                if (self.parse_error_count < 50) {
                    self.parse_error_count += 1;
                    self.diags.add(self.alloc, .{
                        .severity = .err,
                        .message = "parse error",
                        .filename = self.filename,
                        .line = self.cur.span.line,
                        .col = self.cur.span.col,
                        .source_line = null,
                        .len = @max(self.cur.span.len(), 1),
                    }) catch {};
                }
                self.recover();
                continue;
            };
            try body.append(self.alloc, stmt);
        }
        if (self.opts.jsx_automatic and (self.jsx_uses_jsx or self.jsx_uses_jsxs or self.jsx_uses_fragment)) {
            const import_id = try self.makeJsxRuntimeImport();
            try body.insert(self.alloc, 0, import_id);
        }
        const span = @import("ast").Span{ .start = 0, .end = @intCast(self.src.len), .line = 1, .col = 1 };
        return try self.arena.push(.{ .program = .{ .body = try body.toOwnedSlice(self.alloc), .source_type = self.opts.source_type, .span = span } });
    }

    fn recover(self: *Parser) void {
        var depth: u32 = 0;
        while (self.cur.kind != .eof) {
            if (self.cur.kind == .lbrace) depth += 1;
            if (self.cur.kind == .rbrace) {
                if (depth > 0) {
                    depth -= 1;
                    self.advance();
                    continue;
                }
                self.advance();
                continue;
            }
            if (depth == 0 and self.cur.kind == .semicolon) {
                self.advance();
                break;
            }
            self.advance();
        }
    }

    fn parseStatement(self: *Parser) anyerror!@import("ast").NodeId {
        try self.enterStmt();
        defer self.leaveStmt();
        return self.parseStatementInner();
    }

    fn parseStatementInner(self: *Parser) anyerror!@import("ast").NodeId {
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
                        if (self.cur.kind == .ident or self.cur.kind == .string or self.cur.kind == .kw_default or keywordName(self.cur.kind).len > 0) {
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
                if (isBindingNameKind(self.cur.kind)) id2 = try self.parseIdentExpr();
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
            if (isBindingNameKind(self.cur.kind)) label = try self.parseIdentExpr();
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

    fn skipToSemicolonOrBrace(self: *Parser) void {
        var depth: u32 = 0;
        while (self.cur.kind != .eof) {
            if (self.cur.kind == .lbrace) depth += 1;
            if (self.cur.kind == .rbrace) {
                if (depth > 0) {
                    depth -= 1;
                    self.advance();
                    continue;
                }
                self.advance();
                continue;
            }
            if (depth == 0 and self.cur.kind == .semicolon) {
                self.advance();
                break;
            }
            self.advance();
        }
    }
    fn skipBalancedBlock(self: *Parser) void {
        // consume until matching } or ; at top level
        var seen_brace = false;
        var depth: u32 = 0;
        while (self.cur.kind != .eof) {
            if (self.cur.kind == .lbrace) {
                depth += 1;
                seen_brace = true;
                self.advance();
                continue;
            }
            if (self.cur.kind == .rbrace) {
                if (depth > 0) {
                    depth -= 1;
                    self.advance();
                    if (depth == 0 and seen_brace) break;
                    continue;
                }
                break;
            }
            if (depth == 0 and self.cur.kind == .semicolon and !seen_brace) {
                self.advance();
                break;
            }
            self.advance();
        }
    }
    fn skipTsConstruct(self: *Parser) void {
        // consume until { } or ;
        if (self.cur.kind == .kw_interface) {
            self.advance();
            if (self.cur.kind == .ident) self.advance();
            if (self.cur.kind == .lt) self.skipTypeParams();
            if (self.cur.kind == .kw_extends) {
                self.advance();
                while (self.cur.kind != .lbrace and self.cur.kind != .eof) self.advance();
            }
            if (self.cur.kind == .lbrace) self.skipBalanced(.lbrace, .rbrace);
            return;
        }
        if (self.cur.kind == .kw_type) {
            self.advance();
            if (self.cur.kind == .ident) self.advance();
            if (self.cur.kind == .lt) self.skipTypeParams();
            if (self.cur.kind == .eq) {
                self.advance();
                _ = self.parseTsType() catch {};
            }
            _ = self.eat(.semicolon);
            return;
        }
        if (self.cur.kind == .kw_enum) {
            self.advance();
            if (self.cur.kind == .ident) self.advance();
            if (self.cur.kind == .lbrace) self.skipBalanced(.lbrace, .rbrace);
            return;
        }
        if (self.cur.kind == .kw_namespace or self.cur.kind == .kw_module) {
            self.advance();
            if (self.cur.kind == .ident or self.cur.kind == .string) self.advance();
            if (self.cur.kind == .lbrace) self.skipBalanced(.lbrace, .rbrace);
            return;
        }
        if (self.cur.kind == .kw_declare or self.cur.kind == .kw_abstract) {
            self.advance();
            _ = self.parseStatement() catch @as(@import("ast").NodeId, 0);
            return;
        }
        self.advance();
    }

    fn skipBalanced(self: *Parser, open: lexer_mod.TokenKind, close: lexer_mod.TokenKind) void {
        if (self.cur.kind != open) return;
        var depth: u32 = 0;
        while (self.cur.kind != .eof) {
            if (self.cur.kind == open) depth += 1;
            if (self.cur.kind == close) {
                depth -= 1;
                self.advance();
                if (depth == 0) break;
                continue;
            }
            self.advance();
        }
    }
    fn skipTypeParams(self: *Parser) void {
        if (self.cur.kind != .lt) return;
        var depth: u32 = 0;
        while (self.cur.kind != .eof) {
            if (self.cur.kind == .lt) depth += 1;
            if (self.cur.kind == .gt) {
                depth -= 1;
                self.advance();
                if (depth == 0) break;
                continue;
            }
            if (self.cur.kind == .gt2 or self.cur.kind == .gt2_eq) {
                self.advance();
                depth -= @min(depth, 2);
                if (depth == 0) break;
                continue;
            }
            if (self.cur.kind == .gt3 or self.cur.kind == .gt3_eq) {
                self.advance();
                depth -= @min(depth, 3);
                if (depth == 0) break;
                continue;
            }
            self.advance();
        }
    }

    // ---- var decl ----
    fn parseVarDecl(self: *Parser) anyerror!@import("ast").NodeId {
        return self.parseVarDeclCore(null, false);
    }

    fn parseVarDeclCore(self: *Parser, forced_kind: ?@import("ast").VarKind, is_await: bool) anyerror!@import("ast").NodeId {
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

    fn parseBindingPattern(self: *Parser) anyerror!@import("ast").NodeId {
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
                const name = keywordName(self.cur.kind);
                if (name.len == 0) return error.ParseError;
                const sp = self.cur.span;
                self.advance();
                return try self.arena.push(.{ .ident = .{ .name = name, .span = sp } });
            },
        }
    }

    fn parseObjectBindingPattern(self: *Parser) anyerror!@import("ast").NodeId {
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

    fn parseArrayBindingPattern(self: *Parser) anyerror!@import("ast").NodeId {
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
    fn expressionToBindingPattern(self: *Parser, node_id: @import("ast").NodeId) anyerror!@import("ast").NodeId {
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

    const ParsedImportAttributes = struct {
        attributes: []@import("ast").ImportAttribute = &.{},
        syntax: @import("ast").ImportAttributeSyntax = .none,
    };

    fn parseImportAttributes(self: *Parser) anyerror!ParsedImportAttributes {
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
            } else if (self.cur.kind == .ident or keywordName(self.cur.kind).len > 0) {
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
                while (self.cur.kind != .eof) {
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

    fn parseImportDecl(self: *Parser) anyerror!@import("ast").NodeId {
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

    fn parseImportNamedList(self: *Parser, specifiers: *std.ArrayListUnmanaged(@import("ast").ImportSpecifier), base_type_only: bool) !void {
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
    fn parseExpr(self: *Parser) anyerror!@import("ast").NodeId {
        const first = try self.parseAssign();
        if (self.cur.kind != .comma) return first;

        var exprs = std.ArrayListUnmanaged(@import("ast").NodeId).empty;
        try exprs.append(self.alloc, first);
        while (self.eat(.comma)) {
            try exprs.append(self.alloc, try self.parseAssign());
        }
        return try self.arena.push(.{ .seq_expr = .{
            .exprs = try exprs.toOwnedSlice(self.alloc),
            .span = expr_span(self.arena, first),
        } });
    }

    fn parseAssign(self: *Parser) anyerror!@import("ast").NodeId {
        try self.enterExpr();
        defer self.leaveExpr();
        return self.parseAssignInner();
    }

    fn parseAssignInner(self: *Parser) anyerror!@import("ast").NodeId {
        // AssignmentExpression never consumes an unparenthesized comma. The
        // previous implementation parsed it here, merging call arguments,
        // array elements and arrow parameters into one comma expression.
        const left = try self.parseCond(1);
        if (self.cur.kind == .arrow) {
            self.advance();
            const saved_await_ctx = self.enterFunctionCtx(false, false);
            const body = self.parseArrowBody() catch |err| {
                self.restoreFunctionCtx(saved_await_ctx);
                return err;
            };
            self.restoreFunctionCtx(saved_await_ctx);
            const sp = expr_span(self.arena, left);
            const params = try self.alloc.dupe(@import("ast").NodeId, &[_]@import("ast").NodeId{left});
            return try self.pushArrowFn(.{ .type_params = &.{}, .params = params, .param_types = &.{}, .param_defaults = &.{}, .body = body, .is_async = false, .is_expr_body = self.arena.get(body).* != .block, .span = sp });
        }
        if (isAssignOp(self.cur.kind)) {
            const op = self.cur.kind;
            self.advance();
            const right = try self.parseAssign();
            const sp = left_span(self.arena, left);
            return try self.arena.push(.{ .assign_expr = .{ .left = left, .op = toAssignOp(op), .right = right, .span = sp } });
        }
        return left;
    }
    fn parseCond(self: *Parser, min_prec: u8) anyerror!@import("ast").NodeId {
        try self.enterExpr();
        defer self.leaveExpr();
        return self.parseCondInner(min_prec);
    }

    fn parseCondInner(self: *Parser, min_prec: u8) anyerror!@import("ast").NodeId {
        const test_expr = try self.parseBinary(min_prec);
        // `p?: T` in an arrow parameter list reaches here as `?` then
        // `:`; that is the optional-parameter marker, not a conditional
        // (a conditional always has a consequent expression after `?`).
        // Same for `x?=0`, `x?,` and `x?)`.
        if (self.cur.kind == .question and !(self.opts.typescript and switch (self.lx.peek().kind) {
            .colon, .eq, .comma, .rparen => true,
            else => false,
        })) {
            self.advance();
            const cons = try self.parseAssign();
            try self.expect(.colon);
            const alt = try self.parseCond(1);
            const sp = expr_span(self.arena, test_expr);
            return try self.arena.push(.{ .cond_expr = .{ .cond = test_expr, .consequent = cons, .alternate = alt, .span = sp } });
        }
        return test_expr;
    }
    fn parseBinary(self: *Parser, min_prec: u8) anyerror!@import("ast").NodeId {
        try self.enterExpr();
        defer self.leaveExpr();
        return self.parseBinaryInner(min_prec);
    }

    fn parseBinaryInner(self: *Parser, min_prec: u8) anyerror!@import("ast").NodeId {
        var left = try self.parseUnary();
        var flat_chain: u32 = 0;
        while (true) {
            // Flat operator chains build left-deep ASTs that recursive
            // transform/codegen walks cannot survive; bound them here.
            flat_chain += 1;
            if (flat_chain > 2048) {
                self.depthError();
                return error.ParseError;
            }
            if (min_prec >= 1 and self.cur.kind == .comma) break;
            if (self.no_in_operator and self.cur.kind == .kw_in) break;
            if (self.decorator_stop_at_computed and self.cur.kind == .lbracket and self.bracketFollowedByMemberEnd()) break;
            const prec = infixPrec(self.cur.kind);
            if (prec == 0 or prec < min_prec) break;
            const op = self.cur.kind;
            self.advance();
            const next_min: u8 = if (op == .star2) prec else prec + 1;
            const right = try self.parseBinary(next_min);
            const sp = expr_span(self.arena, left);
            left = try self.arena.push(.{ .binary_expr = .{ .op = toBinOp(op), .left = left, .right = right, .span = sp } });
        }
        return left;
    }
    fn parseUnary(self: *Parser) anyerror!@import("ast").NodeId {
        try self.enterExpr();
        defer self.leaveExpr();
        return self.parseUnaryInner();
    }

    fn parseUnaryInner(self: *Parser) anyerror!@import("ast").NodeId {
        if (self.cur.kind == .kw_await and self.awaitIsOperator()) {
            self.advance();
            const arg = try self.parseUnary();
            const sp = expr_span(self.arena, arg);
            return try self.arena.push(.{ .await_expr = .{ .argument = arg, .span = sp } });
        }
        if (self.cur.kind == .kw_yield and self.yieldIsOperator()) {
            self.advance();
            var delegate = false;
            if (self.cur.kind == .star) {
                delegate = true;
                self.advance();
            }
            var arg: ?@import("ast").NodeId = null;
            if (self.cur.kind != .semicolon and self.cur.kind != .comma and self.cur.kind != .rparen and self.cur.kind != .rbrace and self.cur.kind != .eof) {
                arg = try self.parseAssign();
            }
            const sp = if (arg) |a| expr_span(self.arena, a) else self.cur.span;
            return try self.arena.push(.{ .yield_expr = .{ .argument = arg, .delegate = delegate, .span = sp } });
        }
        if (self.cur.kind == .plus2 or self.cur.kind == .minus2) {
            const op = self.cur.kind;
            self.advance();
            const arg = try self.parseUnary();
            const sp = expr_span(self.arena, arg);
            return try self.arena.push(.{ .update_expr = .{ .op = if (op == .plus2) .plus2 else .minus2, .prefix = true, .argument = arg, .span = sp } });
        }
        if (self.cur.kind == .plus or self.cur.kind == .minus or self.cur.kind == .bang or self.cur.kind == .tilde) {
            const op = self.cur.kind;
            const start = self.cur.span.start;
            self.advance();
            const arg = try self.parseUnary();
            const sp = @import("ast").Span{ .start = start, .end = self.cur.span.start, .line = 1, .col = 1 };
            return try self.arena.push(.{ .unary_expr = .{ .op = toUnaryOp(op), .prefix = true, .argument = arg, .span = sp } });
        }
        if (self.cur.kind == .kw_typeof) {
            self.advance();
            const arg = try self.parseUnary();
            const sp = expr_span(self.arena, arg);
            return try self.arena.push(.{ .unary_expr = .{ .op = .typeof, .prefix = true, .argument = arg, .span = sp } });
        }
        if (self.cur.kind == .kw_void) {
            self.advance();
            const arg = try self.parseUnary();
            const sp = expr_span(self.arena, arg);
            return try self.arena.push(.{ .unary_expr = .{ .op = .void, .prefix = true, .argument = arg, .span = sp } });
        }
        if (self.cur.kind == .kw_delete) {
            self.advance();
            const arg = try self.parseUnary();
            const sp = expr_span(self.arena, arg);
            return try self.arena.push(.{ .unary_expr = .{ .op = .delete, .prefix = true, .argument = arg, .span = sp } });
        }
        const expr = try self.parsePostfix();
        // postfix ++ --
        if (self.cur.kind == .plus2 or self.cur.kind == .minus2) {
            const op = self.cur.kind;
            const sp = expr_span(self.arena, expr);
            self.advance();
            return try self.arena.push(.{ .update_expr = .{ .op = if (op == .plus2) .plus2 else .minus2, .prefix = false, .argument = expr, .span = sp } });
        }
        return expr;
    }
    fn parsePostfix(self: *Parser) anyerror!@import("ast").NodeId {
        var expr = try self.parsePrimary();
        var flat_chain: u32 = 0;
        while (true) {
            // Member/call/index chains build left-deep ASTs; bound them for
            // the same reason as flat binary chains in parseBinaryInner.
            flat_chain += 1;
            if (flat_chain > 2048) {
                self.depthError();
                return error.ParseError;
            }
            if (self.opts.typescript and self.cur.kind == .bang) {
                // Non-null assertion inside the chain so `x!.y`,
                // `x!(...)` and repeated `x!!!` all parse (`!=` is a
                // single lexer token, so a bare bang here is never
                // the comparison operator).
                self.advance();
                const sp = expr_span(self.arena, expr);
                expr = try self.arena.push(.{ .ts_non_null = .{ .expr = expr, .span = sp } });
                continue;
            }
            if (self.cur.kind == .dot) {
                self.advance();
                if (isPropertyNameKind(self.cur.kind)) {
                    const prop = try self.parseIdentExpr();
                    const sp = expr_span(self.arena, expr);
                    expr = try self.arena.push(.{ .member_expr = .{ .object = expr, .prop = prop, .computed = false, .optional = false, .span = sp } });
                } else break;
            } else if (self.cur.kind == .question_dot) {
                self.advance();
                if (self.cur.kind == .lbracket) {
                    self.advance();
                    const prop = try self.parseExpr();
                    try self.expect(.rbracket);
                    const sp = expr_span(self.arena, expr);
                    expr = try self.arena.push(.{ .member_expr = .{ .object = expr, .prop = prop, .computed = true, .optional = true, .span = sp } });
                    continue;
                }
                if (self.cur.kind == .lparen) {
                    self.advance();
                    const args = try self.parseArguments();
                    const sp = expr_span(self.arena, expr);
                    expr = try self.arena.push(.{ .call_expr = .{ .callee = expr, .type_args = &.{}, .args = args, .optional = true, .span = sp } });
                    continue;
                }
                if (self.cur.kind == .template_no_sub or self.cur.kind == .template_head) {
                    const quasi = try self.parseTemplateLiteral();
                    const sp = expr_span(self.arena, expr);
                    expr = try self.arena.push(.{ .tagged_template = .{ .tag = expr, .quasi = quasi, .optional = true, .span = sp } });
                    continue;
                }
                const prop = try self.parseIdentExpr();
                const sp = expr_span(self.arena, expr);
                expr = try self.arena.push(.{ .member_expr = .{ .object = expr, .prop = prop, .computed = false, .optional = true, .span = sp } });
            } else if (self.cur.kind == .lbracket) {
                if (self.decorator_stop_at_computed and self.bracketFollowedByMemberEnd()) break;
                self.advance();
                const prop = try self.parseExpr();
                try self.expect(.rbracket);
                const sp = expr_span(self.arena, expr);
                expr = try self.arena.push(.{ .member_expr = .{ .object = expr, .prop = prop, .computed = true, .optional = false, .span = sp } });
            } else if (self.opts.typescript and self.cur.kind == .lt and self.ltStartsTypeArgsCall()) {
                // Generic instantiation call: `foo<T>(...)`. Type
                // arguments are dropped for JS emit (strip semantics).
                self.skipTypeParams();
            } else if (self.cur.kind == .lparen) {
                self.advance();
                const args = try self.parseArguments();
                const sp = expr_span(self.arena, expr);
                expr = try self.arena.push(.{ .call_expr = .{ .callee = expr, .type_args = &.{}, .args = args, .optional = false, .span = sp } });
            } else if (self.cur.kind == .template_no_sub or self.cur.kind == .template_head) {
                const quasi = try self.parseTemplateLiteral();
                const sp = expr_span(self.arena, expr);
                expr = try self.arena.push(.{ .tagged_template = .{ .tag = expr, .quasi = quasi, .span = sp } });
            } else break;
        }
        // TS non-null assertions are handled inside the postfix loop
        // above so chains like `x!.y` and calls `x!()` parse.
        // TS as/satisfies (possibly chained: `x as A as B`)
        if (self.opts.typescript) {
            while (self.cur.kind == .kw_as or self.cur.kind == .kw_satisfies) {
                const sp = expr_span(self.arena, expr);
                if (self.cur.kind == .kw_as) {
                    self.advance();
                    _ = try self.parseTsType();
                    expr = try self.arena.push(.{ .ts_as_expr = .{ .expr = expr, .type_ann = 0, .span = sp } });
                } else {
                    self.advance();
                    _ = try self.parseTsType();
                    expr = try self.arena.push(.{ .ts_satisfies = .{ .expr = expr, .type_ann = 0, .span = sp } });
                }
            }
        }
        return expr;
    }

    /// Parse a call/new argument list after the opening `(` was consumed.
    /// Consumes the closing `)`. Spread is represented by `Argument.spread`.
    fn parseArguments(self: *Parser) anyerror![]@import("ast").Argument {
        var args = std.ArrayListUnmanaged(@import("ast").Argument).empty;
        while (self.cur.kind != .rparen and self.cur.kind != .eof) {
            const spread = self.eat(.dotdotdot);
            const arg = try self.parseAssign();
            try args.append(self.alloc, .{ .expr = arg, .spread = spread });
            if (!self.eat(.comma)) break;
        }
        try self.expect(.rparen);
        return args.toOwnedSlice(self.alloc);
    }

    fn parsePrimary(self: *Parser) anyerror!@import("ast").NodeId {
        const sp0 = self.cur.span;
        // Decorated class expression: `@dec class { ... }` in operand
        // position (statement-level decorated declarations never reach
        // here). Decorators attach to the class expression node.
        var pending_decorators: []@import("ast").NodeId = &.{};
        if (self.cur.kind == .at) {
            pending_decorators = try self.parseDecoratorList();
            if (self.cur.kind != .kw_class) return error.ParseError;
        }
        switch (self.cur.kind) {
            .ident => {
                const raw = self.cur.raw;
                const sp = self.cur.span;
                self.advance();
                return try self.arena.push(.{ .ident = .{ .name = raw, .span = sp } });
            },
            .kw_this => {
                self.advance();
                return try self.arena.push(.{ .ident = .{ .name = "this", .span = sp0 } });
            },
            .kw_super => {
                self.advance();
                return try self.arena.push(.{ .ident = .{ .name = "super", .span = sp0 } });
            },
            .kw_null => {
                self.advance();
                return try self.arena.push(.{ .null_lit = .{ .span = sp0 } });
            },
            .kw_true, .kw_false => {
                const v = self.cur.kind == .kw_true;
                self.advance();
                return try self.arena.push(.{ .bool_lit = .{ .value = v, .span = sp0 } });
            },
            .number => {
                const raw = self.cur.raw;
                self.advance();
                return try self.arena.push(.{ .num_lit = .{ .raw = raw, .span = sp0 } });
            },
            .string => {
                const raw = self.cur.raw;
                self.advance();
                return try self.arena.push(.{ .str_lit = .{ .raw = raw, .value = try self.stringValue(raw), .span = sp0 } });
            },
            .kw_import => {
                self.advance();
                var had_type_args = false;
                if (self.opts.typescript and self.cur.kind == .lt) {
                    // Instantiation: `import<T>("m")` / bare `import<T>`.
                    self.skipTypeParams();
                    had_type_args = true;
                }
                if (self.cur.kind == .lparen) {
                    self.saw_module_specifier = true;
                    self.advance();
                    const source = try self.parseAssign();
                    if (self.eat(.comma) and self.cur.kind != .rparen) {
                        // Parse the options object even though import-call
                        // attributes are not preserved yet.
                        _ = try self.parseAssign();
                    }
                    try self.expect(.rparen);
                    return try self.arena.push(.{ .import_call = .{
                        .source = source,
                        .attributes = &.{},
                        .span = sp0,
                    } });
                }
                if (self.cur.kind == .dot) {
                    self.advance();
                    const prop = try self.parseIdentExpr();
                    const meta_id = try self.arena.push(.{ .import_meta = .{ .span = sp0 } });
                    if (std.mem.eql(u8, self.arena.get(prop).ident.name, "meta")) {
                        return meta_id;
                    }
                    // Lenient: `import.<anything>` parses as a member of
                    // import.meta (TS error-recovery fixtures use
                    // import.metal etc.; valid JS only allows .meta).
                    const sp = expr_span(self.arena, meta_id);
                    return try self.arena.push(.{ .member_expr = .{ .object = meta_id, .prop = prop, .computed = false, .optional = false, .span = sp } });
                }
                if (had_type_args) {
                    return try self.arena.push(.{ .ident = .{ .name = "import", .span = sp0 } });
                }
                return error.ParseError;
            },
            .kw_function => {
                self.advance();
                return self.parseFunctionExpression(false, sp0);
            },
            .kw_class => {
                self.advance();
                var id: ?@import("ast").NodeId = null;
                // `class implements I {}` in expression position is an
                // anonymous class with an implements clause, not a class
                // named "implements".
                if (isBindingNameKind(self.cur.kind) and self.cur.kind != .kw_implements) id = try self.parseIdentExpr();
                if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
                var super_class: ?@import("ast").NodeId = null;
                if (self.cur.kind == .kw_extends) {
                    self.advance();
                    super_class = try self.parseUnary();
                    if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
                    if (self.cur.kind == .comma) self.advance();
                }
                if (self.opts.typescript and self.cur.kind == .kw_implements) {
                    self.advance();
                    while (self.cur.kind != .lbrace and self.cur.kind != .eof) {
                        _ = try self.parseTsType();
                        if (self.cur.kind == .comma) self.advance();
                    }
                }
                const body = try self.parseClassBody();
                return try self.pushClassExpr(.{
                    .id = id,
                    .type_params = &.{},
                    .super_class = super_class,
                    .body = body,
                    .decorators = pending_decorators,
                    .span = sp0,
                });
            },
            .kw_new => {
                self.advance();
                if (self.cur.kind == .dot and self.lx.peek().kind == .ident and
                    std.mem.eql(u8, self.lx.peek().raw, "target"))
                {
                    self.advance(); // .
                    self.advance(); // target
                    return try self.arena.push(.{ .new_target = .{ .span = sp0 } });
                }
                var callee = try self.parsePrimary();
                while (self.cur.kind == .dot or self.cur.kind == .question_dot) {
                    const optional = self.cur.kind == .question_dot;
                    self.advance();
                    const prop = try self.parseIdentExpr();
                    const sp = expr_span(self.arena, callee);
                    callee = try self.arena.push(.{ .member_expr = .{ .object = callee, .prop = prop, .computed = false, .optional = optional, .span = sp } });
                }
                if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
                var args: []@import("ast").Argument = &.{};
                if (self.cur.kind == .lparen) {
                    self.advance();
                    args = try self.parseArguments();
                }
                return try self.arena.push(.{ .new_expr = .{ .callee = callee, .type_args = &.{}, .args = args, .span = sp0 } });
            },
            .lparen => return self.parseParenExprOrArrow(false, sp0),
            .lbracket => {
                self.advance();
                var elems: std.ArrayListUnmanaged(?@import("ast").NodeId) = .empty;
                while (self.cur.kind != .rbracket and self.cur.kind != .eof) {
                    if (self.cur.kind == .comma) {
                        try elems.append(self.alloc, null);
                        self.advance();
                        continue;
                    }
                    if (self.cur.kind == .dotdotdot) {
                        self.advance();
                        const a = try self.parseAssign();
                        const sp = expr_span(self.arena, a);
                        try elems.append(self.alloc, try self.arena.push(.{ .spread_elem = .{ .argument = a, .span = sp } }));
                    } else try elems.append(self.alloc, try self.parseAssign());
                    if (self.cur.kind == .comma) self.advance();
                }
                try self.expect(.rbracket);
                return try self.arena.push(.{ .array_expr = .{ .elements = try elems.toOwnedSlice(self.alloc), .span = sp0 } });
            },
            .lbrace => return self.parseObjectExpr(),
            .template_no_sub, .template_head => return self.parseTemplateLiteral(),
            .kw_async => {
                self.advance();
                if (self.cur.kind == .kw_function) {
                    self.advance();
                    return self.parseFunctionExpression(true, sp0);
                }
                if (self.opts.typescript and self.cur.kind == .lt) {
                    // Generic async arrow: `async <T>(x: T) => x`.
                    self.skipTypeParams();
                    if (self.cur.kind == .lparen and self.parenFollowedByArrow()) {
                        return self.parseParenExprOrArrow(true, sp0);
                    }
                    // Not an arrow after all: `async` is an identifier.
                    return try self.arena.push(.{ .ident = .{ .name = "async", .span = sp0 } });
                }
                if (self.cur.kind == .lparen and self.parenFollowedByArrow()) {
                    return self.parseParenExprOrArrow(true, sp0);
                }
                if (self.cur.kind == .ident and self.lx.peek().kind == .arrow) {
                    const param = try self.parseIdentExpr();
                    self.advance(); // =>
                    const saved_await_ctx = self.enterFunctionCtx(true, false);
                    const body = self.parseArrowBody() catch |err| {
                        self.restoreFunctionCtx(saved_await_ctx);
                        return err;
                    };
                    self.restoreFunctionCtx(saved_await_ctx);
                    const params = try self.alloc.dupe(@import("ast").NodeId, &.{param});
                    return try self.pushArrowFn(.{
                        .type_params = &.{},
                        .params = params,
                        .param_types = &.{},
                        .param_defaults = &.{},
                        .body = body,
                        .is_async = true,
                        .is_expr_body = self.arena.get(body).* != .block,
                        .span = sp0,
                    });
                }
                // Not an arrow: leave the following tokens for parsePostfix,
                // so `async(x)` remains a normal call expression.
                return try self.arena.push(.{ .ident = .{ .name = "async", .span = sp0 } });
            },
            else => {
                // JSX is only enabled for TSX/JSX inputs. In a .ts file,
                // `<Foo>bar` is a TypeScript type assertion, not an element.
                // An empty fragment `<>` cannot be a type assertion, so it
                // is recognized in .ts inputs too (e.g. JSDoc-typed files).
                if (self.cur.kind == .lt and self.peekNextIsJsxTag() and
                    (self.jsxEnabled() or self.lx.peek().kind == .gt))
                {
                    const raw = self.consumeJsxRaw();
                    const out = self.transformJsx(raw);
                    return try self.arena.push(.{ .raw_js = .{ .code = out, .span = @import("ast").Span{ .start = 0, .end = 0, .line = 1, .col = 1 } } });
                }
                if (self.opts.typescript and self.cur.kind == .lt) {
                    self.skipTypeParams();
                    return try self.parseUnary();
                }
                const raw = self.cur.raw;
                const sp = self.cur.span;
                self.advance();
                return try self.arena.push(.{ .ident = .{ .name = if (raw.len > 0) raw else "_", .span = sp } });
            },
        }
    }

    /// Look ahead after `async` without mutating parser/lexer state.
    fn parenFollowedByArrow(self: *Parser) bool {
        var lx = self.lx;
        var depth: u32 = 1;
        while (depth > 0) {
            const token = lx.next();
            switch (token.kind) {
                .lparen => depth += 1,
                .rparen => {
                    depth -= 1;
                    if (depth == 0) {
                        const next = lx.next().kind;
                        if (next == .arrow) return true;
                        // `(x): T => ...` return-type annotation: in TS
                        // a colon after a parenthesized group is only
                        // valid in arrow position.
                        return self.opts.typescript and next == .colon;
                    }
                },
                .eof => return false,
                else => {},
            }
        }
        return false;
    }

    fn isArrowParamModifier(self: *Parser) bool {
        const is_mod = self.cur.kind == .kw_readonly or self.cur.kind == .kw_override or
            (self.cur.kind == .ident and (std.mem.eql(u8, self.cur.raw, "public") or std.mem.eql(u8, self.cur.raw, "private") or std.mem.eql(u8, self.cur.raw, "protected")));
        return is_mod and isParamNameStartKind(self.lx.peek().kind);
    }

    fn parseParenExprOrArrow(self: *Parser, is_async: bool, sp0: @import("ast").Span) anyerror!@import("ast").NodeId {
        try self.expect(.lparen);
        var items = std.ArrayListUnmanaged(@import("ast").NodeId).empty;
        var has_rest = false;

        while (self.cur.kind != .rparen and self.cur.kind != .eof) {
            if (self.eat(.dotdotdot)) {
                const argument = try self.parseBindingPattern();
                try items.append(self.alloc, try self.arena.push(.{ .rest_elem = .{
                    .argument = argument,
                    .span = self.arena.get(argument).span(),
                } }));
                has_rest = true;
                if (self.opts.typescript and self.cur.kind == .question) self.advance();
                if (self.opts.typescript and self.cur.kind == .colon) {
                    self.advance();
                    _ = try self.parseTsType();
                }
                if (self.cur.kind == .eq) {
                    self.advance();
                    _ = try self.parseAssign();
                }
                if (!self.eat(.comma)) break;
                continue;
            }

            while (self.isArrowParamModifier()) self.advance();
            var item = try self.parseAssign();
            // `x!:` / `x!?` / `x! = default`: the bang was the definite
            // assignment marker, not a non-null assertion.
            if (self.opts.typescript and self.arena.get(item).* == .ts_non_null) {
                switch (self.cur.kind) {
                    .colon, .question, .eq, .comma, .rparen => item = self.arena.get(item).ts_non_null.expr,
                    else => {},
                }
            }
            if (self.opts.typescript and self.cur.kind == .question) self.advance();
            if (self.opts.typescript and self.cur.kind == .eq) {
                // `(x? = 0)` / `(x?=0)`: default without type annotation.
                self.advance();
                const right = try self.parseAssign();
                item = try self.arena.push(.{ .assign_expr = .{
                    .op = .eq,
                    .left = item,
                    .right = right,
                    .span = expr_span(self.arena, item),
                } });
            }
            if (self.opts.typescript and self.cur.kind == .colon) {
                self.advance();
                _ = try self.parseTsType();
                if (self.cur.kind == .eq) {
                    self.advance();
                    const right = try self.parseAssign();
                    item = try self.arena.push(.{ .assign_expr = .{
                        .op = .eq,
                        .left = item,
                        .right = right,
                        .span = expr_span(self.arena, item),
                    } });
                }
            }
            try items.append(self.alloc, item);
            if (!self.eat(.comma)) break;
        }
        try self.expect(.rparen);

        // Return-type annotation: `(): T => ...`. Only consume the
        // colon when a type skipped on a cloned lexer is followed by
        // `=>`; a plain parenthesized expression in a conditional
        // (`cond ? (b) : c`) must keep its colon.
        if (self.opts.typescript and self.cur.kind == .colon) {
            var clone = self.lx;
            _ = jsxSkipTypeTokens(&clone, true);
            if (clone.next().kind == .arrow) {
                self.advance();
                const saved_in_return = self.in_return_type;
                self.in_return_type = true;
                _ = try self.parseTsType();
                self.in_return_type = saved_in_return;
            }
        }

        if (self.eat(.arrow)) {
            // Erase a leading TS `this` parameter.
            var start_idx: usize = 0;
            if (items.items.len > 0) {
                const first = arena_item_kind: {
                    const n = self.arena.get(items.items[0]);
                    switch (n.*) {
                        .ident => |id| break :arena_item_kind std.mem.eql(u8, id.name, "this"),
                        .assign_expr => |a| break :arena_item_kind self.arena.get(a.left).* == .ident and std.mem.eql(u8, self.arena.get(a.left).ident.name, "this"),
                        else => break :arena_item_kind false,
                    }
                };
                if (first) start_idx = 1;
            }
            const param_items = items.items[start_idx..];
            const params = try self.alloc.alloc(@import("ast").NodeId, param_items.len);
            const defaults = try self.alloc.alloc(?@import("ast").NodeId, param_items.len);
            for (param_items, 0..) |item, i| {
                switch (self.arena.get(item).*) {
                    .assign_expr => |a| if (a.op == .eq) {
                        params[i] = try self.expressionToBindingPattern(a.left);
                        defaults[i] = a.right;
                    } else {
                        params[i] = try self.expressionToBindingPattern(item);
                        defaults[i] = null;
                    },
                    else => {
                        params[i] = try self.expressionToBindingPattern(item);
                        defaults[i] = null;
                    },
                }
            }
            const saved_await_ctx = self.enterFunctionCtx(is_async, false);
            const body = self.parseArrowBody() catch |err| {
                self.restoreFunctionCtx(saved_await_ctx);
                return err;
            };
            self.restoreFunctionCtx(saved_await_ctx);
            return try self.pushArrowFn(.{
                .type_params = &.{},
                .params = params,
                .param_types = &.{},
                .param_defaults = defaults,
                .body = body,
                .is_async = is_async,
                .is_expr_body = self.arena.get(body).* != .block,
                .span = sp0,
            });
        }

        if (has_rest or items.items.len == 0) return error.ParseError;
        if (items.items.len == 1) return items.items[0];
        return try self.arena.push(.{ .seq_expr = .{
            .exprs = try items.toOwnedSlice(self.alloc),
            .span = sp0,
        } });
    }

    fn parseIdentExpr(self: *Parser) anyerror!@import("ast").NodeId {
        const raw = self.cur.raw;
        const sp = self.cur.span;
        if (self.cur.kind == .ident or self.cur.kind == .private_name) {
            self.advance();
            return try self.arena.push(.{ .ident = .{ .name = raw, .span = sp } });
        }
        const name = keywordName(self.cur.kind);
        if (name.len > 0) {
            self.advance();
            return try self.arena.push(.{ .ident = .{ .name = name, .span = sp } });
        }
        return error.ParseError;
    }

    fn parseObjectExpr(self: *Parser) anyerror!@import("ast").NodeId {
        const sp0 = self.cur.span;
        try self.expect(.lbrace);
        var props: std.ArrayListUnmanaged(@import("ast").ObjectProp) = .empty;
        while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
            if (self.eat(.dotdotdot)) {
                const value = try self.parseAssign();
                try props.append(self.alloc, .{ .spread = value });
                if (!self.eat(.comma)) break;
                continue;
            }

            var kind: @import("ast").ClassMemberKind = .method;
            var is_async = false;
            var is_generator = false;
            // Stray accessibility/readonly modifiers in object literals
            // (`{ public foo: 1 }`, error-recovery fixtures): consume and
            // discard when a member name follows.
            while (self.cur.kind == .ident or self.cur.kind == .kw_readonly or self.cur.kind == .kw_abstract or self.cur.kind == .kw_override) {
                const raw = self.cur.raw;
                const is_mod = self.cur.kind == .kw_readonly or self.cur.kind == .kw_abstract or self.cur.kind == .kw_override or
                    std.mem.eql(u8, raw, "public") or std.mem.eql(u8, raw, "private") or std.mem.eql(u8, raw, "protected");
                if (!is_mod or !self.nextCanStartObjectMemberName()) break;
                self.advance();
            }
            if (self.cur.kind == .kw_async and self.nextCanStartObjectMemberName()) {
                is_async = true;
                self.advance();
            }
            if ((self.cur.kind == .kw_get or self.cur.kind == .kw_set) and self.nextCanStartObjectMemberName() and
                !(self.opts.typescript and self.lx.peek().kind == .lt))
            {
                kind = if (self.cur.kind == .kw_get) .getter else .setter;
                self.advance();
            }
            if (self.cur.kind == .star) {
                is_generator = true;
                self.advance();
            }

            // Anonymous generator method: `{ *() {} }` has no key token.
            const key = if (self.cur.kind == .lparen and is_generator)
                try self.arena.push(.{ .ident = .{ .name = "", .span = self.cur.span } })
            else
                try self.parsePropKey();
            const computed = self.last_prop_key_computed;
            const sp = expr_span(self.arena, key);

            if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
            if (self.cur.kind == .colon) {
                self.advance();
                // Assignment is accepted so destructuring-assignment
                // patterns reused as object expressions (`{0: a = ""}`)
                // in rest elements parse; plain object literals never
                // reach here with a following `=`.
                const value = try self.parseAssign();
                try props.append(self.alloc, .{ .kv = .{
                    .key = key,
                    .value = value,
                    .computed = computed,
                    .span = sp,
                } });
            } else if (self.cur.kind == .lparen) {
                self.advance();
                const saved_await_ctx = self.enterFunctionCtx(is_async, is_generator);
                const function = blk: {
                    errdefer self.restoreFunctionCtx(saved_await_ctx);
                    const pp = try self.parseFnParams();
                    try self.expect(.rparen);
                    var return_type: ?@import("ast").NodeId = null;
                    if (self.opts.typescript and self.cur.kind == .colon) {
                        self.advance();
                        return_type = try self.parseTsType();
                    }
                    if (self.cur.kind != .lbrace) return error.ParseError;
                    const body = try self.parseBlock();
                    break :blk try self.pushFnExpr(.{
                        .id = null,
                        .type_params = &.{},
                        .params = pp.ids,
                        .param_decorators = pp.decorators,
                        .param_types = pp.types,
                        .param_defaults = pp.defaults,
                        .param_access = pp.access,
                        .param_readonly = pp.readonly,
                        .body = body,
                        .return_type = return_type,
                        .is_async = is_async,
                        .is_generator = is_generator,
                        .span = sp,
                    });
                };
                self.restoreFunctionCtx(saved_await_ctx);
                try props.append(self.alloc, .{ .method = .{
                    .key = key,
                    .value = function,
                    .kind = kind,
                    .computed = computed,
                    .span = sp,
                } });
            } else if (self.cur.kind == .eq) {
                // Shorthand with default (`{ headers = {} }` in a
                // parameter/destructuring pattern): represented as a
                // kv entry whose value is the assignment so pattern
                // conversion sees the default.
                self.advance();
                const default_value = try self.parseAssign();
                const assign_node = try self.arena.push(.{ .assign_expr = .{
                    .op = .eq,
                    .left = key,
                    .right = default_value,
                    .span = self.arena.get(key).span(),
                } });
                try props.append(self.alloc, .{ .kv = .{
                    .key = key,
                    .value = assign_node,
                    .computed = computed,
                    .span = sp,
                } });
            } else {
                try props.append(self.alloc, .{ .shorthand = key });
            }
            if (!self.eat(.comma)) break;
        }
        try self.expect(.rbrace);
        return try self.arena.push(.{ .object_expr = .{ .props = try props.toOwnedSlice(self.alloc), .span = sp0 } });
    }

    fn nextCanStartObjectMemberName(self: *Parser) bool {
        return switch (self.lx.peek().kind) {
            .lparen, .colon, .comma, .semicolon, .eq, .rbrace => false,
            else => true,
        };
    }

    fn parsePropKey(self: *Parser) anyerror!@import("ast").NodeId {
        self.last_prop_key_computed = false;
        if (self.cur.kind == .private_name) {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            self.advance();
            return try self.arena.push(.{ .ident = .{ .name = raw, .span = sp } });
        }
        if (self.cur.kind == .string) {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            self.advance();
            return try self.arena.push(.{ .str_lit = .{ .raw = raw, .value = try self.stringValue(raw), .span = sp } });
        }
        if (self.cur.kind == .number) {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            self.advance();
            return try self.arena.push(.{ .num_lit = .{ .raw = raw, .span = sp } });
        }
        if (self.cur.kind == .template_no_sub) {
            // Template literal as a literal property name: `` `a`: 1 ``.
            // Template literals are not valid literal keys in JS output,
            // so convert to a plain string literal key.
            const raw = self.cur.raw;
            const sp = self.cur.span;
            self.advance();
            const inner = if (raw.len >= 2) raw[1 .. raw.len - 1] else "";
            var quoted = std.ArrayListUnmanaged(u8).empty;
            try quoted.append(self.alloc, '"');
            var j: usize = 0;
            while (j < inner.len) {
                if (inner[j] == '\\' and j + 1 < inner.len and inner[j + 1] == '`') {
                    try quoted.append(self.alloc, '`');
                    j += 2;
                } else if (inner[j] == '"') {
                    try quoted.appendSlice(self.alloc, "\\\"");
                    j += 1;
                } else {
                    try quoted.append(self.alloc, inner[j]);
                    j += 1;
                }
            }
            try quoted.append(self.alloc, '"');
            const qraw = try quoted.toOwnedSlice(self.alloc);
            return try self.arena.push(.{ .str_lit = .{ .raw = qraw, .value = try self.stringValue(qraw), .span = sp } });
        }
        if (self.cur.kind == .template_head) {
            // Template literal with substitutions as a property name:
            // `` `abc${123}def`: 321 `` — computed in JS output.
            self.last_prop_key_computed = true;
            return self.parseTemplateLiteral();
        }
        if (self.cur.kind == .lbracket) {
            self.last_prop_key_computed = true;
            self.advance();
            const e = try self.parseExpr();
            try self.expect(.rbracket);
            return e;
        }
        return self.parseIdentExpr();
    }

    fn parseTemplateLiteral(self: *Parser) anyerror!@import("ast").NodeId {
        const sp0 = self.cur.span;
        var quasis: std.ArrayListUnmanaged(@import("ast").TemplateElem) = .empty;
        var exprs: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
        if (self.cur.kind == .template_no_sub) {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            try quasis.append(self.alloc, .{ .raw = raw, .span = sp });
            self.advance();
        } else if (self.cur.kind == .template_head) {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            try quasis.append(self.alloc, .{ .raw = raw, .span = sp });
            self.advance();
            try exprs.append(self.alloc, try self.parseExpr());
            while (self.cur.kind == .template_middle) {
                const r = self.cur.raw;
                const spm = self.cur.span;
                try quasis.append(self.alloc, .{ .raw = r, .span = spm });
                self.advance();
                try exprs.append(self.alloc, try self.parseExpr());
            }
            if (self.cur.kind == .template_tail) {
                const r = self.cur.raw;
                const spm = self.cur.span;
                try quasis.append(self.alloc, .{ .raw = r, .span = spm });
                self.advance();
            }
        } else {
            self.advance();
        }
        return try self.arena.push(.{ .template_lit = .{ .quasis = try quasis.toOwnedSlice(self.alloc), .exprs = try exprs.toOwnedSlice(self.alloc), .span = sp0 } });
    }

    fn parseArrowBody(self: *Parser) anyerror!@import("ast").NodeId {
        if (self.cur.kind == .lbrace) {
            const b = try self.parseBlock();
            return b;
        }
        // The body is an AssignmentExpression, not a full Expression:
        // a comma ends the arrow (object property, argument, declarator
        // or parameter separator), it does not join a sequence into the
        // body. Sequence bodies require parentheses.
        return try self.parseAssign();
    }

    fn parseBlock(self: *Parser) anyerror!@import("ast").NodeId {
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

    fn parseTsType(self: *Parser) anyerror!@import("ast").NodeId {
        // Consume the type text. The returned placeholder node carries the
        // REAL source span so declaration emit can reproduce the type
        // verbatim (sourceSlice of the span) instead of collapsing to `any`.
        const start = self.cur.span;
        self.skipType();
        const sp = @import("ast").Span{ .start = start.start, .end = self.cur.span.start, .line = start.line, .col = start.col };
        return try self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
    }

    fn isStatementStartKind(k: lexer_mod.TokenKind) bool {
        return switch (k) {
            .kw_var, .kw_let, .kw_const, .kw_function, .kw_class, .kw_interface, .kw_type, .kw_enum, .kw_namespace, .kw_module, .kw_import, .kw_export, .kw_declare, .kw_abstract, .kw_async, .kw_return, .kw_if, .kw_for, .kw_while, .kw_do, .kw_switch, .kw_try, .kw_throw, .kw_break, .kw_continue => true,
            else => false,
        };
    }

    fn typeTokenExpectsOperand(k: lexer_mod.TokenKind) bool {
        // After these tokens a type operand must follow; after anything else
        // (identifiers, closing brackets, literal/type keywords) the type
        // may be complete.
        return switch (k) {
            .pipe, .amp, .amp2, .caret, .question, .colon, .dot, .comma, .lt, .lt2, .gt2, .gt3, .arrow, .dotdotdot, .minus, .plus, .bang, .tilde, .star, .slash, .percent, .kw_extends, .kw_keyof, .kw_typeof, .kw_infer, .kw_readonly, .kw_is, .kw_new, .kw_in, .kw_of => true,
            else => false,
        };
    }

    /// Continuation check used after a type closer reaches depth 0.
    /// Besides the operator continuations, a `(` group followed by
    /// `=>` continues the type (generic function type `<T>(x) => R`);
    /// a plain call `Foo<T>(args)` in expression position must not be
    /// swallowed (e.g. `(fn as Foo<T>)(1)`).
    fn typeContinuesHere(self: *Parser) bool {
        if (isTypeContinuationKind(self.cur.kind)) return true;
        if (self.cur.kind != .lparen) return false;
        var lx = self.lx;
        var depth: u32 = 1;
        var scanned: u32 = 0;
        while (scanned < 8192) : (scanned += 1) {
            switch (lx.next().kind) {
                .lparen => depth += 1,
                .rparen => {
                    depth -= 1;
                    if (depth == 0) return lx.next().kind == .arrow;
                },
                .eof => return false,
                else => {},
            }
        }
        return false;
    }

    fn isTypeContinuationKind(k: lexer_mod.TokenKind) bool {
        return switch (k) {
            .arrow, .pipe, .amp, .amp2, .caret, .question, .colon, .dot, .lbracket, .kw_extends => true,
            else => false,
        };
    }

    fn skipType(self: *Parser) void {
        // Consume a type until a boundary. A `{` only opens a type literal
        // when an operand is expected; after a complete type at depth 0 a
        // `{` is a function/block body and must not be consumed (that ate
        // bodies of `(): number { ... }` functions). Likewise a statement
        // keyword after a complete type at depth 0 starts the next
        // statement (semicolon-less alias followed by a declaration).
        var depth: u32 = 0;
        var expecting_operand = true;
        var prev_kind: ?lexer_mod.TokenKind = null;
        var pending_conditional = false;
        // `asserts x is T` juxtaposes identifiers legitimately; every
        // other juxtaposed identifier at depth 0 is the next statement
        // or class member (ASI), e.g. a field type followed by the
        // constructor declaration without a semicolon.
        const asserts_mode_initial = self.cur.kind == .ident and std.mem.eql(u8, self.cur.raw, "asserts");
        var asserts_mode = asserts_mode_initial;
        const started_with_paren = self.cur.kind == .lparen;
        var initial_paren_closed = false;
        while (self.cur.kind != .eof) {
            const k = self.cur.kind;
            defer prev_kind = k;
            if (k == .gt2 or k == .gt2_eq or k == .gt3 or k == .gt3_eq) {
                const closers: u32 = if (k == .gt2 or k == .gt2_eq) 2 else 3;
                if (depth > 0) {
                    depth -= @min(depth, closers);
                    expecting_operand = false;
                    self.advance();
                    // At depth 0 only continue for type-continuation
                    // operators (`|`, `&`, `?`, `extends`, `[`, `.`);
                    // anything else ends the type (previous behavior
                    // broke unconditionally here).
                    if (depth == 0 and !self.typeContinuesHere()) break;
                    continue;
                }
                break;
            }
            if (k == .rparen or k == .gt or k == .rbrace or k == .rbracket) {
                if (depth > 0) {
                    depth -= 1;
                    expecting_operand = false;
                    if (depth == 0 and k == .rparen and started_with_paren) initial_paren_closed = true;
                    self.advance();
                    if (depth == 0 and !self.typeContinuesHere()) break;
                    continue;
                }
                break;
            }
            if (depth == 0) {
                if (k == .comma or k == .eq or k == .semicolon) break;
                // A colon ends the type unless a conditional type's
                // `?` at this depth is still awaiting its branch
                // (`x as const` in a ternary must stop at the colon).
                if (k == .colon and !pending_conditional) break;
                // A second cast keyword ends this type: the postfix
                // loop handles chained `as`/`satisfies` itself.
                if ((k == .kw_as or k == .kw_satisfies) and !expecting_operand) break;
                if (k == .question) pending_conditional = true;
                // `=>` continues a type only after `)` (function type);
                // anywhere else it belongs to the arrow function itself
                // (return-type annotation `(): T => body`). After `)`
                // the arrow is the arrow function's only when a block
                // body follows immediately (`(): (() => arg) => {}`):
                // otherwise `() => void` etc. is a function type.
                if (k == .arrow and prev_kind != .rparen) break;
                if (k == .arrow and prev_kind == .rparen and self.in_return_type and initial_paren_closed) break;
                if (!expecting_operand and k == .lbrace) break;
                if (!expecting_operand and isStatementStartKind(k)) break;
                // Member modifiers after a complete type start the next
                // class member (ASI), they do not continue the type.
                if (!expecting_operand and (k == .kw_readonly or k == .kw_accessor)) break;
                // A bracket group followed by `:` is the next class
                // member's index signature, not an indexed-access type
                // (a conditional `? T[K] : ...` has pending_conditional).
                if (!expecting_operand and k == .lbracket and !pending_conditional and self.bracketGroupFollowedByColon()) break;
                if (!expecting_operand and k == .lbracket and !pending_conditional and self.bracketGroupFollowedByMethodParams()) break;
                if (!expecting_operand and k == .ident and !asserts_mode) break;
                if (!expecting_operand and (k == .number or k == .string or k == .template_no_sub or k == .template_head)) break;
            }
            if (k == .template_head) {
                depth += 1;
                expecting_operand = true;
                self.advance();
                continue;
            }
            if (k == .template_middle) {
                expecting_operand = true;
                self.advance();
                continue;
            }
            if (k == .template_tail) {
                if (depth > 0) {
                    depth -= 1;
                    expecting_operand = false;
                    self.advance();
                    if (depth == 0 and !self.typeContinuesHere()) break;
                    continue;
                }
                break;
            }
            if (k == .template_no_sub) {
                expecting_operand = false;
                self.advance();
                continue;
            }
            if (k == .lparen or k == .lt or k == .lbracket or k == .lbrace) {
                depth += 1;
                expecting_operand = true;
                self.advance();
                continue;
            }
            if (k == .ident and expecting_operand and std.mem.eql(u8, self.cur.raw, "asserts")) {
                asserts_mode = true;
            }
            expecting_operand = typeTokenExpectsOperand(k);
            self.advance();
        }
    }

    fn parseIfStmt(self: *Parser) anyerror!@import("ast").NodeId {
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
    fn parseForStmt(self: *Parser) anyerror!@import("ast").NodeId {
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
    fn parseWhileStmt(self: *Parser) anyerror!@import("ast").NodeId {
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
    fn parseDoWhileStmt(self: *Parser) anyerror!@import("ast").NodeId {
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
    fn parseFnDeclStmt(self: *Parser, is_async: bool) anyerror!@import("ast").NodeId {
        const start_pos = self.cur.span.start;
        const start_line = self.cur.span.line;
        const start_col = self.cur.span.col;
        if (self.cur.kind == .kw_function) self.advance();
        var is_generator = false;
        if (self.cur.kind == .star) {
            is_generator = true;
            self.advance();
        }
        const saved_ctx = self.enterFunctionCtx(is_async, is_generator);
        defer self.restoreFunctionCtx(saved_ctx);
        var id: ?@import("ast").NodeId = null;
        if (isBindingNameKind(self.cur.kind)) id = try self.parseIdentExpr();
        if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
        try self.expect(.lparen);
        const params = try self.parseFnParams();
        try self.expect(.rparen);
        var return_type: ?@import("ast").NodeId = null;
        if (self.opts.typescript and self.cur.kind == .colon) {
            self.advance();
            return_type = try self.parseTsType();
        }
        // Ambient/overload signature: `function f(): void;` has no body.
        var is_ambient = false;
        const body: @import("ast").NodeId = blk: {
            // Ambient/overload signature terminated by `;`, EOF, or simply
            // the next statement (no body brace) in TypeScript mode.
            if (self.opts.typescript and self.cur.kind != .lbrace) {
                if (self.cur.kind == .semicolon) self.advance();
                is_ambient = true;
                break :blk try self.arena.push(.{ .block = .{ .body = &.{}, .span = self.cur.span } });
            }
            break :blk try self.parseBlock();
        };
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
        return try self.pushFnDecl(.{
            .id = id,
            .type_params = &.{},
            .params = params.ids,
            .param_decorators = params.decorators,
            .param_types = params.types,
            .param_defaults = params.defaults,
            .param_access = params.access,
            .param_readonly = params.readonly,
            .body = body,
            .return_type = return_type,
            .is_async = is_async,
            .is_generator = is_generator,
            .is_declare = is_ambient,
            .span = sp,
        });
    }
    fn parseFunctionExpression(self: *Parser, is_async: bool, sp0: @import("ast").Span) anyerror!@import("ast").NodeId {
        var is_generator = false;
        if (self.cur.kind == .star) {
            is_generator = true;
            self.advance();
        }
        const saved_ctx = self.enterFunctionCtx(is_async, is_generator);
        defer self.restoreFunctionCtx(saved_ctx);
        var id: ?@import("ast").NodeId = null;
        if (isBindingNameKind(self.cur.kind)) id = try self.parseIdentExpr();
        if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
        try self.expect(.lparen);
        const params = try self.parseFnParams();
        try self.expect(.rparen);
        var return_type: ?@import("ast").NodeId = null;
        if (self.opts.typescript and self.cur.kind == .colon) {
            self.advance();
            return_type = try self.parseTsType();
        }
        const body = try self.parseBlock();
        return try self.pushFnExpr(.{
            .id = id,
            .type_params = &.{},
            .params = params.ids,
            .param_decorators = params.decorators,
            .param_types = params.types,
            .param_defaults = params.defaults,
            .param_access = params.access,
            .param_readonly = params.readonly,
            .body = body,
            .return_type = return_type,
            .is_async = is_async,
            .is_generator = is_generator,
            .span = sp0,
        });
    }

    fn parseClassDeclStmt(self: *Parser) anyerror!@import("ast").NodeId {
        return self.parseClassDeclStmtWithDecorators(&.{});
    }

    /// True when the current `[` group is followed by a token that can
    /// only be a computed member-name continuation (method call,
    /// initializer, type annotation, terminator or body).
    fn bracketGroupFollowedByMethodParams(self: *Parser) bool {
        var lx = self.lx;
        var depth: u32 = 1;
        var scanned: u32 = 0;
        while (scanned < 8192) : (scanned += 1) {
            switch (lx.next().kind) {
                .lbracket => depth += 1,
                .rbracket => {
                    depth -= 1;
                    if (depth == 0) {
                        if (lx.next().kind != .lparen) return false;
                        var pdepth: u32 = 1;
                        var scanned2: u32 = 0;
                        while (scanned2 < 8192) : (scanned2 += 1) {
                            switch (lx.next().kind) {
                                .lparen => pdepth += 1,
                                .rparen => {
                                    pdepth -= 1;
                                    if (pdepth == 0) {
                                        const n = lx.next().kind;
                                        return n == .colon or n == .lbrace;
                                    }
                                },
                                .eof => return false,
                                else => {},
                            }
                        }
                        return false;
                    }
                },
                .eof => return false,
                else => {},
            }
        }
        return false;
    }

    fn bracketGroupFollowedByColon(self: *Parser) bool {
        var lx = self.lx;
        var depth: u32 = 1;
        var scanned: u32 = 0;
        while (scanned < 8192) : (scanned += 1) {
            switch (lx.next().kind) {
                .lbracket => depth += 1,
                .rbracket => {
                    depth -= 1;
                    if (depth == 0) return lx.next().kind == .colon;
                },
                .eof => return false,
                else => {},
            }
        }
        return false;
    }

    fn bracketFollowedByMemberEnd(self: *Parser) bool {
        var lx = self.lx;
        var depth: u32 = 1;
        var scanned: u32 = 0;
        while (scanned < 8192) : (scanned += 1) {
            switch (lx.next().kind) {
                .lbracket => depth += 1,
                .rbracket => {
                    depth -= 1;
                    if (depth == 0) {
                        return switch (lx.next().kind) {
                            .lparen, .eq, .colon, .semicolon, .lbrace => true,
                            else => false,
                        };
                    }
                },
                .eof => return false,
                else => {},
            }
        }
        return false;
    }

    fn parseDecoratorList(self: *Parser) anyerror![]@import("ast").NodeId {
        if (self.cur.kind == .at) self.saw_decorators = true;
        var decorators = std.ArrayListUnmanaged(@import("ast").NodeId).empty;
        while (self.cur.kind == .at) {
            self.advance();
            // Decorator expressions are LeftHandSideExpressions, not
            // full binary expressions: parsing with parseUnary prevents
            // `@g<number> class C {}` from swallowing the class as the
            // right operand of `>`.
            try decorators.append(self.alloc, try self.parseUnary());
            // Instantiation-expression decorator: `@g<number> class`.
            if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
        }
        return decorators.toOwnedSlice(self.alloc);
    }

    /// True when current token is `[` followed by `ident :` — a TS
    /// index signature rather than a computed property name.
    fn peekIsIndexSignature(self: *Parser) bool {
        var lx = self.lx;
        if (lx.next().kind != .ident) return false;
        var t = lx.next().kind;
        if (t == .question) t = lx.next().kind;
        return t == .colon;
    }

    /// True when the current `<` opens type arguments that end (at
    /// matching `>`) right before a call argument list or tagged
    /// template — i.e. a generic instantiation call `foo<T>(...)`
    /// rather than a `<` comparison. Lookahead clones the lexer and
    /// is bounded; expressions like `a < b > c` return false.
    fn ltStartsTypeArgsCall(self: *Parser) bool {
        var lx = self.lx;
        var depth: u32 = 1; // the current `<`
        var scanned: u32 = 0;
        while (scanned < 4096) : (scanned += 1) {
            const t = lx.next();
            switch (t.kind) {
                .lt => depth += 1,
                .gt => {
                    depth -= 1;
                    if (depth == 0) {
                        const n = lx.next().kind;
                        return n == .lparen or n == .template_no_sub or n == .template_head;
                    }
                },
                .gt2, .gt2_eq => {
                    depth -= @min(depth, 2);
                    if (depth == 0) {
                        const n = lx.next().kind;
                        return n == .lparen or n == .template_no_sub or n == .template_head;
                    }
                },
                .gt3, .gt3_eq => {
                    depth -= @min(depth, 3);
                    if (depth == 0) {
                        const n = lx.next().kind;
                        return n == .lparen or n == .template_no_sub or n == .template_head;
                    }
                },
                .eof => return false,
                else => {},
            }
        }
        return false;
    }

    fn parseClassDeclStmtWithDecorators(self: *Parser, decorators: []@import("ast").NodeId) anyerror!@import("ast").NodeId {
        const start_pos = self.cur.span.start;
        const start_line = self.cur.span.line;
        const start_col = self.cur.span.col;
        self.advance(); // class
        var id: ?@import("ast").NodeId = null;
        if (isBindingNameKind(self.cur.kind)) id = try self.parseIdentExpr();
        if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
        var super_class: ?@import("ast").NodeId = null;
        if (self.cur.kind == .kw_extends) {
            self.advance();
            super_class = try self.parseUnary();
            if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
            if (self.cur.kind == .comma) self.advance();
        }
        if (self.opts.typescript and self.cur.kind == .kw_implements) {
            self.advance();
            while (self.cur.kind != .lbrace and self.cur.kind != .eof) {
                _ = try self.parseTsType();
                if (self.cur.kind == .comma) self.advance();
            }
        }
        const body = try self.parseClassBody();
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
        return try self.pushClassDecl(.{ .id = id, .type_params = &.{}, .super_class = super_class, .body = body, .decorators = decorators, .span = sp });
    }

    const FnParams = struct {
        ids: []@import("ast").NodeId,
        types: []?@import("ast").NodeId,
        defaults: []?@import("ast").NodeId,
        decorators: []const []const @import("ast").NodeId,
        access: []?@import("ast").Accessibility,
        readonly: []bool,
    };
    fn parseFnParams(self: *Parser) anyerror!FnParams {
        var ids: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
        var types: std.ArrayListUnmanaged(?@import("ast").NodeId) = .empty;
        var defaults: std.ArrayListUnmanaged(?@import("ast").NodeId) = .empty;
        var decorators: std.ArrayListUnmanaged([]const @import("ast").NodeId) = .empty;
        var access: std.ArrayListUnmanaged(?@import("ast").Accessibility) = .empty;
        var readonly: std.ArrayListUnmanaged(bool) = .empty;

        while (self.cur.kind != .rparen and self.cur.kind != .eof) {
            // Empty parameter slots (`get x(,)`) carry no parameter.
            if (self.eat(.comma)) continue;
            const param_decorators = if (self.opts.decorators)
                try self.parseDecoratorList()
            else
                &.{};

            var param_access: ?@import("ast").Accessibility = null;
            var param_readonly = false;
            if (self.opts.typescript) {
                while (true) {
                    switch (self.cur.kind) {
                        .kw_readonly => {
                            param_readonly = true;
                            self.advance();
                        },
                        .kw_override, .kw_abstract, .kw_declare, .kw_static => {
                            // A param actually named e.g. `static` is not
                            // a modifier when no parameter name follows.
                            if (!isParamNameStartKind(self.lx.peek().kind)) break;
                            self.advance();
                        },
                        .ident => {
                            const maybe_access = accessibilityFromName(self.cur.raw);
                            if (maybe_access == null or !isParamNameStartKind(self.lx.peek().kind)) break;
                            param_access = maybe_access;
                            self.advance();
                        },
                        else => break,
                    }
                }
            }

            if (self.eat(.dotdotdot)) {
                const id = try self.parseBindingPattern();
                const rest = try self.arena.push(.{ .rest_elem = .{
                    .argument = id,
                    .span = self.arena.get(id).span(),
                } });
                try ids.append(self.alloc, rest);
                try types.append(self.alloc, null);
                if (self.cur.kind == .question) self.advance();
                if (self.cur.kind == .colon and self.opts.typescript) {
                    self.advance();
                    _ = try self.parseTsType();
                }
                if (self.cur.kind == .eq) {
                    // Rest with initializer (`...b = [1,2,3]`): invalid
                    // TS, but consume it instead of failing the parse.
                    self.advance();
                    _ = try self.parseAssign();
                }
                try defaults.append(self.alloc, null);
                try decorators.append(self.alloc, param_decorators);
                try access.append(self.alloc, param_access);
                try readonly.append(self.alloc, param_readonly);
                // Invalid TS (rest must be last) but parses: keep going
                // after a comma instead of failing the whole file.
                if (!self.eat(.comma)) break;
                continue;
            }

            // TS `this` parameter: erased entirely (not a runtime param).
            if (ids.items.len == 0 and self.cur.kind == .kw_this) {
                self.advance();
                if (self.cur.kind == .question) self.advance();
                if (self.cur.kind == .bang) self.advance();
                if (self.opts.typescript and self.cur.kind == .colon) {
                    self.advance();
                    _ = try self.parseTsType();
                }
                if (self.cur.kind == .eq) {
                    self.advance();
                    _ = try self.parseAssign();
                }
                if (!self.eat(.comma)) break;
                continue;
            }

            const id = try self.parseBindingPattern();
            try ids.append(self.alloc, id);
            var t: ?@import("ast").NodeId = null;
            if (self.opts.typescript and self.cur.kind == .bang) self.advance();
            if (self.cur.kind == .question) self.advance();
            if (self.cur.kind == .colon and self.opts.typescript) {
                self.advance();
                t = try self.parseTsType();
            }
            var default_node: ?@import("ast").NodeId = null;
            if (self.cur.kind == .eq) {
                self.advance();
                default_node = try self.parseAssign();
            }
            try types.append(self.alloc, t);
            try defaults.append(self.alloc, default_node);
            try decorators.append(self.alloc, param_decorators);
            try access.append(self.alloc, param_access);
            try readonly.append(self.alloc, param_readonly);
            if (!self.eat(.comma)) break;
        }
        return .{
            .ids = try ids.toOwnedSlice(self.alloc),
            .types = try types.toOwnedSlice(self.alloc),
            .defaults = try defaults.toOwnedSlice(self.alloc),
            .decorators = try decorators.toOwnedSlice(self.alloc),
            .access = try access.toOwnedSlice(self.alloc),
            .readonly = try readonly.toOwnedSlice(self.alloc),
        };
    }

    fn isParamNameStartKind(k: lexer_mod.TokenKind) bool {
        // After an accessibility modifier (private/public/protected) the next
        // token may be another modifier (readonly/override/...), a binding
        // name/pattern, or `...`. `readonly` lexes as .kw_readonly, not .ident,
        // so requiring .ident here broke `private readonly x`.
        return isBindingNameKind(k) or k == .private_name or k == .lbrace or k == .lbracket or k == .dotdotdot;
    }

    fn accessibilityFromName(name: []const u8) ?@import("ast").Accessibility {
        if (std.mem.eql(u8, name, "public")) return .public;
        if (std.mem.eql(u8, name, "private")) return .private;
        if (std.mem.eql(u8, name, "protected")) return .protected;
        return null;
    }

    fn parseClassBody(self: *Parser) anyerror![]@import("ast").ClassMember {
        try self.expect(.lbrace);
        var members: std.ArrayListUnmanaged(@import("ast").ClassMember) = .empty;
        while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
            if (self.eat(.semicolon)) continue;

            var member_decorators: []@import("ast").NodeId = &.{};
            if (self.opts.decorators) {
                self.decorator_stop_at_computed = true;
                member_decorators = self.parseDecoratorList() catch |err| {
                    self.decorator_stop_at_computed = false;
                    return err;
                };
                self.decorator_stop_at_computed = false;
            }

            // A static block is not a modifier followed by a member.
            if (self.cur.kind == .kw_static and self.lx.peek().kind == .lbrace) {
                const key_span = self.cur.span;
                self.advance();
                const key = try self.arena.push(.{ .ident = .{ .name = "static", .span = key_span } });
                const body = try self.parseBlock();
                try members.append(self.alloc, .{
                    .kind = .static_block,
                    .key = key,
                    .value = body,
                    .type_ann = null,
                    .is_declare = false,
                    .is_static = true,
                    .is_computed = false,
                    .accessibility = null,
                    .is_abstract = false,
                    .is_readonly = false,
                    .decorators = member_decorators,
                    .span = key_span,
                });
                continue;
            }

            var is_static = false;
            var is_async = false;
            var is_generator = false;
            var is_readonly = false;
            var is_declare = false;
            var is_abstract = false;
            var is_accessor = false;
            var accessibility: ?@import("ast").Accessibility = null;
            var explicit_kind: ?@import("ast").ClassMemberKind = null;

            while (true) {
                switch (self.cur.kind) {
                    .kw_static => {
                        if (!self.nextCanStartMemberName()) break;
                        is_static = true;
                        self.advance();
                    },
                    .kw_async => {
                        if (!self.nextCanStartMemberName()) break;
                        is_async = true;
                        self.advance();
                    },
                    .kw_get, .kw_set => {
                        if (!self.nextCanStartMemberName()) break;
                        // Generic method named get/set: `get<K>(...)` —
                        // the `<` means these are the method name, not
                        // an accessor kind.
                        if (self.opts.typescript and self.lx.peek().kind == .lt) break;
                        explicit_kind = if (self.cur.kind == .kw_get) .getter else .setter;
                        self.advance();
                    },
                    .kw_readonly => {
                        if (!self.nextCanStartMemberName()) break;
                        is_readonly = true;
                        self.advance();
                    },
                    .kw_abstract => {
                        if (!self.nextCanStartMemberName()) break;
                        is_abstract = true;
                        self.advance();
                    },
                    .kw_declare => {
                        if (!self.nextCanStartMemberName()) break;
                        is_declare = true;
                        self.advance();
                    },
                    .kw_override => {
                        if (!self.nextCanStartMemberName()) break;
                        self.advance();
                    },
                    .kw_accessor => {
                        if (!self.nextCanStartMemberName()) break;
                        is_accessor = true;
                        self.advance();
                    },
                    .star => {
                        is_generator = true;
                        self.advance();
                    },
                    .ident => {
                        const access = accessibilityFromName(self.cur.raw) orelse break;
                        if (!self.nextCanStartMemberName()) break;
                        // `public`/`private`/`protected` as the member
                        // name itself: `static public<T>() {}`
                        if (self.opts.typescript) {
                            switch (self.lx.peek().kind) {
                                .lt, .lparen, .eq, .colon, .question => break,
                                else => {},
                            }
                        }
                        accessibility = access;
                        self.advance();
                    },
                    else => break,
                }
            }

            if (self.eat(.semicolon)) continue;
            if (self.cur.kind == .rbrace) break;

            // Index signature member: `[i: string]: T` (skipped, like
            // interface members — it has no runtime footprint).
            if (self.opts.typescript and self.cur.kind == .lbracket and self.peekIsIndexSignature()) {
                self.advance(); // [
                self.advance(); // parameter name
                if (self.cur.kind == .question) self.advance();
                self.advance(); // :
                self.skipType();
                try self.expect(.rbracket);
                if (self.cur.kind == .colon) {
                    self.advance();
                    self.skipType();
                }
                _ = self.eat(.semicolon);
                continue;
            }

            var key: @import("ast").NodeId = 0;
            var is_constructor = false;
            if (self.cur.kind == .ident and std.mem.eql(u8, self.cur.raw, "constructor") and
                self.lx.peek().kind == .lparen)
            {
                is_constructor = true;
                const sp = self.cur.span;
                key = try self.arena.push(.{ .ident = .{ .name = "constructor", .span = sp } });
                self.advance();
            } else if (self.cur.kind == .lparen and is_generator) {
                // Anonymous generator method: `class C { *() {} }`.
                key = try self.arena.push(.{ .ident = .{ .name = "", .span = self.cur.span } });
            } else {
                key = try self.parsePropKey();
            }
            const key_is_computed = self.last_prop_key_computed;

            var member_optional = false;
            if (self.cur.kind == .question) {
                member_optional = true;
                self.advance();
            }
            // Definite-assignment assertion on fields: `a!: string`.
            if (self.opts.typescript and self.cur.kind == .bang) self.advance();
            if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();

            var value: ?@import("ast").NodeId = null;
            var field_type: ?@import("ast").NodeId = null;
            var kind: @import("ast").ClassMemberKind = if (is_constructor)
                .constructor
            else if (explicit_kind) |k|
                k
            else if (is_accessor)
                .auto_accessor
            else
                .field;

            if (self.cur.kind == .lparen) {
                self.advance();
                const saved_await_ctx = self.enterFunctionCtx(is_async, is_generator);
                errdefer self.restoreFunctionCtx(saved_await_ctx);
                const pp = try self.parseFnParams();
                try self.expect(.rparen);
                var return_type: ?@import("ast").NodeId = null;
                if (self.opts.typescript and self.cur.kind == .colon) {
                    self.advance();
                    return_type = try self.parseTsType();
                }
                if (self.cur.kind == .lbrace) {
                    const body = try self.parseBlock();
                    value = try self.pushFnExpr(.{
                        .id = null,
                        .type_params = &.{},
                        .params = pp.ids,
                        .param_decorators = pp.decorators,
                        .param_types = pp.types,
                        .param_defaults = pp.defaults,
                        .param_access = pp.access,
                        .param_readonly = pp.readonly,
                        .body = body,
                        .return_type = return_type,
                        .is_async = is_async,
                        .is_generator = is_generator,
                        .span = self.arena.get(key).span(),
                    });
                    if (!is_constructor and explicit_kind == null) kind = .method;
                } else {
                    _ = self.eat(.semicolon);
                    if (!is_constructor and explicit_kind == null) kind = .method;
                }
                self.restoreFunctionCtx(saved_await_ctx);
            } else {
                if (self.cur.kind == .colon) {
                    self.advance();
                    field_type = try self.parseTsType();
                }
                if (self.cur.kind == .eq) {
                    self.advance();
                    value = try self.parseAssign();
                }
                _ = self.eat(.semicolon);
            }

            try members.append(self.alloc, .{
                .kind = kind,
                .key = key,
                .value = value,
                .type_ann = field_type,
                .is_optional = member_optional,
                .is_declare = is_declare,
                .is_static = is_static,
                .is_computed = key_is_computed,
                .accessibility = accessibility,
                .is_abstract = is_abstract,
                .is_readonly = is_readonly,
                .decorators = member_decorators,
                .span = self.arena.get(key).span(),
            });
        }
        try self.expect(.rbrace);
        return try members.toOwnedSlice(self.alloc);
    }

    fn nextCanStartMemberName(self: *Parser) bool {
        return switch (self.lx.peek().kind) {
            .lparen, .semicolon, .eq, .colon, .question, .rbrace => false,
            else => true,
        };
    }

    fn parseTryStmt(self: *Parser) anyerror!@import("ast").NodeId {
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
    fn parseSwitchStmt(self: *Parser) anyerror!@import("ast").NodeId {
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

    fn jsxEnabled(self: *const Parser) bool {
        if (!self.opts.jsx) return false;
        return std.mem.endsWith(u8, self.filename, ".tsx") or
            std.mem.endsWith(u8, self.filename, ".jsx");
    }

    fn peekNextIsJsxTag(self: *Parser) bool {
        // advance temporarily? We can't easily peek two. Use raw heuristic: next token after '<'
        // self.cur is '<' (.lt). We need next token. Lexer doesn't expose. Use self.lx.peek? Lexer has peek().
        const t = self.lx.peek();
        if (t.kind == .gt) return true; // <>
        if (t.kind == .slash) return true; // </
        // ident or keyword-named tag (`<this.x>`, `<type>`) or {
        if (t.kind == .ident or keywordName(t.kind).len > 0) return true;
        return false;
    }
    fn consumeJsxRaw(self: *Parser) []const u8 {
        const start = self.cur.span.start;
        var i: usize = start;
        var in_str: u8 = 0;
        var brace: u32 = 0;
        var depth: i32 = 0;
        while (i < self.src.len) {
            const c = self.src[i];
            if (in_str != 0) {
                if (c == '\\') {
                    i += 2;
                    continue;
                }
                if (c == in_str) in_str = 0;
                i += 1;
                continue;
            }
            if (c == '"' or c == '\'' or c == '`') {
                in_str = c;
                i += 1;
                continue;
            }
            if (c == '{') {
                brace += 1;
                i += 1;
                continue;
            }
            if (c == '}') {
                if (brace > 0) brace -= 1;
                i += 1;
                continue;
            }
            if (brace > 0) {
                i += 1;
                continue;
            }
            if (c == '<') {
                // closing tag?
                if (i + 1 < self.src.len and self.src[i + 1] == '/') {
                    depth -= 1;
                    // consume until >
                    i += 2;
                    while (i < self.src.len and self.src[i] != '>') {
                        i += 1;
                    }
                    if (i < self.src.len) i += 1; // >
                    if (depth <= 0) break;
                    continue;
                }
                // opening tag
                depth += 1;
                i += 1;
                // consume until > (handle strings/braces)
                var in_s: u8 = 0;
                while (i < self.src.len) {
                    const cc = self.src[i];
                    if (in_s != 0) {
                        if (cc == '\\') {
                            i += 2;
                            continue;
                        }
                        if (cc == in_s) in_s = 0;
                        i += 1;
                        continue;
                    }
                    if (cc == '"' or cc == '\'' or cc == '`') {
                        in_s = cc;
                        i += 1;
                        continue;
                    }
                    if (cc == '{') { // consume balanced brace expr
                        var b: u32 = 1;
                        i += 1;
                        var ins: u8 = 0;
                        while (i < self.src.len and b > 0) {
                            const ccc = self.src[i];
                            if (ins != 0) {
                                if (ccc == '\\') {
                                    i += 2;
                                    continue;
                                }
                                if (ccc == ins) ins = 0;
                                i += 1;
                                continue;
                            }
                            if (ccc == '"' or ccc == '\'' or ccc == '`') {
                                ins = ccc;
                                i += 1;
                                continue;
                            }
                            if (ccc == '{') b += 1;
                            if (ccc == '}') b -= 1;
                            i += 1;
                        }
                        continue;
                    }
                    if (cc == '>') {
                        // self-closing?
                        if (i > 0 and self.src[i - 1] == '/') {
                            depth -= 1;
                        }
                        i += 1;
                        break;
                    }
                    i += 1;
                }
                // A self-closing tag that balanced the outermost element
                // ends the raw JSX slice here; continuing would swallow
                // following statements into this element's raw text.
                if (depth <= 0) break;
                continue;
            }
            i += 1;
        }
        const raw = self.src[start..i];
        while (self.cur.span.start < i and self.cur.kind != .eof) self.advance();
        return raw;
    }

    fn parseEnumDeclStmt(self: *Parser, is_const: bool) anyerror!@import("ast").NodeId {
        const start_pos = self.cur.span.start;
        const start_line = self.cur.span.line;
        const start_col = self.cur.span.col;
        self.advance(); // enum
        // const enum handled by preceding 'const'? TS allows `const enum`. Detect via preceding? Here just enum.
        var id: @import("ast").NodeId = 0;
        if (isBindingNameKind(self.cur.kind)) id = try self.parseIdentExpr();
        if (self.cur.kind == .lbrace) {
            self.advance();
            var members: std.ArrayListUnmanaged(@import("ast").TsEnumMember) = .empty;
            while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
                const mid = switch (self.cur.kind) {
                    .ident => try self.parseIdentExpr(),
                    .string => blk: {
                        const raw = self.cur.raw;
                        const sp = self.cur.span;
                        self.advance();
                        break :blk try self.arena.push(.{ .str_lit = .{
                            .raw = raw,
                            .value = try self.stringValue(raw),
                            .span = sp,
                        } });
                    },
                    .number => blk: {
                        const raw = self.cur.raw;
                        const sp = self.cur.span;
                        self.advance();
                        break :blk try self.arena.push(.{ .num_lit = .{ .raw = raw, .span = sp } });
                    },
                    else => if (keywordName(self.cur.kind).len > 0) try self.parseIdentExpr() else return error.ParseError,
                };
                var initv: ?@import("ast").NodeId = null;
                if (self.cur.kind == .eq) {
                    self.advance();
                    initv = try self.parseCond(1);
                }
                const msp = @import("ast").Span{ .start = 0, .end = 0, .line = 1, .col = 1 };
                try members.append(self.alloc, .{ .id = mid, .init = initv, .span = msp });
                if (!self.eat(.comma) and self.cur.kind != .rbrace) return error.ParseError;
            }
            try self.expect(.rbrace);
            const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
            return try self.arena.push(.{ .ts_enum = .{ .id = id, .members = try members.toOwnedSlice(self.alloc), .is_const = is_const, .span = sp } });
        }
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
        return try self.arena.push(.{ .ts_enum = .{ .id = id, .members = &.{}, .is_const = is_const, .span = sp } });
    }
    fn parseNamespaceDeclStmt(self: *Parser) anyerror!@import("ast").NodeId {
        const start_pos = self.cur.span.start;
        const start_line = self.cur.span.line;
        const start_col = self.cur.span.col;
        self.advance(); // namespace/module
        var id: ?@import("ast").NodeId = null;
        var dotted: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
        if (self.cur.kind == .ident or self.cur.kind == .string) {
            if (isBindingNameKind(self.cur.kind)) id = try self.parseIdentExpr() else {
                const raw = self.cur.raw;
                const sp = self.cur.span;
                self.advance();
                id = try self.arena.push(.{ .str_lit = .{ .raw = raw, .value = try self.stringValue(raw), .span = sp } });
            }
        }
        // Dotted namespace name: `namespace A.B.C {}` desugars to
        // nested ts_namespace nodes.
        if (id) |first_id| {
            try dotted.append(self.alloc, first_id);
            while (self.eat(.dot)) {
                if (self.cur.kind != .ident) return error.ParseError;
                try dotted.append(self.alloc, try self.parseIdentExpr());
            }
        }
        var body: []@import("ast").NodeId = &.{};
        if (self.cur.kind == .lbrace) {
            self.advance();
            var stmts: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
            while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
                try stmts.append(self.alloc, try self.parseStatement());
            }
            try self.expect(.rbrace);
            body = try stmts.toOwnedSlice(self.alloc);
        }
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start, .line = start_line, .col = start_col };
        if (dotted.items.len > 1) {
            var current_body = body;
            var idx = dotted.items.len;
            var result: @import("ast").NodeId = 0;
            while (idx > 0) {
                idx -= 1;
                result = try self.arena.push(.{ .ts_namespace = .{ .id = dotted.items[idx], .body = current_body, .span = sp } });
                current_body = try self.alloc.dupe(@import("ast").NodeId, &.{result});
            }
            return result;
        }
        const idnode = if (id) |i| i else try self.arena.push(.{ .ident = .{ .name = "ns", .span = sp } });
        return try self.arena.push(.{ .ts_namespace = .{ .id = idnode, .body = body, .span = sp } });
    }

    fn makeJsxRuntimeImport(self: *Parser) anyerror!@import("ast").NodeId {
        const zero_sp = @import("ast").Span{ .start = 0, .end = 0, .line = 1, .col = 1 };
        const base: []const u8 = if (self.opts.jsx_import_source.len > 0) self.opts.jsx_import_source else "react";
        const source_text = try std.fmt.allocPrint(self.alloc, "{s}/jsx-runtime", .{base});
        const quoted = try std.fmt.allocPrint(self.alloc, "\"{s}\"", .{source_text});
        const source_node = try self.arena.push(.{ .str_lit = .{ .raw = quoted, .value = source_text, .span = zero_sp } });

        var specs = std.ArrayListUnmanaged(@import("ast").ImportSpecifier).empty;
        const wanted = [_]struct { imported: []const u8, local: []const u8, needed: bool }{
            .{ .imported = "jsx", .local = "_jsx", .needed = self.jsx_uses_jsx },
            .{ .imported = "jsxs", .local = "_jsxs", .needed = self.jsx_uses_jsxs },
            .{ .imported = "Fragment", .local = "_Fragment", .needed = self.jsx_uses_fragment },
        };
        for (wanted) |w| {
            if (!w.needed) continue;
            const imported_id = try self.arena.push(.{ .ident = .{ .name = w.imported, .span = zero_sp } });
            const local_id = try self.arena.push(.{ .ident = .{ .name = w.local, .span = zero_sp } });
            try specs.append(self.alloc, .{
                .kind = .named,
                .local = local_id,
                .imported = imported_id,
                .is_type_only = false,
                .span = zero_sp,
            });
        }
        return try self.arena.push(.{ .import_decl = .{
            .specifiers = try specs.toOwnedSlice(self.alloc),
            .source = source_node,
            .is_type_only = false,
            .attributes = &.{},
            .span = zero_sp,
        } });
    }

    fn transformJsx(self: *Parser, src: []const u8) []const u8 {
        var i: usize = 0;
        const res = self.jsxParseElement(src, &i);
        return res;
    }

    fn jsxSkipWs(src: []const u8, i: *usize) void {
        while (i.* < src.len and (src[i.*] == ' ' or src[i.*] == '\t' or src[i.*] == '\n' or src[i.*] == '\r')) i.* += 1;
    }

    fn jsxReadName(self: *Parser, src: []const u8, i: *usize) []const u8 {
        const start = i.*;
        while (i.* < src.len) {
            const c = src[i.*];
            if (std.ascii.isAlphanumeric(c) or c == '_' or c == '$' or c == '.' or c == '-') {
                i.* += 1;
            } else break;
        }
        if (i.* == start) return "";
        return self.alloc.dupe(u8, src[start..i.*]) catch "";
    }

    fn jsxNameToExpr(self: *Parser, name: []const u8) []const u8 {
        if (name.len == 0) return "";
        // fragment handled separately
        if (name[0] >= 'a' and name[0] <= 'z' and std.mem.indexOfScalar(u8, name, '.') == null) {
            // quoted string for host components
            return std.fmt.allocPrint(self.alloc, "\"{s}\"", .{name}) catch name;
        }
        return name; // component identifier / member
    }

    fn jsxFactoryExpr(self: *Parser) []const u8 {
        return if (self.opts.jsx_factory.len > 0) self.opts.jsx_factory else "React.createElement";
    }

    fn jsxFragmentExpr(self: *Parser) []const u8 {
        return if (self.opts.jsx_fragment.len > 0) self.opts.jsx_fragment else "React.Fragment";
    }

    fn jsxAutomaticCall(self: *Parser, tag_expr: []const u8, props: []const u8, children: JsxChildren) []const u8 {
        if (children.count == 0) {
            self.jsx_uses_jsx = true;
            const p: []const u8 = if (std.mem.eql(u8, props, "null")) "{}" else props;
            return std.fmt.allocPrint(self.alloc, "_jsx({s}, {s})", .{ tag_expr, p }) catch "";
        }
        if (children.count == 1) {
            self.jsx_uses_jsx = true;
            if (std.mem.eql(u8, props, "null")) {
                return std.fmt.allocPrint(self.alloc, "_jsx({s}, {{ children: {s} }})", .{ tag_expr, children.text }) catch "";
            }
            return std.fmt.allocPrint(self.alloc, "_jsx({s}, {s}, children: {s} }})", .{ tag_expr, props[0 .. props.len - 1], children.text }) catch "";
        }
        self.jsx_uses_jsxs = true;
        if (std.mem.eql(u8, props, "null")) {
            return std.fmt.allocPrint(self.alloc, "_jsxs({s}, {{ children: [{s}] }})", .{ tag_expr, children.text }) catch "";
        }
        return std.fmt.allocPrint(self.alloc, "_jsxs({s}, {s}, children: [{s}] }})", .{ tag_expr, props[0 .. props.len - 1], children.text }) catch "";
    }

    fn jsxParseElement(self: *Parser, src: []const u8, i: *usize) []const u8 {
        jsxSkipWs(src, i);
        if (i.* >= src.len or src[i.*] != '<') return "";
        i.* += 1; // <
        const factory = self.jsxFactoryExpr();
        // fragment?
        if (i.* < src.len and src[i.*] == '>') {
            i.* += 1; // >
            const children = self.jsxParseChildren(src, i);
            // consume closing </>
            if (i.* + 1 < src.len and src[i.*] == '<' and src[i.* + 1] == '/') {
                i.* += 2;
                while (i.* < src.len and src[i.*] != '>') i.* += 1;
                if (i.* < src.len) i.* += 1;
            }
            if (self.opts.jsx_automatic) {
                self.jsx_uses_fragment = true;
                return self.jsxAutomaticCall("_Fragment", "null", children);
            }
            const frag = self.jsxFragmentExpr();
            if (children.count == 0) return std.fmt.allocPrint(self.alloc, "{s}({s}, null)", .{ factory, frag }) catch "";
            return std.fmt.allocPrint(self.alloc, "{s}({s}, null, {s})", .{ factory, frag, children.text }) catch "";
        }
        const name = self.jsxReadName(src, i);
        const name_expr = self.jsxNameToExpr(name);
        // attrs
        const props = self.jsxParseAttrs(src, i);
        // self-closing?
        jsxSkipWs(src, i);
        var self_closing = false;
        if (i.* + 1 < src.len and src[i.*] == '/' and src[i.* + 1] == '>') {
            self_closing = true;
            i.* += 2;
        } else if (i.* < src.len and src[i.*] == '>') {
            i.* += 1;
        }
        if (self_closing) {
            if (self.opts.jsx_automatic) {
                return self.jsxAutomaticCall(name_expr, props, .{ .text = "", .count = 0 });
            }
            if (std.mem.eql(u8, props, "null")) {
                return std.fmt.allocPrint(self.alloc, "{s}({s}, null)", .{ factory, name_expr }) catch "";
            }
            return std.fmt.allocPrint(self.alloc, "{s}({s}, {s})", .{ factory, name_expr, props }) catch "";
        }
        const children = self.jsxParseChildren(src, i);
        // consume closing tag </name>
        jsxSkipWs(src, i);
        if (i.* < src.len and src[i.*] == '<') {
            i.* += 1;
            if (i.* < src.len and src[i.*] == '/') i.* += 1;
            while (i.* < src.len and (std.ascii.isAlphanumeric(src[i.*]) or src[i.*] == '.' or src[i.*] == '_' or src[i.*] == '$' or src[i.*] == '-')) i.* += 1;
            jsxSkipWs(src, i);
            if (i.* < src.len and src[i.*] == '>') i.* += 1;
        }
        if (self.opts.jsx_automatic) {
            return self.jsxAutomaticCall(name_expr, props, children);
        }
        if (children.count == 0) {
            if (std.mem.eql(u8, props, "null")) {
                return std.fmt.allocPrint(self.alloc, "{s}({s}, null)", .{ factory, name_expr }) catch "";
            }
            return std.fmt.allocPrint(self.alloc, "{s}({s}, {s})", .{ factory, name_expr, props }) catch "";
        }
        if (std.mem.eql(u8, props, "null")) {
            return std.fmt.allocPrint(self.alloc, "{s}({s}, null, {s})", .{ factory, name_expr, children.text }) catch "";
        }
        return std.fmt.allocPrint(self.alloc, "{s}({s}, {s}, {s})", .{ factory, name_expr, props, children.text }) catch "";
    }

    fn jsxParseAttrs(self: *Parser, src: []const u8, i: *usize) []const u8 {
        var first = true;
        // build object literal
        var has = false;
        var obj: std.ArrayListUnmanaged(u8) = .empty;
        obj.appendSlice(self.alloc, "{") catch {};
        while (true) {
            jsxSkipWs(src, i);
            if (i.* >= src.len) break;
            if (src[i.*] == '>' or src[i.*] == '/') break;
            if (src[i.*] == '{' and i.* + 1 < src.len and src[i.* + 1] == '.') {
                // spread {...expr}
                i.* += 1; // {
                // find matching }
                const start = i.*;
                var depth: u32 = 1;
                i.* += 1; // .
                // skip ...
                // expect ...
                // consume until matching }
                while (i.* < src.len and depth > 0) {
                    if (src[i.*] == '{') depth += 1;
                    if (src[i.*] == '}') depth -= 1;
                    if (depth > 0) i.* += 1;
                }
                // now i at }
                const expr_src = src[start..i.*];
                // expr_src includes {...} ? start was after { ; includes ...expr
                if (!first) obj.appendSlice(self.alloc, ", ") catch {};
                first = false;
                has = true;
                obj.appendSlice(self.alloc, "...") catch {};
                // expr_src currently "...expr"? we started after '{', so expr_src = "...expr"? Actually start after {, so includes "...expr". Need strip leading ...
                // expr_src starts with "..." already? We did i.*+=1 for {, then start=i (at .). So expr_src = "...expr"? The source has {...expr}; after { is "...expr". So expr_src = "...expr". Good.
                obj.appendSlice(self.alloc, self.jsxTransformNested(expr_src)) catch {};
                if (i.* < src.len) i.* += 1; // }
                continue;
            }
            // named attr
            const name = self.jsxReadName(src, i);
            if (name.len == 0) {
                i.* += 1;
                continue;
            }
            jsxSkipWs(src, i);
            if (i.* < src.len and src[i.*] == '=') {
                i.* += 1;
                jsxSkipWs(src, i);
                var val: []const u8 = "";
                if (i.* < src.len and src[i.*] == '"') {
                    // string
                    const q = src[i.*];
                    i.* += 1;
                    const vstart = i.*;
                    while (i.* < src.len and src[i.*] != q) i.* += 1;
                    const vraw = src[vstart..i.*];
                    if (i.* < src.len) i.* += 1; // closing quote
                    const escaped = self.jsxEscapeString(vraw) catch vraw;
                    val = std.fmt.allocPrint(self.alloc, "\"{s}\"", .{escaped}) catch "";
                } else if (i.* < src.len and src[i.*] == '{') {
                    i.* += 1;
                    const vstart = i.*;
                    var depth: u32 = 1;
                    while (i.* < src.len and depth > 0) {
                        if (src[i.*] == '{') depth += 1;
                        if (src[i.*] == '}') depth -= 1;
                        if (depth > 0) i.* += 1;
                    }
                    const expr_src = src[vstart..i.*];
                    val = self.jsxTransformNested(expr_src);
                    if (i.* < src.len) i.* += 1; // }
                } else {
                    val = "true";
                }
                if (!first) obj.appendSlice(self.alloc, ", ") catch {};
                first = false;
                has = true;
                // Hyphenated attributes (data-*, aria-*) must be quoted.
                if (jsxIsValidIdent(name)) {
                    obj.appendSlice(self.alloc, name) catch {};
                } else {
                    obj.appendSlice(self.alloc, "\"") catch {};
                    obj.appendSlice(self.alloc, name) catch {};
                    obj.appendSlice(self.alloc, "\"") catch {};
                }
                obj.appendSlice(self.alloc, ": ") catch {};
                obj.appendSlice(self.alloc, val) catch {};
            } else {
                // boolean attr (no value)
                if (!first) obj.appendSlice(self.alloc, ", ") catch {};
                first = false;
                has = true;
                obj.appendSlice(self.alloc, name) catch {};
                obj.appendSlice(self.alloc, ": true") catch {};
            }
        }
        obj.appendSlice(self.alloc, "}") catch {};
        if (!has) return "null";
        return obj.toOwnedSlice(self.alloc) catch "null";
    }

    const JsxChildren = struct { text: []const u8, count: usize };

    /// Transform JSX elements appearing inside a captured expression
    /// (children container, attribute value, spread): `{items.map(x =>
    /// <li/>)}` previously leaked the inner JSX into the output
    /// verbatim. String literals are skipped so `"<div>"` stays text.
    fn jsxTransformNested(self: *Parser, src: []const u8) []const u8 {
        const cleaned = self.jsxCleanExpr(src);
        var out = std.ArrayListUnmanaged(u8).empty;
        var seg_start: usize = 0;
        var j: usize = 0;
        while (j < cleaned.len) {
            const c = cleaned[j];
            if (c == '"' or c == '\'' or c == '`') {
                const q = c;
                j += 1;
                while (j < cleaned.len and cleaned[j] != q) {
                    if (cleaned[j] == '\\' and j + 1 < cleaned.len) j += 1;
                    j += 1;
                }
                if (j < cleaned.len) j += 1;
                continue;
            }
            if (c == '<' and j + 1 < cleaned.len and (std.ascii.isAlphabetic(cleaned[j + 1]) or cleaned[j + 1] == '>' or cleaned[j + 1] == '_')) {
                var k = j;
                const el = self.jsxParseElement(cleaned, &k);
                if (el.len > 0 and k > j) {
                    out.appendSlice(self.alloc, cleaned[seg_start..j]) catch {};
                    out.appendSlice(self.alloc, el) catch {};
                    seg_start = k;
                    j = k;
                    continue;
                }
            }
            j += 1;
        }
        out.appendSlice(self.alloc, cleaned[seg_start..]) catch {};
        return out.toOwnedSlice(self.alloc) catch cleaned;
    }

    /// Token-walk cleaner for captured JSX expressions (copied
    /// verbatim into JS output): drops postfix non-null `!`, `as` /
    /// `satisfies` casts with their type, and generic call type
    /// arguments `foo<T>(...)`. Mirrors the parser's skipType boundary
    /// rules on the raw token stream.
    fn jsxCleanExpr(self: *Parser, src: []const u8) []const u8 {
        var lx = lexer_mod.Lexer.init(src);
        var out = std.ArrayListUnmanaged(u8).empty;
        var seg_start: usize = 0;
        var prev_ends = false;
        var prev_kind: ?lexer_mod.TokenKind = null;
        var paren_depth: u32 = 0;
        while (true) {
            const tok = lx.next();
            if (tok.kind == .eof) break;
            if (tok.kind == .lparen) paren_depth += 1;
            if (tok.kind == .rparen and paren_depth > 0) paren_depth -= 1;
            // Arrow parameter/return annotations: `(c: T) =>`,
            // `(c?: T = d) =>`, `(c): R =>`. Drop `:` plus type when
            // the enclosing group (or the type itself at depth 0) is
            // followed by `=>` (optionally via a return-type colon).
            if (tok.kind == .colon and jsxColonStartsArrowAnnotation(&lx, paren_depth, prev_kind)) {
                out.appendSlice(self.alloc, src[seg_start..tok.span.start]) catch {};
                seg_start = jsxSkipTypeTokens(&lx, true);
                prev_ends = false;
                prev_kind = .colon;
                continue;
            }
            // `as` / `satisfies` cast after an operand: drop keyword + type.
            if ((tok.kind == .kw_as or tok.kind == .kw_satisfies) and prev_ends) {
                out.appendSlice(self.alloc, src[seg_start..tok.span.start]) catch {};
                const end = jsxSkipTypeTokens(&lx, false);
                seg_start = end;
                prev_ends = true;
                prev_kind = tok.kind;
                continue;
            }
            // Postfix non-null assertion.
            if (tok.kind == .bang and prev_ends) {
                out.appendSlice(self.alloc, src[seg_start..tok.span.start]) catch {};
                seg_start = tok.span.end;
                continue;
            }
            // Generic call/arrow type arguments after an operand
            // (or after `async` in `async <T>(...)`).
            if (tok.kind == .lt and (prev_ends or prev_kind == .kw_async)) {
                if (jsxLtStartsGenericArgs(&lx)) {
                    out.appendSlice(self.alloc, src[seg_start..tok.span.start]) catch {};
                    seg_start = jsxSkipTypeArgsTokens(&lx);
                    prev_ends = true;
                    prev_kind = tok.kind;
                    continue;
                }
            }
            prev_ends = jsxTokenEndsOperand(tok.kind);
            prev_kind = tok.kind;
        }
        out.appendSlice(self.alloc, src[seg_start..]) catch {};
        return out.toOwnedSlice(self.alloc) catch src;
    }

    fn jsxTokenEndsOperand(k: lexer_mod.TokenKind) bool {
        return switch (k) {
            .ident, .private_name, .number, .string, .template_no_sub, .template_tail, .regex, .rparen, .rbracket, .rbrace, .kw_this, .kw_super, .kw_true, .kw_false, .kw_null, .plus2, .minus2 => true,
            else => false,
        };
    }

    /// Clone-lexer lookahead: true when tokens from just after the `<`
    /// close at matching `>` immediately before `(`.
    fn jsxLtStartsGenericArgs(lx: *lexer_mod.Lexer) bool {
        var clone = lx.*;
        var depth: u32 = 1;
        var scanned: u32 = 0;
        while (scanned < 4096) : (scanned += 1) {
            switch (clone.next().kind) {
                .lt => depth += 1,
                .gt => {
                    depth -= 1;
                    if (depth == 0) return clone.next().kind == .lparen;
                },
                .gt2, .gt2_eq => {
                    depth -= @min(depth, 2);
                    if (depth == 0) return clone.next().kind == .lparen;
                },
                .gt3, .gt3_eq => {
                    depth -= @min(depth, 3);
                    if (depth == 0) return clone.next().kind == .lparen;
                },
                .eof => return false,
                else => {},
            }
        }
        return false;
    }

    /// Consume `<...>` type arguments (lexer is positioned just after
    /// `<`); returns the offset just past the closing `>`.
    fn jsxSkipTypeArgsTokens(lx: *lexer_mod.Lexer) usize {
        var depth: u32 = 1;
        var end: usize = 0;
        var scanned: u32 = 0;
        while (scanned < 8192) : (scanned += 1) {
            const t = lx.next();
            end = t.span.end;
            switch (t.kind) {
                .lt => depth += 1,
                .gt => {
                    depth -= 1;
                    if (depth == 0) break;
                },
                .gt2, .gt2_eq => {
                    depth -= @min(depth, 2);
                    if (depth == 0) break;
                },
                .gt3, .gt3_eq => {
                    depth -= @min(depth, 3);
                    if (depth == 0) break;
                },
                .eof => break,
                else => {},
            }
        }
        return end;
    }

    /// Consume a type on a raw token stream (mirrors skipType boundary
    /// rules); returns offset just past the last consumed token.
    fn jsxSkipTypeTokens(lx: *lexer_mod.Lexer, stop_at_final_arrow: bool) usize {
        var depth: u32 = 0;
        var expecting = true;
        var pending_cond = false;
        var asserts_mode = false;
        var prev_kind: ?lexer_mod.TokenKind = null;
        var end: usize = 0;
        var scanned: u32 = 0;
        const started_with_paren = lx.peek().kind == .lparen;
        var initial_paren_closed = false;
        while (scanned < 16384) : (scanned += 1) {
            const tok = lx.next();
            const k = tok.kind;
            if (k == .eof) break;
            defer prev_kind = k;
            if (k == .gt2 or k == .gt2_eq or k == .gt3 or k == .gt3_eq) {
                if (depth > 0) {
                    depth -= @min(depth, if (k == .gt2 or k == .gt2_eq) @as(u32, 2) else 3);
                    expecting = false;
                    end = tok.span.end;
                    if (depth == 0 and !jsxTypeContinues(lx)) break;
                    continue;
                }
                lx.peeked = tok;
                break;
            }
            if (k == .rparen or k == .gt or k == .rbrace or k == .rbracket) {
                if (depth > 0) {
                    depth -= 1;
                    expecting = false;
                    if (depth == 0 and k == .rparen and started_with_paren) initial_paren_closed = true;
                    end = tok.span.end;
                    if (depth == 0 and !jsxTypeContinues(lx)) break;
                    continue;
                }
                lx.peeked = tok;
                break;
            }
            if (depth == 0) {
                if (k == .comma or k == .eq or k == .semicolon) {
                    lx.peeked = tok;
                    break;
                }
                if (k == .colon and !pending_cond) {
                    lx.peeked = tok;
                    break;
                }
                if ((k == .kw_as or k == .kw_satisfies) and !expecting) {
                    lx.peeked = tok;
                    break;
                }
                if (k == .question) pending_cond = true;
                if (k == .arrow and prev_kind != .rparen) {
                    lx.peeked = tok;
                    break;
                }
                if (stop_at_final_arrow and k == .arrow and prev_kind == .rparen and initial_paren_closed) {
                    lx.peeked = tok;
                    break;
                }
                if (!expecting and k == .lbrace) {
                    lx.peeked = tok;
                    break;
                }
                if (!expecting and k == .ident and !asserts_mode) {
                    lx.peeked = tok;
                    break;
                }
                if (!expecting and (k == .number or k == .string or k == .template_no_sub or k == .template_head)) {
                    lx.peeked = tok;
                    break;
                }
            }
            if (k == .template_head) {
                depth += 1;
                expecting = true;
                end = tok.span.end;
                continue;
            }
            if (k == .template_middle) {
                expecting = true;
                end = tok.span.end;
                continue;
            }
            if (k == .template_tail) {
                if (depth > 0) {
                    depth -= 1;
                    expecting = false;
                    end = tok.span.end;
                    if (depth == 0 and !jsxTypeContinues(lx)) break;
                    continue;
                }
                lx.peeked = tok;
                break;
            }
            if (k == .template_no_sub) {
                expecting = false;
                end = tok.span.end;
                continue;
            }
            if (k == .lparen or k == .lt or k == .lbracket or k == .lbrace) {
                depth += 1;
                expecting = true;
                end = tok.span.end;
                continue;
            }
            if (k == .ident and expecting and std.mem.eql(u8, tok.raw, "asserts")) asserts_mode = true;
            if (k == .lbracket and !expecting and !pending_cond and jsxBracketFollowedByColon(lx)) {
                lx.peeked = tok;
                break;
            }
            expecting = Parser.typeTokenExpectsOperand(k);
            end = tok.span.end;
        }
        return end;
    }

    fn jsxTypeContinues(lx: *lexer_mod.Lexer) bool {
        const k = lx.peek().kind;
        if (Parser.isTypeContinuationKind(k)) return true;
        if (k != .lparen) return false;
        var clone = lx.*;
        _ = clone.next(); // consume peeked `(`
        var depth: u32 = 1;
        var scanned: u32 = 0;
        while (scanned < 4096) : (scanned += 1) {
            switch (clone.next().kind) {
                .lparen => depth += 1,
                .rparen => {
                    depth -= 1;
                    if (depth == 0) return clone.next().kind == .arrow;
                },
                .eof => return false,
                else => {},
            }
        }
        return false;
    }

    /// Lookahead from just after a `:` in a JSX expression: true when
    /// skipping the type lands before `=>` — directly (return type at
    /// depth 0) or after the enclosing paren group closes (parameter
    /// annotation). Clone-based; does not disturb the real lexer.
    fn jsxColonStartsArrowAnnotation(lx: *lexer_mod.Lexer, paren_depth: u32, prev_kind: ?lexer_mod.TokenKind) bool {
        var clone = lx.*;
        _ = jsxSkipTypeTokens(&clone, true);
        // Return-type colon: `(params): R => ...` — prev token is `)`.
        if (prev_kind == .rparen or paren_depth == 0) {
            return clone.next().kind == .arrow;
        }
        var rel: u32 = 0;
        var scanned: u32 = 0;
        while (scanned < 8192) : (scanned += 1) {
            switch (clone.next().kind) {
                .lparen => rel += 1,
                .rparen => {
                    if (rel == 0) {
                        const n = clone.next().kind;
                        return n == .arrow or n == .colon;
                    }
                    rel -= 1;
                },
                .eof => return false,
                else => {},
            }
        }
        return false;
    }

    fn jsxBracketFollowedByColon(lx: *lexer_mod.Lexer) bool {
        var clone = lx.*;
        var depth: u32 = 1;
        var scanned: u32 = 0;
        while (scanned < 4096) : (scanned += 1) {
            switch (clone.next().kind) {
                .lbracket => depth += 1,
                .rbracket => {
                    depth -= 1;
                    if (depth == 0) return clone.next().kind == .colon;
                },
                .eof => return false,
                else => {},
            }
        }
        return false;
    }

    fn jsxParseChildren(self: *Parser, src: []const u8, i: *usize) JsxChildren {
        var children: std.ArrayListUnmanaged([]const u8) = .empty;
        while (i.* < src.len) {
            jsxSkipWs(src, i);
            if (i.* >= src.len) break;
            // closing tag?
            if (src[i.*] == '<' and i.* + 1 < src.len and src[i.* + 1] == '/') break;
            // child
            if (src[i.*] == '<') {
                const child = self.jsxParseElement(src, i);
                children.append(self.alloc, child) catch {};
                continue;
            }
            if (src[i.*] == '{') {
                i.* += 1;
                const start = i.*;
                var depth: u32 = 1;
                while (i.* < src.len and depth > 0) {
                    if (src[i.*] == '{') depth += 1;
                    if (src[i.*] == '}') depth -= 1;
                    if (depth > 0) i.* += 1;
                }
                const expr_src = src[start..i.*];
                if (i.* < src.len) i.* += 1; // }
                children.append(self.alloc, self.jsxTransformNested(expr_src)) catch {};
                continue;
            }
            // text
            const start = i.*;
            while (i.* < src.len) {
                const c = src[i.*];
                if (c == '<' or c == '{') break;
                i.* += 1;
            }
            if (i.* > start) {
                const text = src[start..i.*];
                // trim
                const trimmed = std.mem.trim(u8, text, " \t\n\r");
                if (trimmed.len > 0) {
                    const escaped = self.jsxEscapeString(trimmed) catch trimmed;
                    const lit = std.fmt.allocPrint(self.alloc, "\"{s}\"", .{escaped}) catch "";
                    children.append(self.alloc, lit) catch {};
                }
            }
        }
        // join
        var buf: std.ArrayListUnmanaged(u8) = .empty;
        for (children.items, 0..) |c, idx| {
            if (idx > 0) buf.appendSlice(self.alloc, ", ") catch {};
            buf.appendSlice(self.alloc, c) catch {};
        }
        return .{ .text = buf.toOwnedSlice(self.alloc) catch "", .count = children.items.len };
    }

    fn jsxEscapeString(self: *Parser, s: []const u8) ![]const u8 {
        var out: std.ArrayListUnmanaged(u8) = .empty;
        try out.ensureTotalCapacity(self.alloc, s.len);
        for (s) |c| switch (c) {
            '\\' => try out.appendSlice(self.alloc, "\\\\"),
            '"' => try out.appendSlice(self.alloc, "\\\""),
            '\n' => try out.appendSlice(self.alloc, "\\n"),
            '\r' => try out.appendSlice(self.alloc, "\\r"),
            '\t' => try out.appendSlice(self.alloc, "\\t"),
            else => try out.append(self.alloc, c),
        };
        return out.toOwnedSlice(self.alloc);
    }

    fn jsxIsValidIdent(name: []const u8) bool {
        if (name.len == 0) return false;
        if (!(std.ascii.isAlphabetic(name[0]) or name[0] == '_' or name[0] == '$')) return false;
        for (name[1..]) |c| {
            if (!(std.ascii.isAlphanumeric(c) or c == '_' or c == '$')) return false;
        }
        return true;
    }

    fn infixPrec(kind: lexer_mod.TokenKind) u8 {
        return switch (kind) {
            .eq2, .bang_eq, .eq3, .bang_eq2 => 10,
            .lt, .lt_eq, .gt, .gt_eq, .kw_in, .kw_instanceof => 11,
            .lt2, .gt2, .gt3 => 12,
            .plus, .minus => 13,
            .star, .slash, .percent => 14,
            .star2 => 15,
            .amp => 9,
            .caret => 8,
            .pipe => 7,
            .amp2 => 6,
            .pipe2 => 5,
            .question2 => 5,
            .dot, .lbracket, .lparen, .question_dot => 19,
            .arrow => 0,
            .comma => 1,
            else => 0,
        };
    }
    fn isAssignOp(k: lexer_mod.TokenKind) bool {
        return k == .eq or k == .plus_eq or k == .minus_eq or k == .star_eq or k == .slash_eq or k == .percent_eq or k == .amp_eq or k == .pipe_eq or k == .caret_eq or k == .lt2_eq or k == .gt2_eq or k == .gt3_eq or k == .star2_eq or k == .question2_eq or k == .amp2_eq or k == .pipe2_eq;
    }
    fn toAssignOp(k: lexer_mod.TokenKind) @import("ast").AssignOp {
        return switch (k) {
            .eq => .eq,
            .plus_eq => .plus_eq,
            .minus_eq => .minus_eq,
            .star_eq => .star_eq,
            .slash_eq => .slash_eq,
            .percent_eq => .percent_eq,
            .amp_eq => .amp_eq,
            .pipe_eq => .pipe_eq,
            .caret_eq => .caret_eq,
            .lt2_eq => .lt2_eq,
            .gt2_eq => .gt2_eq,
            .gt3_eq => .gt3_eq,
            .star2_eq => .star2_eq,
            .question2_eq => .question2_eq,
            .amp2_eq => .amp2_eq,
            .pipe2_eq => .pipe2_eq,
            else => .eq,
        };
    }
    fn toBinOp(k: lexer_mod.TokenKind) @import("ast").BinOp {
        return switch (k) {
            .eq2 => .eq2,
            .eq3 => .eq3,
            .bang_eq => .neq,
            .bang_eq2 => .neq2,
            .lt => .lt,
            .lt_eq => .lte,
            .gt => .gt,
            .gt_eq => .gte,
            .plus => .plus,
            .minus => .minus,
            .star => .star,
            .slash => .slash,
            .percent => .percent,
            .star2 => .star2,
            .amp => .amp,
            .pipe => .pipe,
            .caret => .caret,
            .amp2 => .amp2,
            .pipe2 => .pipe2,
            .question2 => .question2,
            .lt2 => .lt2,
            .gt2 => .gt2,
            .gt3 => .gt3,
            .kw_in => .in,
            .kw_instanceof => .instanceof,
            .comma => .comma,
            else => .plus,
        };
    }
    fn toUnaryOp(k: lexer_mod.TokenKind) @import("ast").UnaryOp {
        return switch (k) {
            .plus => .plus,
            .minus => .minus,
            .bang => .bang,
            .tilde => .tilde,
            .kw_typeof => .typeof,
            .kw_void => .void,
            .kw_delete => .delete,
            else => .plus,
        };
    }
    fn isPropertyNameKind(k: lexer_mod.TokenKind) bool {
        // Any keyword (including contextual ones like get/set/catch/type) is a
        // valid property name after `.` in JS/TS.
        return k == .ident or k == .private_name or keywordName(k).len > 0;
    }

    fn isBindingNameKind(k: lexer_mod.TokenKind) bool {
        // Contextual keywords that are valid binding/function names in
        // JS/TS (`let get`, `function set()`) even though the lexer does
        // not tokenize them as .ident. Reserved words stay excluded.
        if (k == .ident) return true;
        return switch (k) {
            .kw_get, .kw_set, .kw_async, .kw_await, .kw_yield, .kw_let, .kw_type, .kw_interface, .kw_namespace, .kw_declare, .kw_abstract, .kw_override, .kw_implements, .kw_readonly, .kw_satisfies, .kw_keyof, .kw_infer, .kw_never, .kw_unknown, .kw_is, .kw_module, .kw_accessor, .kw_from, .kw_as, .kw_of, .kw_static => true,
            else => false,
        };
    }

    fn keywordName(k: lexer_mod.TokenKind) []const u8 {
        // minimal
        return switch (k) {
            .kw_var => "var",
            .kw_let => "let",
            .kw_const => "const",
            .kw_function => "function",
            .kw_return => "return",
            .kw_if => "if",
            .kw_else => "else",
            .kw_for => "for",
            .kw_while => "while",
            .kw_do => "do",
            .kw_break => "break",
            .kw_continue => "continue",
            .kw_switch => "switch",
            .kw_case => "case",
            .kw_default => "default",
            .kw_throw => "throw",
            .kw_try => "try",
            .kw_catch => "catch",
            .kw_finally => "finally",
            .kw_new => "new",
            .kw_delete => "delete",
            .kw_typeof => "typeof",
            .kw_instanceof => "instanceof",
            .kw_void => "void",
            .kw_in => "in",
            .kw_of => "of",
            .kw_class => "class",
            .kw_extends => "extends",
            .kw_super => "super",
            .kw_this => "this",
            .kw_import => "import",
            .kw_export => "export",
            .kw_from => "from",
            .kw_as => "as",
            .kw_async => "async",
            .kw_await => "await",
            .kw_yield => "yield",
            .kw_static => "static",
            .kw_get => "get",
            .kw_set => "set",
            .kw_true => "true",
            .kw_false => "false",
            .kw_null => "null",
            .kw_with => "with",
            .kw_debugger => "debugger",
            .kw_type => "type",
            .kw_interface => "interface",
            .kw_namespace => "namespace",
            .kw_declare => "declare",
            .kw_abstract => "abstract",
            .kw_override => "override",
            .kw_implements => "implements",
            .kw_readonly => "readonly",
            .kw_satisfies => "satisfies",
            .kw_keyof => "keyof",
            .kw_infer => "infer",
            .kw_never => "never",
            .kw_unknown => "unknown",
            .kw_is => "is",
            .kw_enum => "enum",
            .kw_module => "module",
            .kw_using => "using",
            .kw_accessor => "accessor",
            else => "",
        };
    }
};

fn expr_span(arena: *@import("ast").Arena, id: @import("ast").NodeId) @import("ast").Span {
    return arena.get(id).span();
}
fn left_span(arena: *@import("ast").Arena, id: @import("ast").NodeId) @import("ast").Span {
    return expr_span(arena, id);
}
