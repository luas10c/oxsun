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
pub fn parseExpr(self: *Parser) anyerror!@import("ast").NodeId {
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

pub fn parseAssign(self: *Parser) anyerror!@import("ast").NodeId {
    try self.enterExpr();
    defer self.leaveExpr();
    return self.parseAssignInner();
}

pub fn parseAssignInner(self: *Parser) anyerror!@import("ast").NodeId {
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
    if (ops.isAssignOp(self.cur.kind)) {
        const op = self.cur.kind;
        self.advance();
        const right = try self.parseAssign();
        const sp = left_span(self.arena, left);
        return try self.arena.push(.{ .assign_expr = .{ .left = left, .op = ops.toAssignOp(op), .right = right, .span = sp } });
    }
    return left;
}
pub fn parseCond(self: *Parser, min_prec: u8) anyerror!@import("ast").NodeId {
    try self.enterExpr();
    defer self.leaveExpr();
    return self.parseCondInner(min_prec);
}

pub fn parseCondInner(self: *Parser, min_prec: u8) anyerror!@import("ast").NodeId {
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
pub fn parseBinary(self: *Parser, min_prec: u8) anyerror!@import("ast").NodeId {
    try self.enterExpr();
    defer self.leaveExpr();
    return self.parseBinaryInner(min_prec);
}

pub fn parseBinaryInner(self: *Parser, min_prec: u8) anyerror!@import("ast").NodeId {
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
        const prec = ops.infixPrec(self.cur.kind);
        if (prec == 0 or prec < min_prec) break;
        const op = self.cur.kind;
        self.advance();
        const next_min: u8 = if (op == .star2) prec else prec + 1;
        const right = try self.parseBinary(next_min);
        const sp = expr_span(self.arena, left);
        left = try self.arena.push(.{ .binary_expr = .{ .op = ops.toBinOp(op), .left = left, .right = right, .span = sp } });
    }
    return left;
}
pub fn parseUnary(self: *Parser) anyerror!@import("ast").NodeId {
    try self.enterExpr();
    defer self.leaveExpr();
    return self.parseUnaryInner();
}

pub fn parseUnaryInner(self: *Parser) anyerror!@import("ast").NodeId {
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
        return try self.arena.push(.{ .unary_expr = .{ .op = ops.toUnaryOp(op), .prefix = true, .argument = arg, .span = sp } });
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
pub fn parsePostfix(self: *Parser) anyerror!@import("ast").NodeId {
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
            if (ops.isPropertyNameKind(self.cur.kind)) {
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
pub fn parseArguments(self: *Parser) anyerror![]@import("ast").Argument {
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

pub fn parsePrimary(self: *Parser) anyerror!@import("ast").NodeId {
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
            if (ops.isBindingNameKind(self.cur.kind) and self.cur.kind != .kw_implements) id = try self.parseIdentExpr();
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
                    const before = self.cur.span.start;
                    _ = try self.parseTsType();
                    if (self.cur.kind == .comma) {
                        self.advance();
                    } else if (self.cur.span.start == before) {
                        return error.ParseError;
                    }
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
            while (self.cur.kind == .dot or self.cur.kind == .question_dot or self.cur.kind == .lbracket) {
                if (self.cur.kind == .lbracket) {
                    self.advance(); // [
                    const prop = try self.parseExpr();
                    try self.expect(.rbracket);
                    const sp = expr_span(self.arena, callee);
                    callee = try self.arena.push(.{ .member_expr = .{ .object = callee, .prop = prop, .computed = true, .optional = false, .span = sp } });
                } else {
                    const optional = self.cur.kind == .question_dot;
                    self.advance();
                    const prop = try self.parseIdentExpr();
                    const sp = expr_span(self.arena, callee);
                    callee = try self.arena.push(.{ .member_expr = .{ .object = callee, .prop = prop, .computed = false, .optional = optional, .span = sp } });
                }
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
                return try self.transformJsxToAst(raw, sp0);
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
pub fn parenFollowedByArrow(self: *Parser) bool {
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

pub fn isArrowParamModifier(self: *Parser) bool {
    const is_mod = self.cur.kind == .kw_readonly or self.cur.kind == .kw_override or
        (self.cur.kind == .ident and (std.mem.eql(u8, self.cur.raw, "public") or std.mem.eql(u8, self.cur.raw, "private") or std.mem.eql(u8, self.cur.raw, "protected")));
    return is_mod and ops.isParamNameStartKind(self.lx.peek().kind);
}

pub fn parseParenExprOrArrow(self: *Parser, is_async: bool, sp0: @import("ast").Span) anyerror!@import("ast").NodeId {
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
        _ = jsx_helpers.skipTypeTokens(&clone, true);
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

pub fn parseIdentExpr(self: *Parser) anyerror!@import("ast").NodeId {
    const raw = self.cur.raw;
    const sp = self.cur.span;
    if (self.cur.kind == .ident or self.cur.kind == .private_name) {
        self.advance();
        return try self.arena.push(.{ .ident = .{ .name = raw, .span = sp } });
    }
    const name = ops.keywordName(self.cur.kind);
    if (name.len > 0) {
        self.advance();
        return try self.arena.push(.{ .ident = .{ .name = name, .span = sp } });
    }
    return error.ParseError;
}

pub fn parseObjectExpr(self: *Parser) anyerror!@import("ast").NodeId {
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

pub fn nextCanStartObjectMemberName(self: *Parser) bool {
    return switch (self.lx.peek().kind) {
        .lparen, .colon, .comma, .semicolon, .eq, .rbrace => false,
        else => true,
    };
}

pub fn parsePropKey(self: *Parser) anyerror!@import("ast").NodeId {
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

pub fn parseTemplateLiteral(self: *Parser) anyerror!@import("ast").NodeId {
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

pub fn parseArrowBody(self: *Parser) anyerror!@import("ast").NodeId {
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

