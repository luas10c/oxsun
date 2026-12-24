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
pub fn skipToSemicolonOrBrace(self: *Parser) void {
    var depth: u32 = 0;
    while (self.cur.kind != .eof and !self.step_budget_exceeded) {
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
pub fn skipBalancedBlock(self: *Parser) void {
    // consume until matching } or ; at top level
    var seen_brace = false;
    var depth: u32 = 0;
    while (self.cur.kind != .eof and !self.step_budget_exceeded) {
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
pub fn skipTsConstruct(self: *Parser) void {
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

pub fn skipBalanced(self: *Parser, open: lexer_mod.TokenKind, close: lexer_mod.TokenKind) void {
    if (self.cur.kind != open) return;
    var depth: u32 = 0;
    while (self.cur.kind != .eof and !self.step_budget_exceeded) {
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
pub fn skipTypeParams(self: *Parser) void {
    if (self.cur.kind != .lt) return;
    var depth: u32 = 0;
    while (self.cur.kind != .eof and !self.step_budget_exceeded) {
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

pub fn parseTsType(self: *Parser) anyerror!@import("ast").NodeId {
    // Consume the type text. The returned placeholder node carries the
    // REAL source span so declaration emit can reproduce the type
    // verbatim (sourceSlice of the span) instead of collapsing to `any`.
    const start = self.cur.span;
    self.skipType();
    const sp = @import("ast").Span{ .start = start.start, .end = self.cur.span.start, .line = start.line, .col = start.col };
    return try self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
}

const isStatementStartKind = ops.isStatementStartKind;
const typeTokenExpectsOperand = ops.typeTokenExpectsOperand;

pub fn typeContinuesHere(self: *Parser) bool {
    if (ops.isTypeContinuationKind(self.cur.kind)) return true;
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

const isTypeContinuationKind = ops.isTypeContinuationKind;

pub fn skipType(self: *Parser) void {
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
    while (self.cur.kind != .eof and !self.step_budget_exceeded) {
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
            if (!expecting_operand and ops.isStatementStartKind(k)) break;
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
        expecting_operand = ops.typeTokenExpectsOperand(k);
        self.advance();
    }
}

