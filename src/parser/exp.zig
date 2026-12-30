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
    const in_cond_true = self.cur.span.start == self.cond_true_start;
    const left = try self.parseCond(1);
    if (self.cur.kind == .arrow) {
        if (@import("lexer").token.hasNewlineBetween(self.lx.src, self.prev_end, self.cur.span.start)) {
            return self.reportError(self.cur.span, "Illegal newline before arrow");
        }
        self.advance();
        if (in_cond_true) self.cond_true_start = self.cur.span.start;
        const saved_await_ctx = self.enterFunctionCtx(false, false);
        const body = self.parseArrowBody() catch |err| {
            self.restoreFunctionCtx(saved_await_ctx);
            return err;
        };
        self.restoreFunctionCtx(saved_await_ctx);
        relexSlashAsRegexAfterArrow(self, body);
        const sp = expr_span(self.arena, left);
        const params = try self.alloc.dupe(@import("ast").NodeId, &[_]@import("ast").NodeId{left});
        return try self.pushArrowFn(.{ .type_params = &.{}, .params = params, .param_types = &.{}, .param_defaults = &.{}, .body = body, .is_async = false, .is_expr_body = self.arena.get(body).* != .block, .span = sp });
    }
    if (ops.isAssignOp(self.cur.kind)) {
        const op = self.cur.kind;
        if (!isValidAssignTarget(self.arena, left, op == .eq, self.opts.typescript)) {
            return self.reportError(left_span(self.arena, left), "Invalid left-hand side in assignment");
        }
        self.advance();
        if (in_cond_true) self.cond_true_start = self.cur.span.start;
        const right = try self.parseAssign();
        const sp = left_span(self.arena, left);
        return try self.arena.push(.{ .assign_expr = .{ .left = left, .op = ops.toAssignOp(op), .right = right, .span = sp } });
    }
    return left;
}

fn isPrivateMemberRef(arena: *const @import("ast").Arena, id: @import("ast").NodeId) bool {
    return switch (arena.get(id).*) {
        .member_expr => |m| !m.computed and blk: {
            const p = arena.get(m.prop).*;
            break :blk p == .ident and p.ident.name.len > 0 and p.ident.name[0] == '#';
        },
        else => false,
    };
}

pub fn isValidAssignTarget(arena: *const @import("ast").Arena, id: @import("ast").NodeId, is_simple_eq: bool, is_ts: bool) bool {
    return switch (arena.get(id).*) {
        .ident => |ident| !std.mem.eql(u8, ident.name, "this") and (is_ts or !@import("lexer").token.isEscapedReservedWord(ident.name)),
        .undefined_ref => true,
        .member_expr => |m| !m.optional,
        .object_pat, .array_pat => is_simple_eq,
        .object_expr => |o| is_simple_eq and isValidObjectAssignTarget(arena, o, is_ts),
        .array_expr => |a| is_simple_eq and isValidArrayAssignTarget(arena, a, is_ts),
        .ts_as_expr => |e| is_ts and isValidAssignTarget(arena, e.expr, is_simple_eq, is_ts),
        .ts_satisfies => |e| is_ts and isValidAssignTarget(arena, e.expr, is_simple_eq, is_ts),
        .ts_non_null => |e| is_ts and isValidAssignTarget(arena, e.expr, is_simple_eq, is_ts),
        .ts_type_assert => |e| is_ts and isValidAssignTarget(arena, e.expr, is_simple_eq, is_ts),
        else => false,
    };
}

fn isValidObjectAssignTarget(arena: *const @import("ast").Arena, o: @import("ast").ObjectExpr, is_ts: bool) bool {
    for (o.props, 0..) |prop, idx| {
        switch (prop) {
            .shorthand => |key| {
                if (!isValidAssignTarget(arena, key, true, is_ts)) return false;
            },
            .kv => |kv| {
                const v = arena.get(kv.value).*;
                if (v == .assign_expr) {
                    if (v.assign_expr.op != .eq) return false;
                    if (!isValidAssignTarget(arena, v.assign_expr.left, true, is_ts)) return false;
                } else if (!isValidAssignTarget(arena, kv.value, true, is_ts)) {
                    return false;
                }
            },
            .spread => |val| {
                if (idx + 1 != o.props.len) return false;
                if (!isValidAssignTarget(arena, val, false, is_ts)) return false;
            },
            .method => return false,
        }
    }
    return true;
}

fn isValidArrayAssignTarget(arena: *const @import("ast").Arena, a: @import("ast").ArrayExpr, is_ts: bool) bool {
    for (a.elements, 0..) |maybe_el, idx| {
        const el_id = maybe_el orelse continue;
        const el = arena.get(el_id).*;
        switch (el) {
            .spread_elem => |s| {
                if (idx + 1 != a.elements.len) return false;
                if (!isValidAssignTarget(arena, s.argument, true, is_ts)) return false;
            },
            .assign_expr => |ae| {
                if (ae.op != .eq) return false;
                if (!isValidAssignTarget(arena, ae.left, true, is_ts)) return false;
            },
            else => {
                if (!isValidAssignTarget(arena, el_id, true, is_ts)) return false;
            },
        }
    }
    return true;
}
pub fn parseCond(self: *Parser, min_prec: u8) anyerror!@import("ast").NodeId {
    return self.parseCondInner(min_prec);
}

pub fn parseCondInner(self: *Parser, min_prec: u8) anyerror!@import("ast").NodeId {
    const in_cond_true = self.cur.span.start == self.cond_true_start;
    const test_expr = try self.parseBinary(min_prec);
    if (self.cur.kind == .question and !isBareArrow(self, test_expr) and !(self.opts.typescript and switch (self.lx.peek().kind) {
        .colon, .eq, .comma, .rparen => true,
        else => false,
    })) {
        self.advance();
        const saved_no_in = self.no_in_operator;
        self.no_in_operator = false;
        self.cond_true_start = self.cur.span.start;
        const cons = self.parseAssign() catch |err| {
            self.no_in_operator = saved_no_in;
            return err;
        };
        self.no_in_operator = saved_no_in;
        try self.expect(.colon);
        if (in_cond_true) self.cond_true_start = self.cur.span.start;
        const alt = try self.parseAssign();
        const sp = expr_span(self.arena, test_expr);
        return try self.arena.push(.{ .cond_expr = .{ .cond = test_expr, .consequent = cons, .alternate = alt, .span = sp } });
    }
    return test_expr;
}
pub fn parseBinary(self: *Parser, min_prec: u8) anyerror!@import("ast").NodeId {
    return self.parseBinaryInner(min_prec);
}

pub fn parseBinaryInner(self: *Parser, min_prec: u8) anyerror!@import("ast").NodeId {
    var left = try self.parseUnary();
    if (isBareArrow(self, left)) return left;
    var flat_chain: u32 = 0;
    while (true) {
        flat_chain += 1;
        if (flat_chain > 2048) {
            self.depthError();
            return error.ParseError;
        }
        if (min_prec >= 1 and self.cur.kind == .comma) break;
        if (self.no_in_operator and self.cur.kind == .kw_in) break;
        if (self.decorator_stop_at_computed and self.cur.kind == .lbracket and self.bracketFollowedByMemberEnd()) break;
        if (self.opts.typescript and (self.cur.kind == .kw_as or self.cur.kind == .kw_satisfies)) {
            if (min_prec > ops.infixPrec(.lt)) break;
            if (@import("lexer").token.hasNewlineBetween(self.lx.src, self.prev_end, self.cur.span.start)) break;
            const is_as = self.cur.kind == .kw_as;
            self.advance();
            const ty_id = try self.parseTsType();
            self.readSlashAsDivision();
            const sp = expr_span(self.arena, left);
            left = try self.arena.push(if (is_as)
                .{ .ts_as_expr = .{ .expr = left, .type_ann = ty_id, .span = sp } }
            else
                .{ .ts_satisfies = .{ .expr = left, .type_ann = ty_id, .span = sp } });
            continue;
        }
        const prec = ops.infixPrec(self.cur.kind);
        if (prec == 0 or prec < min_prec) break;
        const op = self.cur.kind;
        self.advance();
        const next_min: u8 = if (op == .star2) prec else prec + 1;
        if (!self.opts.typescript and op == .star2 and left != self.last_paren_expr) {
            switch (self.arena.get(left).*) {
                .unary_expr, .await_expr => return self.reportError(expr_span(self.arena, left), "Unary operator used immediately before exponentiation expression"),
                else => {},
            }
        }
        const left_has_parens = left == self.last_paren_expr;
        const right = if (op == .star2) blk: {
            try self.enterExpr();
            defer self.leaveExpr();
            break :blk try self.parseBinary(next_min);
        } else try self.parseBinary(next_min);
        if (!self.opts.typescript) {
            const is_op_nullish = op == .question2;
            const is_op_logical = op == .amp2 or op == .pipe2;
            if (is_op_nullish or is_op_logical) {
                if (!left_has_parens and self.arena.get(left).* == .binary_expr) {
                    const lop = self.arena.get(left).binary_expr.op;
                    if (is_op_nullish and (lop == .amp2 or lop == .pipe2)) {
                        return self.reportError(expr_span(self.arena, left), "Cannot mix '??' with '&&' or '||' without parentheses");
                    }
                    if (is_op_logical and lop == .question2) {
                        return self.reportError(expr_span(self.arena, left), "Cannot mix '??' with '&&' or '||' without parentheses");
                    }
                }
                if (right != self.last_paren_expr and self.arena.get(right).* == .binary_expr) {
                    const rop = self.arena.get(right).binary_expr.op;
                    if (is_op_nullish and (rop == .amp2 or rop == .pipe2)) {
                        return self.reportError(expr_span(self.arena, right), "Cannot mix '??' with '&&' or '||' without parentheses");
                    }
                    if (is_op_logical and rop == .question2) {
                        return self.reportError(expr_span(self.arena, right), "Cannot mix '??' with '&&' or '||' without parentheses");
                    }
                }
            }
        }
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
        const kw_end = self.cur.span.end;
        self.advance();
        var delegate = false;
        if (self.cur.kind == .star) {
            if (@import("lexer").token.hasNewlineBetween(self.lx.src, kw_end, self.cur.span.start)) {
                return self.reportError(self.cur.span, "Illegal newline before '*' in yield expression");
            }
            delegate = true;
            self.advance();
        }
        var arg: ?@import("ast").NodeId = null;
        const ends_here = switch (self.cur.kind) {
            .semicolon, .comma, .colon, .rparen, .rbrace, .rbracket, .template_middle, .template_tail, .kw_in, .kw_of, .eof => true,
            else => @import("lexer").token.hasNewlineBetween(self.lx.src, kw_end, self.cur.span.start),
        };
        if (delegate or !ends_here) arg = try self.parseAssign();
        const sp = if (arg) |a| expr_span(self.arena, a) else self.cur.span;
        return try self.arena.push(.{ .yield_expr = .{ .argument = arg, .delegate = delegate, .span = sp } });
    }
    if (self.cur.kind == .plus2 or self.cur.kind == .minus2) {
        const op = self.cur.kind;
        self.advance();
        const arg = try self.parseUnary();
        if (!isValidAssignTarget(self.arena, arg, false, self.opts.typescript)) {
            return self.reportError(expr_span(self.arena, arg), "Invalid left-hand side expression in prefix operation");
        }
        const sp = expr_span(self.arena, arg);
        return try self.arena.push(.{ .update_expr = .{ .op = if (op == .plus2) .plus2 else .minus2, .prefix = true, .argument = arg, .span = sp } });
    }
    if (self.cur.kind == .plus or self.cur.kind == .minus or self.cur.kind == .bang or self.cur.kind == .tilde) {
        const op = self.cur.kind;
        const start = self.cur.span.start;
        self.advance();
        const arg = try self.parseUnary();
        const sp = @import("ast").Span{ .start = start, .end = self.cur.span.start };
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
        if (!self.opts.typescript and isPrivateMemberRef(self.arena, arg)) {
            return self.reportError(sp, "Private fields can not be deleted");
        }
        return try self.arena.push(.{ .unary_expr = .{ .op = .delete, .prefix = true, .argument = arg, .span = sp } });
    }
    const expr = try self.parsePostfix();
    if ((self.cur.kind == .plus2 or self.cur.kind == .minus2) and
        !@import("lexer").token.hasNewlineBetween(self.lx.src, self.prev_end, self.cur.span.start))
    {
        if (!isValidAssignTarget(self.arena, expr, false, self.opts.typescript)) {
            return self.reportError(expr_span(self.arena, expr), "Invalid left-hand side expression in postfix operation");
        }
        const op = self.cur.kind;
        const sp = expr_span(self.arena, expr);
        self.advance();
        return try self.arena.push(.{ .update_expr = .{ .op = if (op == .plus2) .plus2 else .minus2, .prefix = false, .argument = expr, .span = sp } });
    }
    return expr;
}
fn isOptionalChain(self: *Parser, expr: @import("ast").NodeId) bool {
    var id = expr;
    while (true) switch (self.arena.get(id).*) {
        .member_expr => |m| if (m.optional) return true else {
            id = m.object;
        },
        .call_expr => |c| if (c.optional) return true else {
            id = c.callee;
        },
        .ts_non_null => |e| id = e.expr,
        .ts_as_expr => |e| id = e.expr,
        .ts_satisfies => |e| id = e.expr,
        .ts_type_assert => |e| id = e.expr,
        .ts_instantiation => |e| id = e.expr,
        else => return false,
    };
}

/// `() => {}` takes no operators, so a line that starts with `(` or `+` after it is a new statement.
fn isBareArrow(self: *Parser, expr: @import("ast").NodeId) bool {
    return expr != self.last_paren_expr and self.arena.get(expr).* == .arrow_fn;
}

pub fn parsePostfix(self: *Parser) anyerror!@import("ast").NodeId {
    var expr = try self.parsePrimary();
    if (isBareArrow(self, expr)) return expr;
    // `(a?.b).c` throws where `a?.b.c` short-circuits, so the parentheses have to survive.
    if (expr == self.last_paren_expr) switch (self.cur.kind) {
        .dot, .lbracket, .lparen, .bang, .template_no_sub, .template_head => if (isOptionalChain(self, expr)) {
            const exprs = try self.alloc.dupe(@import("ast").NodeId, &.{expr});
            expr = try self.arena.push(.{ .seq_expr = .{ .exprs = exprs, .span = expr_span(self.arena, expr) } });
        },
        else => {},
    };
    var flat_chain: u32 = 0;
    var in_optional_chain = false;
    while (true) {
        flat_chain += 1;
        if (flat_chain > 2048) {
            self.depthError();
            return error.ParseError;
        }
        if (self.opts.typescript and self.cur.kind == .bang) {
            if (@import("lexer").token.hasNewlineBetween(self.lx.src, self.prev_end, self.cur.span.start)) break;
            // A `/` after `x!` divides, while after a prefix `!` it would open a regex.
            if (self.lx.peeked) |next| if (next.kind == .regex) {
                self.lx.pos = next.span.start;
                self.lx.peeked = null;
            };
            self.lx.last_kind = .rparen;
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
            in_optional_chain = true;
            self.advance();
            if (self.cur.kind == .lbracket) {
                self.advance();
                const prop = try parseComputedMember(self);
                try self.expect(.rbracket);
                const sp = expr_span(self.arena, expr);
                expr = try self.arena.push(.{ .member_expr = .{ .object = expr, .prop = prop, .computed = true, .optional = true, .span = sp } });
                continue;
            }
            if (self.eatTypeArgs()) {
                in_optional_chain = true;
                if (self.cur.kind == .lparen) {
                    self.advance();
                    const args = try self.parseArguments();
                    const sp = expr_span(self.arena, expr);
                    expr = try self.arena.pushCallExpr(.{ .callee = expr, .args = args, .optional = true, .span = sp });
                }
                continue;
            }
            if (self.cur.kind == .lparen) {
                self.advance();
                const args = try self.parseArguments();
                const sp = expr_span(self.arena, expr);
                expr = try self.arena.pushCallExpr(.{ .callee = expr, .args = args, .optional = true, .span = sp });
                continue;
            }
            if (self.cur.kind == .template_no_sub or self.cur.kind == .template_head) {
                if (!self.opts.typescript) {
                    return self.reportError(self.cur.span, "Invalid tagged template on optional chain");
                }
                const quasi = try self.parseTemplateLiteral();
                const sp = expr_span(self.arena, expr);
                expr = try self.arena.push(.{ .tagged_template = .{ .tag = expr, .quasi = quasi, .optional = true, .span = sp } });
                continue;
            }
            in_optional_chain = true;
            const prop = try self.parseIdentExpr();
            const sp = expr_span(self.arena, expr);
            expr = try self.arena.push(.{ .member_expr = .{ .object = expr, .prop = prop, .computed = false, .optional = true, .span = sp } });
        } else if (self.cur.kind == .lbracket) {
            if (self.decorator_stop_at_computed and self.bracketFollowedByMemberEnd()) break;
            self.advance();
            const prop = try parseComputedMember(self);
            try self.expect(.rbracket);
            const sp = expr_span(self.arena, expr);
            expr = try self.arena.push(.{ .member_expr = .{ .object = expr, .prop = prop, .computed = true, .optional = false, .span = sp } });
        } else if (self.eatTypeArgs()) {
            continue;
        } else if (self.cur.kind == .lparen) {
            self.advance();
            const args = try self.parseArguments();
            const sp = expr_span(self.arena, expr);
            expr = try self.arena.pushCallExpr(.{ .callee = expr, .args = args, .optional = false, .span = sp });
        } else if (self.cur.kind == .template_no_sub or self.cur.kind == .template_head) {
            if (!self.opts.typescript and in_optional_chain) {
                return self.reportError(self.cur.span, "Invalid tagged template on optional chain");
            }
            const quasi = try self.parseTemplateLiteral();
            const sp = expr_span(self.arena, expr);
            expr = try self.arena.push(.{ .tagged_template = .{ .tag = expr, .quasi = quasi, .span = sp } });
        } else break;
    }
    return expr;
}

fn parseComputedMember(self: *Parser) anyerror!@import("ast").NodeId {
    const saved_no_in = self.no_in_operator;
    self.no_in_operator = false;
    defer self.no_in_operator = saved_no_in;
    return self.parseExpr();
}

pub fn parseArguments(self: *Parser) anyerror![]@import("ast").Argument {
    const saved_no_in = self.no_in_operator;
    self.no_in_operator = false;
    defer self.no_in_operator = saved_no_in;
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
    var pending_decorators: []@import("ast").NodeId = &.{};
    if (self.cur.kind == .at) {
        pending_decorators = try self.parseDecoratorList();
        if (self.cur.kind != .kw_class) return error.ParseError;
    }
    switch (self.cur.kind) {
        .ident => {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            if (!self.opts.typescript) {
                var esc_buf: [32]u8 = undefined;
                if (@import("lexer").token.decodeEscapedIdent(raw, &esc_buf)) |decoded| {
                    if (@import("lexer").token.isEscapedReservedWord(raw)) {
                        return self.reportError(sp, "Keyword must not contain escaped characters");
                    }
                    if (self.in_async_fn and std.mem.eql(u8, decoded, "await")) {
                        return self.reportError(sp, "Keyword 'await' must not contain escaped characters");
                    }
                    if (self.gen_ctx and std.mem.eql(u8, decoded, "yield")) {
                        return self.reportError(sp, "Keyword 'yield' must not contain escaped characters");
                    }
                }
            }
            self.advance();
            return try self.arena.push(.{ .ident = .{ .name = raw, .span = sp } });
        },
        .kw_this => {
            self.advance();
            return try self.arena.push(.{ .ident = .{ .name = "this", .span = sp0 } });
        },
        .kw_await => {
            if (self.in_async_fn) {
                return self.reportError(sp0, "Cannot use 'await' as an identifier in an async context");
            }
            self.advance();
            return try self.arena.push(.{ .ident = .{ .name = "await", .span = sp0 } });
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
            return try self.arena.pushStrLit(.{ .raw = raw, .value = try self.stringValue(raw), .span = sp0 });
        },
        .kw_import => {
            self.advance();
            var had_type_args = false;
            if (self.opts.typescript and self.cur.kind == .lt) {
                self.skipTypeParams();
                had_type_args = true;
            }
            if (self.cur.kind == .lparen) {
                self.saw_module_specifier = true;
                self.advance();
                const saved_no_in = self.no_in_operator;
                self.no_in_operator = false;
                defer self.no_in_operator = saved_no_in;
                if (self.cur.kind == .dotdotdot) {
                    return self.reportError(self.cur.span, "Spread argument is not allowed in import call");
                }
                const source = try self.parseAssign();
                var options: ?@import("ast").NodeId = null;
                if (self.eat(.comma) and self.cur.kind != .rparen) {
                    options = try self.parseAssign();
                    _ = self.eat(.comma);
                }
                try self.expect(.rparen);
                return try self.arena.pushImportCall(.{
                    .source = source,
                    .options = options,
                    .span = sp0,
                });
            }
            if (self.cur.kind == .dot) {
                self.advance();
                const prop = try self.parseIdentExpr();
                const meta_id = try self.arena.push(.{ .import_meta = .{ .span = sp0 } });
                const prop_name = self.arena.get(prop).ident.name;
                if (std.mem.eql(u8, prop_name, "meta")) {
                    if (!self.opts.typescript and self.opts.source_type != .module) {
                        return self.reportError(sp0, "Cannot use 'import.meta' outside a module");
                    }
                    return meta_id;
                }
                if ((std.mem.eql(u8, prop_name, "source") or std.mem.eql(u8, prop_name, "defer")) and self.cur.kind == .lparen) {
                    self.saw_module_specifier = true;
                    self.advance();
                    const saved_no_in = self.no_in_operator;
                    self.no_in_operator = false;
                    defer self.no_in_operator = saved_no_in;
                    if (self.cur.kind == .dotdotdot) {
                        return self.reportError(self.cur.span, "Spread argument is not allowed in import call");
                    }
                    const source = try self.parseAssign();
                    var options: ?@import("ast").NodeId = null;
                    if (self.opts.typescript and self.eat(.comma) and self.cur.kind != .rparen) {
                        options = try self.parseAssign();
                        _ = self.eat(.comma);
                    }
                    try self.expect(.rparen);
                    return try self.arena.pushImportCall(.{
                        .phase = prop_name,
                        .source = source,
                        .options = options,
                        .span = sp0,
                    });
                }
                if (!self.opts.typescript) {
                    return self.reportError(self.arena.get(prop).span(), "The only valid meta property for 'import' is 'import.meta'");
                }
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
            try self.enterExpr();
            defer self.leaveExpr();
            var callee = try self.parsePrimary();
            if (callee != self.last_paren_expr and self.arena.get(callee).* == .import_call) {
                return self.reportError(sp0, "Cannot use 'new' with import()");
            }
            if (!self.opts.typescript and self.arena.get(callee).* == .ident and
                std.mem.eql(u8, self.arena.get(callee).ident.name, "await") and
                (self.opts.source_type == .module or self.in_async_fn))
            {
                return self.reportError(sp0, "Cannot use 'await' directly as operand of 'new'");
            }
            while (true) {
                if (self.opts.typescript and self.cur.kind == .bang and
                    !@import("lexer").token.hasNewlineBetween(self.lx.src, self.prev_end, self.cur.span.start))
                {
                    self.advance();
                } else if (self.cur.kind == .template_no_sub or self.cur.kind == .template_head) {
                    const sp = expr_span(self.arena, callee);
                    const quasi = try self.parseTemplateLiteral();
                    callee = try self.arena.push(.{ .tagged_template = .{ .tag = callee, .quasi = quasi, .span = sp } });
                } else if (self.cur.kind == .lbracket) {
                    self.advance(); // [
                    const prop = try parseComputedMember(self);
                    try self.expect(.rbracket);
                    const sp = expr_span(self.arena, callee);
                    callee = try self.arena.push(.{ .member_expr = .{ .object = callee, .prop = prop, .computed = true, .optional = false, .span = sp } });
                } else if (self.cur.kind == .dot or self.cur.kind == .question_dot) {
                    const optional = self.cur.kind == .question_dot;
                    if (optional) {
                        return self.reportError(self.cur.span, "Optional chaining cannot appear in 'new' expression");
                    }
                    self.advance();
                    const prop = try self.parseIdentExpr();
                    const sp = expr_span(self.arena, callee);
                    callee = try self.arena.push(.{ .member_expr = .{ .object = callee, .prop = prop, .computed = false, .optional = optional, .span = sp } });
                } else if (!self.eatTypeArgs()) break;
            }
            var args: []@import("ast").Argument = &.{};
            if (self.cur.kind == .lparen) {
                self.advance();
                args = try self.parseArguments();
            }
            return try self.arena.pushNewExpr(.{ .callee = callee, .args = args, .span = sp0 });
        },
        .lparen => return self.parseParenExprOrArrow(false, sp0),
        .regex => {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            self.advance();
            return try self.arena.push(.{ .regex_lit = .{ .raw = raw, .span = sp } });
        },
        .slash, .slash_eq => {
            const re_tok = self.lx.reLexRegex(sp0.start);
            if (re_tok.kind != .regex) {
                return self.reportError(re_tok.span, "Invalid regular expression literal");
            }
            self.cur = re_tok;
            self.advance();
            return try self.arena.push(.{ .regex_lit = .{ .raw = re_tok.raw, .span = re_tok.span } });
        },
        .lbracket => {
            self.advance();
            const saved_no_in = self.no_in_operator;
            self.no_in_operator = false;
            defer self.no_in_operator = saved_no_in;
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
                if (self.cur.kind != .rbracket) try self.expect(.comma);
            }
            try self.expect(.rbracket);
            return try self.arena.push(.{ .array_expr = .{ .elements = try elems.toOwnedSlice(self.alloc), .span = sp0 } });
        },
        .lbrace => return self.parseObjectExpr(),
        .template_no_sub, .template_head => return self.parseTemplateLiteral(),
        .kw_async => {
            self.advance();
            const no_nl = !@import("lexer").token.hasNewlineBetween(self.lx.src, sp0.end, self.cur.span.start);
            if (no_nl and self.cur.kind == .kw_function) {
                self.advance();
                return self.parseFunctionExpression(true, sp0);
            }
            if (no_nl and self.opts.typescript and self.cur.kind == .lt) {
                self.skipTypeParams();
                if (self.cur.kind == .lparen and self.parenFollowedByArrow()) {
                    return self.parseParenExprOrArrow(true, sp0);
                }
                return try self.arena.push(.{ .ident = .{ .name = "async", .span = sp0 } });
            }
            if (no_nl and self.cur.kind == .lparen and self.parenFollowedByArrow()) {
                return self.parseParenExprOrArrow(true, sp0);
            }
            if (no_nl and ops.isBindingNameKind(self.cur.kind) and self.lx.peek().kind == .arrow) {
                if (self.cur.kind == .kw_await) {
                    return self.reportError(self.cur.span, "Cannot use 'await' as an identifier in an async context");
                }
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
            return try self.arena.push(.{ .ident = .{ .name = "async", .span = sp0 } });
        },
        else => {
            if (self.cur.kind == .lt and self.peekNextIsJsxTag() and
                (self.jsxEnabled() or self.lx.peek().kind == .gt))
            {
                var i: usize = self.cur.span.start;
                const node = try self.jsxParseElementNode(&i);
                self.lx.pos = @intCast(i);
                self.lx.peeked = null;
                self.lx.last_kind = .gt;
                self.advance();
                return node;
            }
            if (self.opts.typescript and (self.cur.kind == .lt or self.cur.kind == .lt2)) {
                self.skipTypeParams();
                return try self.parseUnary();
            }
            if (switch (self.cur.kind) {
                .invalid, .semicolon, .rbrace, .rparen, .rbracket, .colon, .comma, .eof, .kw_else, .kw_catch, .kw_finally, .kw_case, .kw_default, .kw_instanceof, .kw_do, .kw_for, .kw_if, .kw_return, .kw_switch, .kw_throw, .kw_try, .kw_var, .kw_while, .kw_with, .kw_break, .kw_continue, .kw_debugger, .kw_export, .kw_extends, .kw_enum, .kw_const => true,
                else => false,
            }) {
                return self.reportError(self.cur.span, "Unexpected token");
            }
            const raw = self.cur.raw;
            const sp = self.cur.span;
            self.advance();
            return try self.arena.push(.{ .ident = .{ .name = if (raw.len > 0) raw else "_", .span = sp } });
        },
    }
}

pub fn parenFollowedByArrow(self: *Parser) bool {
    var lx = self.lx;
    var depth: u32 = 1;
    while (depth > 0) {
        if (self.step_budget == 0) {
            self.step_budget_exceeded = true;
            return false;
        }
        self.step_budget -= 1;
        const token = lx.next();
        switch (token.kind) {
            .lparen => depth += 1,
            .rparen => {
                depth -= 1;
                if (depth == 0) {
                    const rp_end = token.span.end;
                    const next_tok = lx.next();
                    if (next_tok.kind == .arrow) {
                        return !@import("lexer").token.hasNewlineBetween(lx.src, rp_end, next_tok.span.start);
                    }
                    return self.opts.typescript and next_tok.kind == .colon;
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
    if (!is_mod) return false;
    const next_kind = self.lx.peek().kind;
    if (next_kind == .kw_as or next_kind == .kw_satisfies) return false;
    return ops.isParamNameStartKind(next_kind);
}

pub fn parseParenExprOrArrow(self: *Parser, is_async: bool, sp0: @import("ast").Span) anyerror!@import("ast").NodeId {
    try self.expect(.lparen);
    const saved_no_in = self.no_in_operator;
    self.no_in_operator = false;
    errdefer self.no_in_operator = saved_no_in;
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
                if (!self.opts.typescript) {
                    return self.reportError(self.cur.span, "Rest parameter may not have a default initializer");
                }
                self.advance();
                _ = try self.parseAssign();
            }
            if (self.cur.kind == .comma and !self.opts.typescript) {
                return self.reportError(self.cur.span, "Rest parameter must be last formal parameter");
            }
            if (!self.eat(.comma)) break;
            continue;
        }

        while (self.isArrowParamModifier()) self.advance();
        var item = try self.parseAssign();
        if (self.opts.typescript and self.arena.get(item).* == .ts_non_null) {
            switch (self.cur.kind) {
                .colon, .question, .eq, .comma, .rparen => item = self.arena.get(item).ts_non_null.expr,
                else => {},
            }
        }
        if (self.opts.typescript and self.cur.kind == .question) self.advance();
        if (self.opts.typescript and self.cur.kind == .eq) {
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
    self.no_in_operator = saved_no_in;
    try self.expect(.rparen);

    const in_cond_true = sp0.start == self.cond_true_start;
    if (self.opts.typescript and self.cur.kind == .colon and !self.failed_cond_arrows.contains(sp0.start)) {
        const before = self.snapshot();
        self.advance();
        _ = try self.parseTsType();
        if (self.cur.kind == .arrow) {
            if (!in_cond_true) return self.finishParenArrow(items.items, is_async, sp0);
            // `a ? (b) : c => d` reads as an arrow with a return type unless a `:` is still to come.
            const attempt: ?@import("ast").NodeId = self.finishParenArrow(items.items, is_async, sp0) catch |err| switch (err) {
                error.ParseError => null,
                else => return err,
            };
            if (attempt) |arrow| if (self.cur.kind == .colon) return arrow;
            try self.failed_cond_arrows.put(self.alloc, sp0.start, {});
        }
        self.rewind(before);
    }

    if (self.cur.kind == .arrow) return self.finishParenArrow(items.items, is_async, sp0);

    if (has_rest or items.items.len == 0) return error.ParseError;
    if (items.items.len == 1) {
        self.last_paren_expr = items.items[0];
        return items.items[0];
    }
    const seq_id = try self.arena.push(.{ .seq_expr = .{
        .exprs = try items.toOwnedSlice(self.alloc),
        .span = sp0,
    } });
    self.last_paren_expr = seq_id;
    return seq_id;
}

fn relexSlashAsRegexAfterArrow(self: *Parser, body: @import("ast").NodeId) void {
    if (self.arena.get(body).* != .block) return;
    if (self.cur.kind != .slash and self.cur.kind != .slash_eq) return;
    if (!@import("lexer").token.hasNewlineBetween(self.lx.src, self.prev_end, self.cur.span.start)) return;
    self.lx.pos = self.cur.span.start;
    self.lx.peeked = null;
    self.lx.last_kind = .semicolon;
    self.cur = self.lx.next();
}

/// Parses `=> body` for a parenthesized parameter list already read as expressions.
pub fn finishParenArrow(self: *Parser, items: []const @import("ast").NodeId, is_async: bool, sp0: @import("ast").Span) anyerror!@import("ast").NodeId {
    try self.expect(.arrow);
    var start_idx: usize = 0;
    if (items.len > 0) {
        const first = arena_item_kind: {
            const n = self.arena.get(items[0]);
            switch (n.*) {
                .ident => |id| break :arena_item_kind std.mem.eql(u8, id.name, "this"),
                .assign_expr => |a| break :arena_item_kind self.arena.get(a.left).* == .ident and std.mem.eql(u8, self.arena.get(a.left).ident.name, "this"),
                else => break :arena_item_kind false,
            }
        };
        if (first) start_idx = 1;
    }
    const param_items = items[start_idx..];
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
        if (is_async) {
            const pnode = self.arena.get(params[i]).*;
            if (pnode == .ident and std.mem.eql(u8, pnode.ident.name, "await")) {
                return self.reportError(pnode.ident.span, "Cannot use 'await' as an identifier in an async context");
            }
            if (defaults[i]) |def_id| {
                const dnode = self.arena.get(def_id).*;
                if (dnode == .ident and std.mem.eql(u8, dnode.ident.name, "await")) {
                    return self.reportError(dnode.ident.span, "Cannot use 'await' as an identifier in an async context");
                }
                if (dnode == .arrow_fn) {
                    for (dnode.arrow_fn.params) |ap| {
                        const apn = self.arena.get(ap).*;
                        if (apn == .ident and std.mem.eql(u8, apn.ident.name, "await")) {
                            return self.reportError(apn.ident.span, "Cannot use 'await' as an identifier in an async context");
                        }
                    }
                }
            }
        }
    }
    if (sp0.start == self.cond_true_start) self.cond_true_start = self.cur.span.start;
    const saved_await_ctx = self.enterFunctionCtx(is_async, false);
    const body = self.parseArrowBody() catch |err| {
        self.restoreFunctionCtx(saved_await_ctx);
        return err;
    };
    self.restoreFunctionCtx(saved_await_ctx);
    relexSlashAsRegexAfterArrow(self, body);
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
    const saved_no_in = self.no_in_operator;
    self.no_in_operator = false;
    defer self.no_in_operator = saved_no_in;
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
        while (self.cur.kind == .ident or self.cur.kind == .kw_readonly or self.cur.kind == .kw_abstract or self.cur.kind == .kw_override) {
            const raw = self.cur.raw;
            const is_mod = self.cur.kind == .kw_readonly or self.cur.kind == .kw_abstract or self.cur.kind == .kw_override or
                std.mem.eql(u8, raw, "public") or std.mem.eql(u8, raw, "private") or std.mem.eql(u8, raw, "protected");
            if (!is_mod or !self.nextCanStartObjectMemberName()) break;
            self.advance();
        }
        if (self.cur.kind == .kw_async and self.nextCanStartObjectMemberName() and
            !@import("lexer").token.hasNewlineBetween(self.lx.src, self.cur.span.end, self.lx.peek().span.start))
        {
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

        if (self.cur.kind == .private_name) {
            return self.reportError(self.cur.span, "Private identifier is not allowed in property names");
        }
        const key = if (self.cur.kind == .lparen and is_generator)
            try self.arena.push(.{ .ident = .{ .name = "", .span = self.cur.span } })
        else
            try self.parsePropKey();
        const computed = self.last_prop_key_computed;
        const sp = expr_span(self.arena, key);

        if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
        if (self.cur.kind == .colon) {
            self.advance();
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
            if (!self.opts.typescript) {
                if (computed) {
                    return self.reportError(expr_span(self.arena, key), "Invalid shorthand property initializer");
                }
                switch (self.arena.get(key).*) {
                    .num_lit, .str_lit, .bool_lit, .null_lit => {
                        return self.reportError(expr_span(self.arena, key), "Invalid shorthand property initializer");
                    },
                    .ident => |id| {
                        if (id.name.len > 0 and id.name[0] == '#') {
                            return self.reportError(id.span, "Private identifier is not allowed in object literal");
                        }
                    },
                    else => {},
                }
            }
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
        return try self.arena.pushStrLit(.{ .raw = raw, .value = try self.stringValue(raw), .span = sp });
    }
    if (self.cur.kind == .number) {
        const raw = self.cur.raw;
        const sp = self.cur.span;
        self.advance();
        return try self.arena.push(.{ .num_lit = .{ .raw = raw, .span = sp } });
    }
    if (self.cur.kind == .template_no_sub) {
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
        return try self.arena.pushStrLit(.{ .raw = qraw, .value = try self.stringValue(qraw), .span = sp });
    }
    if (self.cur.kind == .template_head) {
        const e = try self.parseTemplateLiteral();
        self.last_prop_key_computed = true;
        return e;
    }
    if (self.cur.kind == .lbracket) {
        self.advance();
        const saved_no_in = self.no_in_operator;
        self.no_in_operator = false;
        defer self.no_in_operator = saved_no_in;
        const e = try self.parseExpr();
        try self.expect(.rbracket);
        self.last_prop_key_computed = true;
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
    return try self.arena.pushTemplateLit(.{ .quasis = try quasis.toOwnedSlice(self.alloc), .exprs = try exprs.toOwnedSlice(self.alloc), .span = sp0 });
}

pub fn parseArrowBody(self: *Parser) anyerror!@import("ast").NodeId {
    if (self.cur.kind == .lbrace) {
        const b = try self.parseBlock();
        return b;
    }
    return try self.parseAssign();
}
