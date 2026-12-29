const std = @import("std");
const lexer_mod = @import("lexer");
const ops = @import("./ops.zig");
const Lexer = lexer_mod.Lexer;
const Token = lexer_mod.Token;
const TokenKind = lexer_mod.TokenKind;

/// Walks over TypeScript types by the language grammar, so it stops exactly where a type ends.
/// Bracketed groups are skipped as balanced tokens without looking inside.
pub const TypeSkipper = struct {
    lx: Lexer,
    cur: Token,
    /// End of the token before `cur`.
    prev_end: u32,
    /// Tokens this may still read.
    steps: usize,
    depth: u32 = 0,

    const MAX_DEPTH = 256;

    /// `lx` must be positioned right before the first token of the type.
    pub fn init(lx: Lexer) TypeSkipper {
        var self = TypeSkipper{ .lx = lx, .cur = undefined, .prev_end = 0, .steps = std.math.maxInt(usize) };
        self.prev_end = if (lx.peeked) |t| t.span.start else lx.pos;
        self.cur = self.lx.next();
        return self;
    }

    pub fn advance(self: *TypeSkipper) void {
        if (self.steps == 0) {
            self.cur.kind = .eof;
            return;
        }
        self.steps -= 1;
        self.prev_end = self.cur.span.end;
        self.cur = self.lx.next();
    }

    pub fn eat(self: *TypeSkipper, k: TokenKind) bool {
        if (self.cur.kind != k) return false;
        self.advance();
        return true;
    }

    pub fn onSameLine(self: *const TypeSkipper) bool {
        return !lexer_mod.token.hasNewlineBetween(self.lx.src, self.prev_end, self.cur.span.start);
    }

    fn nextOnSameLine(self: *TypeSkipper) bool {
        return !lexer_mod.token.hasNewlineBetween(self.lx.src, self.cur.span.end, self.lx.peek().span.start);
    }

    /// Re-reads from `pos`, which must be inside `cur` or at its end.
    fn relexFrom(self: *TypeSkipper, pos: u32) void {
        self.lx.pos = pos;
        self.lx.peeked = null;
    }

    /// After an expression such as `a as B<C>` a `/` divides, but the lexer expects a regex after `>`.
    pub fn readSlashAsDivision(self: *TypeSkipper) void {
        if (self.cur.kind != .regex) return;
        self.relexFrom(self.cur.span.start);
        self.lx.last_kind = .rparen;
        self.cur = self.lx.next();
    }

    pub fn skipBalanced(self: *TypeSkipper, open: TokenKind, close: TokenKind) void {
        if (self.cur.kind != open) return;
        var depth: u32 = 0;
        while (self.cur.kind != .eof) {
            if (self.cur.kind == open) depth += 1;
            if (self.cur.kind == close) depth -= 1;
            self.advance();
            if (depth == 0) return;
        }
    }

    /// Skips a `<...>` list. Tokens such as `>>` and `>=` are split when only part of them closes it.
    pub fn skipTypeParams(self: *TypeSkipper) void {
        if (self.cur.kind != .lt and self.cur.kind != .lt2) return;
        var depth: u32 = 0;
        while (true) {
            const closers: u32 = switch (self.cur.kind) {
                .lt => {
                    depth += 1;
                    self.advance();
                    continue;
                },
                .lt2 => {
                    depth += 2;
                    self.advance();
                    continue;
                },
                .lparen => {
                    self.skipBalanced(.lparen, .rparen);
                    continue;
                },
                .lbracket => {
                    self.skipBalanced(.lbracket, .rbracket);
                    continue;
                },
                .lbrace => {
                    self.skipBalanced(.lbrace, .rbrace);
                    continue;
                },
                .gt, .gt_eq => 1,
                .gt2, .gt2_eq => 2,
                .gt3, .gt3_eq => 3,
                // Not a type list after all.
                .eof, .rparen, .rbracket, .rbrace, .semicolon => return,
                else => {
                    self.advance();
                    continue;
                },
            };
            if (depth > closers) {
                depth -= closers;
                self.advance();
                continue;
            }
            const end = self.cur.span.start + depth;
            if (end < self.cur.span.end) {
                self.relexFrom(end);
                self.lx.last_kind = .gt;
            }
            self.advance();
            self.prev_end = end;
            return;
        }
    }

    /// Skips the current `<...>` if it is a list of type arguments, by the rule TypeScript uses:
    /// a list of types has to parse, and what follows `>` must not turn it into a comparison.
    /// On false the position is unspecified, so call this on a copy.
    pub fn skipTypeArgs(self: *TypeSkipper) bool {
        var list = self.*;
        // `f<<T>(x: T) => T>(y)`: the first `<` opens the list, the second a generic function type.
        if (list.cur.kind == .lt2) list.relexFrom(list.cur.span.start + 1);
        list.advance();
        while (true) {
            const start = list.cur.span.start;
            list.skipType();
            if (list.cur.span.start == start) return false;
            if (!list.eat(.comma)) break;
        }
        switch (list.cur.kind) {
            .gt, .gt_eq, .gt2, .gt2_eq, .gt3, .gt3_eq => {},
            else => return false,
        }
        self.skipTypeParams();
        self.readSlashAsDivision();
        // In `a < b >> c` and `a < b >= c` the `>` is part of a longer operator.
        if (self.prev_end < self.lx.src.len) switch (self.lx.src[self.prev_end]) {
            '>', '=' => return false,
            else => {},
        };
        return switch (self.cur.kind) {
            .lparen, .template_no_sub, .template_head => true,
            .lt, .gt, .plus, .minus => false,
            else => |k| !self.onSameLine() or ops.infixPrec(k) > 0 or k == .kw_as or k == .kw_satisfies or !ops.startsExpression(k),
        };
    }

    /// Skips one type. Consumes nothing when the current token cannot start one.
    pub fn skipType(self: *TypeSkipper) void {
        self.skipTypeIn(false);
    }

    fn skipTypeIn(self: *TypeSkipper, in_extends: bool) void {
        var no_conditional = in_extends;
        if (self.depth >= MAX_DEPTH) return;
        self.depth += 1;
        defer self.depth -= 1;
        while (true) {
            self.skipPredicatePrefix();
            while (self.startsFunctionType()) {
                if (!self.skipFunctionTypeHead()) return;
                // A return type may be conditional even where the function type itself may not.
                no_conditional = false;
                self.skipPredicatePrefix();
            }
            self.skipUnionType(no_conditional);
            if (no_conditional or self.cur.kind != .kw_extends or !self.onSameLine()) return;
            self.advance();
            self.skipTypeIn(true);
            if (!self.eat(.question)) return;
            self.skipTypeIn(false);
            if (!self.eat(.colon)) return;
        }
    }

    /// `x is`, `this is`, `asserts x` and `asserts x is`, up to the type that follows.
    fn skipPredicatePrefix(self: *TypeSkipper) void {
        if (self.cur.kind == .ident and std.mem.eql(u8, self.cur.raw, "asserts") and self.nextOnSameLine()) {
            const next = self.lx.peek().kind;
            if ((ops.isTypeNameKind(next) and next != .kw_is) or next == .kw_this) self.advance();
        }
        if ((ops.isTypeNameKind(self.cur.kind) or self.cur.kind == .kw_this) and
            self.lx.peek().kind == .kw_is and self.nextOnSameLine())
        {
            self.advance();
            self.advance();
        }
    }

    fn startsFunctionType(self: *TypeSkipper) bool {
        return switch (self.cur.kind) {
            .lt, .kw_new => true,
            .kw_abstract => self.lx.peek().kind == .kw_new,
            .lparen => self.parenStartsFunctionType(),
            else => false,
        };
    }

    /// Same lookahead TypeScript uses to tell `(a: T) => U` from a parenthesized type.
    fn parenStartsFunctionType(self: *TypeSkipper) bool {
        var lx = self.lx;
        const first = lx.next().kind;
        switch (first) {
            .rparen, .dotdotdot => return true,
            .lbrace, .lbracket => {
                var depth: u32 = 1;
                while (depth > 0) switch (lx.next().kind) {
                    .lbrace, .lbracket => depth += 1,
                    .rbrace, .rbracket => depth -= 1,
                    .eof => return false,
                    else => {},
                };
            },
            else => {
                if (!ops.isTypeNameKind(first) and first != .kw_this) return false;
                while (ops.isTypeNameKind(lx.peek().kind)) _ = lx.next();
            },
        }
        return switch (lx.next().kind) {
            .colon, .comma, .question, .eq => true,
            .rparen => lx.next().kind == .arrow,
            else => false,
        };
    }

    fn skipFunctionTypeHead(self: *TypeSkipper) bool {
        _ = self.eat(.kw_abstract);
        _ = self.eat(.kw_new);
        self.skipTypeParams();
        self.skipBalanced(.lparen, .rparen);
        return self.eat(.arrow);
    }

    fn skipUnionType(self: *TypeSkipper, no_conditional: bool) void {
        while (true) {
            while (self.cur.kind == .pipe or self.cur.kind == .amp) self.advance();
            if (self.startsFunctionType()) return self.skipTypeIn(no_conditional);
            if (!self.skipTypeOperator(no_conditional)) return;
            if (self.cur.kind != .pipe and self.cur.kind != .amp) return;
        }
    }

    fn skipTypeOperator(self: *TypeSkipper, no_conditional: bool) bool {
        while (true) switch (self.cur.kind) {
            .kw_keyof, .kw_readonly => self.advance(),
            .ident => {
                if (!std.mem.eql(u8, self.cur.raw, "unique") or self.lx.peek().kind != .ident or !self.nextOnSameLine()) break;
                self.advance();
            },
            .kw_infer => {
                self.advance();
                if (ops.isTypeNameKind(self.cur.kind)) self.advance();
                if (self.cur.kind == .kw_extends and self.onSameLine()) {
                    // `infer U extends X ? A : B` is a conditional on `infer U`, not a constraint.
                    var constraint = self.*;
                    constraint.advance();
                    constraint.skipTypeIn(true);
                    if (no_conditional or constraint.cur.kind != .question) self.* = constraint;
                }
                return true;
            },
            else => break,
        };
        if (!self.skipPrimaryType()) return false;
        while (self.cur.kind == .lbracket and self.onSameLine()) self.skipBalanced(.lbracket, .rbracket);
        return true;
    }

    fn skipPrimaryType(self: *TypeSkipper) bool {
        switch (self.cur.kind) {
            .lparen => self.skipBalanced(.lparen, .rparen),
            .lbracket => self.skipBalanced(.lbracket, .rbracket),
            .lbrace => self.skipBalanced(.lbrace, .rbrace),
            .template_head => self.skipBalanced(.template_head, .template_tail),
            .minus => {
                self.advance();
                return self.eat(.number);
            },
            .string, .number, .template_no_sub, .kw_void, .kw_null, .kw_true, .kw_false, .kw_this, .kw_const => self.advance(),
            .kw_typeof => {
                self.advance();
                if (self.cur.kind == .kw_import) return self.skipPrimaryType();
                if (!ops.isTypeNameKind(self.cur.kind) and self.cur.kind != .kw_this) return false;
                self.skipReference();
            },
            .kw_import => {
                self.advance();
                if (self.cur.kind != .lparen) return false;
                self.skipBalanced(.lparen, .rparen);
                self.skipReferenceRest();
            },
            else => {
                if (!ops.isTypeNameKind(self.cur.kind)) return false;
                self.skipReference();
            },
        }
        return true;
    }

    /// `A.B.C<T>`
    fn skipReference(self: *TypeSkipper) void {
        self.advance();
        self.skipReferenceRest();
    }

    fn skipReferenceRest(self: *TypeSkipper) void {
        while (self.cur.kind == .dot and ops.isPropertyNameKind(self.lx.peek().kind)) {
            self.advance();
            self.advance();
        }
        if (self.onSameLine()) self.skipTypeParams();
    }

    /// Skips `interface Name<T> extends A, B { ... }`, starting at `interface`.
    pub fn skipInterface(self: *TypeSkipper) void {
        self.advance();
        if (ops.isTypeNameKind(self.cur.kind)) self.advance();
        self.skipTypeParams();
        if (self.eat(.kw_extends)) {
            self.skipType();
            while (self.eat(.comma)) self.skipType();
        }
        self.skipBalanced(.lbrace, .rbrace);
    }

    /// Skips `type Name<T> = Type;`, starting at `type`. False when there is no `= Type`.
    pub fn skipTypeAlias(self: *TypeSkipper) bool {
        self.advance();
        if (ops.isTypeNameKind(self.cur.kind)) self.advance();
        self.skipTypeParams();
        if (!self.eat(.eq)) return false;
        const start = self.cur.span.start;
        self.skipType();
        const skipped = self.cur.span.start != start;
        _ = self.eat(.semicolon);
        return skipped;
    }
};
