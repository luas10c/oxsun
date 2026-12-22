const std = @import("std");

pub const Span = struct {
    start: u32,
    end: u32,
    line: u32,
    col: u32,

    pub fn len(self: Span) u32 {
        return self.end - self.start;
    }
};

pub const TokenKind = enum {
    // Literals
    number,
    string,
    template_head,
    template_middle,
    template_tail,
    template_no_sub,
    regex,

    // Identifier
    ident,
    private_name, // #field

    // JS keywords
    kw_var,
    kw_let,
    kw_const,
    kw_function,
    kw_return,
    kw_if,
    kw_else,
    kw_for,
    kw_while,
    kw_do,
    kw_break,
    kw_continue,
    kw_switch,
    kw_case,
    kw_default,
    kw_throw,
    kw_try,
    kw_catch,
    kw_finally,
    kw_new,
    kw_delete,
    kw_typeof,
    kw_instanceof,
    kw_void,
    kw_in,
    kw_of,
    kw_class,
    kw_extends,
    kw_super,
    kw_this,
    kw_import,
    kw_export,
    kw_from,
    kw_as,
    kw_async,
    kw_await,
    kw_yield,
    kw_static,
    kw_get,
    kw_set,
    kw_true,
    kw_false,
    kw_null,
    kw_with,
    kw_debugger,

    // TS keywords (contextual)
    kw_type,
    kw_interface,
    kw_namespace,
    kw_declare,
    kw_abstract,
    kw_override,
    kw_implements,
    kw_readonly,
    kw_satisfies,
    kw_keyof,
    kw_infer,
    kw_never,
    kw_unknown,
    kw_is,
    kw_enum,
    kw_module,
    kw_using,
    kw_accessor,

    // Punctuators
    lparen,
    rparen,
    lbrace,
    rbrace,
    lbracket,
    rbracket,
    semicolon,
    colon,
    comma,
    dot,
    dotdotdot,
    question,
    at,

    // Operators
    eq,
    eq2,
    eq3,
    bang,
    bang_eq,
    bang_eq2,
    plus,
    plus_eq,
    plus2,
    minus,
    minus_eq,
    minus2,
    star,
    star_eq,
    star2,
    star2_eq,
    slash,
    slash_eq,
    percent,
    percent_eq,
    lt,
    lt_eq,
    lt2,
    lt2_eq,
    gt,
    gt_eq,
    gt2,
    gt2_eq,
    gt3,
    gt3_eq,
    amp,
    amp_eq,
    amp2,
    amp2_eq,
    pipe,
    pipe_eq,
    pipe2,
    pipe2_eq,
    caret,
    caret_eq,
    tilde,
    arrow,
    question2,
    question2_eq,
    question_dot,

    // JSX
    jsx_text,

    // Special
    eof,
    invalid,
};

pub const Token = struct {
    kind: TokenKind,
    span: Span,
    raw: []const u8,
};

const kw_map = std.StaticStringMap(TokenKind).initComptime(.{
    .{ "var", .kw_var },               .{ "let", .kw_let },
    .{ "const", .kw_const },           .{ "function", .kw_function },
    .{ "return", .kw_return },         .{ "if", .kw_if },
    .{ "else", .kw_else },             .{ "for", .kw_for },
    .{ "while", .kw_while },           .{ "do", .kw_do },
    .{ "break", .kw_break },           .{ "continue", .kw_continue },
    .{ "switch", .kw_switch },         .{ "case", .kw_case },
    .{ "default", .kw_default },       .{ "throw", .kw_throw },
    .{ "try", .kw_try },               .{ "catch", .kw_catch },
    .{ "finally", .kw_finally },       .{ "new", .kw_new },
    .{ "delete", .kw_delete },         .{ "typeof", .kw_typeof },
    .{ "instanceof", .kw_instanceof }, .{ "void", .kw_void },
    .{ "in", .kw_in },                 .{ "of", .kw_of },
    .{ "class", .kw_class },           .{ "extends", .kw_extends },
    .{ "super", .kw_super },           .{ "this", .kw_this },
    .{ "import", .kw_import },         .{ "export", .kw_export },
    .{ "from", .kw_from },             .{ "as", .kw_as },
    .{ "async", .kw_async },           .{ "await", .kw_await },
    .{ "yield", .kw_yield },           .{ "static", .kw_static },
    .{ "get", .kw_get },               .{ "set", .kw_set },
    .{ "true", .kw_true },             .{ "false", .kw_false },
    .{ "null", .kw_null },             .{ "with", .kw_with },
    .{ "debugger", .kw_debugger },     .{ "type", .kw_type },
    .{ "interface", .kw_interface },   .{ "namespace", .kw_namespace },
    .{ "declare", .kw_declare },       .{ "abstract", .kw_abstract },
    .{ "override", .kw_override },     .{ "implements", .kw_implements },
    .{ "readonly", .kw_readonly },     .{ "satisfies", .kw_satisfies },
    .{ "keyof", .kw_keyof },           .{ "infer", .kw_infer },
    .{ "never", .kw_never },           .{ "unknown", .kw_unknown },
    .{ "is", .kw_is },                 .{ "enum", .kw_enum },
    .{ "module", .kw_module },         .{ "using", .kw_using },
    .{ "accessor", .kw_accessor },
});

pub fn lookupKeyword(s: []const u8) ?TokenKind {
    // Longest keyword is 10 chars ("instanceof"/"implements"): skip the
    // hash for longer identifiers entirely.
    if (s.len > 10) return null;
    return kw_map.get(s);
}

/// Decode a quoted string token's `raw` (including surrounding quotes) into
/// its cooked value. Handles JS escapes: \\, \n \t \r \b \f \v \0,
/// \xNN, \uNNNN, \u{...}, line continuations, and `\'`/`\"`/`\``.
/// `alloc` owns the returned slice. On any malformed escape, returns the
/// remaining raw text unchanged (never fails, never reads out of bounds).
pub fn decodeStringValue(alloc: std.mem.Allocator, raw: []const u8) std.mem.Allocator.Error![]const u8 {
    if (raw.len < 2) return alloc.dupe(u8, raw);

    const quote = raw[0];
    const body_end = raw.len - 1;
    const body = raw[1..body_end];

    // Fast path: no escapes means the cooked value is the body itself.
    // Single allocation, no ArrayList growth, same ownership as before.
    if (std.mem.indexOfScalar(u8, body, '\\') == null) return alloc.dupe(u8, body);

    var out: std.ArrayListUnmanaged(u8) = .empty;
    errdefer out.deinit(alloc);
    try out.ensureTotalCapacity(alloc, body.len);

    var i: usize = 0;
    while (i < body.len) {
        const c = body[i];
        if (c != '\\') {
            try out.append(alloc, c);
            i += 1;
            continue;
        }
        // escape
        if (i + 1 >= body.len) {
            // trailing backslash: keep it
            try out.append(alloc, c);
            i += 1;
            continue;
        }
        const e = body[i + 1];
        switch (e) {
            'n' => {
                try out.append(alloc, '\n');
                i += 2;
            },
            't' => {
                try out.append(alloc, '\t');
                i += 2;
            },
            'r' => {
                try out.append(alloc, '\r');
                i += 2;
            },
            'b' => {
                try out.append(alloc, 0x08);
                i += 2;
            },
            'f' => {
                try out.append(alloc, 0x0C);
                i += 2;
            },
            'v' => {
                try out.append(alloc, 0x0B);
                i += 2;
            },
            '0' => {
                try out.append(alloc, 0x00);
                i += 2;
            },
            '\\' => {
                try out.append(alloc, '\\');
                i += 2;
            },
            '\'' => {
                try out.append(alloc, '\'');
                i += 2;
            },
            '"' => {
                try out.append(alloc, '"');
                i += 2;
            },
            '`' => {
                try out.append(alloc, '`');
                i += 2;
            },
            'x' => {
                // \xNN
                if (i + 3 < body.len and isHex(body[i + 2]) and isHex(body[i + 3])) {
                    const hi = hexVal(body[i + 2]);
                    const lo = hexVal(body[i + 3]);
                    try out.append(alloc, hi * 16 + lo);
                    i += 4;
                } else {
                    try out.append(alloc, 'x');
                    i += 2;
                }
            },
            'u' => {
                if (i + 2 < body.len and body[i + 2] == '{') {
                    // \u{...}
                    var j = i + 3;
                    var cp: u21 = 0;
                    var ok = false;
                    while (j < body.len and isHex(body[j])) : (j += 1) {
                        cp = cp *| 16 +| hexVal(body[j]);
                        ok = true;
                    }
                    if (j < body.len and body[j] == '}' and ok and cp <= 0x10FFFF) {
                        try appendUtf8(alloc, &out, cp);
                        i = j + 1;
                    } else {
                        try out.append(alloc, 'u');
                        i += 2;
                    }
                } else if (i + 5 < body.len + 1 and i + 5 <= body.len and
                    isHex(at(body, i + 2)) and isHex(at(body, i + 3)) and
                    isHex(at(body, i + 4)) and isHex(at(body, i + 5)))
                {
                    // \uNNNN
                    const cp: u21 = @as(u21, hexVal(at(body, i + 2))) * 4096 +
                        @as(u21, hexVal(at(body, i + 3))) * 256 +
                        @as(u21, hexVal(at(body, i + 4))) * 16 +
                        hexVal(at(body, i + 5));
                    try appendUtf8(alloc, &out, cp);
                    i += 6;
                } else {
                    try out.append(alloc, 'u');
                    i += 2;
                }
            },
            '\n' => {
                i += 2;
            }, // line continuation
            '\r' => { // line continuation, CRLF counts once
                i += 2;
                if (i < body.len and body[i] == '\n') i += 1;
            },
            else => {
                try out.append(alloc, e);
                i += 2;
            },
        }
    }
    _ = quote;
    return out.toOwnedSlice(alloc);
}

fn at(s: []const u8, idx: usize) u8 {
    return if (idx < s.len) s[idx] else 0;
}
fn isHex(c: u8) bool {
    return (c >= '0' and c <= '9') or (c >= 'a' and c <= 'f') or (c >= 'A' and c <= 'F');
}
fn hexVal(c: u8) u8 {
    if (c >= '0' and c <= '9') return c - '0';
    if (c >= 'a' and c <= 'f') return c - 'a' + 10;
    return c - 'A' + 10;
}
fn appendUtf8(alloc: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), cp: u21) !void {
    var buf: [4]u8 = undefined;
    const n = std.unicode.utf8Encode(cp, &buf) catch {
        try out.append(alloc, '?');
        return;
    };
    try out.appendSlice(alloc, buf[0..n]);
}
