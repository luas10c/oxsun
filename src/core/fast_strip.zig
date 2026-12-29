const std = @import("std");
const lexer_mod = @import("lexer");
const Token = lexer_mod.Token;
const TokenKind = lexer_mod.TokenKind;
const Lexer = lexer_mod.Lexer;

inline fn currentOffset(lx: *const Lexer) usize {
    return if (lx.peeked) |p| p.span.start else lx.pos;
}

fn isTypeKeywordStart(k: TokenKind) bool {
    return k == .kw_interface or k == .kw_type or k == .kw_declare;
}

fn isMemberModifier(raw: []const u8) bool {
    return std.mem.eql(u8, raw, "public") or
        std.mem.eql(u8, raw, "private") or
        std.mem.eql(u8, raw, "protected") or
        std.mem.eql(u8, raw, "readonly") or
        std.mem.eql(u8, raw, "override") or
        std.mem.eql(u8, raw, "abstract");
}

fn skipBalanced(lx: *Lexer, open: TokenKind, close: TokenKind) bool {
    var depth: u32 = 1;
    while (depth > 0) {
        const t = lx.next();
        if (t.kind == .eof or t.kind == .invalid) return false;
        if (t.kind == open) {
            depth += 1;
        } else if (t.kind == close) {
            depth -= 1;
        }
    }
    return true;
}

fn skipGenericArgs(lx: *Lexer) bool {
    var depth: u32 = 1;
    var guard = lexer_mod.token.TypeArgsGuard{};
    while (depth > 0) {
        const t = lx.next();
        if (!guard.accepts(t.kind)) return false;
        switch (t.kind) {
            // An unmatched closer ends the enclosing expression, so `<` was a comparison.
            .eof, .invalid, .semicolon, .rparen, .rbrace, .rbracket => return false,
            .lt => depth += 1,
            .gt => depth -= 1,
            .gt2 => {
                if (depth <= 2) return true;
                depth -= 2;
            },
            .gt3 => {
                if (depth <= 3) return true;
                depth -= 3;
            },
            .lparen => if (!skipBalanced(lx, .lparen, .rparen) or !guard.accepts(.rparen)) return false,
            .lbrace => if (!skipBalanced(lx, .lbrace, .rbrace) or !guard.accepts(.rbrace)) return false,
            .lbracket => if (!skipBalanced(lx, .lbracket, .rbracket) or !guard.accepts(.rbracket)) return false,
            else => {},
        }
    }
    return true;
}

/// Spots TypeScript that the single-pass copy would get wrong, so the caller falls back to the
/// full parser. A false positive only costs speed; a miss emits broken code.
const Guard = struct {
    prev2: TokenKind = .eof,
    last: TokenKind = .eof,
    /// Depths of the latest `=` in a declaration, to find the next declarator of the same list.
    var_init: ?struct { paren: u32, brace: u32 } = null,

    const State = struct {
        prev: TokenKind,
        paren_depth: u32,
        brace_depth: u32,
        in_class_body: bool,
        in_var_decl: bool,
        in_fn_header: bool,
        fn_header_paren_depth: u32,
        fn_header_brace_depth: u32,
        ternary_depth: u32,
    };

    inline fn mustFallBack(self: *Guard, lx: *const Lexer, tok: Token, st: State) bool {
        // `prev` lags behind on the paths that drop a token, which keeps the older one here.
        defer {
            self.prev2 = st.prev;
            self.last = tok.kind;
        }
        switch (tok.kind) {
            // Non-null assertion: `a!`.
            .bang => return !isPrefixBang(lx.src, tok.span.start, st.prev, self.prev2),
            .eq => if (st.in_var_decl) {
                self.var_init = .{ .paren = st.paren_depth, .brace = st.brace_depth };
            },
            .semicolon => self.var_init = null,
            // A later declarator with a type: `let a = 1, b: T`.
            .comma => if (self.var_init) |v| {
                if (v.paren == st.paren_depth and v.brace == st.brace_depth) return startsTypedDeclarator(lx.*);
            },
            // Optional method: `m?()` or `m?<T>()`.
            .question => if (st.in_class_body) {
                var probe = lx.*;
                const next = probe.peek().kind;
                return next == .lparen or next == .lt;
            },
            .colon => {
                // Annotated destructuring: `let [a]: T`.
                if (st.in_var_decl and (st.prev == .rbracket or st.prev == .rbrace)) return true;
                // A typed arrow parameter inside a ternary looks like the ternary's own `:`.
                if (st.ternary_depth > 0 and st.in_fn_header and
                    st.paren_depth == st.fn_header_paren_depth + 1 and st.brace_depth == st.fn_header_brace_depth)
                {
                    return st.prev == .rbrace or st.prev == .rbracket or
                        self.prev2 == .lparen or self.prev2 == .comma or self.prev2 == .dotdotdot;
                }
            },
            // A return type inside a ternary: `c ? (a): T => a : b`.
            .rparen => if (st.ternary_depth > 0) return startsReturnType(lx.*),
            // Member modifiers in a parameter list declare properties: `constructor(private a)`.
            .kw_readonly, .kw_override, .ident => if (st.in_class_body and (st.prev == .lparen or st.prev == .comma)) {
                if (tok.kind != .ident or isMemberModifier(tok.raw)) {
                    var probe = lx.*;
                    const next = probe.peek().kind;
                    return next != .comma and next != .rparen and next != .colon;
                }
            },
            else => {},
        }
        return false;
    }

    fn isPrefixBang(src: []const u8, start: u32, prev: TokenKind, prev2: TokenKind) bool {
        var i: usize = start;
        while (i > 0 and (src[i - 1] == ' ' or src[i - 1] == '\t')) i -= 1;
        if (i == 0 or src[i - 1] == '\n' or src[i - 1] == '\r') return true;
        // A keyword after a dot is a property name, so the `!` follows a value.
        if (prev2 == .dot or prev2 == .question_dot) return false;
        return switch (prev) {
            .eof, .semicolon, .lparen, .lbracket, .lbrace, .comma, .eq, .colon, .question, .amp2, .pipe2, .question2, .arrow, .bang, .amp, .pipe, .caret, .tilde, .plus, .minus, .star, .star2, .slash, .percent, .lt, .lt_eq, .gt, .gt_eq, .eq2, .eq3, .bang_eq, .bang_eq2, .plus_eq, .amp2_eq, .pipe2_eq, .question2_eq, .dotdotdot, .kw_return, .kw_throw, .kw_typeof, .kw_case, .kw_else, .kw_do, .kw_void, .kw_delete, .kw_in, .kw_yield, .kw_await => true,
            else => false,
        };
    }

    fn startsTypedDeclarator(lx_in: Lexer) bool {
        var lx = lx_in;
        switch (lx.next().kind) {
            .lbracket => if (!skipBalanced(&lx, .lbracket, .rbracket)) return true,
            .lbrace => if (!skipBalanced(&lx, .lbrace, .rbrace)) return true,
            else => {},
        }
        const next = lx.peek().kind;
        return next == .colon or next == .bang;
    }

    /// `lx` is right after a `)`. True when a `:` follows and then, at the same level, a `=>`.
    fn startsReturnType(lx_in: Lexer) bool {
        var lx = lx_in;
        if (lx.next().kind != .colon) return false;
        var depth: u32 = 0;
        var saw_extends = false;
        while (true) {
            switch (lx.next().kind) {
                .eof, .invalid => return false,
                .lparen, .lbracket, .lbrace, .lt => depth += 1,
                .rparen, .rbracket, .rbrace, .gt => {
                    if (depth == 0) return false;
                    depth -= 1;
                },
                .gt2 => depth -|= 2,
                .gt3 => depth -|= 3,
                .arrow => if (depth == 0) return true,
                .kw_extends => saw_extends = true,
                .comma, .semicolon, .eq => if (depth == 0) return false,
                .question, .colon => if (depth == 0 and !saw_extends) return false,
                else => {},
            }
        }
    }
};

/// Answers "does the paren group opened here end in `=>`?" for the main scan.
/// One lookahead from an outer `(` records the answer for every `(` nested in it,
/// so nested calls and callbacks are not scanned again at each level.
const ArrowParens = struct {
    const Entry = struct { start: u32, is_arrow: bool };

    alloc: std.mem.Allocator,
    /// Ordered by `start`.
    entries: std.ArrayListUnmanaged(Entry) = .empty,
    open: std.ArrayListUnmanaged(usize) = .empty,
    cursor: usize = 0,

    fn deinit(self: *ArrowParens) void {
        self.entries.deinit(self.alloc);
        self.open.deinit(self.alloc);
    }

    /// Call when the main scan jumps ahead, since recorded answers may no longer match its tokens.
    fn reset(self: *ArrowParens) void {
        self.entries.clearRetainingCapacity();
        self.cursor = 0;
    }

    /// `lx` must be positioned right after the `(` that starts at `start`.
    fn isParamList(self: *ArrowParens, lx: Lexer, start: u32) !bool {
        while (self.cursor < self.entries.items.len) : (self.cursor += 1) {
            const entry = self.entries.items[self.cursor];
            if (entry.start == start) return entry.is_arrow;
            if (entry.start > start) break;
        }
        try self.scan(lx, start);
        return self.entries.items[0].is_arrow;
    }

    fn scan(self: *ArrowParens, lx_in: Lexer, start: u32) !void {
        var lx = lx_in;
        self.reset();
        self.open.clearRetainingCapacity();
        try self.entries.append(self.alloc, .{ .start = start, .is_arrow = false });
        try self.open.append(self.alloc, 0);
        while (self.open.items.len > 0) {
            const t = lx.next();
            switch (t.kind) {
                .eof, .invalid => return,
                .lparen => {
                    try self.open.append(self.alloc, self.entries.items.len);
                    try self.entries.append(self.alloc, .{ .start = t.span.start, .is_arrow = false });
                },
                .rparen => self.entries.items[self.open.pop().?].is_arrow = lx.peek().kind == .arrow,
                else => {},
            }
        }
    }
};

fn isTypeContinueAfter(k: TokenKind) bool {
    return switch (k) {
        .pipe,
        .amp,
        .arrow,
        .question,
        .colon,
        .lt,
        .comma,
        .eq,
        .dot,
        .question_dot,
        .kw_extends,
        .kw_infer,
        .kw_keyof,
        .kw_readonly,
        .kw_typeof,
        .kw_is,
        .kw_in,
        => true,
        else => false,
    };
}

fn isTypeContinueBefore(k: TokenKind) bool {
    return switch (k) {
        .pipe,
        .amp,
        .arrow,
        .question,
        .colon,
        .kw_extends,
        .kw_is,
        => true,
        else => false,
    };
}

fn skipTypeExpr(lx: *Lexer, stop_at_lbrace: bool) ?usize {
    var paren_depth: u32 = 0;
    var bracket_depth: u32 = 0;
    var brace_depth: u32 = 0;
    var angle_depth: u32 = 0;
    var saw_any = false;
    var prev_end: u32 = 0;
    var prev_tok_kind: TokenKind = .eof;
    while (true) {
        const tok = lx.peek();
        const k = tok.kind;
        if (k == .eof or k == .invalid) return if (saw_any) prev_end else null;

        if (paren_depth == 0 and bracket_depth == 0 and brace_depth == 0 and angle_depth == 0) {
            if (saw_any and lexer_mod.token.hasNewlineBetween(lx.src, prev_end, tok.span.start)) {
                if (!isTypeContinueAfter(prev_tok_kind) and !isTypeContinueBefore(k)) {
                    return prev_end;
                }
            }
            switch (k) {
                .comma, .rparen, .rbracket, .rbrace, .semicolon, .eq => return if (saw_any) prev_end else null,
                .lbrace => {
                    if (stop_at_lbrace) return if (saw_any) prev_end else null;
                },
                else => {},
            }
        }

        switch (k) {
            .lparen => paren_depth += 1,
            .rparen => {
                if (paren_depth == 0) return if (saw_any) prev_end else null;
                paren_depth -= 1;
            },
            .lbracket => bracket_depth += 1,
            .rbracket => {
                if (bracket_depth == 0) return if (saw_any) prev_end else null;
                bracket_depth -= 1;
            },
            .lbrace => brace_depth += 1,
            .rbrace => {
                if (brace_depth == 0) return if (saw_any) prev_end else null;
                brace_depth -= 1;
            },
            .lt => angle_depth += 1,
            .gt => {
                if (angle_depth > 0) angle_depth -= 1;
            },
            .gt2 => {
                if (angle_depth >= 2) angle_depth -= 2 else angle_depth = 0;
            },
            .gt3 => {
                if (angle_depth >= 3) angle_depth -= 3 else angle_depth = 0;
            },
            else => {},
        }
        saw_any = true;
        prev_end = tok.span.end;
        prev_tok_kind = k;
        _ = lx.next();
    }
}

fn skipTypeAliasStmt(lx: *Lexer) ?usize {
    var saw_eq = false;
    var prev_end: u32 = 0;
    var prev_tok_kind: TokenKind = .eof;
    while (true) {
        const peek_tok = lx.peek();
        if (peek_tok.kind == .eof or peek_tok.kind == .invalid) return null;
        if (saw_eq and lexer_mod.token.hasNewlineBetween(lx.src, prev_end, peek_tok.span.start)) {
            if (!isTypeContinueAfter(prev_tok_kind) and !isTypeContinueBefore(peek_tok.kind)) {
                return prev_end;
            }
        }
        const nt = lx.next();
        prev_end = nt.span.end;
        prev_tok_kind = nt.kind;
        if (nt.kind == .eq) {
            saw_eq = true;
        } else if (nt.kind == .lbrace) {
            if (!skipBalanced(lx, .lbrace, .rbrace)) return null;
            prev_end = lx.pos;
            prev_tok_kind = .rbrace;
        } else if (nt.kind == .lparen) {
            if (!skipBalanced(lx, .lparen, .rparen)) return null;
            prev_end = lx.pos;
            prev_tok_kind = .rparen;
        } else if (nt.kind == .lbracket) {
            if (!skipBalanced(lx, .lbracket, .rbracket)) return null;
            prev_end = lx.pos;
            prev_tok_kind = .rbracket;
        } else if (nt.kind == .semicolon) {
            return nt.span.end;
        }
    }
}

/// Fast single-pass JS copy for plain ES2020+ files (validates no syntax errors / decorators / using).
/// Returns null to fall back to the full AST pipeline.
pub fn tryFastJs(src: []const u8, alloc: std.mem.Allocator) !?[]u8 {
    var lx = Lexer.init(src);
    var paren: i32 = 0;
    var brace: i32 = 0;
    var bracket: i32 = 0;
    while (true) {
        const t = lx.next();
        switch (t.kind) {
            .eof => {
                if (paren != 0 or brace != 0 or bracket != 0) return null;
                return try alloc.dupe(u8, src);
            },
            .invalid, .at, .kw_import, .kw_using, .kw_interface, .kw_type, .kw_enum, .kw_namespace, .kw_declare, .kw_implements, .kw_satisfies, .kw_as, .kw_readonly, .kw_override, .kw_abstract, .kw_async, .kw_await => return null,
            .lparen => paren += 1,
            .rparen => {
                paren -= 1;
                if (paren < 0) return null;
            },
            .lbrace => brace += 1,
            .rbrace => {
                brace -= 1;
                if (brace < 0) return null;
            },
            .lbracket => bracket += 1,
            .rbracket => {
                bracket -= 1;
                if (bracket < 0) return null;
            },
            else => {},
        }
    }
}

/// Fast single-pass TypeScript type-stripping using span copying (`@memcpy`).
/// Returns null on any unsupported/ambiguous construct so caller falls back to full AST pipeline.
pub fn tryFastTsStrip(src: []const u8, alloc: std.mem.Allocator) !?[]u8 {
    var out = std.ArrayListUnmanaged(u8).empty;
    defer out.deinit(alloc);
    try out.ensureTotalCapacity(alloc, src.len);

    var lx = Lexer.init(src);
    var copy_start: usize = 0;
    var prev_kind: TokenKind = .eof;
    var paren_depth: u32 = 0;
    var brace_depth: u32 = 0;
    var in_class_brace: [32]u32 = undefined;
    var class_depth: usize = 0;
    var expect_class_brace = false;
    var in_fn_header_paren = false;
    var fn_header_paren_depth: u32 = 0;
    var fn_header_brace_depth: u32 = 0;
    var in_var_decl = false;
    var ternary_depth: u32 = 0;
    var arrow_parens = ArrowParens{ .alloc = alloc };
    defer arrow_parens.deinit();
    var guard = Guard{};

    while (true) {
        const tok = lx.next();
        const k = tok.kind;
        if (k == .eof) break;

        switch (k) {
            .invalid, .at, .kw_import, .kw_enum, .kw_namespace, .kw_module, .kw_using, .kw_declare, .kw_implements, .kw_as, .kw_satisfies, .kw_async, .kw_await, .kw_abstract, .private_name => return null,
            .kw_extends => {
                const nk = lx.peek().kind;
                if (nk == .kw_void or nk == .kw_null or nk == .lbrace or nk == .lbracket) return null;
            },
            else => {},
        }

        if (guard.mustFallBack(&lx, tok, .{
            .prev = prev_kind,
            .paren_depth = paren_depth,
            .brace_depth = brace_depth,
            .in_class_body = class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth,
            .in_var_decl = in_var_decl,
            .in_fn_header = in_fn_header_paren,
            .fn_header_paren_depth = fn_header_paren_depth,
            .fn_header_brace_depth = fn_header_brace_depth,
            .ternary_depth = ternary_depth,
        })) return null;

        if (k == .kw_export) {
            const pk = lx.peek().kind;
            if (pk == .kw_interface or pk == .kw_type) {
                if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                const next_tok = lx.next();
                if (next_tok.kind == .kw_interface) {
                    while (true) {
                        const nt = lx.next();
                        if (nt.kind == .eof or nt.kind == .invalid) return null;
                        if (nt.kind == .lbrace) {
                            if (!skipBalanced(&lx, .lbrace, .rbrace)) return null;
                            break;
                        }
                    }
                    copy_start = lx.pos;
                    prev_kind = .semicolon;
                    continue;
                } else {
                    if (lx.peek().kind == .lbrace or lx.peek().kind == .star) return null;
                    const end_pos = skipTypeAliasStmt(&lx) orelse return null;
                    copy_start = end_pos;
                    prev_kind = .semicolon;
                    continue;
                }
            }
        }

        if ((k == .kw_interface or k == .kw_type) and (prev_kind == .eof or prev_kind == .semicolon or prev_kind == .rbrace or prev_kind == .lbrace)) {
            if (k == .kw_interface) {
                if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                while (true) {
                    const nt = lx.next();
                    if (nt.kind == .eof or nt.kind == .invalid) return null;
                    if (nt.kind == .lbrace) {
                        if (!skipBalanced(&lx, .lbrace, .rbrace)) return null;
                        break;
                    }
                }
                copy_start = lx.pos;
                prev_kind = .semicolon;
                continue;
            }
            if (lx.peek().kind == .ident) {
                var probe = lx;
                _ = probe.next();
                const after_name = probe.peek().kind;
                if (after_name == .eq or after_name == .lt) {
                    if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                    const end_pos = skipTypeAliasStmt(&lx) orelse return null;
                    copy_start = end_pos;
                    prev_kind = .semicolon;
                    continue;
                }
            }
        }

        if (k == .kw_import and lx.peek().kind == .kw_type) return null;

        if (k == .kw_class) {
            const nk = lx.peek().kind;
            if (nk != .ident and nk != .lbrace and nk != .kw_extends and nk != .kw_implements) return null;
            expect_class_brace = true;
        }
        if (k == .kw_function or (k == .kw_catch and lx.peek().kind == .lparen)) {
            in_fn_header_paren = true;
            fn_header_paren_depth = paren_depth;
            fn_header_brace_depth = brace_depth;
        }
        if (k == .kw_var or k == .kw_let or k == .kw_const) {
            in_var_decl = true;
        } else if (k == .eq or k == .semicolon or k == .kw_return or k == .kw_if or k == .kw_for or k == .kw_while or k == .kw_switch or k == .kw_try or k == .kw_throw or k == .kw_break or k == .kw_continue) {
            in_var_decl = false;
        }

        if (k == .lparen) {
            const is_arrow_params = try arrow_parens.isParamList(lx, tok.span.start);
            if (!in_fn_header_paren and is_arrow_params) {
                in_fn_header_paren = true;
                fn_header_paren_depth = paren_depth;
                fn_header_brace_depth = brace_depth;
            } else if (in_fn_header_paren and is_arrow_params) {
                return null;
            }
            paren_depth += 1;
        } else if (k == .rparen) {
            if (paren_depth == 0) return null;
            paren_depth -= 1;
            if (ternary_depth == 0 and lx.peek().kind == .colon) {
                if (!in_fn_header_paren) return null;
                const colon = lx.next();
                if (colon.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..colon.span.start]);
                const type_end = skipTypeExpr(&lx, true) orelse return null;
                if (class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth and lx.peek().kind != .lbrace) {
                    return null;
                }
                copy_start = type_end;
                prev_kind = .rparen;
                in_fn_header_paren = false;
                continue;
            }
            if (in_fn_header_paren and paren_depth == fn_header_paren_depth) {
                in_fn_header_paren = false;
            }
        } else if (k == .lbrace) {
            brace_depth += 1;
            if (expect_class_brace) {
                if (class_depth < in_class_brace.len) {
                    in_class_brace[class_depth] = brace_depth;
                    class_depth += 1;
                } else return null;
                expect_class_brace = false;
            }
        } else if (k == .rbrace) {
            if (brace_depth == 0) return null;
            if (class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth) {
                class_depth -= 1;
            }
            brace_depth -= 1;
        } else if (k == .question) {
            if (in_fn_header_paren and paren_depth == fn_header_paren_depth + 1 and brace_depth == fn_header_brace_depth and lx.peek().kind == .colon) {
                if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                _ = lx.next();
                const type_end = skipTypeExpr(&lx, true) orelse return null;
                copy_start = type_end;
                prev_kind = .ident;
                continue;
            }
            ternary_depth += 1;
        } else if (k == .colon) {
            if (ternary_depth > 0) {
                ternary_depth -= 1;
            } else if (in_fn_header_paren and paren_depth == fn_header_paren_depth + 1 and brace_depth == fn_header_brace_depth) {
                if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                const type_end = skipTypeExpr(&lx, true) orelse return null;
                copy_start = type_end;
                prev_kind = .ident;
                continue;
            } else if (prev_kind == .ident and (in_var_decl or (class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth))) {
                if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                const type_end = skipTypeExpr(&lx, true) orelse return null;
                copy_start = type_end;
                if (in_var_decl and lx.peek().kind != .comma) {
                    in_var_decl = false;
                }
                prev_kind = .ident;
                continue;
            }
        }

        if (class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth and
            (k == .kw_readonly or k == .kw_override or k == .kw_abstract or (k == .ident and isMemberModifier(tok.raw))))
        {
            const nk = lx.peek().kind;
            if (nk == .ident or nk == .kw_readonly or nk == .kw_override or nk == .kw_abstract or nk == .kw_static or nk == .kw_async or nk == .kw_get or nk == .kw_set or nk == .private_name or nk == .lbracket or nk == .star) {
                if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                copy_start = tok.span.end;
                continue;
            }
        }

        if (k == .lt and (prev_kind == .ident or prev_kind == .kw_class or prev_kind == .kw_function)) {
            var probe = lx;
            if (skipGenericArgs(&probe)) {
                const after = probe.peek().kind;
                if (after == .lparen or after == .lbrace or after == .kw_extends or after == .kw_implements) {
                    if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                    _ = skipGenericArgs(&lx);
                    copy_start = currentOffset(&lx);
                    continue;
                }
                // Instantiation expression, tagged template, `?.()`: the parser can tell.
                return null;
            }
        }

        if (class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth and (k == .ident or k == .kw_get or k == .kw_set) and lx.peek().kind == .lparen) {
            in_fn_header_paren = true;
            fn_header_paren_depth = paren_depth;
            fn_header_brace_depth = brace_depth;
        }

        prev_kind = k;
    }

    if (paren_depth != 0 or brace_depth != 0) return null;
    if (copy_start < src.len) try out.appendSlice(alloc, src[copy_start..src.len]);
    return try out.toOwnedSlice(alloc);
}

const JsxState = struct {
    src: []const u8,
    alloc: std.mem.Allocator,
    used_jsx: bool = false,
    used_jsxs: bool = false,
    used_fragment: bool = false,
    is_ts: bool = true,
};

inline fn skipWsIdx(src: []const u8, i: *usize) void {
    while (i.* < src.len and (src[i.*] == ' ' or src[i.*] == '\t' or src[i.*] == '\n' or src[i.*] == '\r')) i.* += 1;
}

fn isJsxTagStart(src: []const u8, pos: usize) bool {
    if (pos + 1 >= src.len or src[pos] != '<') return false;
    const c = src[pos + 1];
    return c == '>' or std.ascii.isAlphabetic(c) or c == '_' or c == '$';
}

fn canStartJsxAfter(k: TokenKind) bool {
    return switch (k) {
        .eof, .semicolon, .lparen, .lbracket, .lbrace, .comma, .question, .colon, .eq, .arrow, .kw_return, .amp2, .pipe2, .question2, .bang, .kw_throw, .kw_yield, .kw_await, .kw_case => true,
        else => false,
    };
}

fn emitEscapedStr(out: *std.ArrayListUnmanaged(u8), alloc: std.mem.Allocator, s: []const u8) !void {
    try out.append(alloc, '"');
    var start: usize = 0;
    for (s, 0..) |c, idx| {
        const esc: ?[]const u8 = switch (c) {
            '\\' => "\\\\",
            '"' => "\\\"",
            '\n' => "\\n",
            '\r' => "\\r",
            '\t' => "\\t",
            else => null,
        };
        if (esc) |e| {
            if (idx > start) try out.appendSlice(alloc, s[start..idx]);
            try out.appendSlice(alloc, e);
            start = idx + 1;
        }
    }
    if (start < s.len) try out.appendSlice(alloc, s[start..]);
    try out.append(alloc, '"');
}

fn emitPropKey(out: *std.ArrayListUnmanaged(u8), alloc: std.mem.Allocator, name: []const u8) !void {
    if (std.mem.indexOfScalar(u8, name, '-') != null or std.mem.indexOfScalar(u8, name, ':') != null) {
        try emitEscapedStr(out, alloc, name);
    } else {
        try out.appendSlice(alloc, name);
    }
}

fn readJsxNameSlice(src: []const u8, i: *usize) []const u8 {
    const start = i.*;
    while (i.* < src.len) {
        const c = src[i.*];
        if (std.ascii.isAlphanumeric(c) or c == '_' or c == '$' or c == '.' or c == '-' or c == ':') {
            i.* += 1;
        } else break;
    }
    return src[start..i.*];
}

fn scanBraceSlice(src: []const u8, i: *usize) ?[]const u8 {
    const start = i.*;
    var depth: u32 = 1;
    while (i.* < src.len and depth > 0) {
        const c = src[i.*];
        if (c == '"' or c == '\'') {
            const q = c;
            i.* += 1;
            while (i.* < src.len and src[i.*] != q) {
                if (src[i.*] == '\\' and i.* + 1 < src.len) i.* += 1;
                i.* += 1;
            }
            if (i.* >= src.len) return null;
            i.* += 1;
            continue;
        }
        if (c == '`') {
            i.* += 1;
            while (i.* < src.len and src[i.*] != '`') {
                if (src[i.*] == '\\' and i.* + 1 < src.len) {
                    i.* += 2;
                    continue;
                }
                if (src[i.*] == '$' and i.* + 1 < src.len and src[i.* + 1] == '{') {
                    i.* += 2;
                    if (scanBraceSlice(src, i) == null) return null;
                    continue;
                }
                i.* += 1;
            }
            if (i.* >= src.len) return null;
            i.* += 1;
            continue;
        }
        if (c == '/' and i.* + 1 < src.len) {
            if (src[i.* + 1] == '/') {
                i.* += 2;
                while (i.* < src.len and src[i.*] != '\n') i.* += 1;
                continue;
            }
            if (src[i.* + 1] == '*') {
                i.* += 2;
                while (i.* + 1 < src.len and !(src[i.*] == '*' and src[i.* + 1] == '/')) i.* += 1;
                if (i.* + 1 >= src.len) return null;
                i.* += 2;
                continue;
            }
        }
        if (c == '{') {
            depth += 1;
            i.* += 1;
            continue;
        }
        if (c == '}') {
            depth -= 1;
            if (depth == 0) {
                const slice = src[start..i.*];
                i.* += 1;
                return slice;
            }
            i.* += 1;
            continue;
        }
        i.* += 1;
    }
    return null;
}

fn emitJsxChildExpr(st: *JsxState, expr_src: []const u8, out: *std.ArrayListUnmanaged(u8)) anyerror!bool {
    if (std.mem.indexOfScalar(u8, expr_src, '<') == null) {
        try out.appendSlice(st.alloc, expr_src);
        return true;
    }
    var sub_state = JsxState{
        .src = expr_src,
        .alloc = st.alloc,
        .used_jsx = st.used_jsx,
        .used_jsxs = st.used_jsxs,
        .used_fragment = st.used_fragment,
        .is_ts = st.is_ts,
    };
    const ok = try emitTsxRange(&sub_state, expr_src, out);
    if (!ok) return false;
    st.used_jsx = sub_state.used_jsx;
    st.used_jsxs = sub_state.used_jsxs;
    st.used_fragment = sub_state.used_fragment;
    return true;
}

fn emitJsxElement(st: *JsxState, src: []const u8, i: *usize, out: *std.ArrayListUnmanaged(u8)) anyerror!bool {
    if (i.* >= src.len or src[i.*] != '<') return false;
    i.* += 1;

    var is_fragment = false;
    var tag_name: []const u8 = "";
    if (i.* < src.len and src[i.*] == '>') {
        is_fragment = true;
        st.used_fragment = true;
        i.* += 1;
    } else {
        tag_name = readJsxNameSlice(src, i);
        if (tag_name.len == 0) return false;
    }

    var props_buf = std.ArrayListUnmanaged(u8).empty;
    defer props_buf.deinit(st.alloc);
    var prop_count: usize = 0;
    var key_expr: ?[]const u8 = null;
    var self_closing = false;

    if (!is_fragment) {
        skipWsIdx(src, i);
        if (st.is_ts and i.* < src.len and src[i.*] == '<') return false;

        while (true) {
            skipWsIdx(src, i);
            if (i.* >= src.len) return false;
            if (src[i.*] == '>') {
                i.* += 1;
                break;
            }
            if (i.* + 1 < src.len and src[i.*] == '/' and src[i.* + 1] == '>') {
                self_closing = true;
                i.* += 2;
                break;
            }
            if (src[i.*] == '{') return false;

            const attr_name = readJsxNameSlice(src, i);
            if (attr_name.len == 0) return false;
            skipWsIdx(src, i);

            var is_key = std.mem.eql(u8, attr_name, "key");
            if (i.* < src.len and src[i.*] == '=') {
                i.* += 1;
                skipWsIdx(src, i);
                if (i.* >= src.len) return false;
                if (src[i.*] == '"' or src[i.*] == '\'') {
                    const q = src[i.*];
                    const vstart = i.*;
                    i.* += 1;
                    while (i.* < src.len and src[i.*] != q) {
                        if (src[i.*] == '\\' and i.* + 1 < src.len) i.* += 1;
                        i.* += 1;
                    }
                    if (i.* >= src.len) return false;
                    i.* += 1;
                    const vslice = src[vstart..i.*];
                    if (is_key) {
                        key_expr = vslice;
                    } else {
                        if (prop_count > 0) try props_buf.appendSlice(st.alloc, ", ");
                        try emitPropKey(&props_buf, st.alloc, attr_name);
                        try props_buf.appendSlice(st.alloc, ": ");
                        try props_buf.appendSlice(st.alloc, vslice);
                        prop_count += 1;
                    }
                } else if (src[i.*] == '{') {
                    i.* += 1;
                    const expr_src = scanBraceSlice(src, i) orelse return false;
                    const trimmed = std.mem.trim(u8, expr_src, " \t\n\r");
                    if (trimmed.len == 0) return false;
                    if (is_key) {
                        key_expr = trimmed;
                    } else {
                        if (prop_count > 0) try props_buf.appendSlice(st.alloc, ", ");
                        try emitPropKey(&props_buf, st.alloc, attr_name);
                        try props_buf.appendSlice(st.alloc, ": ");
                        if (!try emitJsxChildExpr(st, trimmed, &props_buf)) return false;
                        prop_count += 1;
                    }
                } else {
                    return false;
                }
            } else {
                is_key = false;
                if (prop_count > 0) try props_buf.appendSlice(st.alloc, ", ");
                try emitPropKey(&props_buf, st.alloc, attr_name);
                try props_buf.appendSlice(st.alloc, ": true");
                prop_count += 1;
            }
        }
    }

    var children_bufs: [16][]u8 = undefined;
    var extra_children = std.ArrayListUnmanaged([]u8).empty;
    var child_count: usize = 0;
    defer {
        for (0..@min(child_count, children_bufs.len)) |ci| st.alloc.free(children_bufs[ci]);
        for (extra_children.items) |buf| st.alloc.free(buf);
        extra_children.deinit(st.alloc);
    }

    if (!self_closing) {
        while (i.* < src.len) {
            if (i.* + 1 < src.len and src[i.*] == '<' and src[i.* + 1] == '/') {
                i.* += 2;
                while (i.* < src.len and src[i.*] != '>') i.* += 1;
                if (i.* >= src.len) return false;
                i.* += 1;
                break;
            }
            if (src[i.*] == '<') {
                var cbuf = std.ArrayListUnmanaged(u8).empty;
                errdefer cbuf.deinit(st.alloc);
                if (!try emitJsxElement(st, src, i, &cbuf)) {
                    cbuf.deinit(st.alloc);
                    return false;
                }
                const slice = try cbuf.toOwnedSlice(st.alloc);
                if (child_count < children_bufs.len) {
                    children_bufs[child_count] = slice;
                } else {
                    try extra_children.append(st.alloc, slice);
                }
                child_count += 1;
            } else if (src[i.*] == '{') {
                i.* += 1;
                const expr_src = scanBraceSlice(src, i) orelse return false;
                const trimmed = std.mem.trim(u8, expr_src, " \t\n\r");
                if (trimmed.len == 0) continue;
                if (trimmed.len >= 4 and trimmed[0] == '/' and trimmed[1] == '*' and trimmed[trimmed.len - 2] == '*' and trimmed[trimmed.len - 1] == '/') continue;
                var cbuf = std.ArrayListUnmanaged(u8).empty;
                errdefer cbuf.deinit(st.alloc);
                if (!try emitJsxChildExpr(st, trimmed, &cbuf)) {
                    cbuf.deinit(st.alloc);
                    return false;
                }
                const slice = try cbuf.toOwnedSlice(st.alloc);
                if (child_count < children_bufs.len) {
                    children_bufs[child_count] = slice;
                } else {
                    try extra_children.append(st.alloc, slice);
                }
                child_count += 1;
            } else {
                const tstart = i.*;
                while (i.* < src.len and src[i.*] != '<' and src[i.*] != '{') i.* += 1;
                const trimmed = std.mem.trim(u8, src[tstart..i.*], " \t\n\r");
                if (trimmed.len == 0) continue;
                var cbuf = std.ArrayListUnmanaged(u8).empty;
                errdefer cbuf.deinit(st.alloc);
                try emitEscapedStr(&cbuf, st.alloc, trimmed);
                const slice = try cbuf.toOwnedSlice(st.alloc);
                if (child_count < children_bufs.len) {
                    children_bufs[child_count] = slice;
                } else {
                    try extra_children.append(st.alloc, slice);
                }
                child_count += 1;
            }
        }
    }

    if (child_count > 1) {
        st.used_jsxs = true;
        try out.appendSlice(st.alloc, "_jsxs(");
    } else {
        st.used_jsx = true;
        try out.appendSlice(st.alloc, "_jsx(");
    }

    if (is_fragment) {
        try out.appendSlice(st.alloc, "_Fragment");
    } else if (tag_name[0] >= 'a' and tag_name[0] <= 'z' and std.mem.indexOfScalar(u8, tag_name, '.') == null) {
        try out.append(st.alloc, '"');
        try out.appendSlice(st.alloc, tag_name);
        try out.append(st.alloc, '"');
    } else {
        try out.appendSlice(st.alloc, tag_name);
    }

    try out.appendSlice(st.alloc, ", {");
    if (prop_count > 0) {
        try out.append(st.alloc, ' ');
        try out.appendSlice(st.alloc, props_buf.items);
    }
    if (child_count == 1) {
        if (prop_count > 0) try out.appendSlice(st.alloc, ", ");
        try out.appendSlice(st.alloc, "children: ");
        try out.appendSlice(st.alloc, children_bufs[0]);
    } else if (child_count > 1) {
        if (prop_count > 0) try out.appendSlice(st.alloc, ", ");
        try out.appendSlice(st.alloc, "children: [");
        for (0..child_count) |ci| {
            if (ci > 0) try out.appendSlice(st.alloc, ", ");
            const s = if (ci < children_bufs.len) children_bufs[ci] else extra_children.items[ci - children_bufs.len];
            try out.appendSlice(st.alloc, s);
        }
        try out.append(st.alloc, ']');
    }
    if (prop_count > 0 or child_count > 0) try out.append(st.alloc, ' ');
    try out.append(st.alloc, '}');
    if (key_expr) |ke| {
        try out.appendSlice(st.alloc, ", ");
        try out.appendSlice(st.alloc, ke);
    }
    try out.append(st.alloc, ')');
    return true;
}

fn emitTsxRange(st: *JsxState, src: []const u8, out: *std.ArrayListUnmanaged(u8)) anyerror!bool {
    var lx = Lexer.init(src);
    var copy_start: usize = 0;
    var prev_kind: TokenKind = .eof;
    var paren_depth: u32 = 0;
    var brace_depth: u32 = 0;
    var in_class_brace: [32]u32 = undefined;
    var class_depth: usize = 0;
    var expect_class_brace = false;
    var in_fn_header_paren = false;
    var fn_header_paren_depth: u32 = 0;
    var fn_header_brace_depth: u32 = 0;
    var in_var_decl = false;
    var ternary_depth: u32 = 0;
    var arrow_parens = ArrowParens{ .alloc = st.alloc };
    defer arrow_parens.deinit();
    var guard = Guard{};

    while (true) {
        const tok = lx.next();
        const k = tok.kind;
        if (k == .eof) break;

        switch (k) {
            .invalid, .at, .kw_import, .kw_enum, .kw_namespace, .kw_module, .kw_using, .kw_declare, .kw_implements, .kw_as, .kw_satisfies, .kw_async, .kw_await, .kw_abstract, .private_name => return false,
            .kw_extends => {
                const nk = lx.peek().kind;
                if (nk == .kw_void or nk == .kw_null or nk == .lbrace or nk == .lbracket) return false;
            },
            else => {},
        }

        if (k == .lt and canStartJsxAfter(prev_kind) and isJsxTagStart(src, tok.span.start)) {
            if (tok.span.start > copy_start) try out.appendSlice(st.alloc, src[copy_start..tok.span.start]);
            var i: usize = tok.span.start;
            if (!try emitJsxElement(st, src, &i, out)) return false;
            lx.pos = @intCast(i);
            lx.peeked = null;
            lx.last_kind = .rparen;
            arrow_parens.reset();
            copy_start = i;
            prev_kind = .rparen;
            continue;
        }

        if (st.is_ts and guard.mustFallBack(&lx, tok, .{
            .prev = prev_kind,
            .paren_depth = paren_depth,
            .brace_depth = brace_depth,
            .in_class_body = class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth,
            .in_var_decl = in_var_decl,
            .in_fn_header = in_fn_header_paren,
            .fn_header_paren_depth = fn_header_paren_depth,
            .fn_header_brace_depth = fn_header_brace_depth,
            .ternary_depth = ternary_depth,
        })) return false;

        if (st.is_ts and k == .kw_export) {
            const pk = lx.peek().kind;
            if (pk == .kw_interface or pk == .kw_type) {
                if (tok.span.start > copy_start) try out.appendSlice(st.alloc, src[copy_start..tok.span.start]);
                const next_tok = lx.next();
                if (next_tok.kind == .kw_interface) {
                    while (true) {
                        const nt = lx.next();
                        if (nt.kind == .eof or nt.kind == .invalid) return false;
                        if (nt.kind == .lbrace) {
                            if (!skipBalanced(&lx, .lbrace, .rbrace)) return false;
                            break;
                        }
                    }
                    copy_start = currentOffset(&lx);
                    prev_kind = .semicolon;
                    continue;
                } else {
                    if (lx.peek().kind == .lbrace or lx.peek().kind == .star) return false;
                    const end_pos = skipTypeAliasStmt(&lx) orelse return false;
                    copy_start = end_pos;
                    prev_kind = .semicolon;
                    continue;
                }
            }
        }

        if (st.is_ts and (k == .kw_interface or k == .kw_type) and (prev_kind == .eof or prev_kind == .semicolon or prev_kind == .rbrace or prev_kind == .lbrace)) {
            if (k == .kw_interface) {
                if (tok.span.start > copy_start) try out.appendSlice(st.alloc, src[copy_start..tok.span.start]);
                while (true) {
                    const nt = lx.next();
                    if (nt.kind == .eof or nt.kind == .invalid) return false;
                    if (nt.kind == .lbrace) {
                        if (!skipBalanced(&lx, .lbrace, .rbrace)) return false;
                        break;
                    }
                }
                copy_start = currentOffset(&lx);
                prev_kind = .semicolon;
                continue;
            }
            if (lx.peek().kind == .ident) {
                var probe = lx;
                _ = probe.next();
                const after_name = probe.peek().kind;
                if (after_name == .eq or after_name == .lt) {
                    if (tok.span.start > copy_start) try out.appendSlice(st.alloc, src[copy_start..tok.span.start]);
                    const end_pos = skipTypeAliasStmt(&lx) orelse return false;
                    copy_start = end_pos;
                    prev_kind = .semicolon;
                    continue;
                }
            }
        }

        if (k == .kw_class) {
            const nk = lx.peek().kind;
            if (nk != .ident and nk != .lbrace and nk != .kw_extends and nk != .kw_implements) return false;
            expect_class_brace = true;
        }
        if (k == .kw_function or (st.is_ts and k == .kw_catch and lx.peek().kind == .lparen)) {
            in_fn_header_paren = true;
            fn_header_paren_depth = paren_depth;
            fn_header_brace_depth = brace_depth;
        }
        if (k == .kw_var or k == .kw_let or k == .kw_const) {
            in_var_decl = true;
        } else if (k == .eq or k == .semicolon or k == .kw_return or k == .kw_if or k == .kw_for or k == .kw_while or k == .kw_switch or k == .kw_try or k == .kw_throw or k == .kw_break or k == .kw_continue) {
            in_var_decl = false;
        }

        if (k == .lparen) {
            const is_arrow_params = st.is_ts and try arrow_parens.isParamList(lx, tok.span.start);
            if (!in_fn_header_paren and is_arrow_params) {
                in_fn_header_paren = true;
                fn_header_paren_depth = paren_depth;
                fn_header_brace_depth = brace_depth;
            } else if (in_fn_header_paren and is_arrow_params) {
                return false;
            }
            paren_depth += 1;
        } else if (k == .rparen) {
            if (paren_depth == 0) return false;
            paren_depth -= 1;
            if (st.is_ts and ternary_depth == 0 and lx.peek().kind == .colon) {
                if (!in_fn_header_paren) return false;
                const colon = lx.next();
                if (colon.span.start > copy_start) try out.appendSlice(st.alloc, src[copy_start..colon.span.start]);
                const type_end = skipTypeExpr(&lx, true) orelse return false;
                if (class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth and lx.peek().kind != .lbrace) {
                    return false;
                }
                copy_start = type_end;
                prev_kind = .rparen;
                in_fn_header_paren = false;
                continue;
            }
            if (in_fn_header_paren and paren_depth == fn_header_paren_depth) {
                in_fn_header_paren = false;
            }
        } else if (k == .lbrace) {
            brace_depth += 1;
            if (expect_class_brace) {
                if (class_depth < in_class_brace.len) {
                    in_class_brace[class_depth] = brace_depth;
                    class_depth += 1;
                } else return false;
                expect_class_brace = false;
            }
        } else if (k == .rbrace) {
            if (brace_depth == 0) return false;
            if (class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth) {
                class_depth -= 1;
            }
            brace_depth -= 1;
        } else if (k == .question) {
            if (st.is_ts and in_fn_header_paren and paren_depth == fn_header_paren_depth + 1 and brace_depth == fn_header_brace_depth and lx.peek().kind == .colon) {
                if (tok.span.start > copy_start) try out.appendSlice(st.alloc, src[copy_start..tok.span.start]);
                _ = lx.next();
                const type_end = skipTypeExpr(&lx, true) orelse return false;
                copy_start = type_end;
                prev_kind = .ident;
                continue;
            }
            ternary_depth += 1;
        } else if (k == .colon) {
            if (ternary_depth > 0) {
                ternary_depth -= 1;
            } else if (st.is_ts and in_fn_header_paren and paren_depth == fn_header_paren_depth + 1 and brace_depth == fn_header_brace_depth) {
                if (tok.span.start > copy_start) try out.appendSlice(st.alloc, src[copy_start..tok.span.start]);
                const type_end = skipTypeExpr(&lx, true) orelse return false;
                copy_start = type_end;
                prev_kind = .ident;
                continue;
            } else if (st.is_ts and prev_kind == .ident and (in_var_decl or (class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth))) {
                if (tok.span.start > copy_start) try out.appendSlice(st.alloc, src[copy_start..tok.span.start]);
                const type_end = skipTypeExpr(&lx, true) orelse return false;
                copy_start = type_end;
                if (in_var_decl and lx.peek().kind != .comma) {
                    in_var_decl = false;
                }
                prev_kind = .ident;
                continue;
            }
        }

        if (st.is_ts and class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth and
            (k == .kw_readonly or k == .kw_override or k == .kw_abstract or (k == .ident and isMemberModifier(tok.raw))))
        {
            const nk = lx.peek().kind;
            if (nk == .ident or nk == .kw_readonly or nk == .kw_override or nk == .kw_abstract or nk == .kw_static or nk == .kw_async or nk == .kw_get or nk == .kw_set or nk == .private_name or nk == .lbracket or nk == .star) {
                if (tok.span.start > copy_start) try out.appendSlice(st.alloc, src[copy_start..tok.span.start]);
                copy_start = tok.span.end;
                continue;
            }
        }

        if (st.is_ts and k == .lt and (prev_kind == .ident or prev_kind == .kw_class or prev_kind == .kw_function)) {
            var probe = lx;
            if (skipGenericArgs(&probe)) {
                const after = probe.peek().kind;
                if (after == .lparen or after == .lbrace or after == .kw_extends or after == .kw_implements) {
                    if (tok.span.start > copy_start) try out.appendSlice(st.alloc, src[copy_start..tok.span.start]);
                    _ = skipGenericArgs(&lx);
                    copy_start = currentOffset(&lx);
                    continue;
                }
                // Instantiation expression, tagged template, `?.()`: the parser can tell.
                return false;
            }
        }

        if (class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth and (k == .ident or k == .kw_get or k == .kw_set) and lx.peek().kind == .lparen) {
            in_fn_header_paren = true;
            fn_header_paren_depth = paren_depth;
            fn_header_brace_depth = brace_depth;
        }

        prev_kind = k;
    }

    if (paren_depth != 0 or brace_depth != 0) return false;
    if (copy_start < src.len) try out.appendSlice(st.alloc, src[copy_start..src.len]);
    return true;
}

/// Fast single-pass TSX/JSX lowering directly to `_jsx` / `_jsxs` (automatic runtime only).
/// Returns null on any unsupported/ambiguous construct so caller falls back to full AST pipeline.
pub fn tryFastTsxStrip(src: []const u8, is_ts: bool, import_source: []const u8, alloc: std.mem.Allocator) !?[]u8 {
    var body = std.ArrayListUnmanaged(u8).empty;
    errdefer body.deinit(alloc);
    try body.ensureTotalCapacity(alloc, src.len + 256);

    var st = JsxState{
        .src = src,
        .alloc = alloc,
        .is_ts = is_ts,
    };

    const ok = try emitTsxRange(&st, src, &body);
    if (!ok) {
        body.deinit(alloc);
        return null;
    }

    if (!st.used_jsx and !st.used_jsxs and !st.used_fragment) {
        return try body.toOwnedSlice(alloc);
    }

    var final = std.ArrayListUnmanaged(u8).empty;
    errdefer final.deinit(alloc);
    try final.ensureTotalCapacity(alloc, body.items.len + 128);
    try final.appendSlice(alloc, "import { ");
    var first = true;
    if (st.used_jsx) {
        try final.appendSlice(alloc, "jsx as _jsx");
        first = false;
    }
    if (st.used_jsxs) {
        if (!first) try final.appendSlice(alloc, ", ");
        try final.appendSlice(alloc, "jsxs as _jsxs");
        first = false;
    }
    if (st.used_fragment) {
        if (!first) try final.appendSlice(alloc, ", ");
        try final.appendSlice(alloc, "Fragment as _Fragment");
    }
    try final.appendSlice(alloc, " } from \"");
    try final.appendSlice(alloc, import_source);
    try final.appendSlice(alloc, "/jsx-runtime\";\n");
    try final.appendSlice(alloc, body.items);
    body.deinit(alloc);
    return try final.toOwnedSlice(alloc);
}
