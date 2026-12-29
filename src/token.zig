const std = @import("std");

pub const Span = struct {
    start: u32,
    end: u32,

    pub fn len(self: Span) u32 {
        return self.end - self.start;
    }
};

pub const LineCol = struct {
    line: u32,
    col: u32,
};

pub fn hasNewlineBetween(src: []const u8, start: u32, end: u32) bool {
    const s = @min(@as(usize, start), src.len);
    const e = @min(@as(usize, end), src.len);
    if (s >= e) return false;
    var i = s;
    while (i < e) : (i += 1) {
        const c = src[i];
        if (c == '\n' or c == '\r') return true;
        if (c == 0xE2 and i + 2 < e and src[i + 1] == 0x80 and (src[i + 2] == 0xA8 or src[i + 2] == 0xA9)) return true;
    }
    return false;
}

pub fn lineColAt(src: []const u8, offset: u32) LineCol {
    const limit = @min(@as(usize, offset), src.len);
    var line: u32 = 1;
    var line_start: usize = 0;
    var i: usize = 0;
    while (i < limit) : (i += 1) {
        const c = src[i];
        if (c == '\n') {
            line += 1;
            line_start = i + 1;
        } else if (c == '\r') {
            line += 1;
            if (i + 1 < limit and src[i + 1] == '\n') i += 1;
            line_start = i + 1;
        }
    }
    return .{ .line = line, .col = @intCast(limit - line_start + 1) };
}

pub const LineIndex = struct {
    starts: []u32,

    pub fn build(alloc: std.mem.Allocator, src: []const u8) !LineIndex {
        var starts = std.ArrayListUnmanaged(u32).empty;
        errdefer starts.deinit(alloc);
        try starts.append(alloc, 0);
        var i: usize = 0;
        while (i < src.len) : (i += 1) {
            const c = src[i];
            if (c == '\n') {
                try starts.append(alloc, @intCast(i + 1));
            } else if (c == '\r') {
                if (i + 1 < src.len and src[i + 1] == '\n') i += 1;
                try starts.append(alloc, @intCast(i + 1));
            }
        }
        return .{ .starts = try starts.toOwnedSlice(alloc) };
    }

    pub fn deinit(self: *LineIndex, alloc: std.mem.Allocator) void {
        alloc.free(self.starts);
    }

    pub fn lookup(self: *const LineIndex, offset: u32) LineCol {
        var lo: usize = 0;
        var hi: usize = self.starts.len;
        while (lo + 1 < hi) {
            const mid = lo + (hi - lo) / 2;
            if (self.starts[mid] <= offset) {
                lo = mid;
            } else {
                hi = mid;
            }
        }
        const line_start = self.starts[lo];
        return .{
            .line = @intCast(lo + 1),
            .col = if (offset >= line_start) offset - line_start + 1 else 1,
        };
    }
};

/// A `LineIndex` that is built by the first lookup, since most files need none.
pub const LazyLineIndex = struct {
    index: ?LineIndex = null,

    pub fn lookup(self: *LazyLineIndex, alloc: std.mem.Allocator, src: []const u8, offset: u32) LineCol {
        if (self.index == null) self.index = LineIndex.build(alloc, src) catch return lineColAt(src, offset);
        return self.index.?.lookup(@min(offset, @as(u32, @intCast(src.len))));
    }

    pub fn deinit(self: *LazyLineIndex, alloc: std.mem.Allocator) void {
        if (self.index) |*index| index.deinit(alloc);
        self.index = null;
    }
};

pub const TokenKind = enum {
    number,
    string,
    template_head,
    template_middle,
    template_tail,
    template_no_sub,
    regex,

    ident,
    private_name, // #field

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

    jsx_text,

    eof,
    invalid,
};

/// Tells type arguments from a comparison while scanning the tokens after a `<`.
/// Feed it every token; once `accepts` returns false the `<` was a comparison.
pub const TypeArgsGuard = struct {
    nest: u32 = 0,
    saw_extends: bool = false,
    prev: TokenKind = .lt,

    pub fn accepts(self: *TypeArgsGuard, k: TokenKind) bool {
        const expects_type = switch (self.prev) {
            .lt, .comma, .pipe, .amp, .question, .colon, .arrow, .eq, .kw_extends => true,
            else => false,
        };
        self.prev = k;
        switch (k) {
            .lparen, .lbracket, .lbrace => self.nest += 1,
            .rparen, .rbracket, .rbrace => self.nest -|= 1,
            .kw_extends => self.saw_extends = true,
            .amp2,
            .pipe2,
            .question2,
            .eq2,
            .eq3,
            .bang_eq,
            .bang_eq2,
            .lt_eq,
            .star,
            .star2,
            .slash,
            .percent,
            .caret,
            .plus2,
            .minus2,
            => return false,
            // Inside brackets these can be optional markers or mapped type modifiers.
            .plus, .question_dot, .kw_instanceof => return self.nest > 0,
            // Conditional type.
            .question => return self.nest > 0 or self.saw_extends,
            // Negative literal type.
            .minus => return self.nest > 0 or expects_type,
            else => {},
        }
        return true;
    }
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
    if (s.len > 10) return null;
    return kw_map.get(s);
}

pub fn decodeEscapedIdent(raw: []const u8, buf: *[32]u8) ?[]const u8 {
    if (std.mem.indexOfScalar(u8, raw, '\\') == null) return null;
    var out_len: usize = 0;
    var i: usize = 0;
    while (i < raw.len) {
        if (out_len >= buf.len) return null;
        if (raw[i] == '\\' and i + 1 < raw.len and raw[i + 1] == 'u') {
            i += 2;
            var code: u21 = 0;
            if (i < raw.len and raw[i] == '{') {
                i += 1;
                var digits: usize = 0;
                while (i < raw.len and raw[i] != '}') : (i += 1) {
                    const d = std.fmt.charToDigit(raw[i], 16) catch return null;
                    code = (code << 4) | d;
                    digits += 1;
                    if (digits > 6 or code > 0x10FFFF) return null;
                }
                if (digits == 0 or i >= raw.len) return null;
                i += 1;
            } else {
                if (i + 4 > raw.len) return null;
                for (0..4) |_| {
                    const d = std.fmt.charToDigit(raw[i], 16) catch return null;
                    code = (code << 4) | d;
                    i += 1;
                }
            }
            if (code >= 0x80) return null;
            buf[out_len] = @intCast(code);
            out_len += 1;
        } else {
            buf[out_len] = raw[i];
            out_len += 1;
            i += 1;
        }
    }
    return buf[0..out_len];
}

pub fn isEscapedReservedWord(raw: []const u8) bool {
    var buf: [32]u8 = undefined;
    const decoded = decodeEscapedIdent(raw, &buf) orelse return false;
    const kind = lookupKeyword(decoded) orelse return false;
    return switch (kind) {
        .kw_break,
        .kw_case,
        .kw_catch,
        .kw_class,
        .kw_const,
        .kw_continue,
        .kw_debugger,
        .kw_default,
        .kw_delete,
        .kw_do,
        .kw_else,
        .kw_enum,
        .kw_export,
        .kw_extends,
        .kw_false,
        .kw_finally,
        .kw_for,
        .kw_function,
        .kw_if,
        .kw_import,
        .kw_in,
        .kw_instanceof,
        .kw_new,
        .kw_null,
        .kw_return,
        .kw_super,
        .kw_switch,
        .kw_this,
        .kw_throw,
        .kw_true,
        .kw_try,
        .kw_typeof,
        .kw_var,
        .kw_void,
        .kw_while,
        .kw_with,
        => true,
        else => false,
    };
}

pub fn decodeStringValue(alloc: std.mem.Allocator, raw: []const u8) std.mem.Allocator.Error![]const u8 {
    if (raw.len < 2) return alloc.dupe(u8, raw);

    const quote = raw[0];
    const body_end = raw.len - 1;
    const body = raw[1..body_end];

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
        if (i + 1 >= body.len) {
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
