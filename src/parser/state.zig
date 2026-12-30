const std = @import("std");
const _ast = @import("ast");
const lexer_mod = @import("lexer");
const diagnostics = @import("diagnostics");
const ops = @import("./ops.zig");
const jsx_helpers = @import("./jsx.zig");
const statements = @import("./stmt.zig");
const expressions = @import("./exp.zig");
const declarations = @import("./decl.zig");
const ts_types = @import("./types.zig");

pub const ast = @import("ast");

pub const SourceType = @import("ast").SourceType;

pub const ParseOptions = struct {
    typescript: bool = true,
    jsx: bool = false,
    decorators: bool = false,
    source_type: SourceType = .module,
    check: bool = false,
    is_strict: bool = false,
    jsx_factory: []const u8 = "React.createElement",
    jsx_fragment: []const u8 = "React.Fragment",
    jsx_automatic: bool = false,
    jsx_dev: bool = false,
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
    step_budget: usize = 0,
    step_budget_exceeded: bool = false,
    budget_error_reported: bool = false,
    parse_error_count: u32 = 0,
    jsx_uses_jsx: bool = false,
    jsx_uses_jsxs: bool = false,
    jsx_uses_jsxdev: bool = false,
    jsx_uses_fragment: bool = false,
    jsx_uses_create_element: bool = false,
    await_ctx: bool = false,
    in_async_fn: bool = false,
    gen_ctx: bool = false,
    saw_decorators: bool = false,
    /// Start of the branch between `?` and `:`, where `(a) : T => b` is only an arrow
    /// function if another `:` follows its body.
    cond_true_start: u32 = std.math.maxInt(u32),
    failed_cond_arrows: std.AutoHashMapUnmanaged(u32, void) = .empty,
    no_gt_until: u32 = 0,
    in_declare: bool = false,
    decorator_stop_at_computed: bool = false,
    in_decorator: bool = false,
    no_in_operator: bool = false,
    saw_imports: bool = false,
    saw_module_specifier: bool = false,
    last_paren_expr: u32 = std.math.maxInt(u32),
    prev_end: u32 = 0,
    lines: lexer_mod.token.LazyLineIndex = .{},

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
            .step_budget = src.len *| 16 +| 8192,
        };
        p.cur = p.lx.next();
        p.await_ctx = opts.source_type == .module;
        return p;
    }

    pub fn A() type {
        return @import("ast");
    }

    pub fn peek(self: *Parser) lexer_mod.TokenKind {
        return self.cur.kind;
    }
    pub const SavedFunctionCtx = struct { await_ctx: bool, in_async_fn: bool, gen_ctx: bool };
    pub fn enterFunctionCtx(self: *Parser, is_async: bool, is_generator: bool) SavedFunctionCtx {
        const saved = SavedFunctionCtx{ .await_ctx = self.await_ctx, .in_async_fn = self.in_async_fn, .gen_ctx = self.gen_ctx };
        self.await_ctx = is_async;
        self.in_async_fn = is_async;
        self.gen_ctx = is_generator;
        return saved;
    }
    pub fn restoreFunctionCtx(self: *Parser, saved: SavedFunctionCtx) void {
        self.await_ctx = saved.await_ctx;
        self.in_async_fn = saved.in_async_fn;
        self.gen_ctx = saved.gen_ctx;
    }
    pub fn pushFnDecl(self: *Parser, v: @import("ast").FnDecl) !@import("ast").NodeId {
        const p = try self.alloc.create(@import("ast").FnDecl);
        p.* = v;
        return self.arena.push(.{ .fn_decl = p });
    }
    pub fn pushFnExpr(self: *Parser, v: @import("ast").FnExpr) !@import("ast").NodeId {
        const p = try self.alloc.create(@import("ast").FnExpr);
        p.* = v;
        return self.arena.push(.{ .fn_expr = p });
    }
    pub fn pushArrowFn(self: *Parser, v: @import("ast").ArrowFn) !@import("ast").NodeId {
        const p = try self.alloc.create(@import("ast").ArrowFn);
        p.* = v;
        return self.arena.push(.{ .arrow_fn = p });
    }
    pub fn pushClassDecl(self: *Parser, v: @import("ast").ClassDecl) !@import("ast").NodeId {
        const p = try self.alloc.create(@import("ast").ClassDecl);
        p.* = v;
        return self.arena.push(.{ .class_decl = p });
    }
    pub fn pushClassExpr(self: *Parser, v: @import("ast").ClassExpr) !@import("ast").NodeId {
        const p = try self.alloc.create(@import("ast").ClassExpr);
        p.* = v;
        return self.arena.push(.{ .class_expr = p });
    }
    pub fn yieldIsOperator(self: *Parser) bool {
        return switch (self.lx.peek().kind) {
            .ident, .number, .string, .regex, .lbrace, .bang, .tilde, .plus, .minus, .plus2, .minus2, .kw_get, .kw_set, .kw_async, .kw_await, .kw_yield, .kw_this, .kw_super, .kw_null, .kw_true, .kw_false, .kw_function, .kw_class, .kw_new, .kw_delete, .kw_typeof, .kw_void, .kw_import, .kw_static, .kw_type, .kw_interface, .kw_namespace, .kw_declare, .kw_abstract, .kw_override, .kw_implements, .kw_readonly, .kw_satisfies, .kw_keyof, .kw_infer, .kw_never, .kw_unknown, .kw_is, .kw_module, .kw_accessor, .kw_from, .kw_as, .kw_of, .kw_using => true,
            else => self.gen_ctx,
        };
    }
    pub fn awaitIsOperator(self: *Parser) bool {
        if (!self.await_ctx) return false;
        return switch (self.lx.peek().kind) {
            .lparen, .lbracket, .dot, .question_dot, .template_no_sub, .template_head => self.await_ctx,
            .ident, .number, .string, .regex, .lbrace, .bang, .tilde, .plus, .minus, .plus2, .minus2, .kw_get, .kw_set, .kw_async, .kw_await, .kw_yield, .kw_this, .kw_super, .kw_null, .kw_true, .kw_false, .kw_function, .kw_class, .kw_new, .kw_delete, .kw_typeof, .kw_void, .kw_import, .kw_static, .kw_type, .kw_interface, .kw_namespace, .kw_declare, .kw_abstract, .kw_override, .kw_implements, .kw_readonly, .kw_satisfies, .kw_keyof, .kw_infer, .kw_never, .kw_unknown, .kw_is, .kw_module, .kw_accessor, .kw_from, .kw_as, .kw_of, .kw_using => true,
            else => false,
        };
    }
    pub fn stringValue(self: *Parser, raw: []const u8) ![]const u8 {
        return lexer_mod.token.decodeStringValue(self.alloc, raw);
    }
    pub fn advance(self: *Parser) void {
        if (self.step_budget > 0) {
            self.step_budget -= 1;
        } else {
            self.step_budget_exceeded = true;
            self.cur.kind = .eof;
            return;
        }
        self.prev_end = self.cur.span.end;
        self.cur = self.lx.next();
    }

    pub const Snapshot = struct { parser: Parser, diag_count: usize, node_count: usize };
    pub fn snapshot(self: *Parser) Snapshot {
        return .{ .parser = self.*, .diag_count = self.diags.items.items.len, .node_count = self.arena.nodes.items.len };
    }
    /// Undoes everything parsed since `saved`. Steps stay spent, so repeated attempts are bounded.
    pub fn rewind(self: *Parser, saved: Snapshot) void {
        const step_budget = self.step_budget;
        const step_budget_exceeded = self.step_budget_exceeded;
        const failed_cond_arrows = self.failed_cond_arrows;
        const no_gt_until = self.no_gt_until;
        self.* = saved.parser;
        self.step_budget = step_budget;
        self.step_budget_exceeded = step_budget_exceeded;
        self.failed_cond_arrows = failed_cond_arrows;
        self.no_gt_until = no_gt_until;
        self.diags.items.shrinkRetainingCapacity(saved.diag_count);
        self.arena.nodes.shrinkRetainingCapacity(saved.node_count);
    }

    pub fn eatSemicolonOrASI(self: *Parser) !void {
        if (self.eat(.semicolon)) return;
        if (self.cur.kind == .eof or self.cur.kind == .rbrace) return;
        if (lexer_mod.token.hasNewlineBetween(self.lx.src, self.prev_end, self.cur.span.start)) return;
        return self.reportError(self.cur.span, "Expected ';'");
    }
    pub fn eat(self: *Parser, k: lexer_mod.TokenKind) bool {
        if (self.cur.kind == k) {
            self.advance();
            return true;
        }
        return false;
    }
    pub fn expect(self: *Parser, k: lexer_mod.TokenKind) !void {
        if (self.cur.kind != k) return error.ParseError;
        self.advance();
    }

    const MAX_EXPR_DEPTH: u32 = 1024;
    const MAX_STMT_DEPTH: u32 = 512;

    pub fn lineCol(self: *Parser, offset: u32) lexer_mod.token.LineCol {
        return self.lines.lookup(self.alloc, self.src, offset);
    }

    pub fn reportError(self: *Parser, span: @import("ast").Span, message: []const u8) error{ParseError} {
        const lc = self.lineCol(span.start);
        self.diags.add(self.alloc, .{
            .severity = .err,
            .message = message,
            .filename = self.filename,
            .line = lc.line,
            .col = lc.col,
            .source_line = diagnostics.sourceLineAt(self.src, span.start),
            .len = span.len(),
        }) catch {};
        return error.ParseError;
    }

    pub fn depthError(self: *Parser) void {
        if (self.depth_error_reported) return;
        self.depth_error_reported = true;
        const lc = self.lineCol(self.cur.span.start);
        self.diags.add(self.alloc, .{
            .severity = .err,
            .message = "maximum nesting depth exceeded",
            .filename = self.filename,
            .line = lc.line,
            .col = lc.col,
            .source_line = diagnostics.sourceLineAt(self.src, self.cur.span.start),
            .len = 1,
        }) catch {};
    }

    pub fn budgetError(self: *Parser) void {
        self.step_budget_exceeded = true;
        if (self.budget_error_reported) return;
        self.budget_error_reported = true;
        const lc = self.lineCol(self.cur.span.start);
        self.diags.add(self.alloc, .{
            .severity = .err,
            .message = "parser step budget exceeded",
            .filename = self.filename,
            .line = lc.line,
            .col = lc.col,
            .source_line = diagnostics.sourceLineAt(self.src, self.cur.span.start),
            .len = 1,
        }) catch {};
    }

    pub inline fn consumeStep(self: *Parser) !void {
        if (self.step_budget == 0) {
            self.budgetError();
            return error.ParseError;
        }
        self.step_budget -= 1;
    }

    pub inline fn enterExpr(self: *Parser) !void {
        try self.consumeStep();
        if (self.expr_depth >= MAX_EXPR_DEPTH) {
            self.depthError();
            return error.ParseError;
        }
        self.expr_depth += 1;
    }
    pub inline fn leaveExpr(self: *Parser) void {
        self.expr_depth -= 1;
    }
    pub inline fn enterStmt(self: *Parser) !void {
        try self.consumeStep();
        if (self.stmt_depth >= MAX_STMT_DEPTH) {
            self.depthError();
            return error.ParseError;
        }
        self.stmt_depth += 1;
    }
    pub inline fn leaveStmt(self: *Parser) void {
        self.stmt_depth -= 1;
    }

    pub fn parseProgram(self: *Parser) anyerror!@import("ast").NodeId {
        var body: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
        while (self.cur.kind != .eof and !self.step_budget_exceeded) {
            const stmt = self.parseStatement() catch |err| {
                if (err == error.OutOfMemory) return err;
                if (self.parse_error_count < 50) {
                    self.parse_error_count += 1;
                    const lc = self.lineCol(self.cur.span.start);
                    self.diags.add(self.alloc, .{
                        .severity = .err,
                        .message = "parse error",
                        .filename = self.filename,
                        .line = lc.line,
                        .col = lc.col,
                        .source_line = diagnostics.sourceLineAt(self.src, self.cur.span.start),
                        .len = @max(self.cur.span.len(), 1),
                    }) catch {};
                }
                self.recover();
                continue;
            };
            try body.append(self.alloc, stmt);
        }
        if (self.step_budget_exceeded) self.budgetError();
        if (self.opts.jsx_automatic) try self.insertJsxRuntimeImports(&body);
        const span = @import("ast").Span{ .start = 0, .end = @intCast(self.src.len) };
        const program_id = try self.arena.pushProgram(.{ .body = try body.toOwnedSlice(self.alloc), .source_type = self.opts.source_type, .span = span });
        if (!self.opts.typescript and self.parse_error_count == 0) {
            if (@import("./early_errors.zig").checkProgram(self.arena, self.alloc, program_id)) |ee| {
                self.parse_error_count += 1;
                const lc = self.lineCol(ee.span.start);
                self.diags.add(self.alloc, .{
                    .severity = .err,
                    .message = ee.message,
                    .filename = self.filename,
                    .line = lc.line,
                    .col = lc.col,
                    .source_line = diagnostics.sourceLineAt(self.src, ee.span.start),
                    .len = @max(ee.span.len(), 1),
                }) catch {};
            }
        }
        return program_id;
    }

    pub fn recover(self: *Parser) void {
        var depth: u32 = 0;
        while (self.cur.kind != .eof and self.step_budget > 0) {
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

    pub const parseStatement = statements.parseStatement;
    pub const parseStatementInner = statements.parseStatementInner;
    pub const parseVarDecl = statements.parseVarDecl;
    pub const parseVarDeclCore = statements.parseVarDeclCore;
    pub const parseBindingPattern = statements.parseBindingPattern;
    pub const parseObjectBindingPattern = statements.parseObjectBindingPattern;
    pub const parseArrayBindingPattern = statements.parseArrayBindingPattern;
    pub const expressionToBindingPattern = statements.expressionToBindingPattern;
    pub const ParsedImportAttributes = statements.ParsedImportAttributes;
    pub const parseImportAttributes = statements.parseImportAttributes;
    pub const parseImportDecl = statements.parseImportDecl;
    pub const parseImportNamedList = statements.parseImportNamedList;
    pub const parseBlock = statements.parseBlock;
    pub const parseIfStmt = statements.parseIfStmt;
    pub const parseForStmt = statements.parseForStmt;
    pub const parseWhileStmt = statements.parseWhileStmt;
    pub const parseDoWhileStmt = statements.parseDoWhileStmt;
    pub const parseTryStmt = statements.parseTryStmt;
    pub const parseSwitchStmt = statements.parseSwitchStmt;

    pub const parseExpr = expressions.parseExpr;
    pub const parseAssign = expressions.parseAssign;
    pub const parseAssignInner = expressions.parseAssignInner;
    pub const parseCond = expressions.parseCond;
    pub const parseCondInner = expressions.parseCondInner;
    pub const parseBinary = expressions.parseBinary;
    pub const parseBinaryInner = expressions.parseBinaryInner;
    pub const parseUnary = expressions.parseUnary;
    pub const parseUnaryInner = expressions.parseUnaryInner;
    pub const parsePostfix = expressions.parsePostfix;
    pub const parseArguments = expressions.parseArguments;
    pub const parsePrimary = expressions.parsePrimary;
    pub const parenFollowedByArrow = expressions.parenFollowedByArrow;
    pub const isArrowParamModifier = expressions.isArrowParamModifier;
    pub const parseParenExprOrArrow = expressions.parseParenExprOrArrow;
    pub const finishParenArrow = expressions.finishParenArrow;
    pub const parseIdentExpr = expressions.parseIdentExpr;
    pub const parseObjectExpr = expressions.parseObjectExpr;
    pub const nextCanStartObjectMemberName = expressions.nextCanStartObjectMemberName;
    pub const parsePropKey = expressions.parsePropKey;
    pub const parseTemplateLiteral = expressions.parseTemplateLiteral;
    pub const parseArrowBody = expressions.parseArrowBody;

    pub const parseFnDeclStmt = declarations.parseFnDeclStmt;
    pub const parseFunctionExpression = declarations.parseFunctionExpression;
    pub const parseClassDeclStmt = declarations.parseClassDeclStmt;
    pub const bracketFollowedByMemberEnd = declarations.bracketFollowedByMemberEnd;
    pub const parseDecoratorList = declarations.parseDecoratorList;
    pub const peekIsIndexSignature = declarations.peekIsIndexSignature;
    pub const eatTypeArgs = ts_types.eatTypeArgs;
    pub const parseClassDeclStmtWithDecorators = declarations.parseClassDeclStmtWithDecorators;
    pub const FnParams = declarations.FnParams;
    pub const parseFnParams = declarations.parseFnParams;
    pub const parseClassBody = declarations.parseClassBody;
    pub const nextCanStartMemberName = declarations.nextCanStartMemberName;
    pub const parseEnumDeclStmt = declarations.parseEnumDeclStmt;
    pub const parseNamespaceDeclStmt = declarations.parseNamespaceDeclStmt;

    pub const skipToSemicolonOrBrace = ts_types.skipToSemicolonOrBrace;
    pub const skipBalancedBlock = ts_types.skipBalancedBlock;
    pub const skipTsConstruct = ts_types.skipTsConstruct;
    pub const skipBalanced = ts_types.skipBalanced;
    pub const skipTypeParams = ts_types.skipTypeParams;
    pub const parseTsType = ts_types.parseTsType;
    pub const skipType = ts_types.skipType;
    pub const readSlashAsDivision = ts_types.readSlashAsDivision;

    pub const jsxEnabled = jsx_helpers.jsxEnabled;
    pub const peekNextIsJsxTag = jsx_helpers.peekNextIsJsxTag;
    pub const insertJsxRuntimeImports = jsx_helpers.insertJsxRuntimeImports;
    pub const hasKeyAfterSpread = jsx_helpers.hasKeyAfterSpread;
    pub const jsxReadName = jsx_helpers.jsxReadName;
    pub const jsxDottedExprToNode = jsx_helpers.jsxDottedExprToNode;
    pub const jsxNameToNode = jsx_helpers.jsxNameToNode;
    pub const jsxFactoryExpr = jsx_helpers.jsxFactoryExpr;
    pub const jsxFragmentExpr = jsx_helpers.jsxFragmentExpr;
    pub const jsxParseBraces = jsx_helpers.jsxParseBraces;
    pub const jsxBuildCallNode = jsx_helpers.jsxBuildCallNode;
    pub const jsxParseElementNode = jsx_helpers.jsxParseElementNode;
    pub const jsxParseAttrsNodes = jsx_helpers.jsxParseAttrsNodes;
    pub const jsxParseChildrenNodes = jsx_helpers.jsxParseChildrenNodes;
    pub const jsxSkipWs = jsx_helpers.skipWs;
    pub const jsxIsValidIdent = jsx_helpers.isValidIdent;

    pub fn jsxEscapeString(self: *Parser, s: []const u8) ![]const u8 {
        return jsx_helpers.escapeString(self.alloc, s);
    }

    pub const isParamNameStartKind = ops.isParamNameStartKind;
    pub const accessibilityFromName = ops.accessibilityFromName;
    pub const infixPrec = ops.infixPrec;
    pub const isAssignOp = ops.isAssignOp;
    pub const toAssignOp = ops.toAssignOp;
    pub const toBinOp = ops.toBinOp;
    pub const toUnaryOp = ops.toUnaryOp;
    pub const isPropertyNameKind = ops.isPropertyNameKind;
    pub const isBindingNameKind = ops.isBindingNameKind;
    pub const keywordName = ops.keywordName;
};
