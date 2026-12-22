const std = @import("std");
const Lexer = @import("lexer").Lexer;
const Comment = @import("lexer").Lexer.Comment;
const tok = @import("lexer").token;
const ast = @import("ast");
const diagnostics = @import("diagnostics");
const types_mod = @import("types.zig");

const Token = tok.Token;
const TokenKind = tok.TokenKind;
const NodeId = ast.NodeId;
const NULL_NODE = ast.NULL_NODE;
const Diag = diagnostics;
const Parser = types_mod.Parser;
const ParseOptions = types_mod.ParseOptions;
const DeclKind = types_mod.DeclKind;
const ValueType = types_mod.ValueType;
const FnContext = types_mod.FnContext;
const LabelContext = types_mod.LabelContext;
const Binding = types_mod.Binding;
const Scope = types_mod.Scope;
const ParsedParams = types_mod.ParsedParams;
const ParamModifiers = types_mod.ParamModifiers;
const ImportAttributeClause = types_mod.ImportAttributeClause;
const BinPrec = types_mod.BinPrec;
const MemberModifiers = types_mod.MemberModifiers;
const LexerSnapshot = types_mod.LexerSnapshot;

const cls_mod = @import("classes.zig");
const errors_mod = @import("errors.zig");
const guards_mod = @import("guards.zig");
const jsx_mod = @import("jsx.zig");
const lexer_util = @import("lexer_util.zig");
const pat_mod = @import("patterns.zig");
const scope_mod = @import("scope.zig");
const stmt_mod = @import("statements.zig");
const ts_mod = @import("typescript.zig");

pub fn parseExpr(self: *Parser) !NodeId {
    try guards_mod.checkDepth(self);
    defer self.parse_depth -= 1;
    const left = try parseAssignExpr(self);
    if (lexer_util.check(self, .comma)) {
        var exprs = std.ArrayListUnmanaged(NodeId).empty;
        try exprs.append(self.alloc, left);
        while (lexer_util.eatIf(self, .comma) != null) {
            try exprs.append(self.alloc, try parseAssignExpr(self));
        }
        const sp = self.arena.get(left).span();
        return self.arena.push(.{ .seq_expr = .{
            .exprs = try exprs.toOwnedSlice(self.alloc),
            .span = sp,
        } });
    }
    return left;
}

fn isInsideStaticBlockDirect(self: *const Parser) bool {
    if (self.static_block_depth == 0) return false;
    if (self.fn_contexts.items.len <= self.static_block_fn_boundary) return true;
    if (self.fn_contexts.items.len == self.static_block_fn_boundary + 1) {
        const last = self.fn_contexts.items[self.fn_contexts.items.len - 1];
        if (last.is_arrow and !last.in_arrow_body) return true;
    }
    return false;
}

fn setExprParenthesized(arena: *ast.Arena, node_id: NodeId) void {
    const node = arena.get(node_id);
    switch (node.*) {
        .ident => arena.getMut(node_id).ident.is_parenthesized = true,
        .str_lit => arena.getMut(node_id).str_lit.is_parenthesized = true,
        .assign_expr => arena.getMut(node_id).assign_expr.is_parenthesized = true,
        .object_expr => arena.getMut(node_id).object_expr.is_parenthesized = true,
        .array_expr => arena.getMut(node_id).array_expr.is_parenthesized = true,
        .unary_expr => arena.getMut(node_id).unary_expr.is_parenthesized = true,
        .binary_expr => arena.getMut(node_id).binary_expr.is_parenthesized = true,
        .arrow_fn => arena.getMut(node_id).arrow_fn.is_parenthesized = true,
        .ts_as_expr => |a| setExprParenthesized(arena, a.expr),
        .ts_type_assert => |a| setExprParenthesized(arena, a.expr),
        .ts_satisfies => |a| setExprParenthesized(arena, a.expr),
        .ts_non_null => |a| setExprParenthesized(arena, a.expr),
        else => {},
    }
}

fn isExprParenthesized(arena: *const ast.Arena, node_id: NodeId) bool {
    const node = arena.get(node_id);
    return switch (node.*) {
        .ident => |i| i.is_parenthesized,
        .str_lit => |s| s.is_parenthesized,
        .assign_expr => |a| a.is_parenthesized,
        .object_expr => |o| o.is_parenthesized,
        .array_expr => |a| a.is_parenthesized,
        .unary_expr => |u| u.is_parenthesized,
        .binary_expr => |b| b.is_parenthesized,
        .arrow_fn => |a| a.is_parenthesized,
        .ts_as_expr => |a| isExprParenthesized(arena, a.expr),
        .ts_type_assert => |a| isExprParenthesized(arena, a.expr),
        .ts_satisfies => |a| isExprParenthesized(arena, a.expr),
        .ts_non_null => |a| isExprParenthesized(arena, a.expr),
        else => false,
    };
}

fn unwrapTsExpr(arena: *const ast.Arena, node_id: NodeId) NodeId {
    var cur = node_id;
    while (true) {
        const node = arena.get(cur);
        cur = switch (node.*) {
            .ts_as_expr => |a| a.expr,
            .ts_type_assert => |a| a.expr,
            .ts_satisfies => |a| a.expr,
            .ts_non_null => |a| a.expr,
            else => return cur,
        };
    }
}

fn validateExprAsArrowParam(self: *Parser, node_id: NodeId) anyerror!void {
    const node = self.arena.get(node_id);
    switch (node.*) {
        .ident => |i| {
            if (i.is_parenthesized) {
                try errors_mod.emitErrorAtSpan(self, i.span, "arrow parameter identifier cannot be parenthesized");
                return error.ParseError;
            }
            if (std.mem.eql(u8, i.name, "this") or std.mem.eql(u8, i.name, "super") or (i.name.len > 0 and i.name[0] == '#')) {
                try errors_mod.emitErrorAtSpan(self, i.span, "invalid arrow parameter");
                return error.ParseError;
            }
        },
        .array_expr => |arr| {
            if (arr.is_parenthesized) {
                try errors_mod.emitErrorAtSpan(self, self.arena.get(node_id).span(), "arrow parameter array pattern cannot be parenthesized");
                return error.ParseError;
            }
            for (arr.elements, 0..) |elem, i| {
                if (elem) |e| {
                    if (self.arena.get(e).* == .spread_elem) {
                        if (i != arr.elements.len - 1) {
                            try errors_mod.emitErrorAtSpan(self, self.arena.get(e).span(), "rest element must be last in array pattern");
                            return error.ParseError;
                        }
                        const arg = self.arena.get(e).spread_elem.argument;
                        if (self.arena.get(arg).* == .assign_expr) {
                            try errors_mod.emitErrorAtSpan(self, self.arena.get(arg).span(), "rest element cannot have an initializer");
                            return error.ParseError;
                        }
                        if (self.arena.get(arg).* == .ident and self.arena.get(arg).ident.is_parenthesized) {
                            try errors_mod.emitErrorAtSpan(self, self.arena.get(arg).span(), "rest element identifier cannot be parenthesized");
                            return error.ParseError;
                        }
                        try validateExprAsArrowParam(self, arg);
                    } else {
                        try validateExprAsArrowParam(self, e);
                    }
                }
            }
        },
        .object_expr => |obj| {
            if (obj.is_parenthesized) {
                try errors_mod.emitErrorAtSpan(self, self.arena.get(node_id).span(), "arrow parameter object pattern cannot be parenthesized");
                return error.ParseError;
            }
            for (obj.props) |p| {
                switch (p) {
                    .kv => |kv| try validateExprAsArrowParam(self, kv.value),
                    .shorthand => {},
                    .spread => |sp| {
                        if (self.arena.get(sp).* == .ident and self.arena.get(sp).ident.is_parenthesized) {
                            try errors_mod.emitErrorAtSpan(self, self.arena.get(sp).span(), "rest property identifier cannot be parenthesized");
                            return error.ParseError;
                        }
                        try validateExprAsArrowParam(self, sp);
                    },
                    else => {
                        try errors_mod.emitErrorAtSpan(self, self.arena.get(node_id).span(), "invalid object pattern in arrow parameter");
                        return error.ParseError;
                    },
                }
            }
        },
        .assign_expr => |a| {
            if (a.is_parenthesized) {
                try errors_mod.emitErrorAtSpan(self, a.span, "arrow parameter cannot be parenthesized");
                return error.ParseError;
            }
            if (a.op != .eq) {
                try errors_mod.emitErrorAtSpan(self, a.span, "invalid parameter initializer");
                return error.ParseError;
            }
            try validateExprAsArrowParam(self, a.left);
        },
        else => {
            try errors_mod.emitErrorAtSpan(self, self.arena.get(node_id).span(), "invalid arrow parameter");
            return error.ParseError;
        },
    }
}

pub fn validateNoCoverInitializedName(self: *Parser, node_id: NodeId) !void {
    const node = self.arena.get(node_id);
    switch (node.*) {
        .object_expr => |obj| {
            if (obj.has_dup_proto) {
                try errors_mod.emitErrorAtSpan(self, obj.span, "duplicate __proto__ property in object literal");
                return error.ParseError;
            }
            for (obj.props) |prop| {
                switch (prop) {
                    .shorthand => |sh| {
                        if (self.arena.get(sh).* == .assign_pat) {
                            try errors_mod.emitErrorAtSpan(self, self.arena.get(sh).span(), "invalid shorthand property initializer");
                            return error.ParseError;
                        }
                    },
                    .kv => |kv| {
                        try validateNoCoverInitializedName(self, kv.value);
                    },
                    else => {},
                }
            }
        },
        .array_expr => |arr| {
            for (arr.elements) |elem| {
                if (elem) |e| try validateNoCoverInitializedName(self, e);
            }
        },
        else => {},
    }
}
pub fn canBeArrowIdent(self: *Parser, kind: TokenKind) bool {
    if (kind == .ident or kind == .kw_async or kind == .kw_yield) return true;
    return switch (kind) {
        .kw_from, .kw_as, .kw_get, .kw_set, .kw_of, .kw_accessor, .kw_using, .kw_abstract, .kw_declare, .kw_namespace, .kw_module, .kw_type, .kw_override, .kw_readonly, .kw_satisfies, .kw_keyof, .kw_infer, .kw_never, .kw_unknown, .kw_is, .kw_enum => true,
        .kw_implements, .kw_interface, .kw_static => !self.opts.is_strict and self.opts.source_type == .script,
        .kw_let => !self.opts.is_strict and self.opts.source_type == .script,
        else => false,
    };
}

pub fn parseAssignExpr(self: *Parser) anyerror!NodeId {
    // single-param no-paren arrow: `item => body` or `type => body` or `async => body`
    if (canBeArrowIdent(self, lexer_util.cur(self).kind) and lexer_util.peek2Kind(self) == .arrow) {
        const id_tok = lexer_util.cur(self);
        if (lexer_util.peek2(self).span.line > id_tok.span.line) {
            try errors_mod.emitError(self, lexer_util.peek2(self), "line terminator not permitted before '=>'");
            return error.ParseError;
        }
        const param = try parseIdentOrKeywordAsIdent(self);
        _ = try lexer_util.expect(self, .arrow);
        return parseArrowBody(self, self.arena.get(param).span(), &.{param}, &.{null}, &.{}, false);
    }
    if (lexer_util.check(self, .kw_yield) and scope_mod.isInsideGeneratorContext(self)) {
        return parseYield(self);
    }
    const left = try parseTernary(self);
    const op: ?ast.AssignOp = switch (lexer_util.cur(self).kind) {
        .eq => .eq,
        .plus_eq => .plus_eq,
        .minus_eq => .minus_eq,
        .star_eq => .star_eq,
        .slash_eq => .slash_eq,
        .percent_eq => .percent_eq,
        .star2_eq => .star2_eq,
        .amp_eq => .amp_eq,
        .pipe_eq => .pipe_eq,
        .caret_eq => .caret_eq,
        .lt2_eq => .lt2_eq,
        .gt2_eq => .gt2_eq,
        .gt3_eq => .gt3_eq,
        .amp2_eq => .amp2_eq,
        .pipe2_eq => .pipe2_eq,
        .question2_eq => .question2_eq,
        else => null,
    };
    if (op) |o| {
        _ = lexer_util.eat(self);
        const right = try parseAssignExpr(self);
        try validateAssignmentTargetStrict(self, left);
        if (o == .eq) {
            try scope_mod.validateAssignment(self, left, right, true);
        } else {
            const left_node = self.arena.get(left);
            switch (left_node.*) {
                .ident => {},
                .member_expr => |m| {
                    if (m.optional) {
                        try errors_mod.emitErrorAtSpan(self, m.span, "invalid assignment target with optional chaining");
                        return error.ParseError;
                    }
                },
                else => {
                    try errors_mod.emitErrorAtSpan(self, left_node.span(), "invalid left-hand side in compound assignment expression");
                    return error.ParseError;
                },
            }
        }
        const left_span = self.arena.get(left).span();
        const right_span = self.arena.get(right).span();
        const sp = ast.Span{ .start = left_span.start, .end = right_span.end, .line = left_span.line, .col = left_span.col };
        return self.arena.push(.{ .assign_expr = .{ .op = o, .left = left, .right = right, .span = sp } });
    }
    if (self.opts.check and self.cover_initialized_name_allowed_depth == 0) {
        try validateNoCoverInitializedName(self, left);
    }
    var expr = left;
    while (self.opts.typescript) {
        if (lexer_util.cur(self).kind == .kw_as) {
            _ = lexer_util.eat(self);
            const type_ann = try ts_mod.parseTsType(self);
            const expr_sp = self.arena.get(expr).span();
            const type_sp = self.arena.get(type_ann).span();
            const sp = ast.Span{ .start = expr_sp.start, .end = type_sp.end, .line = expr_sp.line, .col = expr_sp.col };
            expr = try self.arena.push(.{ .ts_as_expr = .{ .expr = expr, .type_ann = type_ann, .span = sp } });
            continue;
        }
        if (lexer_util.cur(self).kind == .kw_satisfies) {
            _ = lexer_util.eat(self);
            const type_ann = try ts_mod.parseTsType(self);
            const expr_sp = self.arena.get(expr).span();
            const type_sp = self.arena.get(type_ann).span();
            const sp = ast.Span{ .start = expr_sp.start, .end = type_sp.end, .line = expr_sp.line, .col = expr_sp.col };
            expr = try self.arena.push(.{ .ts_satisfies = .{ .expr = expr, .type_ann = type_ann, .span = sp } });
            continue;
        }
        break;
    }
    return expr;
}

pub fn parseTernary(self: *Parser) anyerror!NodeId {
    const test_expr = try parseBinary(self, 0);
    if (lexer_util.eatIf(self, .question) != null) {
        if (self.arena.get(test_expr).* == .arrow_fn and !self.arena.get(test_expr).arrow_fn.is_parenthesized) {
            try errors_mod.emitErrorAtSpan(self, self.arena.get(test_expr).span(), "arrow function cannot be the condition of a ternary without parentheses");
            return error.ParseError;
        }
        const saved_no_in = self.no_in;
        self.no_in = false;
        const consequent = try parseAssignExpr(self);
        self.no_in = saved_no_in;
        _ = try lexer_util.expect(self, .colon);
        const alternate = try parseAssignExpr(self);
        const start = self.arena.get(test_expr).span().start;
        const end = self.arena.get(alternate).span().end;
        return self.arena.push(.{ .cond_expr = .{
            .cond = test_expr,
            .consequent = consequent,
            .alternate = alternate,
            .span = .{ .start = start, .end = end, .line = 0, .col = 0 },
        } });
    }
    return test_expr;
}

pub fn tokenToBinOp(kind: TokenKind) ?BinPrec {
    return switch (kind) {
        .pipe2 => .{ .op = .pipe2, .prec = 4 },
        .amp2 => .{ .op = .amp2, .prec = 5 },
        .question2 => .{ .op = .question2, .prec = 4 },
        .pipe => .{ .op = .pipe, .prec = 6 },
        .caret => .{ .op = .caret, .prec = 7 },
        .amp => .{ .op = .amp, .prec = 8 },
        .eq2 => .{ .op = .eq2, .prec = 9 },
        .eq3 => .{ .op = .eq3, .prec = 9 },
        .bang_eq => .{ .op = .neq, .prec = 9 },
        .bang_eq2 => .{ .op = .neq2, .prec = 9 },
        .lt => .{ .op = .lt, .prec = 10 },
        .lt_eq => .{ .op = .lte, .prec = 10 },
        .gt => .{ .op = .gt, .prec = 10 },
        .gt_eq => .{ .op = .gte, .prec = 10 },
        .kw_instanceof => .{ .op = .instanceof, .prec = 10 },
        .kw_in => .{ .op = .in, .prec = 10 },
        .lt2 => .{ .op = .lt2, .prec = 11 },
        .gt2 => .{ .op = .gt2, .prec = 11 },
        .gt3 => .{ .op = .gt3, .prec = 11 },
        .plus => .{ .op = .plus, .prec = 12 },
        .minus => .{ .op = .minus, .prec = 12 },
        .star => .{ .op = .star, .prec = 13 },
        .slash => .{ .op = .slash, .prec = 13 },
        .percent => .{ .op = .percent, .prec = 13 },
        .star2 => .{ .op = .star2, .prec = 14, .right_assoc = true },
        else => null,
    };
}

pub fn parseBinary(self: *Parser, min_prec: u8) !NodeId {
    var left = try parseUnary(self);
    while (true) {
        const cur_kind = lexer_util.cur(self).kind;
        if (self.opts.typescript and (cur_kind == .kw_as or cur_kind == .kw_satisfies)) {
            if (10 <= min_prec) break;
            const is_as = cur_kind == .kw_as;
            _ = lexer_util.eat(self);
            const type_ann = try ts_mod.parseTsType(self);
            const left_sp = self.arena.get(left).span();
            const type_sp = self.arena.get(type_ann).span();
            const sp = ast.Span{ .start = left_sp.start, .end = type_sp.end, .line = left_sp.line, .col = left_sp.col };
            if (is_as) {
                left = try self.arena.push(.{ .ts_as_expr = .{ .expr = left, .type_ann = type_ann, .span = sp } });
            } else {
                left = try self.arena.push(.{ .ts_satisfies = .{ .expr = left, .type_ann = type_ann, .span = sp } });
            }
            continue;
        }
        if (self.no_in and cur_kind == .kw_in) break;
        const bp = tokenToBinOp(cur_kind) orelse break;
        if (bp.prec <= min_prec) break;
        const unwrapped_left = unwrapTsExpr(self.arena, left);
        if (self.arena.get(unwrapped_left).* == .arrow_fn and !self.arena.get(unwrapped_left).arrow_fn.is_parenthesized) {
            try errors_mod.emitErrorAtSpan(self, self.arena.get(unwrapped_left).span(), "unparenthesized arrow function cannot be operand of binary operator");
            return error.ParseError;
        }
        if (self.arena.get(unwrapped_left).* == .binary_expr and self.arena.get(unwrapped_left).binary_expr.op == .in) {
            const inner_l = self.arena.get(unwrapped_left).binary_expr.left;
            if (self.arena.get(inner_l).* == .ident and self.arena.get(inner_l).ident.name.len > 0 and self.arena.get(inner_l).ident.name[0] == '#') {
                if (bp.prec <= 10) {
                    try errors_mod.emitError(self, lexer_util.cur(self), "cannot chain relational operators on private field in expression");
                    return error.ParseError;
                }
            }
        }
        if (bp.op == .star2 and self.arena.get(unwrapped_left).* == .unary_expr and !self.arena.get(unwrapped_left).unary_expr.is_parenthesized) {
            try errors_mod.emitErrorAtSpan(self, self.arena.get(unwrapped_left).span(), "unparenthesized unary expression can't appear on the left-hand side of '**'");
            return error.ParseError;
        }
        if (bp.op == .question2 and self.arena.get(unwrapped_left).* == .binary_expr) {
            const lb = self.arena.get(unwrapped_left).binary_expr;
            if ((lb.op == .amp2 or lb.op == .pipe2) and !lb.is_parenthesized) {
                try errors_mod.emitErrorAtSpan(self, lb.span, "cannot use '??' unparenthesized within '&&' or '||' expressions");
                return error.ParseError;
            }
        }
        if ((bp.op == .amp2 or bp.op == .pipe2) and self.arena.get(unwrapped_left).* == .binary_expr) {
            const lb = self.arena.get(unwrapped_left).binary_expr;
            if (lb.op == .question2 and !lb.is_parenthesized) {
                try errors_mod.emitErrorAtSpan(self, lb.span, "cannot use '&&' or '||' unparenthesized within '??' expressions");
                return error.ParseError;
            }
        }
        const is_private_in = bp.op == .in and self.arena.get(left).* == .ident and self.arena.get(left).ident.name.len > 0 and self.arena.get(left).ident.name[0] == '#';
        _ = lexer_util.eat(self);
        const next_prec: u8 = if (is_private_in)
            10
        else if (bp.right_assoc)
            bp.prec - 1
        else
            bp.prec;
        const right = try parseBinary(self, next_prec);
        const unwrapped_right = unwrapTsExpr(self.arena, right);
        if (self.arena.get(unwrapped_right).* == .arrow_fn and !self.arena.get(unwrapped_right).arrow_fn.is_parenthesized) {
            try errors_mod.emitErrorAtSpan(self, self.arena.get(unwrapped_right).span(), "unparenthesized arrow function cannot be operand of binary operator");
            return error.ParseError;
        }
        if (bp.op == .question2 and self.arena.get(unwrapped_right).* == .binary_expr) {
            const rb = self.arena.get(unwrapped_right).binary_expr;
            if ((rb.op == .amp2 or rb.op == .pipe2) and !rb.is_parenthesized) {
                try errors_mod.emitErrorAtSpan(self, rb.span, "cannot use '??' unparenthesized within '&&' or '||' expressions");
                return error.ParseError;
            }
        }
        if ((bp.op == .amp2 or bp.op == .pipe2) and self.arena.get(unwrapped_right).* == .binary_expr) {
            const rb = self.arena.get(unwrapped_right).binary_expr;
            if (rb.op == .question2 and !rb.is_parenthesized) {
                try errors_mod.emitErrorAtSpan(self, rb.span, "cannot use '&&' or '||' unparenthesized within '??' expressions");
                return error.ParseError;
            }
        }
        const left_span = self.arena.get(left).span();
        const right_span = self.arena.get(right).span();
        left = try self.arena.push(.{ .binary_expr = .{ .op = bp.op, .left = left, .right = right, .span = .{ .start = left_span.start, .end = right_span.end, .line = left_span.line, .col = left_span.col } } });
    }
    return left;
}

fn isOptionalChain(arena: *const ast.Arena, node_id: NodeId) bool {
    const node = arena.get(node_id);
    return switch (node.*) {
        .member_expr => |m| m.optional or isOptionalChain(arena, m.object),
        .call_expr => |c| c.optional or isOptionalChain(arena, c.callee),
        else => false,
    };
}

fn isSimpleAssignmentTarget(self: *Parser, node_id: NodeId) bool {
    if (isOptionalChain(self.arena, node_id)) return false;
    return switch (self.arena.get(node_id).*) {
        .ident => |i| !std.mem.eql(u8, i.name, "this") and !std.mem.eql(u8, i.name, "super") and (i.name.len == 0 or i.name[0] != '#'),
        .member_expr => true,
        .ts_as_expr => |a| self.opts.typescript and isSimpleAssignmentTarget(self, a.expr),
        .ts_type_assert => |a| self.opts.typescript and isSimpleAssignmentTarget(self, a.expr),
        .ts_satisfies => |a| self.opts.typescript and isSimpleAssignmentTarget(self, a.expr),
        .ts_non_null => |a| self.opts.typescript and isSimpleAssignmentTarget(self, a.expr),
        else => false,
    };
}

fn validateAssignmentTargetStrict(self: *Parser, left: NodeId) !void {
    const is_strict = self.opts.source_type == .module or self.opts.is_strict;
    if (!is_strict) return;
    switch (self.arena.get(left).*) {
        .ident => |i| {
            if (std.mem.eql(u8, i.name, "eval") or std.mem.eql(u8, i.name, "arguments")) {
                try errors_mod.emitErrorAtSpan(self, i.span, "cannot assign to 'eval' or 'arguments' in strict mode");
                return error.ParseError;
            }
        },
        else => {},
    }
}

fn validateUpdateTarget(self: *Parser, node_id: NodeId, op_span: tok.Span) !void {
    if (!isSimpleAssignmentTarget(self, node_id)) {
        try errors_mod.emitErrorAtSpan(self, op_span, "invalid left-hand side in update expression");
        return error.ParseError;
    }
    const is_strict = self.opts.source_type == .module or self.opts.is_strict;
    if (is_strict) {
        switch (self.arena.get(node_id).*) {
            .ident => |i| {
                if (std.mem.eql(u8, i.name, "eval") or std.mem.eql(u8, i.name, "arguments")) {
                    try errors_mod.emitErrorAtSpan(self, op_span, "cannot update 'eval' or 'arguments' in strict mode");
                    return error.ParseError;
                }
            },
            else => {},
        }
    }
}

fn isPrivateDeleteTarget(self: *Parser, node_id: NodeId) bool {
    const node = self.arena.get(node_id);
    return switch (node.*) {
        .ident => |i| i.name.len > 0 and i.name[0] == '#',
        .member_expr => |m| {
            if (!m.computed) {
                if (self.arena.get(m.prop).* == .ident and self.arena.get(m.prop).ident.name.len > 0 and self.arena.get(m.prop).ident.name[0] == '#') return true;
            }
            if (isPrivateDeleteTarget(self, m.object)) return true;
            if (m.computed and isPrivateDeleteTarget(self, m.prop)) return true;
            return false;
        },
        .call_expr => |c| isPrivateDeleteTarget(self, c.callee),
        .unary_expr => |u| isPrivateDeleteTarget(self, u.argument),
        .update_expr => |u| isPrivateDeleteTarget(self, u.argument),
        else => false,
    };
}

pub fn parseUnary(self: *Parser) !NodeId {
    try guards_mod.checkDepth(self);
    defer self.parse_depth -= 1;
    const t = lexer_util.cur(self);
    switch (t.kind) {
        .bang => {
            _ = lexer_util.eat(self);
            const arg = try parseUnary(self);
            const full_sp = tok.Span{ .start = t.span.start, .end = self.arena.get(arg).span().end, .line = t.span.line, .col = t.span.col };
            return self.arena.push(.{ .unary_expr = .{ .op = .bang, .prefix = true, .argument = arg, .span = full_sp } });
        },
        .tilde => {
            _ = lexer_util.eat(self);
            const arg = try parseUnary(self);
            const full_sp = tok.Span{ .start = t.span.start, .end = self.arena.get(arg).span().end, .line = t.span.line, .col = t.span.col };
            return self.arena.push(.{ .unary_expr = .{ .op = .tilde, .prefix = true, .argument = arg, .span = full_sp } });
        },
        .plus => {
            _ = lexer_util.eat(self);
            const arg = try parseUnary(self);
            const full_sp = tok.Span{ .start = t.span.start, .end = self.arena.get(arg).span().end, .line = t.span.line, .col = t.span.col };
            return self.arena.push(.{ .unary_expr = .{ .op = .plus, .prefix = true, .argument = arg, .span = full_sp } });
        },
        .minus => {
            _ = lexer_util.eat(self);
            const arg = try parseUnary(self);
            const full_sp = tok.Span{ .start = t.span.start, .end = self.arena.get(arg).span().end, .line = t.span.line, .col = t.span.col };
            return self.arena.push(.{ .unary_expr = .{ .op = .minus, .prefix = true, .argument = arg, .span = full_sp } });
        },
        .kw_typeof => {
            _ = lexer_util.eat(self);
            const arg = try parseUnary(self);
            const full_sp = tok.Span{ .start = t.span.start, .end = self.arena.get(arg).span().end, .line = t.span.line, .col = t.span.col };
            return self.arena.push(.{ .unary_expr = .{ .op = .typeof, .prefix = true, .argument = arg, .span = full_sp } });
        },
        .kw_void => {
            _ = lexer_util.eat(self);
            const arg = try parseUnary(self);
            const full_sp = tok.Span{ .start = t.span.start, .end = self.arena.get(arg).span().end, .line = t.span.line, .col = t.span.col };
            return self.arena.push(.{ .unary_expr = .{ .op = .void, .prefix = true, .argument = arg, .span = full_sp } });
        },
        .kw_delete => {
            _ = lexer_util.eat(self);
            const arg = try parseUnary(self);
            if (isPrivateDeleteTarget(self, arg)) {
                try errors_mod.emitErrorAtSpan(self, self.arena.get(arg).span(), "cannot delete private element");
                return error.ParseError;
            }
            if ((self.opts.is_strict or self.opts.source_type == .module) and self.arena.get(arg).* == .ident) {
                try errors_mod.emitErrorAtSpan(self, self.arena.get(arg).span(), "delete of an unqualified identifier in strict mode");
                return error.ParseError;
            }
            const full_sp = tok.Span{ .start = t.span.start, .end = self.arena.get(arg).span().end, .line = t.span.line, .col = t.span.col };
            return self.arena.push(.{ .unary_expr = .{ .op = .delete, .prefix = true, .argument = arg, .span = full_sp } });
        },
        .kw_await => {
            if (isInsideStaticBlockDirect(self)) {
                _ = lexer_util.eat(self);
                try errors_mod.emitError(self, t, "'await' cannot be used in a class static block");
                return error.ParseError;
            }
            const allow_top_level_await = self.opts.source_type == .module and self.fn_contexts.items.len == 0;
            const allow_async_function_await = if (scope_mod.currentFnContext(self)) |ctx| ctx.is_async else false;
            if (!allow_top_level_await and !allow_async_function_await) {
                if (self.opts.source_type == .script and !isInsideStaticBlockDirect(self)) {
                    return parsePostfix(self);
                }
                _ = lexer_util.eat(self);
                try errors_mod.emitError(self, t, "await expression is only valid inside an async function or at the top level of a module");
                return error.ParseError;
            }
            _ = lexer_util.eat(self);
            const arg = try parseUnary(self);
            const full_sp = tok.Span{ .start = t.span.start, .end = self.arena.get(arg).span().end, .line = t.span.line, .col = t.span.col };
            return self.arena.push(.{ .await_expr = .{ .argument = arg, .span = full_sp } });
        },
        .plus2 => {
            _ = lexer_util.eat(self);
            const arg = try parseUnary(self);
            try validateUpdateTarget(self, arg, t.span);
            const full_sp = tok.Span{ .start = t.span.start, .end = self.arena.get(arg).span().end, .line = t.span.line, .col = t.span.col };
            return self.arena.push(.{ .update_expr = .{ .op = .plus2, .prefix = true, .argument = arg, .span = full_sp } });
        },
        .minus2 => {
            _ = lexer_util.eat(self);
            const arg = try parseUnary(self);
            try validateUpdateTarget(self, arg, t.span);
            const full_sp = tok.Span{ .start = t.span.start, .end = self.arena.get(arg).span().end, .line = t.span.line, .col = t.span.col };
            return self.arena.push(.{ .update_expr = .{ .op = .minus2, .prefix = true, .argument = arg, .span = full_sp } });
        },
        else => {},
    }
    return parsePostfix(self);
}

pub fn parsePostfix(self: *Parser) !NodeId {
    var node = try parseCallMember(self);
    const prev_sp = self.arena.get(node).span();
    const cur_tok = lexer_util.cur(self);
    if (cur_tok.span.line > prev_sp.line) return node;
    switch (cur_tok.kind) {
        .plus2 => {
            const t = lexer_util.eat(self);
            try validateUpdateTarget(self, node, t.span);
            const full_sp = tok.Span{ .start = prev_sp.start, .end = t.span.end, .line = prev_sp.line, .col = prev_sp.col };
            node = try self.arena.push(.{ .update_expr = .{ .op = .plus2, .prefix = false, .argument = node, .span = full_sp } });
        },
        .minus2 => {
            const t = lexer_util.eat(self);
            try validateUpdateTarget(self, node, t.span);
            const full_sp = tok.Span{ .start = prev_sp.start, .end = t.span.end, .line = prev_sp.line, .col = prev_sp.col };
            node = try self.arena.push(.{ .update_expr = .{ .op = .minus2, .prefix = false, .argument = node, .span = full_sp } });
        },
        else => {},
    }
    return node;
}

pub fn parseCallMember(self: *Parser) anyerror!NodeId {
    var node = try parsePrimary(self);
    while (true) {
        if (self.arena.get(node).* == .arrow_fn and !isExprParenthesized(self.arena, node)) break;
        switch (lexer_util.cur(self).kind) {
            .dot => {
                _ = lexer_util.eat(self);
                const prop_tok = lexer_util.cur(self);
                if (self.arena.get(node).* == .ident and std.mem.eql(u8, self.arena.get(node).ident.name, "super") and prop_tok.kind == .private_name) {
                    try errors_mod.emitErrorAtSpan(self, prop_tok.span, "cannot access private element on 'super'");
                    return error.ParseError;
                }
                const prop = try parseIdentOrKeywordAsIdent(self);
                if (prop_tok.kind == .private_name) {
                    try cls_mod.usePrivateName(self, prop_tok);
                }
                const prop_sp = self.arena.get(prop).span();
                const inner_sp = self.arena.get(node).span();
                const sp = tok.Span{ .start = inner_sp.start, .end = prop_sp.end, .line = inner_sp.line, .col = inner_sp.col };
                node = try self.arena.push(.{ .member_expr = .{ .object = node, .prop = prop, .computed = false, .optional = false, .span = sp } });
            },
            .question_dot => {
                if (self.arena.get(node).* == .ident and std.mem.eql(u8, self.arena.get(node).ident.name, "super")) {
                    try errors_mod.emitErrorAtSpan(self, self.arena.get(node).span(), "cannot use optional chaining on 'super'");
                    return error.ParseError;
                }
                _ = lexer_util.eat(self);
                if (self.opts.typescript and lexer_util.check(self, .lt)) {
                    if (try ts_mod.tryParseTypeArgsBeforeCall(self)) |type_args| {
                        if (lexer_util.check(self, .lparen)) {
                            const call = try parseCallArgs(self);
                            const inner_sp = self.arena.get(node).span();
                            const sp = tok.Span{ .start = inner_sp.start, .end = call.end, .line = inner_sp.line, .col = inner_sp.col };
                            node = try self.arena.push(.{ .call_expr = .{ .callee = node, .type_args = type_args, .args = call.args, .optional = true, .span = sp } });
                            continue;
                        } else {
                            const sp = self.arena.get(node).span();
                            node = try self.arena.push(.{ .ts_instantiation = .{ .expr = node, .type_args = type_args, .span = sp } });
                            continue;
                        }
                    }
                }
                if (lexer_util.check(self, .lparen)) {
                    const call = try parseCallArgs(self);
                    const inner_sp = self.arena.get(node).span();
                    const sp = tok.Span{ .start = inner_sp.start, .end = call.end, .line = inner_sp.line, .col = inner_sp.col };
                    node = try self.arena.push(.{ .call_expr = .{ .callee = node, .type_args = &.{}, .args = call.args, .optional = true, .span = sp } });
                } else if (lexer_util.check(self, .lbracket)) {
                    _ = lexer_util.eat(self);
                    const prop = try parseExpr(self);
                    const rbrack = try lexer_util.expect(self, .rbracket);
                    const inner_sp = self.arena.get(node).span();
                    const sp = tok.Span{ .start = inner_sp.start, .end = rbrack.span.end, .line = inner_sp.line, .col = inner_sp.col };
                    node = try self.arena.push(.{ .member_expr = .{ .object = node, .prop = prop, .computed = true, .optional = true, .span = sp } });
                } else {
                    const prop = try parseIdentOrKeywordAsIdent(self);
                    const prop_sp = self.arena.get(prop).span();
                    const inner_sp = self.arena.get(node).span();
                    const sp = tok.Span{ .start = inner_sp.start, .end = prop_sp.end, .line = inner_sp.line, .col = inner_sp.col };
                    node = try self.arena.push(.{ .member_expr = .{ .object = node, .prop = prop, .computed = false, .optional = true, .span = sp } });
                }
            },
            .lbracket => {
                _ = lexer_util.eat(self);
                const prop = try parseExpr(self);
                const rbrack = try lexer_util.expect(self, .rbracket);
                const inner_sp = self.arena.get(node).span();
                const sp = tok.Span{ .start = inner_sp.start, .end = rbrack.span.end, .line = inner_sp.line, .col = inner_sp.col };
                node = try self.arena.push(.{ .member_expr = .{ .object = node, .prop = prop, .computed = true, .optional = false, .span = sp } });
            },
            .lparen => {
                if (self.arena.get(node).* == .ident and std.mem.eql(u8, self.arena.get(node).ident.name, "super")) {
                    if (self.super_call_allowed_depth == 0) {
                        try errors_mod.emitErrorAtSpan(self, self.arena.get(node).span(), "'super()' is only valid in derived class constructors");
                        return error.ParseError;
                    }
                }
                const lparen = lexer_util.cur(self);
                if (hasLineTerminatorBetween(self, self.arena.get(node).span(), lparen.span) and looksLikeWrappedFunctionIifeContinuation(self, lparen.span.start)) {
                    break;
                }
                if (shouldReportAsiCallContinuation(self, node, lparen)) {
                    try errors_mod.emitErrorAtSpan(self, lparen.span, "unexpected call of previous expression");
                    return error.ParseError;
                }

                const call = try parseCallArgs(self);
                const inner_sp = self.arena.get(node).span();
                const sp = tok.Span{ .start = inner_sp.start, .end = call.end, .line = inner_sp.line, .col = inner_sp.col };
                node = try self.arena.push(.{ .call_expr = .{ .callee = node, .type_args = &.{}, .args = call.args, .optional = false, .span = sp } });
            },
            .bang => if (self.opts.typescript and !guards_mod.hasLineTerminatorBefore(self, lexer_util.cur(self))) {
                const bang_tok = lexer_util.eat(self);
                const inner_sp = self.arena.get(node).span();
                // The non-null assertion `node!` spans from the inner node's
                // start to the bang token's end. Using `inner_sp` for both
                // would drop the `!` from the span and break range-based fixes.
                const sp = tok.Span{
                    .start = inner_sp.start,
                    .end = bang_tok.span.end,
                    .line = inner_sp.line,
                    .col = inner_sp.col,
                };
                node = try self.arena.push(.{ .ts_non_null = .{ .expr = node, .span = sp } });
            } else break,
            .lt, .lt2 => if (self.opts.typescript) {
                if (try ts_mod.tryParseTypeArgsBeforeCall(self)) |type_args| {
                    if (lexer_util.check(self, .lparen)) {
                        const call = try parseCallArgs(self);
                        const inner_sp = self.arena.get(node).span();
                        const sp = tok.Span{ .start = inner_sp.start, .end = call.end, .line = inner_sp.line, .col = inner_sp.col };
                        node = try self.arena.push(.{ .call_expr = .{ .callee = node, .type_args = type_args, .args = call.args, .optional = false, .span = sp } });
                    } else if (lexer_util.check(self, .template_head) or lexer_util.check(self, .template_no_sub)) {
                        if (isOptionalChain(self.arena, node)) {
                            try errors_mod.emitError(self, lexer_util.cur(self), "tagged template cannot be used on an optional chain");
                            return error.ParseError;
                        }
                        const quasi = try parseTemplateLit(self, true);
                        const quasi_sp = self.arena.get(quasi).span();
                        const inner_sp = self.arena.get(node).span();
                        const sp = tok.Span{ .start = inner_sp.start, .end = quasi_sp.end, .line = inner_sp.line, .col = inner_sp.col };
                        node = try self.arena.push(.{ .tagged_template = .{ .tag = node, .quasi = quasi, .span = sp } });
                    } else {
                        const sp = self.arena.get(node).span();
                        node = try self.arena.push(.{ .ts_instantiation = .{ .expr = node, .type_args = type_args, .span = sp } });
                    }
                } else break;
            } else break,
            .template_head, .template_no_sub => {
                if (isOptionalChain(self.arena, node)) {
                    try errors_mod.emitError(self, lexer_util.cur(self), "tagged template cannot be used on an optional chain");
                    return error.ParseError;
                }
                const quasi = try parseTemplateLit(self, true);
                const quasi_sp = self.arena.get(quasi).span();
                const inner_sp = self.arena.get(node).span();
                const sp = tok.Span{ .start = inner_sp.start, .end = quasi_sp.end, .line = inner_sp.line, .col = inner_sp.col };
                node = try self.arena.push(.{ .tagged_template = .{ .tag = node, .quasi = quasi, .span = sp } });
            },
            else => break,
        }
    }
    return node;
}

pub fn shouldReportAsiCallContinuation(self: *Parser, callee: NodeId, lparen: Token) bool {
    if (!self.opts.check) return false;
    if (!hasLineTerminatorBetween(self, self.arena.get(callee).span(), lparen.span)) return false;
    return isPossiblyNonCallableResult(self, callee);
}

fn looksLikeWrappedFunctionIifeContinuation(self: *const Parser, open_paren: u32) bool {
    const start: usize = @intCast(open_paren);
    if (start >= self.src.len or self.src[start] != '(') return false;

    var inner = start + 1;
    skipSpacesAndComments(self.src, &inner);

    if (startsWithKeyword(self.src, inner, "async")) {
        inner += "async".len;
        skipSpacesAndComments(self.src, &inner);
    }

    if (!startsWithKeyword(self.src, inner, "function")) return false;

    const close = findMatchingParen(self.src, start) orelse return false;
    var after = close + 1;
    skipSpacesAndComments(self.src, &after);
    return after < self.src.len and self.src[after] == '(';
}

fn skipSpacesAndComments(src: []const u8, index: *usize) void {
    while (index.* < src.len) {
        switch (src[index.*]) {
            ' ', '\t', '\n', '\r' => index.* += 1,
            '/' => {
                if (index.* + 1 >= src.len) return;
                if (src[index.* + 1] == '/') {
                    index.* += 2;
                    while (index.* < src.len and src[index.*] != '\n' and src[index.*] != '\r') index.* += 1;
                    continue;
                }
                if (src[index.* + 1] == '*') {
                    index.* += 2;
                    while (index.* + 1 < src.len and !(src[index.*] == '*' and src[index.* + 1] == '/')) index.* += 1;
                    if (index.* + 1 < src.len) index.* += 2;
                    continue;
                }
                return;
            },
            else => return,
        }
    }
}

fn startsWithKeyword(src: []const u8, start: usize, keyword: []const u8) bool {
    if (start + keyword.len > src.len) return false;
    if (!std.mem.eql(u8, src[start .. start + keyword.len], keyword)) return false;
    if (start > 0 and isIdentChar(src[start - 1])) return false;
    const end = start + keyword.len;
    return end >= src.len or !isIdentChar(src[end]);
}

fn isIdentChar(ch: u8) bool {
    return std.ascii.isAlphanumeric(ch) or ch == '_' or ch == '$';
}

fn findMatchingParen(src: []const u8, open_index: usize) ?usize {
    var depth: usize = 0;
    var i = open_index;
    while (i < src.len) : (i += 1) {
        const ch = src[i];
        switch (ch) {
            '\'', '"' => {
                const quote = ch;
                i += 1;
                while (i < src.len and src[i] != quote) : (i += 1) {
                    if (src[i] == '\\' and i + 1 < src.len) i += 1;
                }
            },
            '`' => {
                i += 1;
                while (i < src.len and src[i] != '`') : (i += 1) {
                    if (src[i] == '\\' and i + 1 < src.len) {
                        i += 1;
                        continue;
                    }
                }
            },
            '/' => {
                if (i + 1 >= src.len) continue;
                if (src[i + 1] == '/') {
                    i += 2;
                    while (i < src.len and src[i] != '\n' and src[i] != '\r') : (i += 1) {}
                    continue;
                }
                if (src[i + 1] == '*') {
                    i += 2;
                    while (i + 1 < src.len and !(src[i] == '*' and src[i + 1] == '/')) : (i += 1) {}
                    if (i + 1 < src.len) i += 1;
                    continue;
                }
            },
            '(' => depth += 1,
            ')' => {
                depth -= 1;
                if (depth == 0) return i;
            },
            else => {},
        }
    }
    return null;
}

pub fn hasLineTerminatorBetween(self: *Parser, before: ast.Span, after: ast.Span) bool {
    if (after.start <= before.end) return false;
    const start: usize = @intCast(before.end);
    const end: usize = @intCast(after.start);
    return std.mem.indexOfScalar(u8, self.src[start..end], '\n') != null or
        std.mem.indexOfScalar(u8, self.src[start..end], '\r') != null;
}

pub fn isPossiblyNonCallableResult(self: *Parser, node: NodeId) bool {
    return switch (self.arena.get(node).*) {
        .new_expr,
        .await_expr,
        .import_call,
        => true,
        .ts_non_null => |expr| isPossiblyNonCallableResult(self, expr.expr),
        .ts_as_expr => |expr| isPossiblyNonCallableResult(self, expr.expr),
        .ts_satisfies => |expr| isPossiblyNonCallableResult(self, expr.expr),
        .ts_instantiation => |expr| isPossiblyNonCallableResult(self, expr.expr),
        else => false,
    };
}

pub fn parseCallArgs(self: *Parser) !ast.CallResult {
    _ = try lexer_util.expect(self, .lparen);
    var args = std.ArrayListUnmanaged(ast.Argument).empty;
    while (!lexer_util.check(self, .rparen) and !lexer_util.check(self, .eof)) {
        const spread = lexer_util.eatIf(self, .dotdotdot) != null;
        const expr = try parseAssignExpr(self);
        try args.append(self.alloc, .{ .expr = expr, .spread = spread });
        if (lexer_util.eatIf(self, .comma) == null) break;
    }
    const rparen = try lexer_util.expect(self, .rparen);
    return .{ .args = try args.toOwnedSlice(self.alloc), .end = rparen.span.end };
}

pub fn parsePrimary(self: *Parser) anyerror!NodeId {
    const t = lexer_util.cur(self);
    return switch (t.kind) {
        .ident => if (std.mem.eql(u8, t.raw, "undefined")) blk: {
            // `undefined` in expression position is the global undefined
            // reference (not the keyword `null`/`true`/`false`). Emit the
            // dedicated `undefined_ref` AST node so downstream rules and the
            // formatter both see the canonical node. Binding/property-name
            // positions go through `parseIdent`/`parsePropKey` and keep the
            // generic `.ident` node (legal to shadow `undefined` there).
            _ = lexer_util.eat(self);
            break :blk self.arena.push(.{ .undefined_ref = .{ .span = t.span } });
        } else parseIdent(self),
        .private_name => blk: {
            if (self.class_depth == 0 and self.opts.check) {
                try errors_mod.emitError(self, t, "private identifiers are not allowed outside class bodies");
                return error.ParseError;
            }
            if (lexer_util.peek2Kind(self) != .kw_in and self.opts.check) {
                try errors_mod.emitError(self, t, "private identifier is only allowed on the left-hand side of 'in' or in member access");
                return error.ParseError;
            }
            try cls_mod.usePrivateName(self, t);
            break :blk parseIdent(self);
        },
        .number => blk: {
            const num_tok = lexer_util.eat(self);
            if (isInvalidNumericLiteral(num_tok.raw)) {
                try errors_mod.emitError(self, num_tok, "invalid numeric literal");
                return error.ParseError;
            }
            if ((self.opts.is_strict or self.opts.source_type == .module) and !self.opts.typescript and isLegacyOctalOrNonOctalDecimal(num_tok.raw)) {
                try errors_mod.emitError(self, num_tok, "legacy octal and non-octal decimal literals are not allowed in strict mode");
                return error.ParseError;
            }
            break :blk self.arena.push(.{ .num_lit = .{ .raw = num_tok.raw, .span = num_tok.span } });
        },
        .string => parseStrLit(self),
        .regex => blk: {
            const reg_tok = lexer_util.eat(self);
            if (isInvalidRegExpLiteral(reg_tok.raw)) {
                try errors_mod.emitError(self, reg_tok, "invalid regular expression literal");
                return error.ParseError;
            }
            break :blk self.arena.push(.{ .regex_lit = .{ .raw = reg_tok.raw, .span = reg_tok.span } });
        },
        .slash, .slash_eq => blk: {
            const slash_tok = lexer_util.eat(self);
            const reg_tok = self.lexer.reScanRegex(slash_tok);
            if (reg_tok.kind == .invalid or isInvalidRegExpLiteral(reg_tok.raw)) {
                try errors_mod.emitError(self, reg_tok, "invalid regular expression literal");
                return error.ParseError;
            }
            break :blk self.arena.push(.{ .regex_lit = .{ .raw = reg_tok.raw, .span = reg_tok.span } });
        },
        .template_no_sub, .template_head => parseTemplateLit(self, false),
        .kw_true => blk: {
            _ = lexer_util.eat(self);
            break :blk self.arena.push(.{ .bool_lit = .{ .value = true, .span = t.span } });
        },
        .kw_false => blk: {
            _ = lexer_util.eat(self);
            break :blk self.arena.push(.{ .bool_lit = .{ .value = false, .span = t.span } });
        },
        .kw_null => blk: {
            _ = lexer_util.eat(self);
            break :blk self.arena.push(.{ .null_lit = .{ .span = t.span } });
        },
        .kw_this => blk: {
            _ = lexer_util.eat(self);
            break :blk self.arena.push(.{ .ident = .{ .name = t.raw, .span = t.span } });
        },
        .kw_super => blk: {
            if (self.class_depth == 0 and self.super_prop_allowed_depth == 0) {
                try errors_mod.emitError(self, t, "'super' is only valid inside class methods, constructors, or object methods");
                return error.ParseError;
            }
            _ = lexer_util.eat(self);
            break :blk self.arena.push(.{ .ident = .{ .name = t.raw, .span = t.span } });
        },
        .at => cls_mod.parseDecoratedClass(self),
        .kw_new => if (lexer_util.peek2Kind(self) == .dot) parseNewTarget(self) else parseNew(self),
        .kw_function => parseFnExpr(self, false),
        .kw_class => cls_mod.parseClassExpr(self),
        .kw_async => parseAsyncArrowOrExpr(self),
        .kw_yield => blk: {
            const in_gen = if (scope_mod.currentFnContext(self)) |ctx| ctx.is_generator else false;
            if (in_gen or self.opts.source_type == .module or self.opts.is_strict) {
                try errors_mod.emitError(self, t, "'yield' is a reserved identifier in this context");
                return error.ParseError;
            }
            _ = lexer_util.eat(self);
            break :blk self.arena.push(.{ .ident = .{ .name = t.raw, .span = t.span } });
        },
        .kw_await => blk: {
            const in_async = if (scope_mod.currentFnContext(self)) |ctx| ctx.is_async else false;
            if (in_async or self.opts.source_type == .module or isInsideStaticBlockDirect(self)) {
                try errors_mod.emitError(self, t, "'await' is a reserved identifier in this context");
                return error.ParseError;
            }
            _ = lexer_util.eat(self);
            break :blk self.arena.push(.{ .ident = .{ .name = t.raw, .span = t.span } });
        },
        .lparen => parseGroupOrArrow(self),
        .lbracket => parseArrayExpr(self),
        .lbrace => parseObjectExpr(self),
        .lt => if (self.opts.jsx and self.opts.typescript) blk: {
            if (try ts_mod.tryParseGenericArrow(self)) |arrow| break :blk arrow;
            break :blk jsx_mod.parseJsxElement(self);
        } else if (self.opts.jsx)
            jsx_mod.parseJsxElement(self)
        else if (self.opts.typescript) blk: {
            if (try ts_mod.tryParseGenericArrow(self)) |arrow| break :blk arrow;
            break :blk ts_mod.parseTsTypeAssertion(self);
        } else error.ParseError,
        .kw_import => blk: {
            _ = lexer_util.eat(self);
            if (lexer_util.eatIf(self, .dot) != null) {
                const phase_tok = lexer_util.cur(self);
                if (phase_tok.kind == .ident and (std.mem.eql(u8, phase_tok.raw, "defer") or std.mem.eql(u8, phase_tok.raw, "source"))) {
                    _ = lexer_util.eat(self);
                    _ = try lexer_util.expect(self, .lparen);
                    const saved_no_in = self.no_in;
                    self.no_in = false;
                    defer self.no_in = saved_no_in;
                    const source = try parseAssignExpr(self);
                    var dyn_options: ?NodeId = null;
                    if (lexer_util.eatIf(self, .comma) != null) {
                        if (!lexer_util.check(self, .rparen)) {
                            dyn_options = try parseAssignExpr(self);
                            _ = lexer_util.eatIf(self, .comma);
                        }
                    }
                    _ = try lexer_util.expect(self, .rparen);
                    break :blk self.arena.push(.{ .import_call = .{ .source = source, .attributes = &.{}, .options = dyn_options, .span = t.span } });
                }
                const meta = try lexer_util.expect(self, .ident);
                if (!std.mem.eql(u8, meta.raw, "meta")) {
                    try errors_mod.emitError(self, meta, "expected meta after import.");
                    return error.ParseError;
                }
                if (self.opts.source_type != .module) {
                    try errors_mod.emitError(self, t, "import.meta is only valid in modules");
                    return error.ParseError;
                }
                break :blk self.arena.push(.{ .import_meta = .{ .span = t.span } });
            }
            // import(source) or import(source, options)
            _ = try lexer_util.expect(self, .lparen);
            const saved_no_in = self.no_in;
            self.no_in = false;
            defer self.no_in = saved_no_in;
            const source = try parseAssignExpr(self);
            var dyn_options: ?NodeId = null;
            if (lexer_util.eatIf(self, .comma) != null) {
                if (!lexer_util.check(self, .rparen)) {
                    dyn_options = try parseAssignExpr(self);
                    _ = lexer_util.eatIf(self, .comma);
                }
            }
            _ = try lexer_util.expect(self, .rparen);
            break :blk self.arena.push(.{ .import_call = .{ .source = source, .attributes = &.{}, .options = dyn_options, .span = t.span } });
        },
        else => blk: {
            if (switch (t.kind) {
                .kw_from, .kw_as, .kw_get, .kw_set, .kw_of, .kw_accessor, .kw_using, .kw_abstract, .kw_declare, .kw_namespace, .kw_module, .kw_type, .kw_override, .kw_readonly, .kw_satisfies, .kw_keyof, .kw_infer, .kw_never, .kw_unknown, .kw_is, .kw_enum => true,
                .kw_interface, .kw_implements, .kw_static => !self.opts.is_strict and self.opts.source_type != .module,
                .kw_let => (self.opts.source_type == .script and !self.opts.is_strict) or self.opts.typescript,
                else => false,
            }) {
                break :blk parseIdentOrKeywordAsIdent(self);
            }
            if (self.opts.typescript and ts_mod.isTsContextualIdent(t.kind)) {
                break :blk parseIdentOrKeywordAsIdent(self);
            }
            try errors_mod.emitError(self, t, "unexpected token");
            break :blk error.ParseError;
        },
    };
}

pub fn parseIdent(self: *Parser) !NodeId {
    const t = lexer_util.eat(self);
    if (t.kind == .invalid) {
        try errors_mod.emitError(self, t, "invalid identifier or escape sequence");
        return error.ParseError;
    }
    const in_async = scope_mod.isInsideAsyncContext(self);
    if ((in_async or self.opts.source_type == .module or isInsideStaticBlockDirect(self)) and pat_mod.isEscapedName(t.raw, "await")) {
        try errors_mod.emitError(self, t, "'await' cannot be used as an identifier in this context");
        return error.ParseError;
    }
    const in_gen = scope_mod.isInsideGeneratorContext(self);
    if (in_gen and pat_mod.isEscapedName(t.raw, "yield")) {
        try errors_mod.emitError(self, t, "'yield' cannot be used as an identifier in generator functions");
        return error.ParseError;
    }
    var buf: [128]u8 = undefined;
    const unescaped = pat_mod.unescapeIdent(t.raw, &buf);
    if (std.mem.indexOf(u8, t.raw, "\\u") != null and pat_mod.isReservedWordName(unescaped)) {
        try errors_mod.emitError(self, t, "escaped reserved word cannot be used as identifier");
        return error.ParseError;
    }
    if (!self.opts.typescript and (self.opts.source_type == .module or self.opts.is_strict) and (scope_mod.isStrictModeReservedWord(unescaped) or std.mem.eql(u8, unescaped, "yield") or std.mem.eql(u8, unescaped, "let"))) {
        try errors_mod.emitError(self, t, "reserved word cannot be used as identifier in strict mode");
        return error.ParseError;
    }
    if (isInsideStaticBlockDirect(self) and (std.mem.eql(u8, unescaped, "arguments") or std.mem.eql(u8, unescaped, "await"))) {
        try errors_mod.emitError(self, t, "'arguments'/'await' is not allowed in class static block");
        return error.ParseError;
    }
    return self.arena.push(.{ .ident = .{ .name = t.raw, .span = t.span } });
}

pub fn isIdentOrKeyword(kind: tok.TokenKind) bool {
    if (kind == .ident or kind == .private_name) return true;
    const name = @tagName(kind);
    return std.mem.startsWith(u8, name, "kw_");
}

pub fn parseIdentOrKeywordAsIdent(self: *Parser) !NodeId {
    const t = lexer_util.eat(self);
    if (t.kind == .invalid) {
        try errors_mod.emitError(self, t, "invalid identifier or escape sequence");
        return error.ParseError;
    }
    if (!isIdentOrKeyword(t.kind)) {
        try errors_mod.emitError(self, t, "expected identifier name");
        return error.ParseError;
    }
    return self.arena.push(.{ .ident = .{ .name = t.raw, .span = t.span } });
}

fn validateStringEscapes(self: *Parser, raw: []const u8, span: tok.Span) !void {
    const is_strict = (self.opts.is_strict or self.opts.source_type == .module) and !self.opts.typescript;
    var i: usize = 0;
    while (i < raw.len) {
        if (raw[i] == '\\') {
            i += 1;
            if (i >= raw.len) break;
            const c = raw[i];
            if (c == '0') {
                if (i + 1 < raw.len and (raw[i + 1] >= '0' and raw[i + 1] <= '9') and is_strict) {
                    try errors_mod.emitErrorAtSpan(self, span, "octal escape sequences not allowed in strict mode");
                    return error.ParseError;
                }
            } else if ((c >= '1' and c <= '7') and is_strict) {
                try errors_mod.emitErrorAtSpan(self, span, "octal escape sequences not allowed in strict mode");
                return error.ParseError;
            } else if ((c == '8' or c == '9') and is_strict) {
                try errors_mod.emitErrorAtSpan(self, span, "non-octal decimal escape sequences not allowed in strict mode");
                return error.ParseError;
            } else if (c == 'x') {
                if (i + 2 >= raw.len or !std.ascii.isHex(raw[i + 1]) or !std.ascii.isHex(raw[i + 2])) {
                    try errors_mod.emitErrorAtSpan(self, span, "invalid hexadecimal escape sequence in string literal");
                    return error.ParseError;
                }
                i += 2;
            } else if (c == 'u') {
                if (i + 1 < raw.len and raw[i + 1] == '{') {
                    const close = std.mem.indexOfScalarPos(u8, raw, i + 2, '}') orelse {
                        try errors_mod.emitErrorAtSpan(self, span, "unterminated unicode escape sequence in string literal");
                        return error.ParseError;
                    };
                    const hex = raw[i + 2 .. close];
                    if (hex.len == 0) {
                        try errors_mod.emitErrorAtSpan(self, span, "invalid unicode escape sequence in string literal");
                        return error.ParseError;
                    }
                    for (hex) |hc| {
                        if (!std.ascii.isHex(hc)) {
                            try errors_mod.emitErrorAtSpan(self, span, "invalid unicode escape sequence in string literal");
                            return error.ParseError;
                        }
                    }
                    const cp = std.fmt.parseInt(u32, hex, 16) catch {
                        try errors_mod.emitErrorAtSpan(self, span, "unicode codepoint out of range in string literal");
                        return error.ParseError;
                    };
                    if (cp > 0x10FFFF) {
                        try errors_mod.emitErrorAtSpan(self, span, "unicode codepoint out of range in string literal");
                        return error.ParseError;
                    }
                    i = close;
                } else {
                    if (i + 4 >= raw.len) {
                        try errors_mod.emitErrorAtSpan(self, span, "invalid unicode escape sequence in string literal");
                        return error.ParseError;
                    }
                    for (raw[i + 1 .. i + 5]) |hc| {
                        if (!std.ascii.isHex(hc)) {
                            try errors_mod.emitErrorAtSpan(self, span, "invalid unicode escape sequence in string literal");
                            return error.ParseError;
                        }
                    }
                    i += 4;
                }
            }
        }
        i += 1;
    }
}

pub fn parseStrLit(self: *Parser) !NodeId {
    const t = lexer_util.eat(self);
    try validateStringEscapes(self, t.raw, t.span);
    const inner = if (t.raw.len >= 2) t.raw[1 .. t.raw.len - 1] else t.raw;
    return self.arena.push(.{ .str_lit = .{ .raw = t.raw, .value = inner, .span = t.span } });
}

fn validateUntaggedTemplateEscapes(self: *Parser, raw: []const u8, span: tok.Span) !void {
    var i: usize = 0;
    while (i < raw.len) {
        if (raw[i] == '\\') {
            i += 1;
            if (i >= raw.len) break;
            const c = raw[i];
            if (c == '0') {
                if (i + 1 < raw.len and std.ascii.isDigit(raw[i + 1])) {
                    try errors_mod.emitErrorAtSpan(self, span, "octal escape sequences not allowed in template strings");
                    return error.ParseError;
                }
            } else if (c >= '1' and c <= '9') {
                try errors_mod.emitErrorAtSpan(self, span, "octal escape sequences not allowed in template strings");
                return error.ParseError;
            } else if (c == 'x') {
                if (i + 2 >= raw.len or !std.ascii.isHex(raw[i + 1]) or !std.ascii.isHex(raw[i + 2])) {
                    try errors_mod.emitErrorAtSpan(self, span, "invalid hexadecimal escape sequence in template literal");
                    return error.ParseError;
                }
                i += 2;
            } else if (c == 'u') {
                if (i + 1 < raw.len and raw[i + 1] == '{') {
                    const close = std.mem.indexOfScalarPos(u8, raw, i + 2, '}') orelse {
                        try errors_mod.emitErrorAtSpan(self, span, "unterminated unicode escape sequence in template literal");
                        return error.ParseError;
                    };
                    const hex = raw[i + 2 .. close];
                    if (hex.len == 0) {
                        try errors_mod.emitErrorAtSpan(self, span, "invalid unicode escape sequence in template literal");
                        return error.ParseError;
                    }
                    for (hex) |hc| {
                        if (!std.ascii.isHex(hc)) {
                            try errors_mod.emitErrorAtSpan(self, span, "invalid unicode escape sequence in template literal");
                            return error.ParseError;
                        }
                    }
                    const cp = std.fmt.parseInt(u32, hex, 16) catch {
                        try errors_mod.emitErrorAtSpan(self, span, "unicode codepoint out of range in template literal");
                        return error.ParseError;
                    };
                    if (cp > 0x10FFFF) {
                        try errors_mod.emitErrorAtSpan(self, span, "unicode codepoint out of range in template literal");
                        return error.ParseError;
                    }
                    i = close;
                } else {
                    if (i + 4 >= raw.len) {
                        try errors_mod.emitErrorAtSpan(self, span, "invalid unicode escape sequence in template literal");
                        return error.ParseError;
                    }
                    for (raw[i + 1 .. i + 5]) |hc| {
                        if (!std.ascii.isHex(hc)) {
                            try errors_mod.emitErrorAtSpan(self, span, "invalid unicode escape sequence in template literal");
                            return error.ParseError;
                        }
                    }
                    i += 4;
                }
            }
        }
        i += 1;
    }
}

pub fn parseTemplateLit(self: *Parser, is_tagged: bool) !NodeId {
    var quasis = std.ArrayListUnmanaged(ast.TemplateElem).empty;
    var exprs = std.ArrayListUnmanaged(NodeId).empty;
    const head = lexer_util.eat(self);
    if (!is_tagged) try validateUntaggedTemplateEscapes(self, head.raw, head.span);
    try quasis.append(self.alloc, .{ .raw = head.raw, .span = head.span });
    if (head.kind == .template_no_sub) {
        return self.arena.push(.{ .template_lit = .{
            .quasis = try quasis.toOwnedSlice(self.alloc),
            .exprs = &.{},
            .span = head.span,
        } });
    }
    while (true) {
        try exprs.append(self.alloc, try parseExpr(self));
        const mid = lexer_util.eat(self);
        if (mid.kind != .template_middle and mid.kind != .template_tail) {
            try errors_mod.emitError(self, mid, "unexpected token");
            return error.ParseError;
        }
        if (!is_tagged) try validateUntaggedTemplateEscapes(self, mid.raw, mid.span);
        try quasis.append(self.alloc, .{ .raw = mid.raw, .span = mid.span });
        if (mid.kind == .template_tail) break;
    }
    return self.arena.push(.{ .template_lit = .{
        .quasis = try quasis.toOwnedSlice(self.alloc),
        .exprs = try exprs.toOwnedSlice(self.alloc),
        .span = head.span,
    } });
}

fn canBeArrowAfterParen(self: *Parser) bool {
    var scan_lex = self.lexer;
    var depth: usize = 1;
    while (true) {
        const t = scan_lex.next();
        switch (t.kind) {
            .lparen, .lbracket, .lbrace => depth += 1,
            .rparen, .rbracket, .rbrace => {
                depth -= 1;
                if (depth == 0) {
                    const next_t = scan_lex.next();
                    if (next_t.kind == .arrow) return true;
                    if (self.opts.typescript and next_t.kind == .colon) return true;
                    return false;
                }
            },
            .eof, .invalid => return false,
            .semicolon => if (depth == 1) return false,
            else => {},
        }
    }
}

pub fn parseGroupOrArrow(self: *Parser) !NodeId {
    const lparen = try lexer_util.expect(self, .lparen);
    if (lexer_util.check(self, .rparen)) {
        const rparen = lexer_util.eat(self);
        if (self.opts.typescript and lexer_util.check(self, .colon)) {
            _ = lexer_util.eat(self);
            _ = try ts_mod.parseTsType(self);
        }
        if (guards_mod.hasLineTerminatorAfter(self, rparen)) {
            try errors_mod.emitError(self, lexer_util.cur(self), "line terminator not permitted before '=>'");
            return error.ParseError;
        }
        _ = try lexer_util.expect(self, .arrow);
        return parseArrowBody(self, lparen.span, &.{}, &.{}, &.{}, false);
    }
    // Parenthesized expressions and arrow params are ambiguous:
    //   (resolve)       -> grouped expression
    //   (resolve) => x  -> arrow params
    //   (a, b) => x     -> parenthesized arrow params in JS/TS
    // Only attempt the speculative arrow parse when a trailing `=>` or `:` follows the matching `)`.
    if (canBeArrowAfterParen(self)) {
        if (try tryParseParenthesizedArrowParams(self, false)) |arrow| return arrow;
    }
    const expr = try parseExpr(self);
    const rparen = try lexer_util.expect(self, .rparen);
    setExprParenthesized(self.arena, expr);
    if (self.opts.typescript and lexer_util.check(self, .colon)) {
        const colon_snap = ts_mod.saveLexer(self);
        const arena_len = self.arena.nodes.items.len;
        const diag_len = self.diags.items.items.len;
        _ = lexer_util.eat(self);
        const ret_type = ts_mod.parseTsType(self) catch null;
        if (ret_type != null and lexer_util.cur(self).kind == .arrow) {
            if (guards_mod.hasLineTerminatorAfter(self, rparen)) {
                try errors_mod.emitError(self, lexer_util.cur(self), "line terminator not permitted before '=>'");
                return error.ParseError;
            }
            try validateExprAsArrowParam(self, expr);
            _ = lexer_util.eat(self);
            return parseArrowBody(self, lparen.span, &.{expr}, &.{ret_type}, &.{}, false);
        } else {
            ts_mod.restoreLexer(self, colon_snap);
            self.arena.nodes.items.len = arena_len;
            self.diags.items.items.len = diag_len;
        }
    }
    if (lexer_util.cur(self).kind == .arrow) {
        if (guards_mod.hasLineTerminatorAfter(self, rparen)) {
            try errors_mod.emitError(self, lexer_util.cur(self), "line terminator not permitted before '=>'");
            return error.ParseError;
        }
        try validateExprAsArrowParam(self, expr);
        _ = lexer_util.eat(self);
        return parseArrowBody(self, lparen.span, &.{expr}, &.{null}, &.{}, false);
    }
    return expr;
}

pub fn tryParseParenthesizedArrowParams(self: *Parser, is_async: bool) !?NodeId {
    const parent_is_gen = scope_mod.isInsideGeneratorContext(self);
    try scope_mod.pushFnContext(self, is_async, parent_is_gen, true, false);
    defer scope_mod.popFnContext(self);
    const start_tok = lexer_util.cur(self);
    const snap = ts_mod.saveLexer(self);
    const arena_len = self.arena.nodes.items.len;
    const diag_len = self.diags.items.items.len;

    var params = std.ArrayListUnmanaged(NodeId).empty;
    var param_types = std.ArrayListUnmanaged(?NodeId).empty;
    while (!lexer_util.check(self, .rparen) and !lexer_util.check(self, .eof)) {
        if (self.opts.typescript) _ = stmt_mod.eatTsParamModifiers(self);
        const spread = lexer_util.eatIf(self, .dotdotdot) != null;
        const pat = pat_mod.parseBindingPattern(self) catch {
            ts_mod.restoreLexer(self, snap);
            self.arena.nodes.items.len = arena_len;
            self.diags.items.items.len = diag_len;
            return null;
        };
        if (self.opts.typescript) _ = lexer_util.eatIf(self, .question);
        const type_ann: ?NodeId = if (self.opts.typescript and lexer_util.check(self, .colon)) blk: {
            _ = lexer_util.eat(self);
            break :blk ts_mod.parseTsType(self) catch {
                ts_mod.restoreLexer(self, snap);
                self.arena.nodes.items.len = arena_len;
                self.diags.items.items.len = diag_len;
                return null;
            };
        } else null;
        const param = if (lexer_util.check(self, .eq)) blk: {
            _ = lexer_util.eat(self);
            const def = parseAssignExpr(self) catch {
                ts_mod.restoreLexer(self, snap);
                self.arena.nodes.items.len = arena_len;
                self.diags.items.items.len = diag_len;
                return null;
            };
            if (self.arena.get(def).* == .yield_expr) {
                ts_mod.restoreLexer(self, snap);
                self.arena.nodes.items.len = arena_len;
                self.diags.items.items.len = diag_len;
                return null;
            }
            break :blk try self.arena.push(.{ .assign_pat = .{ .left = pat, .right = def, .span = self.arena.get(pat).span() } });
        } else pat;
        const final = if (spread) try self.arena.push(.{ .rest_elem = .{ .argument = param, .span = self.arena.get(param).span() } }) else param;
        try params.append(self.alloc, final);
        try param_types.append(self.alloc, type_ann);
        if (spread) {
            if (lexer_util.check(self, .comma)) {
                ts_mod.restoreLexer(self, snap);
                self.arena.nodes.items.len = arena_len;
                self.diags.items.items.len = diag_len;
                return null;
            }
            break;
        }
        if (lexer_util.eatIf(self, .comma) == null) break;
    }

    const rparen_tok = lexer_util.expect(self, .rparen) catch {
        ts_mod.restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    };
    var has_return_type = false;
    if (self.opts.typescript and lexer_util.check(self, .colon)) {
        has_return_type = true;
        _ = lexer_util.eat(self);
        _ = ts_mod.parseTsType(self) catch {
            ts_mod.restoreLexer(self, snap);
            self.arena.nodes.items.len = arena_len;
            self.diags.items.items.len = diag_len;
            return null;
        };
    }
    if (!has_return_type and guards_mod.hasLineTerminatorAfter(self, rparen_tok)) {
        ts_mod.restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    }
    _ = lexer_util.expect(self, .arrow) catch {
        ts_mod.restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    };

    const arrow = try parseArrowBody(self, start_tok.span, try params.toOwnedSlice(self.alloc), try param_types.toOwnedSlice(self.alloc), &.{}, is_async);
    return arrow;
}

pub fn parseGenericArrow(self: *Parser) !NodeId {
    const start_sp = lexer_util.cur(self).span;
    const type_params = try ts_mod.parseTsTypeParams(self);
    return parseArrowWithTypeParams(self, start_sp, type_params, false);
}

pub fn parseArrowWithTypeParams(self: *Parser, start_sp: tok.Span, type_params: []ast.TsTypeParam, is_async: bool) !NodeId {
    _ = try lexer_util.expect(self, .lparen);
    var params = std.ArrayListUnmanaged(NodeId).empty;
    var param_types = std.ArrayListUnmanaged(?NodeId).empty;
    while (!lexer_util.check(self, .rparen) and !lexer_util.check(self, .eof)) {
        _ = stmt_mod.eatTsParamModifiers(self);
        const spread = lexer_util.eatIf(self, .dotdotdot) != null;
        const pat = try pat_mod.parseBindingPattern(self);
        _ = lexer_util.eatIf(self, .question);
        const type_ann: ?NodeId = if (lexer_util.check(self, .colon)) blk: {
            _ = lexer_util.eat(self);
            break :blk try ts_mod.parseTsType(self);
        } else null;
        const param = if (lexer_util.check(self, .eq)) blk: {
            _ = lexer_util.eat(self);
            const def = try parseAssignExpr(self);
            break :blk try self.arena.push(.{ .assign_pat = .{ .left = pat, .right = def, .span = self.arena.get(pat).span() } });
        } else pat;
        const final = if (spread) try self.arena.push(.{ .rest_elem = .{ .argument = param, .span = self.arena.get(param).span() } }) else param;
        try params.append(self.alloc, final);
        try param_types.append(self.alloc, type_ann);
        if (lexer_util.eatIf(self, .comma) == null) break;
    }
    _ = try lexer_util.expect(self, .rparen);
    if (lexer_util.check(self, .colon)) {
        _ = lexer_util.eat(self);
        _ = try ts_mod.parseTsType(self);
    }
    _ = try lexer_util.expect(self, .arrow);
    return parseArrowBody(self, start_sp, try params.toOwnedSlice(self.alloc), try param_types.toOwnedSlice(self.alloc), type_params, is_async);
}

pub fn parseArrowBody(self: *Parser, start_sp: tok.Span, params: []const NodeId, param_types: []const ?NodeId, type_params: []const ast.TsTypeParam, is_async: bool) !NodeId {
    try scope_mod.pushFnContext(self, is_async, false, true, true);
    defer scope_mod.popFnContext(self);
    try scope_mod.validateParams(self, params);
    const is_expr = !lexer_util.check(self, .lbrace);
    const body = if (is_expr) try parseAssignExpr(self) else try stmt_mod.parseBlock(self);
    try scope_mod.validateFunctionBodyStrict(self, null, params, body);
    const body_sp = self.arena.get(body).span();
    const full_sp = tok.Span{ .start = start_sp.start, .end = body_sp.end, .line = start_sp.line, .col = start_sp.col };
    return self.arena.push(.{ .arrow_fn = .{
        .type_params = try self.alloc.dupe(ast.TsTypeParam, type_params),
        .params = try self.alloc.dupe(NodeId, params),
        .param_types = try self.alloc.dupe(?NodeId, param_types),
        .param_defaults = &.{},
        .body = body,
        .is_async = is_async,
        .is_expr_body = is_expr,
        .span = full_sp,
    } });
}

pub fn parseMemberOnly(self: *Parser) anyerror!NodeId {
    // Like parseCallMember but stops before consuming call args — for `new` callee
    var node = if (lexer_util.check(self, .kw_new)) try parseNew(self) else try parsePrimary(self);
    while (true) {
        switch (lexer_util.cur(self).kind) {
            .dot => {
                _ = lexer_util.eat(self);
                const prop_tok = lexer_util.cur(self);
                if (self.arena.get(node).* == .ident and std.mem.eql(u8, self.arena.get(node).ident.name, "super") and prop_tok.kind == .private_name) {
                    try errors_mod.emitErrorAtSpan(self, prop_tok.span, "cannot access private element on 'super'");
                    return error.ParseError;
                }
                const prop = try parseIdentOrKeywordAsIdent(self);
                if (prop_tok.kind == .private_name) {
                    try cls_mod.usePrivateName(self, prop_tok);
                }
                const prop_sp = self.arena.get(prop).span();
                const inner_sp = self.arena.get(node).span();
                const sp = tok.Span{ .start = inner_sp.start, .end = prop_sp.end, .line = inner_sp.line, .col = inner_sp.col };
                node = try self.arena.push(.{ .member_expr = .{ .object = node, .prop = prop, .computed = false, .optional = false, .span = sp } });
            },
            .lbracket => {
                _ = lexer_util.eat(self);
                const prop = try parseExpr(self);
                const rbrack = try lexer_util.expect(self, .rbracket);
                const inner_sp = self.arena.get(node).span();
                const sp = tok.Span{ .start = inner_sp.start, .end = rbrack.span.end, .line = inner_sp.line, .col = inner_sp.col };
                node = try self.arena.push(.{ .member_expr = .{ .object = node, .prop = prop, .computed = true, .optional = false, .span = sp } });
            },
            else => break,
        }
    }
    return node;
}

pub fn parseNewTarget(self: *Parser) !NodeId {
    const kw = try lexer_util.expect(self, .kw_new);
    _ = try lexer_util.expect(self, .dot);
    const target = lexer_util.eat(self);
    if (target.kind != .ident or !std.mem.eql(u8, target.raw, "target")) {
        try errors_mod.emitError(self, target, "expected target after new.");
        return error.ParseError;
    }
    var has_non_arrow_fn = false;
    for (self.fn_contexts.items) |fc| {
        if (!fc.is_arrow) {
            has_non_arrow_fn = true;
            break;
        }
    }
    if (!has_non_arrow_fn and self.static_block_depth == 0) {
        try errors_mod.emitError(self, kw, "'new.target' is only allowed within functions or class static blocks");
        return error.ParseError;
    }
    return self.arena.push(.{ .new_target = .{ .span = kw.span } });
}

fn hasImportCallBase(arena: *const ast.Arena, node_id: NodeId) bool {
    const node = arena.get(node_id);
    return switch (node.*) {
        .import_call => true,
        .member_expr => |m| hasImportCallBase(arena, m.object),
        .call_expr => |c| hasImportCallBase(arena, c.callee),
        else => false,
    };
}

pub fn parseNew(self: *Parser) anyerror!NodeId {
    const kw = lexer_util.eat(self);
    const callee = try parseMemberOnly(self);
    try validateNoCoverInitializedName(self, callee);
    if (hasImportCallBase(self.arena, callee)) {
        const callee_span = self.arena.get(callee).span();
        if (callee_span.start >= kw.span.end) {
            const between = self.src[kw.span.end..callee_span.start];
            if (std.mem.indexOf(u8, between, "(") == null) {
                try errors_mod.emitErrorAtSpan(self, callee_span, "cannot use 'new' with import");
                return error.ParseError;
            }
        } else {
            try errors_mod.emitErrorAtSpan(self, callee_span, "cannot use 'new' with import");
            return error.ParseError;
        }
    }
    const type_args: []NodeId = if (self.opts.typescript) (try ts_mod.tryParseTypeArgsBeforeCall(self)) orelse &.{} else &.{};
    var args: []ast.Argument = &.{};
    var end: u32 = self.arena.get(callee).span().end;
    if (lexer_util.check(self, .lparen)) {
        const call = try parseCallArgs(self);
        args = call.args;
        end = call.end;
    }
    return self.arena.push(.{ .new_expr = .{ .callee = callee, .type_args = type_args, .args = args, .span = .{ .start = kw.span.start, .end = end, .line = kw.span.line, .col = kw.span.col } } });
}

pub fn parseYield(self: *Parser) !NodeId {
    const kw = lexer_util.eat(self);
    if (isInsideStaticBlockDirect(self)) {
        try errors_mod.emitError(self, kw, "yield expression is not allowed in class static block");
        return error.ParseError;
    }
    const in_generator = if (scope_mod.currentFnContext(self)) |ctx| ctx.is_generator else false;
    if (!in_generator) {
        const is_strict = self.opts.source_type == .module or self.opts.is_strict;
        if (!is_strict) {
            return self.arena.push(.{ .ident = .{ .name = kw.raw, .span = kw.span } });
        }
        try errors_mod.emitError(self, kw, "yield expression is only valid inside a generator function");
        return error.ParseError;
    }
    if (guards_mod.hasLineTerminatorAfter(self, kw) and lexer_util.check(self, .star)) {
        try errors_mod.emitError(self, lexer_util.cur(self), "line terminator not permitted between 'yield' and '*'");
        return error.ParseError;
    }
    const delegate = lexer_util.eatIf(self, .star) != null;
    const arg: ?NodeId = if (!guards_mod.hasLineTerminatorAfter(self, kw) and
        !lexer_util.check(self, .semicolon) and
        !lexer_util.check(self, .rbrace) and
        !lexer_util.check(self, .rparen) and
        !lexer_util.check(self, .rbracket) and
        !lexer_util.check(self, .comma) and
        !lexer_util.check(self, .colon) and
        !lexer_util.check(self, .template_middle) and
        !lexer_util.check(self, .template_tail) and
        !lexer_util.check(self, .eof))
        try parseAssignExpr(self)
    else
        null;
    return self.arena.push(.{ .yield_expr = .{ .argument = arg, .delegate = delegate, .span = kw.span } });
}

pub fn parseAsyncArrowOrExpr(self: *Parser) !NodeId {
    const kw = lexer_util.eat(self);
    // In expression position `async function` is a function expression, not a
    // declaration, so the IIFE keeps its wrapping parens and leading semicolon.
    if (lexer_util.check(self, .kw_function)) return parseFnExpr(self, true);
    if (self.opts.typescript and lexer_util.check(self, .lt)) {
        const snap = ts_mod.saveLexer(self);
        if (ts_mod.parseTsTypeParams(self)) |type_params| {
            if (parseArrowWithTypeParams(self, kw.span, type_params, true)) |arr| {
                return arr;
            } else |_| {}
        } else |_| {}
        ts_mod.restoreLexer(self, snap);
    }
    if (lexer_util.check(self, .lparen)) {
        if (guards_mod.hasLineTerminatorAfter(self, kw)) {
            const snap = ts_mod.saveLexer(self);
            _ = lexer_util.eat(self);
            var depth: usize = 1;
            while (depth > 0 and !lexer_util.check(self, .eof)) {
                if (lexer_util.check(self, .lparen)) depth += 1;
                if (lexer_util.check(self, .rparen)) depth -= 1;
                _ = lexer_util.eat(self);
            }
            if (lexer_util.check(self, .arrow)) {
                try errors_mod.emitError(self, kw, "line terminator not permitted between 'async' and arrow parameters");
                return error.ParseError;
            }
            ts_mod.restoreLexer(self, snap);
            return self.arena.push(.{ .ident = .{ .name = kw.raw, .span = kw.span } });
        }
        const snap = ts_mod.saveLexer(self);
        _ = lexer_util.eat(self);
        if (lexer_util.check(self, .rparen)) {
            _ = lexer_util.eat(self);
            if (self.opts.typescript and lexer_util.check(self, .colon)) {
                const snap_ret = ts_mod.saveLexer(self);
                _ = lexer_util.eat(self);
                if (ts_mod.parseTsType(self)) |_| {
                    if (lexer_util.check(self, .arrow)) {
                        _ = lexer_util.eat(self);
                        return parseArrowBody(self, kw.span, &.{}, &.{}, &.{}, true);
                    }
                } else |_| {}
                ts_mod.restoreLexer(self, snap_ret);
            }
            if (lexer_util.check(self, .arrow)) {
                _ = lexer_util.eat(self);
                return parseArrowBody(self, kw.span, &.{}, &.{}, &.{}, true);
            }
            ts_mod.restoreLexer(self, snap);
            return self.arena.push(.{ .ident = .{ .name = kw.raw, .span = kw.span } });
        }
        if (canBeArrowAfterParen(self)) {
            if (try tryParseParenthesizedArrowParams(self, true)) |arrow_node| {
                self.arena.getMut(arrow_node).arrow_fn.is_async = true;
                return arrow_node;
            }
        }
        ts_mod.restoreLexer(self, snap);
        return self.arena.push(.{ .ident = .{ .name = kw.raw, .span = kw.span } });
    }
    if (lexer_util.check(self, .ident) or ts_mod.isArrowParamIdent(lexer_util.cur(self).kind)) {
        if (guards_mod.hasLineTerminatorAfter(self, kw)) {
            return self.arena.push(.{ .ident = .{ .name = kw.raw, .span = kw.span } });
        }
        const snap = ts_mod.saveLexer(self);
        const param = try parseIdentOrKeywordAsIdent(self);
        if (lexer_util.check(self, .arrow)) {
            if (guards_mod.hasLineTerminatorAfter(self, lexer_util.cur(self))) {
                ts_mod.restoreLexer(self, snap);
                return self.arena.push(.{ .ident = .{ .name = kw.raw, .span = kw.span } });
            }
            _ = lexer_util.eat(self);
            return parseArrowBody(self, kw.span, &.{param}, &.{null}, &.{}, true);
        }
        ts_mod.restoreLexer(self, snap);
        return self.arena.push(.{ .ident = .{ .name = kw.raw, .span = kw.span } });
    }
    return self.arena.push(.{ .ident = .{ .name = "async", .span = kw.span } });
}

pub fn parseArrayExpr(self: *Parser) !NodeId {
    const open = lexer_util.eat(self);
    self.cover_initialized_name_allowed_depth += 1;
    defer self.cover_initialized_name_allowed_depth -= 1;
    var elems = std.ArrayListUnmanaged(?NodeId).empty;
    var has_trailing_comma = false;
    while (!lexer_util.check(self, .rbracket) and !lexer_util.check(self, .eof)) {
        has_trailing_comma = false;
        if (lexer_util.check(self, .comma)) {
            try elems.append(self.alloc, null);
            _ = lexer_util.eat(self);
            continue;
        }
        const spread = lexer_util.eatIf(self, .dotdotdot) != null;
        const saved_no_in = self.no_in;
        self.no_in = false;
        defer self.no_in = saved_no_in;
        const expr = try parseAssignExpr(self);
        const elem = if (spread) try self.arena.push(.{ .spread_elem = .{ .argument = expr, .span = self.arena.get(expr).span() } }) else expr;
        try elems.append(self.alloc, elem);
        if (lexer_util.eatIf(self, .comma) == null) break;
        has_trailing_comma = true;
    }
    const close = try lexer_util.expect(self, .rbracket);
    const span = ast.Span{ .start = open.span.start, .end = close.span.end, .line = open.span.line, .col = open.span.col };
    return self.arena.push(.{ .array_expr = .{ .elements = try elems.toOwnedSlice(self.alloc), .has_trailing_comma = has_trailing_comma, .span = span } });
}

pub fn parseObjectExpr(self: *Parser) !NodeId {
    const open = lexer_util.eat(self);
    self.cover_initialized_name_allowed_depth += 1;
    defer self.cover_initialized_name_allowed_depth -= 1;
    var props = std.ArrayListUnmanaged(ast.ObjectProp).empty;
    var has_trailing_comma = false;
    var has_seen_proto = false;
    var has_dup_proto = false;
    while (!lexer_util.check(self, .rbrace) and !lexer_util.check(self, .eof)) {
        has_trailing_comma = false;
        if (lexer_util.check(self, .dotdotdot)) {
            _ = lexer_util.eat(self);
            const saved_no_in = self.no_in;
            self.no_in = false;
            defer self.no_in = saved_no_in;
            const arg = try parseAssignExpr(self);
            try props.append(self.alloc, .{ .spread = arg });
        } else {
            if (lexer_util.cur(self).kind == .kw_async and cls_mod.isAsyncAccessorStart(self)) {
                try errors_mod.emitError(self, lexer_util.cur(self), "unexpected token");
                return error.ParseError;
            }
            if (lexer_util.cur(self).kind == .kw_async and (cls_mod.isAsyncMemberModifier(self) or lexer_util.peek2Kind(self) == .star)) {
                if (lexer_util.peek2(self).span.line > lexer_util.cur(self).span.line) {
                    try errors_mod.emitError(self, lexer_util.cur(self), "no line terminator is allowed after 'async'");
                    return error.ParseError;
                }
            }
            const is_async = lexer_util.cur(self).kind == .kw_async and (cls_mod.isAsyncMemberModifier(self) or lexer_util.peek2Kind(self) == .star);
            if (is_async) _ = lexer_util.eat(self);
            const is_generator = lexer_util.eatIf(self, .star) != null;

            var accessor_kind: ?ast.ClassMemberKind = null;
            if (!is_async and !is_generator and isObjectAccessorPrefix(self)) {
                accessor_kind = if (lexer_util.cur(self).kind == .kw_get) .getter else .setter;
                _ = lexer_util.eat(self);
            }

            const pk = try parsePropKey(self);
            if (self.arena.get(pk.key).* == .ident and std.mem.startsWith(u8, self.arena.get(pk.key).ident.name, "#")) {
                try errors_mod.emitErrorAtSpan(self, self.arena.get(pk.key).span(), "private identifier is not allowed in object literal");
                return error.ParseError;
            }
            if ((is_generator or is_async) and !lexer_util.check(self, .lparen)) {
                try errors_mod.emitError(self, lexer_util.cur(self), "generator or async property in object literal must be a method");
                return error.ParseError;
            }
            const type_params: []ast.TsTypeParam = if (self.opts.typescript and lexer_util.check(self, .lt)) try ts_mod.parseTsTypeParams(self) else &.{};
            if (lexer_util.check(self, .colon)) {
                _ = lexer_util.eat(self);
                if (!pk.computed) {
                    const key_node = self.arena.get(pk.key);
                    const key_name = switch (key_node.*) {
                        .ident => |i| i.name,
                        .str_lit => |s| blk: {
                            var v = s.raw;
                            if (v.len >= 2 and (v[0] == '"' or v[0] == '\'') and v[v.len - 1] == v[0]) {
                                v = v[1 .. v.len - 1];
                            }
                            break :blk v;
                        },
                        else => "",
                    };
                    if (std.mem.eql(u8, key_name, "__proto__")) {
                        if (has_seen_proto) {
                            has_dup_proto = true;
                        }
                        has_seen_proto = true;
                    }
                }
                const saved_no_in = self.no_in;
                self.no_in = false;
                defer self.no_in = saved_no_in;
                const val = try parseAssignExpr(self);
                try props.append(self.alloc, .{ .kv = .{ .key = pk.key, .value = val, .computed = pk.computed, .span = self.arena.get(pk.key).span() } });
            } else if (lexer_util.check(self, .lparen)) {
                self.super_prop_allowed_depth += 1;
                defer self.super_prop_allowed_depth -= 1;
                try scope_mod.pushFnContext(self, is_async, is_generator, false, false);
                defer scope_mod.popFnContext(self);
                const parsed_params = try stmt_mod.parseFnParams(self);
                if (accessor_kind == .setter) {
                    if (parsed_params.params.len != 1 or self.arena.get(parsed_params.params[0]).* == .rest_elem) {
                        try errors_mod.emitError(self, lexer_util.cur(self), "setter must have exactly one formal parameter");
                        return error.ParseError;
                    }
                } else if (accessor_kind == .getter) {
                    if (parsed_params.params.len != 0) {
                        try errors_mod.emitError(self, lexer_util.cur(self), "getter must have no formal parameters");
                        return error.ParseError;
                    }
                }
                const return_type: ?NodeId = if (self.opts.typescript and lexer_util.check(self, .colon)) blk: {
                    _ = lexer_util.eat(self);
                    break :blk try ts_mod.parseTsType(self);
                } else null;
                const body = try scope_mod.parseFunctionBodyNode(self, is_async, is_generator, false);
                try scope_mod.validateFunctionBodyStrict(self, null, parsed_params.params, body);
                const fn_node = try self.arena.push(.{ .fn_expr = .{ .id = null, .type_params = type_params, .params = parsed_params.params, .param_decorators = parsed_params.param_decorators, .param_types = parsed_params.param_types, .param_defaults = parsed_params.param_defaults, .param_access = parsed_params.param_access, .param_readonly = parsed_params.param_readonly, .body = body, .return_type = return_type, .is_async = is_async, .is_generator = is_generator, .span = self.arena.get(pk.key).span() } });
                try props.append(self.alloc, .{ .method = .{ .key = pk.key, .value = fn_node, .kind = accessor_kind orelse .method, .computed = pk.computed, .span = self.arena.get(pk.key).span() } });
            } else if (lexer_util.check(self, .eq)) {
                if (self.opts.is_strict or self.opts.source_type == .module) {
                    if (self.arena.get(pk.key).* == .ident) {
                        const id = self.arena.get(pk.key).ident;
                        var buf: [128]u8 = undefined;
                        const unescaped = pat_mod.unescapeIdent(id.name, &buf);
                        if (pat_mod.isReservedIdentName(id.name) or scope_mod.isStrictModeReservedWord(unescaped) or pat_mod.isEscapedName(id.name, "let") or pat_mod.isEscapedName(id.name, "yield")) {
                            try errors_mod.emitErrorAtSpan(self, id.span, "reserved word cannot be used as shorthand property");
                            return error.ParseError;
                        }
                    }
                }
                _ = lexer_util.eat(self);
                const saved_no_in = self.no_in;
                self.no_in = false;
                defer self.no_in = saved_no_in;
                const val = try parseAssignExpr(self);
                const assign_pat = try self.arena.push(.{ .assign_pat = .{ .left = pk.key, .right = val, .span = self.arena.get(pk.key).span() } });
                try props.append(self.alloc, .{ .shorthand = assign_pat });
            } else {
                if (pk.computed or self.arena.get(pk.key).* != .ident) {
                    try errors_mod.emitErrorAtSpan(self, self.arena.get(pk.key).span(), "shorthand property must be an identifier reference");
                    return error.ParseError;
                }
                const id = self.arena.get(pk.key).ident;
                var buf: [128]u8 = undefined;
                const unescaped = pat_mod.unescapeIdent(id.name, &buf);
                if (self.opts.is_strict or self.opts.source_type == .module) {
                    if (pat_mod.isReservedIdentName(id.name) or scope_mod.isStrictModeReservedWord(unescaped) or pat_mod.isEscapedName(id.name, "let") or pat_mod.isEscapedName(id.name, "yield")) {
                        try errors_mod.emitErrorAtSpan(self, id.span, "reserved word cannot be used as shorthand property");
                        return error.ParseError;
                    }
                }
                if (pat_mod.isReservedWordName(unescaped)) {
                    try errors_mod.emitErrorAtSpan(self, id.span, "reserved word cannot be used as shorthand property");
                    return error.ParseError;
                }
                if (isInsideStaticBlockDirect(self) and std.mem.eql(u8, unescaped, "await")) {
                    try errors_mod.emitErrorAtSpan(self, id.span, "'await' cannot be used as shorthand property in static block");
                    return error.ParseError;
                }
                try props.append(self.alloc, .{ .shorthand = pk.key });
            }
        }
        if (lexer_util.eatIf(self, .comma) == null) break;
        has_trailing_comma = true;
    }
    const close = try lexer_util.expect(self, .rbrace);
    const full_sp = tok.Span{ .start = open.span.start, .end = close.span.end, .line = open.span.line, .col = open.span.col };
    return self.arena.push(.{ .object_expr = .{ .props = try props.toOwnedSlice(self.alloc), .has_trailing_comma = has_trailing_comma, .has_dup_proto = has_dup_proto, .span = full_sp } });
}

pub fn isObjectAccessorPrefix(self: *Parser) bool {
    const accessor = lexer_util.cur(self).kind;
    if (accessor != .kw_get and accessor != .kw_set) return false;

    const snap = ts_mod.saveLexer(self);
    defer ts_mod.restoreLexer(self, snap);

    _ = lexer_util.eat(self);

    // `{ get() {} }` / `{ set() {} }` are ordinary methods named
    // "get" / "set", not accessors.
    if (lexer_util.check(self, .lparen)) return false;

    return cls_mod.isClassMemberNameStart(lexer_util.cur(self).kind);
}

pub fn isKeyword(kind: TokenKind) bool {
    return switch (kind) {
        .kw_var,
        .kw_let,
        .kw_const,
        .kw_function,
        .kw_return,
        .kw_if,
        .kw_else,
        .kw_for,
        .kw_while,
        .kw_do,
        .kw_break,
        .kw_continue,
        .kw_switch,
        .kw_case,
        .kw_default,
        .kw_throw,
        .kw_try,
        .kw_catch,
        .kw_finally,
        .kw_new,
        .kw_delete,
        .kw_typeof,
        .kw_instanceof,
        .kw_void,
        .kw_in,
        .kw_of,
        .kw_class,
        .kw_extends,
        .kw_super,
        .kw_this,
        .kw_import,
        .kw_export,
        .kw_from,
        .kw_as,
        .kw_async,
        .kw_await,
        .kw_yield,
        .kw_static,
        .kw_get,
        .kw_set,
        .kw_true,
        .kw_false,
        .kw_null,
        .kw_with,
        .kw_debugger,
        .kw_type,
        .kw_interface,
        .kw_namespace,
        .kw_declare,
        .kw_abstract,
        .kw_override,
        .kw_accessor,
        .kw_implements,
        .kw_readonly,
        .kw_satisfies,
        .kw_keyof,
        .kw_infer,
        .kw_never,
        .kw_unknown,
        .kw_is,
        .kw_enum,
        .kw_module,
        => true,
        else => false,
    };
}

fn isInvalidNumericLiteral(raw: []const u8) bool {
    var r = raw;
    const is_bigint = r.len > 0 and r[r.len - 1] == 'n';
    const is_hex = std.mem.startsWith(u8, r, "0x") or std.mem.startsWith(u8, r, "0X");
    const is_bin = std.mem.startsWith(u8, r, "0b") or std.mem.startsWith(u8, r, "0B");
    const is_oct = std.mem.startsWith(u8, r, "0o") or std.mem.startsWith(u8, r, "0O");
    if (is_bigint) {
        r = r[0 .. r.len - 1];
        if (std.mem.indexOfScalar(u8, r, '.') != null) return true;
        if (!is_hex and !is_bin and !is_oct and (std.mem.indexOfScalar(u8, r, 'e') != null or std.mem.indexOfScalar(u8, r, 'E') != null)) return true;
        if (r.len > 1 and r[0] == '0' and !is_hex and !is_bin and !is_oct and (r[1] >= '0' and r[1] <= '9' or r[1] == '_')) return true;
    }
    if (r.len == 0) return false;
    if (r.len > 1 and r[0] == '0' and r[1] != 'x' and r[1] != 'X' and r[1] != 'b' and r[1] != 'B' and r[1] != 'o' and r[1] != 'O' and r[1] != '.') {
        if (std.mem.indexOf(u8, r, "_") != null) return true;
    }
    if (r.len >= 2 and (is_hex or is_bin or is_oct)) {
        if (r.len == 2) return true;
        if (r.len > 2 and r[2] == '_') return true;
    }
    if (std.mem.indexOf(u8, raw, "_") == null) return false;
    if (r[0] == '_' or r[r.len - 1] == '_') return true;
    if (std.mem.indexOf(u8, r, "__") != null) return true;
    if (std.mem.indexOf(u8, r, "_.") != null or std.mem.indexOf(u8, r, "._") != null) return true;
    if (!is_hex and (std.mem.indexOf(u8, r, "_e") != null or std.mem.indexOf(u8, r, "_E") != null or std.mem.indexOf(u8, r, "e_") != null or std.mem.indexOf(u8, r, "E_") != null)) return true;
    if (std.mem.indexOf(u8, r, "_+") != null or std.mem.indexOf(u8, r, "+_") != null or std.mem.indexOf(u8, r, "_-") != null or std.mem.indexOf(u8, r, "-_") != null) return true;
    if (std.mem.indexOf(u8, r, "0x_") != null or std.mem.indexOf(u8, r, "0X_") != null or std.mem.indexOf(u8, r, "0b_") != null or std.mem.indexOf(u8, r, "0B_") != null or std.mem.indexOf(u8, r, "0o_") != null or std.mem.indexOf(u8, r, "0O_") != null) return true;
    return false;
}

fn isValidRegExpIdent(name: []const u8) bool {
    if (name.len == 0) return false;
    var idx: usize = 0;
    var is_first = true;
    while (idx < name.len) {
        if (name[idx] == '\\' and idx + 1 < name.len and name[idx + 1] == 'u') {
            if (idx + 2 < name.len and name[idx + 2] == '{') {
                const close = std.mem.indexOfScalarPos(u8, name, idx + 3, '}') orelse return false;
                const hex = name[idx + 3 .. close];
                if (!Lexer.isValidHexDigitsOnly(hex)) return false;
                const cp = std.fmt.parseInt(u21, hex, 16) catch return false;
                if (!Lexer.isValidIdentEscape(cp, is_first)) return false;
                idx = close + 1;
            } else if (idx + 5 < name.len) {
                const hex = name[idx + 2 .. idx + 6];
                if (hex.len != 4) return false;
                if (!Lexer.isValidHexDigitsOnly(hex)) return false;
                const cp = std.fmt.parseInt(u21, hex, 16) catch return false;
                if (!Lexer.isValidIdentEscape(cp, is_first)) return false;
                idx += 6;
            } else return false;
        } else {
            const ch = name[idx];
            if (ch > 127) {
                const u_len = std.unicode.utf8ByteSequenceLength(ch) catch return false;
                if (idx + u_len > name.len) return false;
                const cp = std.unicode.utf8Decode(name[idx .. idx + u_len]) catch return false;
                if (!Lexer.isValidIdentEscape(cp, is_first)) return false;
                idx += u_len;
            } else {
                if (is_first) {
                    if (!std.ascii.isAlphabetic(ch) and ch != '_' and ch != '$') return false;
                } else {
                    if (!std.ascii.isAlphanumeric(ch) and ch != '_' and ch != '$') return false;
                }
                idx += 1;
            }
        }
        is_first = false;
    }
    return true;
}

fn isInvalidRegExpLiteral(raw: []const u8) bool {
    const last_slash = std.mem.lastIndexOfScalar(u8, raw, '/') orelse return false;
    if (last_slash == 0) return false;
    const pattern = raw[1..last_slash];
    const flags = raw[last_slash + 1 ..];
    const has_u_or_v = std.mem.indexOfScalar(u8, flags, 'u') != null or std.mem.indexOfScalar(u8, flags, 'v') != null;

    var named_groups: [64][]const u8 = undefined;
    var named_groups_len: usize = 0;
    var num_capturing_groups: usize = 0;

    var gi: usize = 0;
    while (gi < pattern.len) {
        if (pattern[gi] == '\\') {
            gi += 2;
            continue;
        }
        if (pattern[gi] == '[') {
            gi += 1;
            while (gi < pattern.len and pattern[gi] != ']') {
                if (pattern[gi] == '\\') gi += 2 else gi += 1;
            }
            if (gi < pattern.len) gi += 1;
            continue;
        }
        if (pattern[gi] == '(') {
            if (gi + 1 < pattern.len and pattern[gi + 1] == '?') {
                if (gi + 2 < pattern.len and pattern[gi + 2] == '<') {
                    if (gi + 3 < pattern.len and pattern[gi + 3] != '=' and pattern[gi + 3] != '!') {
                        num_capturing_groups += 1;
                        if (std.mem.indexOfScalarPos(u8, pattern, gi + 3, '>')) |close_gt| {
                            const gname = pattern[gi + 3 .. close_gt];
                            for (named_groups[0..named_groups_len]) |existing| {
                                if (std.mem.eql(u8, existing, gname)) {
                                    return true; // duplicate named group
                                }
                            }
                            if (named_groups_len < 64) {
                                named_groups[named_groups_len] = gname;
                                named_groups_len += 1;
                            }
                        }
                    }
                }
            } else {
                num_capturing_groups += 1;
            }
        }
        gi += 1;
    }

    var in_class = false;
    var i: usize = 0;
    while (i < pattern.len) {
        if (pattern[i] == '\\') {
            i += 1;
            if (i >= pattern.len) return true;
            const ch = pattern[i];
            if (ch == 'u' and i + 1 < pattern.len and pattern[i + 1] == '{') {
                const close = std.mem.indexOfScalarPos(u8, pattern, i + 2, '}') orelse return true;
                const hex = pattern[i + 2 .. close];
                if (hex.len == 0) return true;
                for (hex) |hc| {
                    if (!std.ascii.isHex(hc)) return true;
                }
                if (std.fmt.parseInt(u21, hex, 16)) |cp| {
                    if (cp > 0x10FFFF) return true;
                } else |_| return true;
                i = close + 1;
                continue;
            }
            if (ch == 'k') {
                if (i + 1 < pattern.len and pattern[i + 1] == '<') {
                    const close_gt = std.mem.indexOfScalarPos(u8, pattern, i + 2, '>') orelse return true;
                    const gname = pattern[i + 2 .. close_gt];
                    if (!isValidRegExpIdent(gname)) return true;
                    var found_group = false;
                    for (named_groups[0..named_groups_len]) |existing| {
                        if (std.mem.eql(u8, existing, gname)) {
                            found_group = true;
                            break;
                        }
                    }
                    if (!found_group) return true;
                    i = close_gt + 1;
                    continue;
                } else if (has_u_or_v or named_groups_len > 0) {
                    return true;
                }
            }
            if (has_u_or_v) {
                const is_valid_u_esc = switch (ch) {
                    '^', '$', '\\', '.', '*', '+', '?', '(', ')', '[', ']', '{', '}', '|', '/' => true,
                    '-' => in_class,
                    'f', 'n', 'r', 't', 'v', 'b', 'B', '0', 'c', 'x', 'u', 'd', 'D', 's', 'S', 'w', 'W', 'p', 'P' => true,
                    'k' => true,
                    '1'...'9' => true,
                    else => false,
                };
                if (!is_valid_u_esc) return true;
                if (ch == '0' and i + 1 < pattern.len and std.ascii.isDigit(pattern[i + 1])) return true;
                if (ch >= '1' and ch <= '9') {
                    var ref_end = i;
                    while (ref_end < pattern.len and std.ascii.isDigit(pattern[ref_end])) : (ref_end += 1) {}
                    const ref_num = std.fmt.parseInt(usize, pattern[i..ref_end], 10) catch 0;
                    if (ref_num > num_capturing_groups) return true;
                    i = ref_end;
                    continue;
                }
                if (ch == 'c' and (i + 1 >= pattern.len or !std.ascii.isAlphabetic(pattern[i + 1]))) return true;
            }
            i += 1;
            continue;
        }

        if (pattern[i] == '[') {
            in_class = true;
            i += 1;
            continue;
        }

        if (pattern[i] == ']' and in_class) {
            in_class = false;
            i += 1;
            continue;
        }

        if (in_class) {
            if (has_u_or_v and pattern[i] == '-') {
                if (i >= 2 and pattern[i - 2] == '\\' and (pattern[i - 1] == 'd' or pattern[i - 1] == 'D' or pattern[i - 1] == 's' or pattern[i - 1] == 'S' or pattern[i - 1] == 'w' or pattern[i - 1] == 'W' or pattern[i - 1] == 'p' or pattern[i - 1] == 'P')) {
                    return true;
                }
                if (i + 2 < pattern.len and pattern[i + 1] == '\\' and (pattern[i + 2] == 'd' or pattern[i + 2] == 'D' or pattern[i + 2] == 's' or pattern[i + 2] == 'S' or pattern[i + 2] == 'w' or pattern[i + 2] == 'W' or pattern[i + 2] == 'p' or pattern[i + 2] == 'P')) {
                    return true;
                }
            }
        }

        if (!in_class) {
            if (has_u_or_v and (pattern[i] == ']' or pattern[i] == '}')) {
                return true;
            }

            if (pattern[i] == '*' or pattern[i] == '+') {
                if (i == 0 or pattern[i - 1] == '(' or pattern[i - 1] == '|') {
                    return true;
                }
            } else if (pattern[i] == '?') {
                if (i == 0 or pattern[i - 1] == '|') {
                    return true;
                }
            }

            if (pattern[i] == '{') {
                if (std.mem.indexOfScalarPos(u8, pattern, i + 1, '}')) |close_b| {
                    const brace_content = pattern[i + 1 .. close_b];
                    var is_quantifier = true;
                    var comma_count: usize = 0;
                    for (brace_content) |bc| {
                        if (std.ascii.isDigit(bc)) {} else if (bc == ',') {
                            comma_count += 1;
                        } else {
                            is_quantifier = false;
                            break;
                        }
                    }
                    if (is_quantifier and comma_count <= 1 and brace_content.len > 0) {
                        if (i == 0 or pattern[i - 1] == '(' or pattern[i - 1] == '|') {
                            return true;
                        }
                        if (comma_count == 1) {
                            const cpos = std.mem.indexOfScalar(u8, brace_content, ',').?;
                            const min_str = brace_content[0..cpos];
                            const max_str = brace_content[cpos + 1 ..];
                            if (min_str.len > 0 and max_str.len > 0) {
                                const min_v = std.fmt.parseInt(u64, min_str, 10) catch 0;
                                const max_v = std.fmt.parseInt(u64, max_str, 10) catch 0;
                                if (min_v > max_v) return true;
                            }
                        }
                        i = close_b + 1;
                        continue;
                    } else if (has_u_or_v) {
                        return true;
                    }
                } else if (has_u_or_v) {
                    return true;
                }
            }

            if (pattern[i] == '(' and i + 1 < pattern.len and pattern[i + 1] == '?') {
                if (i + 2 >= pattern.len) return true;
                const next_ch = pattern[i + 2];
                if (next_ch == '<') {
                    if (i + 3 < pattern.len and (pattern[i + 3] == '=' or pattern[i + 3] == '!')) {
                        // Lookbehind: find closing ')'
                        var depth: usize = 1;
                        var scan = i + 4;
                        var in_sub_class = false;
                        while (scan < pattern.len and depth > 0) : (scan += 1) {
                            if (pattern[scan] == '\\') {
                                scan += 1;
                                continue;
                            }
                            if (pattern[scan] == '[') in_sub_class = true;
                            if (pattern[scan] == ']' and in_sub_class) in_sub_class = false;
                            if (!in_sub_class) {
                                if (pattern[scan] == '(') depth += 1;
                                if (pattern[scan] == ')') depth -= 1;
                            }
                        }
                        if (scan < pattern.len) {
                            const qch = pattern[scan];
                            if (qch == '?' or qch == '*' or qch == '+' or qch == '{') {
                                return true; // Quantified lookbehind is invalid!
                            }
                        }
                    } else {
                        // Named capture group: (?<GroupName>...)
                        const close_gt = std.mem.indexOfScalarPos(u8, pattern, i + 3, '>') orelse return true;
                        const gname = pattern[i + 3 .. close_gt];
                        if (!isValidRegExpIdent(gname)) return true;
                    }
                } else if (has_u_or_v and (next_ch == '=' or next_ch == '!')) {
                    // Lookahead: find closing ')' in /u mode
                    var depth: usize = 1;
                    var scan = i + 3;
                    var in_sub_class = false;
                    while (scan < pattern.len and depth > 0) : (scan += 1) {
                        if (pattern[scan] == '\\') {
                            scan += 1;
                            continue;
                        }
                        if (pattern[scan] == '[') in_sub_class = true;
                        if (pattern[scan] == ']' and in_sub_class) in_sub_class = false;
                        if (!in_sub_class) {
                            if (pattern[scan] == '(') depth += 1;
                            if (pattern[scan] == ')') depth -= 1;
                        }
                    }
                    if (scan < pattern.len) {
                        const qch = pattern[scan];
                        if (qch == '?' or qch == '*' or qch == '+' or qch == '{') {
                            return true; // Quantified lookahead in /u is invalid!
                        }
                    }
                } else if (next_ch != ':' and next_ch != '=' and next_ch != '!') {
                    // Modifier group (?flags-flags:...)
                    const after_q = pattern[i + 2 ..];
                    const col_pos = std.mem.indexOfScalar(u8, after_q, ':') orelse return true;
                    const mod_str = after_q[0..col_pos];
                    if (mod_str.len == 0) return true;
                    if (std.mem.indexOfScalar(u8, mod_str, '-')) |dash_pos| {
                        const add_flags = mod_str[0..dash_pos];
                        const rem_flags = mod_str[dash_pos + 1 ..];
                        if (add_flags.len == 0 and rem_flags.len == 0) return true;
                        var seen_add: u8 = 0;
                        for (add_flags) |ch| {
                            const bit: u3 = if (ch == 'i') 0 else if (ch == 'm') 1 else if (ch == 's') 2 else return true;
                            if ((seen_add & (@as(u8, 1) << bit)) != 0) return true;
                            seen_add |= @as(u8, 1) << bit;
                        }
                        var seen_rem: u8 = 0;
                        for (rem_flags) |ch| {
                            const bit: u3 = if (ch == 'i') 0 else if (ch == 'm') 1 else if (ch == 's') 2 else return true;
                            if ((seen_rem & (@as(u8, 1) << bit)) != 0) return true;
                            if ((seen_add & (@as(u8, 1) << bit)) != 0) return true;
                            seen_rem |= @as(u8, 1) << bit;
                        }
                    } else {
                        var seen: u8 = 0;
                        for (mod_str) |ch| {
                            const bit: u3 = if (ch == 'i') 0 else if (ch == 'm') 1 else if (ch == 's') 2 else return true;
                            if ((seen & (@as(u8, 1) << bit)) != 0) return true;
                            seen |= @as(u8, 1) << bit;
                        }
                    }
                }
            }
        }

        i += 1;
    }
    return false;
}

fn isLegacyOctalOrNonOctalDecimal(raw: []const u8) bool {
    if (raw.len > 1 and raw[0] == '0') {
        if (raw[1] >= '0' and raw[1] <= '9') {
            return std.mem.indexOfAny(u8, raw, ".eEnxXbBoO") == null;
        }
    }
    return false;
}

pub fn parsePropKey(self: *Parser) !struct { key: ast.NodeId, computed: bool } {
    if (lexer_util.check(self, .lbracket)) {
        _ = lexer_util.eat(self);
        const prev_no_in = self.no_in;
        self.no_in = false;
        defer self.no_in = prev_no_in;
        const k = try parseAssignExpr(self);
        _ = try lexer_util.expect(self, .rbracket);
        return .{ .key = k, .computed = true };
    }
    return switch (lexer_util.cur(self).kind) {
        .ident => .{ .key = try parseIdentOrKeywordAsIdent(self), .computed = false },
        .private_name => .{ .key = try parseIdent(self), .computed = false },
        .string => .{ .key = try parseStrLit(self), .computed = false },
        .number => blk: {
            const t = lexer_util.eat(self);
            if (isInvalidNumericLiteral(t.raw)) {
                try errors_mod.emitError(self, t, "invalid numeric literal");
                return error.ParseError;
            }
            if ((self.opts.is_strict or self.opts.source_type == .module) and !self.opts.typescript and isLegacyOctalOrNonOctalDecimal(t.raw)) {
                try errors_mod.emitError(self, t, "legacy octal and non-octal decimal literals are not allowed in strict mode");
                return error.ParseError;
            }
            break :blk .{ .key = try self.arena.push(.{ .num_lit = .{ .raw = t.raw, .span = t.span } }), .computed = false };
        },
        else => blk: {
            const t = lexer_util.cur(self);
            if (isKeyword(t.kind)) {
                break :blk .{ .key = try parseIdentOrKeywordAsIdent(self), .computed = false };
            }
            try errors_mod.emitError(self, t, "unexpected token");
            break :blk error.ParseError;
        },
    };
}

pub fn parseFnExpr(self: *Parser, is_async: bool) !NodeId {
    const kw = try lexer_util.expect(self, .kw_function);
    const is_gen = lexer_util.eatIf(self, .star) != null;
    const id: ?NodeId = if (!lexer_util.check(self, .lparen) and !(self.opts.typescript and lexer_util.check(self, .lt)))
        try parseIdentOrKeywordAsIdent(self)
    else
        null;
    if (id) |name_id| {
        const name_ident = self.arena.get(name_id).ident;
        if (is_async and (std.mem.eql(u8, name_ident.name, "await") or pat_mod.isReservedIdentName(name_ident.name))) {
            try errors_mod.emitErrorAtSpan(self, name_ident.span, "'await' cannot be used as function expression name in async function");
            return error.ParseError;
        }
        if (is_gen and (std.mem.eql(u8, name_ident.name, "yield") or pat_mod.isReservedIdentName(name_ident.name))) {
            try errors_mod.emitErrorAtSpan(self, name_ident.span, "'yield' cannot be used as function expression name in generator function");
            return error.ParseError;
        }
        if (self.opts.is_strict or self.opts.source_type == .module) {
            var buf: [128]u8 = undefined;
            const unescaped = pat_mod.unescapeIdent(name_ident.name, &buf);
            if (std.mem.eql(u8, name_ident.name, "eval") or std.mem.eql(u8, name_ident.name, "arguments") or scope_mod.isStrictModeReservedWord(unescaped) or std.mem.eql(u8, unescaped, "yield") or std.mem.eql(u8, unescaped, "let")) {
                try errors_mod.emitErrorAtSpan(self, name_ident.span, "function expression cannot use strict mode reserved word as name in strict mode");
                return error.ParseError;
            }
        }
    }
    const type_params: []ast.TsTypeParam = if (self.opts.typescript and lexer_util.check(self, .lt)) try ts_mod.parseTsTypeParams(self) else &.{};
    try scope_mod.pushFnContext(self, is_async, is_gen, false, false);
    defer scope_mod.popFnContext(self);
    const parsed_params = try stmt_mod.parseFnParams(self);
    const return_type: ?NodeId = if (self.opts.typescript and lexer_util.check(self, .colon)) blk: {
        _ = lexer_util.eat(self);
        break :blk try ts_mod.parseTsType(self);
    } else null;
    const body = try scope_mod.parseFunctionBodyNode(self, is_async, is_gen, false);
    try scope_mod.validateFunctionBodyStrict(self, id, parsed_params.params, body);
    if (id) |name_id| {
        const name_ident = self.arena.get(name_id).ident;
        if (scope_mod.bodyContainsUseStrict(self.arena, body)) {
            var buf: [128]u8 = undefined;
            const unescaped = pat_mod.unescapeIdent(name_ident.name, &buf);
            if (std.mem.eql(u8, name_ident.name, "eval") or std.mem.eql(u8, name_ident.name, "arguments") or scope_mod.isStrictModeReservedWord(unescaped) or std.mem.eql(u8, unescaped, "yield") or std.mem.eql(u8, unescaped, "let")) {
                try errors_mod.emitErrorAtSpan(self, name_ident.span, "function expression cannot use strict mode reserved word as name in strict mode");
                return error.ParseError;
            }
        }
    }
    const body_span = self.arena.get(body).span();
    return self.arena.push(.{ .fn_expr = .{ .id = id, .type_params = type_params, .params = parsed_params.params, .param_decorators = parsed_params.param_decorators, .param_types = parsed_params.param_types, .param_defaults = parsed_params.param_defaults, .param_access = parsed_params.param_access, .param_readonly = parsed_params.param_readonly, .body = body, .return_type = return_type, .is_async = is_async, .is_generator = is_gen, .span = .{ .start = kw.span.start, .end = body_span.end, .line = kw.span.line, .col = kw.span.col } } });
}
