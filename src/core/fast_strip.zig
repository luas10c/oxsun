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
    while (depth > 0) {
        const t = lx.next();
        switch (t.kind) {
            .eof, .invalid, .semicolon => return false,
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
            .lparen => if (!skipBalanced(lx, .lparen, .rparen)) return false,
            .lbrace => if (!skipBalanced(lx, .lbrace, .rbrace)) return false,
            .lbracket => if (!skipBalanced(lx, .lbracket, .rbracket)) return false,
            else => {},
        }
    }
    return true;
}

/// Skip a TypeScript type expression starting at the first token AFTER `:`, `as`, or `satisfies`.
/// Leaves `lx` positioned right before the terminating token (`,`, `)`, `=`, `;`, `{`, `}`, `]`, or newline-ASI).
fn skipTypeExpr(lx: *Lexer, stop_at_lbrace: bool) bool {
    var paren_depth: u32 = 0;
    var bracket_depth: u32 = 0;
    var brace_depth: u32 = 0;
    var angle_depth: u32 = 0;
    var saw_any = false;
    while (true) {
        const tok = lx.peek();
        const k = tok.kind;
        if (k == .eof or k == .invalid) return saw_any;

        if (paren_depth == 0 and bracket_depth == 0 and brace_depth == 0 and angle_depth == 0) {
            switch (k) {
                .comma, .rparen, .rbracket, .rbrace, .semicolon, .eq => return saw_any,
                .lbrace => {
                    if (stop_at_lbrace) return saw_any;
                },
                else => {},
            }
        }

        switch (k) {
            .lparen => paren_depth += 1,
            .rparen => {
                if (paren_depth == 0) return saw_any;
                paren_depth -= 1;
            },
            .lbracket => bracket_depth += 1,
            .rbracket => {
                if (bracket_depth == 0) return saw_any;
                bracket_depth -= 1;
            },
            .lbrace => brace_depth += 1,
            .rbrace => {
                if (brace_depth == 0) return saw_any;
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
        _ = lx.next();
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
            .invalid, .at, .kw_import, .kw_using, .kw_interface, .kw_type, .kw_enum, .kw_namespace, .kw_declare, .kw_implements, .kw_satisfies, .kw_as, .kw_readonly, .kw_override, .kw_abstract => return null,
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
    errdefer out.deinit(alloc);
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
    var in_var_decl = false;
    var ternary_depth: u32 = 0;

    while (true) {
        const tok = lx.next();
        const k = tok.kind;
        if (k == .eof) break;

        // Bail out cleanly on constructs handled by the full AST pipeline.
        switch (k) {
            .invalid, .at, .kw_import, .kw_enum, .kw_namespace, .kw_module, .kw_using, .kw_declare, .kw_implements, .kw_as, .kw_satisfies => return null,
            else => {},
        }

        // `export interface ...` / `export type ...`
        if (k == .kw_export) {
            const pk = lx.peek().kind;
            if (pk == .kw_interface or pk == .kw_type) {
                if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                const next_tok = lx.next();
                if (next_tok.kind == .kw_interface) {
                    // interface Name<...> { ... }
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
                    // type Name = ...;
                    // Bail on `export type { ... }` or `export type *`
                    if (lx.peek().kind == .lbrace or lx.peek().kind == .star) return null;
                    while (true) {
                        const nt = lx.next();
                        if (nt.kind == .eof or nt.kind == .invalid) return null;
                        if (nt.kind == .lbrace) {
                            if (!skipBalanced(&lx, .lbrace, .rbrace)) return null;
                        } else if (nt.kind == .lparen) {
                            if (!skipBalanced(&lx, .lparen, .rparen)) return null;
                        } else if (nt.kind == .lbracket) {
                            if (!skipBalanced(&lx, .lbracket, .rbracket)) return null;
                        } else if (nt.kind == .semicolon) {
                            break;
                        }
                    }
                    copy_start = lx.pos;
                    prev_kind = .semicolon;
                    continue;
                }
            }
        }

        // Top-level/block `interface Name { ... }` or `type Name = ...;`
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
                _ = probe.next(); // name
                const after_name = probe.peek().kind;
                if (after_name == .eq or after_name == .lt) {
                    if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                    while (true) {
                        const nt = lx.next();
                        if (nt.kind == .eof or nt.kind == .invalid) return null;
                        if (nt.kind == .lbrace) {
                            if (!skipBalanced(&lx, .lbrace, .rbrace)) return null;
                        } else if (nt.kind == .lparen) {
                            if (!skipBalanced(&lx, .lparen, .rparen)) return null;
                        } else if (nt.kind == .lbracket) {
                            if (!skipBalanced(&lx, .lbracket, .rbracket)) return null;
                        } else if (nt.kind == .semicolon) {
                            break;
                        }
                    }
                    copy_start = lx.pos;
                    prev_kind = .semicolon;
                    continue;
                }
            }
        }

        // `import type ...` — bail to AST pipeline
        if (k == .kw_import and lx.peek().kind == .kw_type) return null;

        // Track class bodies
        if (k == .kw_class) {
            expect_class_brace = true;
        }
        if (k == .kw_function) {
            in_fn_header_paren = true;
            fn_header_paren_depth = paren_depth;
        }
        if (k == .kw_var or k == .kw_let or k == .kw_const) {
            in_var_decl = true;
        } else if (k == .eq or k == .semicolon) {
            in_var_decl = false;
        }

        if (k == .lparen) {
            paren_depth += 1;
        } else if (k == .rparen) {
            if (paren_depth == 0) return null;
            paren_depth -= 1;
            // Function/method return type: `): ReturnType {`
            if (lx.peek().kind == .colon) {
                const colon = lx.next();
                if (colon.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..colon.span.start]);
                if (!skipTypeExpr(&lx, true)) return null;
                copy_start = currentOffset(&lx);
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
            // Optional param `(x?: T)` vs ternary `cond ? a : b`
            if (in_fn_header_paren and paren_depth == fn_header_paren_depth + 1 and lx.peek().kind == .colon) {
                if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                _ = lx.next(); // :
                if (!skipTypeExpr(&lx, true)) return null;
                copy_start = currentOffset(&lx);
                prev_kind = .ident;
                continue;
            }
            ternary_depth += 1;
        } else if (k == .colon) {
            if (ternary_depth > 0) {
                ternary_depth -= 1;
            } else if (in_fn_header_paren and paren_depth == fn_header_paren_depth + 1) {
                // Parameter type annotation `(x: T)`
                if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                if (!skipTypeExpr(&lx, true)) return null;
                copy_start = currentOffset(&lx);
                prev_kind = .ident;
                continue;
            } else if (prev_kind == .ident and (in_var_decl or brace_depth == 0 or (class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth))) {
                // Variable or class field type annotation: `const x: T = ...;`
                if (tok.span.start > copy_start) try out.appendSlice(alloc, src[copy_start..tok.span.start]);
                if (!skipTypeExpr(&lx, true)) return null;
                copy_start = currentOffset(&lx);
                prev_kind = .ident;
                continue;
            }
        }

        // Class member modifiers: `private readonly store = ...`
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

        // Generic type args on `new Map<K, V>()` or `foo<T>()`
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
            }
        }

        // Method header detection inside class body: `public upsert(...)`
        if (class_depth > 0 and in_class_brace[class_depth - 1] == brace_depth and k == .ident and lx.peek().kind == .lparen) {
            in_fn_header_paren = true;
            fn_header_paren_depth = paren_depth;
        }

        prev_kind = k;
    }

    if (paren_depth != 0 or brace_depth != 0) return null;
    if (copy_start < src.len) try out.appendSlice(alloc, src[copy_start..src.len]);
    return try out.toOwnedSlice(alloc);
}
