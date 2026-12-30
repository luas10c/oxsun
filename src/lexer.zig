const std = @import("std");
const tok = @import("token.zig");
pub const Token = tok.Token;
pub const TokenKind = tok.TokenKind;
pub const Span = tok.Span;
pub const token = tok;

pub const LexerMode = enum {
    normal,
    jsx,
    jsx_attr,
    type_pos,
};

pub const Lexer = struct {
    pub const Comment = struct {
        raw: []const u8,
        span: Span,
    };

    src: []const u8,
    pos: u32,
    line: u32,
    line_start: u32,
    mode: LexerMode,
    peeked: ?Token,
    last_kind: ?TokenKind,
    template_stack: [64]u8 = @splat(0),
    template_depth: u8 = 0,
    brace_depth: u8 = 0,

    pub fn init(src: []const u8) Lexer {
        var start_pos: u32 = 0;
        if (std.mem.startsWith(u8, src, "#!")) {
            while (start_pos < src.len) {
                const c = src[start_pos];
                if (c == '\n' or c == '\r') break;
                if (c == 0xE2 and start_pos + 2 < src.len and src[start_pos + 1] == 0x80 and (src[start_pos + 2] == 0xA8 or src[start_pos + 2] == 0xA9)) break;
                start_pos += 1;
            }
        }
        return .{
            .src = src,
            .pos = start_pos,
            .line = 1,
            .line_start = 0,
            .mode = .normal,
            .peeked = null,
            .last_kind = null,
        };
    }

    pub fn peek(self: *Lexer) Token {
        if (self.peeked == null) {
            self.peeked = self.nextInner();
        }
        return self.peeked.?;
    }

    pub fn next(self: *Lexer) Token {
        if (self.peeked) |t| {
            self.peeked = null;
            self.last_kind = t.kind;
            return t;
        }
        const t = self.nextInner();
        self.last_kind = t.kind;
        return t;
    }

    pub fn expect(self: *Lexer, kind: TokenKind) !Token {
        const t = self.next();
        if (t.kind != kind) return error.UnexpectedToken;
        return t;
    }

    pub fn takePendingComments(self: *Lexer) []const Comment {
        _ = self;
        return &.{};
    }

    fn col(self: *const Lexer) u32 {
        if (self.pos < self.line_start) return 1;
        return self.pos - self.line_start + 1;
    }

    fn spanFrom(self: *const Lexer, start: u32, start_line: u32, start_col: u32) Span {
        _ = start_line;
        _ = start_col;
        return .{ .start = start, .end = self.pos };
    }

    fn cur(self: *const Lexer) u8 {
        if (self.pos >= self.src.len) return 0;
        return self.src[self.pos];
    }

    fn peek1(self: *const Lexer) u8 {
        if (self.pos + 1 >= self.src.len) return 0;
        return self.src[self.pos + 1];
    }

    fn advance(self: *Lexer) void {
        if (self.pos < self.src.len) self.pos += 1;
    }

    const IS_IDENT_CONT: [256]bool = blk: {
        var t: [256]bool = @splat(false);
        for ('a'..('z' + 1)) |c| t[c] = true;
        for ('A'..('Z' + 1)) |c| t[c] = true;
        for ('0'..('9' + 1)) |c| t[c] = true;
        t['_'] = true;
        t['$'] = true;
        break :blk t;
    };

    fn skipWhitespace(self: *Lexer) void {
        const Vec = @Vector(16, u8);
        while (self.pos < self.src.len) {
            if (self.pos + 16 <= self.src.len) {
                const chunk: Vec = self.src[self.pos..][0..16].*;
                const sp: Vec = @splat(' ');
                const tab: Vec = @splat('\t');
                const cr: Vec = @splat('\r');
                const is_ws = (chunk == sp) | (chunk == tab) | (chunk == cr);
                if (@reduce(.And, is_ws)) {
                    self.pos += 16;
                    continue;
                }
            }
            const c = self.src[self.pos];
            if (c >= 0x80) {
                if (self.matchInvisibleWhitespace()) continue;
                break;
            }
            switch (c) {
                ' ', '\t', '\r', 0x0B, 0x0C => self.pos += 1,
                '\n' => {
                    self.pos += 1;
                    self.line += 1;
                    self.line_start = self.pos;
                },
                else => break,
            }
        }
    }

    fn matchInvisibleWhitespace(self: *Lexer) bool {
        if (self.pos + 1 < self.src.len and self.src[self.pos] == 0xC2 and self.src[self.pos + 1] == 0xA0) {
            self.pos += 2;
            return true;
        }
        if (self.pos + 2 < self.src.len) {
            const b0 = self.src[self.pos];
            const b1 = self.src[self.pos + 1];
            const b2 = self.src[self.pos + 2];

            if (b0 == 0xEF and b1 == 0xBB and b2 == 0xBF) {
                self.pos += 3;
                return true;
            }

            if (b0 == 0xE2 and b1 == 0x80 and b2 == 0x8B) {
                self.pos += 3;
                return true;
            }

            if (b0 == 0xE2 and b1 == 0x80 and (b2 >= 0x80 and b2 <= 0x8A or b2 == 0xAF)) {
                self.pos += 3;
                return true;
            }

            if (b0 == 0xE1 and b1 == 0x9A and b2 == 0x80) {
                self.pos += 3;
                return true;
            }

            if (b0 == 0xE2 and b1 == 0x81 and b2 == 0x9F) {
                self.pos += 3;
                return true;
            }

            if (b0 == 0xE3 and b1 == 0x80 and b2 == 0x80) {
                self.pos += 3;
                return true;
            }

            if (b0 == 0xE2 and b1 == 0x80 and (b2 == 0xA8 or b2 == 0xA9)) {
                self.pos += 3;
                self.line += 1;
                self.line_start = self.pos;
                return true;
            }
        }
        return false;
    }

    fn skipLineComment(self: *Lexer) void {
        while (self.pos < self.src.len) {
            const c = self.src[self.pos];
            if (c == '\n' or c == '\r') break;
            if (c == 0xE2 and self.pos + 2 < self.src.len and self.src[self.pos + 1] == 0x80 and (self.src[self.pos + 2] == 0xA8 or self.src[self.pos + 2] == 0xA9)) break;
            self.pos += 1;
        }
    }

    fn skipBlockComment(self: *Lexer) bool {
        self.pos += 2;
        const rest = self.src[self.pos..];
        const end_rel = std.mem.indexOf(u8, rest, "*/") orelse {
            self.line += @intCast(std.mem.count(u8, rest, "\n"));
            if (std.mem.lastIndexOfScalar(u8, rest, '\n')) |last| {
                self.line_start = self.pos + @as(u32, @intCast(last)) + 1;
            }
            self.pos = @intCast(self.src.len);
            return false;
        };
        const segment = rest[0..end_rel];
        self.line += @intCast(std.mem.count(u8, segment, "\n"));
        if (std.mem.lastIndexOfScalar(u8, segment, '\n')) |last| {
            self.line_start = self.pos + @as(u32, @intCast(last)) + 1;
        }
        self.pos += @as(u32, @intCast(end_rel)) + 2;
        return true;
    }

    fn readString(self: *Lexer, quote: u8) Token {
        const start = self.pos;
        const sl = self.line;
        const sc = self.col();
        self.advance();
        var closed = false;
        const Vec = @Vector(16, u8);
        const v_quote: Vec = @splat(quote);
        const v_bs: Vec = @splat('\\');
        const v_nl: Vec = @splat('\n');
        const v_cr: Vec = @splat('\r');
        while (self.pos + 16 <= self.src.len) {
            const chunk: Vec = self.src[self.pos..][0..16].*;
            const hit = (chunk == v_quote) | (chunk == v_bs) | (chunk == v_nl) | (chunk == v_cr);
            if (@reduce(.Or, hit)) break;
            self.pos += 16;
        }
        while (self.pos < self.src.len) {
            const rest = self.src[self.pos..];
            const quote_idx = std.mem.indexOfScalarPos(u8, rest, 0, quote) orelse break;
            const within = rest[0..quote_idx];
            const next_backslash = std.mem.indexOfScalarPos(u8, within, 0, '\\');
            const next_newline = std.mem.indexOfScalarPos(u8, within, 0, '\n');
            const next_cr = std.mem.indexOfScalarPos(u8, within, 0, '\r');
            var first: ?usize = null;
            for ([_]?usize{ next_backslash, next_newline, next_cr }) |candidate| {
                if (candidate) |idx| {
                    if (first == null or idx < first.?) first = idx;
                }
            }
            if (first) |offset| {
                self.pos += @intCast(offset);
                const c = self.src[self.pos];
                if (c == '\\') {
                    if (self.pos + 1 < self.src.len) {
                        const nxt = self.src[self.pos + 1];
                        if (nxt == '\r' and self.pos + 2 < self.src.len and self.src[self.pos + 2] == '\n') {
                            self.pos += 3;
                            self.line += 1;
                            self.line_start = self.pos;
                            continue;
                        }
                        if (nxt == '\n' or nxt == '\r') {
                            self.pos += 2;
                            self.line += 1;
                            self.line_start = self.pos;
                            continue;
                        }
                        if (nxt == 0xE2 and self.pos + 3 < self.src.len and self.src[self.pos + 2] == 0x80 and (self.src[self.pos + 3] == 0xA8 or self.src[self.pos + 3] == 0xA9)) {
                            self.pos += 4;
                            self.line += 1;
                            self.line_start = self.pos;
                            continue;
                        }
                    }
                    self.pos += 2;
                    if (self.pos > self.src.len) self.pos = @intCast(self.src.len);
                    continue;
                }
                break; // newline before closing quote: unterminated
            }
            self.pos += @intCast(quote_idx);
            self.advance();
            closed = true;
            break;
        }
        if (!closed) {
            self.pos = start + 1;
            return .{
                .kind = .invalid,
                .span = self.spanFrom(start, sl, sc),
                .raw = self.src[start..self.pos],
            };
        }
        return .{
            .kind = .string,
            .span = self.spanFrom(start, sl, sc),
            .raw = self.src[start..self.pos],
        };
    }

    const TemplateEnd = enum { closed, expr, eof };

    fn scanTemplateSegment(self: *Lexer) TemplateEnd {
        while (self.pos < self.src.len) {
            const rest = self.src[self.pos..];
            const bt_idx = std.mem.indexOfScalarPos(u8, rest, 0, '`') orelse rest.len;
            const within = rest[0..bt_idx];

            var first: ?usize = null;
            for ([_]?usize{
                std.mem.indexOfScalarPos(u8, within, 0, '\\'),
                std.mem.indexOfScalarPos(u8, within, 0, '$'),
                std.mem.indexOfScalarPos(u8, within, 0, '\n'),
            }) |candidate| {
                if (candidate) |idx| {
                    if (first == null or idx < first.?) first = idx;
                }
            }

            const off = first orelse {
                if (bt_idx >= rest.len) {
                    self.pos = @intCast(self.src.len);
                    return .eof;
                }
                self.pos += @as(u32, @intCast(bt_idx)) + 1;
                return .closed;
            };

            const c = within[off];
            if (c == '\\') {
                self.pos += @as(u32, @intCast(off)) + 2;
                if (self.pos > self.src.len) self.pos = @intCast(self.src.len);
                continue;
            }
            if (c == '\n') {
                self.pos += @as(u32, @intCast(off)) + 1;
                self.line += 1;
                self.line_start = self.pos;
                continue;
            }
            if (self.pos + @as(u32, @intCast(off)) + 1 < self.src.len and
                self.src[self.pos + @as(u32, @intCast(off)) + 1] == '{')
            {
                self.pos += @as(u32, @intCast(off)) + 2;
                return .expr;
            }
            self.pos += @as(u32, @intCast(off)) + 1;
        }
        return .eof;
    }

    fn readTemplate(self: *Lexer) Token {
        const start = self.pos;
        const sl = self.line;
        const sc = self.col();
        self.advance();
        var has_expr = false;
        var closed = false;
        switch (self.scanTemplateSegment()) {
            .closed => closed = true,
            .expr => has_expr = true,
            .eof => {},
        }
        if (!has_expr and !closed) {
            self.pos = start + 1;
            return .{
                .kind = .invalid,
                .span = self.spanFrom(start, sl, sc),
                .raw = self.src[start..self.pos],
            };
        }
        const kind: TokenKind = if (has_expr) .template_head else .template_no_sub;
        if (kind == .template_head) {
            if (self.template_depth < 64) {
                self.template_stack[self.template_depth] = self.brace_depth;
                self.template_depth += 1;
            }
        }
        return .{
            .kind = kind,
            .span = self.spanFrom(start, sl, sc),
            .raw = self.src[start..self.pos],
        };
    }

    fn isUnicodeWhitespaceAt(src: []const u8, pos: usize) bool {
        if (pos + 1 < src.len and src[pos] == 0xC2 and src[pos + 1] == 0xA0) return true;
        if (pos + 2 < src.len) {
            const b0 = src[pos];
            const b1 = src[pos + 1];
            const b2 = src[pos + 2];
            if (b0 == 0xEF and b1 == 0xBB and b2 == 0xBF) return true;
            if (b0 == 0xE2 and b1 == 0x80 and ((b2 >= 0x80 and b2 <= 0x8B) or b2 == 0xA8 or b2 == 0xA9 or b2 == 0xAF)) return true;
            if (b0 == 0xE1 and b1 == 0x9A and b2 == 0x80) return true;
            if (b0 == 0xE2 and b1 == 0x81 and b2 == 0x9F) return true;
            if (b0 == 0xE3 and b1 == 0x80 and b2 == 0x80) return true;
        }
        return false;
    }

    fn readTemplateMiddleOrTail(self: *Lexer) Token {
        const start = self.pos;
        const sl = self.line;
        const sc = self.col();
        const kind: TokenKind = switch (self.scanTemplateSegment()) {
            .expr => .template_middle,
            .closed => .template_tail,
            .eof => .invalid,
        };
        if (kind == .template_middle) {
            if (self.template_depth < 64) {
                self.template_stack[self.template_depth] = self.brace_depth;
                self.template_depth += 1;
            }
        }
        return .{
            .kind = kind,
            .span = self.spanFrom(start, sl, sc),
            .raw = self.src[start..self.pos],
        };
    }

    fn hasBadSeparators(s: []const u8, is_hex: bool) bool {
        if (s.len == 0) return false;
        if (s[0] == '_' or s[s.len - 1] == '_') return true;
        var prev: u8 = 0;
        for (s) |c| {
            if (c == '_' and prev == '_') return true;
            if ((c == '.' or c == 'n' or (!is_hex and (c == 'e' or c == 'E'))) and prev == '_') return true;
            if (c == '_' and (prev == '.' or prev == '+' or prev == '-' or (!is_hex and (prev == 'e' or prev == 'E')))) return true;
            prev = c;
        }
        return false;
    }

    fn readNumber(self: *Lexer) Token {
        const start = self.pos;
        const sl = self.line;
        const sc = self.col();
        var invalid = false;
        var has_dot_or_exp = false;
        var is_radix = false;
        if (self.cur() == '0' and (self.peek1() == 'x' or self.peek1() == 'X')) {
            is_radix = true;
            self.pos += 2;
            const dstart = self.pos;
            while (self.pos < self.src.len and (std.ascii.isHex(self.src[self.pos]) or self.src[self.pos] == '_')) self.pos += 1;
            if (self.pos == dstart or hasBadSeparators(self.src[dstart..self.pos], true)) invalid = true;
        } else if (self.cur() == '0' and (self.peek1() == 'b' or self.peek1() == 'B')) {
            is_radix = true;
            self.pos += 2;
            const dstart = self.pos;
            while (self.pos < self.src.len and (self.src[self.pos] == '0' or self.src[self.pos] == '1' or self.src[self.pos] == '_')) self.pos += 1;
            if (self.pos == dstart or hasBadSeparators(self.src[dstart..self.pos], false)) invalid = true;
        } else if (self.cur() == '0' and (self.peek1() == 'o' or self.peek1() == 'O')) {
            is_radix = true;
            self.pos += 2;
            const dstart = self.pos;
            while (self.pos < self.src.len and ((self.src[self.pos] >= '0' and self.src[self.pos] <= '7') or self.src[self.pos] == '_')) self.pos += 1;
            if (self.pos == dstart or hasBadSeparators(self.src[dstart..self.pos], false)) invalid = true;
        } else {
            const int_start = self.pos;
            while (self.pos < self.src.len and (std.ascii.isDigit(self.src[self.pos]) or self.src[self.pos] == '_')) self.pos += 1;
            const int_part = self.src[int_start..self.pos];
            if (hasBadSeparators(int_part, false)) invalid = true;
            if (int_part.len >= 2 and int_part[0] == '0' and std.mem.indexOfScalar(u8, int_part, '_') != null) {
                invalid = true;
            }
            if (self.pos < self.src.len and self.src[self.pos] == '.') {
                has_dot_or_exp = true;
                self.pos += 1;
                const frac_start = self.pos;
                while (self.pos < self.src.len and (std.ascii.isDigit(self.src[self.pos]) or self.src[self.pos] == '_')) self.pos += 1;
                if (self.pos > frac_start and hasBadSeparators(self.src[frac_start..self.pos], false)) invalid = true;
            }
            if (self.pos < self.src.len and (self.src[self.pos] == 'e' or self.src[self.pos] == 'E')) {
                has_dot_or_exp = true;
                self.pos += 1;
                if (self.pos < self.src.len and (self.src[self.pos] == '+' or self.src[self.pos] == '-')) self.pos += 1;
                const exp_start = self.pos;
                while (self.pos < self.src.len and (std.ascii.isDigit(self.src[self.pos]) or self.src[self.pos] == '_')) self.pos += 1;
                if (self.pos == exp_start or hasBadSeparators(self.src[exp_start..self.pos], false)) invalid = true;
            }
        }
        if (self.pos < self.src.len and self.src[self.pos] == 'n') {
            if (has_dot_or_exp) invalid = true;
            if (!is_radix and self.pos - start >= 2 and self.src[start] == '0') invalid = true;
            if (self.pos > start and self.src[self.pos - 1] == '_') invalid = true;
            self.pos += 1;
        }
        if (self.pos < self.src.len) {
            const next_ch = self.src[self.pos];
            if (std.ascii.isDigit(next_ch) or std.ascii.isAlphabetic(next_ch) or next_ch == '$' or next_ch == '_') {
                invalid = true;
            }
        }
        if (invalid) {
            return .{
                .kind = .invalid,
                .span = self.spanFrom(start, sl, sc),
                .raw = self.src[start..self.pos],
            };
        }
        return .{
            .kind = .number,
            .span = self.spanFrom(start, sl, sc),
            .raw = self.src[start..self.pos],
        };
    }

    fn scanUnicodeEscape(self: *Lexer) bool {
        if (self.pos + 1 >= self.src.len or self.src[self.pos] != '\\' or self.src[self.pos + 1] != 'u') return false;
        var i = self.pos + 2;
        if (i < self.src.len and self.src[i] == '{') {
            i += 1;
            const start = i;
            while (i < self.src.len and std.ascii.isHex(self.src[i])) i += 1;
            if (i == start or i >= self.src.len or self.src[i] != '}') return false;
            self.pos = i + 1;
            return true;
        }
        if (i + 4 > self.src.len) return false;
        for (self.src[i .. i + 4]) |h| {
            if (!std.ascii.isHex(h)) return false;
        }
        self.pos = i + 4;
        return true;
    }

    fn readPrivateName(self: *Lexer) Token {
        const start = self.pos;
        const sl = self.line;
        const sc = self.col();
        self.advance(); // eat '#'
        while (self.pos < self.src.len) {
            const ch = self.src[self.pos];
            if (std.ascii.isAlphanumeric(ch) or ch == '_' or ch == '$') {
                self.pos += 1;
            } else if (ch > 127) {
                if (isUnicodeWhitespaceAt(self.src, self.pos)) break;
                self.pos += 1;
            } else if (ch == '\\' and self.scanUnicodeEscape()) {
                continue;
            } else break;
        }
        return .{ .kind = .private_name, .span = self.spanFrom(start, sl, sc), .raw = self.src[start..self.pos] };
    }

    fn readIdent(self: *Lexer) Token {
        const start = self.pos;
        const sl = self.line;
        const sc = self.col();
        const Vec = @Vector(16, u8);
        while (self.pos + 16 <= self.src.len) {
            const chunk: Vec = self.src[self.pos..][0..16].*;
            const is_lower = (chunk >= @as(Vec, @splat('a'))) & (chunk <= @as(Vec, @splat('z')));
            const is_upper = (chunk >= @as(Vec, @splat('A'))) & (chunk <= @as(Vec, @splat('Z')));
            const is_digit = (chunk >= @as(Vec, @splat('0'))) & (chunk <= @as(Vec, @splat('9')));
            const is_extra = (chunk == @as(Vec, @splat('_'))) | (chunk == @as(Vec, @splat('$')));
            if (@reduce(.And, is_lower | is_upper | is_digit | is_extra)) {
                self.pos += 16;
                continue;
            }
            break;
        }
        while (self.pos < self.src.len) {
            const c = self.src[self.pos];
            if (IS_IDENT_CONT[c]) {
                self.pos += 1;
            } else if (c > 127) {
                if (isUnicodeWhitespaceAt(self.src, self.pos)) break;
                self.pos += 1;
            } else if (c == '\\' and self.scanUnicodeEscape()) {
                continue;
            } else break;
        }
        if (self.pos == start) {
            self.advance();
            return .{
                .kind = .invalid,
                .span = self.spanFrom(start, sl, sc),
                .raw = self.src[start..self.pos],
            };
        }
        const raw = self.src[start..self.pos];
        const kind = tok.lookupKeyword(raw) orelse .ident;
        return .{
            .kind = kind,
            .span = self.spanFrom(start, sl, sc),
            .raw = raw,
        };
    }

    fn canStartRegex(self: *const Lexer) bool {
        const kind = self.last_kind orelse return true;
        return switch (kind) {
            .ident,
            .private_name,
            .number,
            .string,
            .regex,
            .kw_true,
            .kw_false,
            .kw_null,
            .kw_this,
            .kw_super,
            .kw_import,
            .kw_of,
            .kw_from,
            .kw_as,
            .kw_get,
            .kw_set,
            .kw_static,
            .kw_async,
            .kw_let,
            .kw_type,
            .kw_interface,
            .kw_namespace,
            .kw_declare,
            .kw_abstract,
            .kw_override,
            .kw_implements,
            .kw_readonly,
            .kw_satisfies,
            .kw_keyof,
            .kw_infer,
            .kw_never,
            .kw_unknown,
            .kw_is,
            .kw_module,
            .kw_accessor,
            .kw_using,
            .template_tail,
            .template_no_sub,
            .rparen,
            .rbracket,
            .rbrace,
            .plus2,
            .minus2,
            => false,
            else => true,
        };
    }

    fn isValidRegexFlags(flags: []const u8) bool {
        var seen: u8 = 0;
        var has_u = false;
        var has_v = false;
        for (flags) |ch| {
            const bit: u8 = switch (ch) {
                'd' => 1 << 0,
                'g' => 1 << 1,
                'i' => 1 << 2,
                'm' => 1 << 3,
                's' => 1 << 4,
                'u' => blk: {
                    has_u = true;
                    break :blk 1 << 5;
                },
                'v' => blk: {
                    has_v = true;
                    break :blk 1 << 6;
                },
                'y' => 1 << 7,
                else => return false,
            };
            if (seen & bit != 0) return false;
            seen |= bit;
        }
        return !(has_u and has_v);
    }

    pub fn reLexRegex(self: *Lexer, start_pos: u32) Token {
        self.pos = start_pos;
        self.peeked = null;
        const re_tok = self.readRegex();
        self.last_kind = re_tok.kind;
        return re_tok;
    }

    fn isValidRegexGroupName(name: []const u8) bool {
        if (name.len == 0) return false;
        var i: usize = 0;
        while (i < name.len) {
            const c = name[i];
            if (c == '\\') {
                if (i + 1 >= name.len or name[i + 1] != 'u') return false;
                if (i + 2 < name.len and name[i + 2] == '{') {
                    var j = i + 3;
                    var val: u64 = 0;
                    var digits: usize = 0;
                    while (j < name.len and name[j] != '}') : (j += 1) {
                        const h = std.fmt.charToDigit(name[j], 16) catch return false;
                        if (val <= 0x10FFFF) val = val * 16 + h;
                        digits += 1;
                    }
                    if (digits == 0 or j >= name.len or name[j] != '}' or val > 0x10FFFF) return false;
                    i = j + 1;
                } else {
                    if (i + 6 > name.len) return false;
                    for (name[i + 2 .. i + 6]) |h| {
                        if (!std.ascii.isHex(h)) return false;
                    }
                    i += 6;
                }
                continue;
            }
            if (i == 0) {
                if (!(std.ascii.isAlphabetic(c) or c == '_' or c == '$' or c >= 0x80)) return false;
            } else {
                if (!(std.ascii.isAlphanumeric(c) or c == '_' or c == '$' or c >= 0x80)) return false;
            }
            i += 1;
        }
        return true;
    }

    /// The `]` of a class with the `v` flag, which can have classes and set operators inside: `[\w--[aeiou]]`.
    fn endOfClassSet(pattern: []const u8, start: usize) ?usize {
        var depth: usize = 0;
        var i = start;
        while (i < pattern.len) : (i += 1) switch (pattern[i]) {
            '\\' => i += 1,
            '[' => depth += 1,
            ']' => {
                depth -= 1;
                if (depth == 0) return i;
            },
            else => {},
        };
        return null;
    }

    fn isValidRegexPattern(pattern: []const u8, has_u_or_v: bool, has_v: bool) bool {
        var i: usize = 0;
        var in_class = false;
        var group_names: [32][]const u8 = undefined;
        var group_count: usize = 0;
        var has_k_ref = false;
        var paren_kind: [64]u8 = undefined; // 0 = normal, 1 = lookahead, 2 = lookbehind
        var paren_depth: usize = 0;
        var total_captures: u32 = 0;
        if (has_u_or_v) {
            var ci: usize = 0;
            var c_in_class = false;
            while (ci < pattern.len) : (ci += 1) {
                if (pattern[ci] == '\\') {
                    ci += 1;
                    continue;
                }
                if (pattern[ci] == '[') {
                    c_in_class = true;
                    continue;
                }
                if (pattern[ci] == ']' and c_in_class) {
                    c_in_class = false;
                    continue;
                }
                if (c_in_class) continue;
                if (pattern[ci] == '(') {
                    if (ci + 1 < pattern.len and pattern[ci + 1] == '?') {
                        if (ci + 2 < pattern.len and pattern[ci + 2] == '<' and
                            ci + 3 < pattern.len and pattern[ci + 3] != '=' and pattern[ci + 3] != '!')
                        {
                            total_captures += 1;
                        }
                    } else {
                        total_captures += 1;
                    }
                }
            }
        }
        const has_alternation = std.mem.indexOfScalar(u8, pattern, '|') != null;
        while (i < pattern.len) : (i += 1) {
            const c = pattern[i];
            if (c == '\\') {
                i += 1;
                if (i >= pattern.len) return false;
                const esc = pattern[i];
                if (has_u_or_v and esc >= '1' and esc <= '9') {
                    var ref_num: u64 = esc - '0';
                    while (i + 1 < pattern.len and std.ascii.isDigit(pattern[i + 1])) {
                        i += 1;
                        if (ref_num <= 1_000_000_000) ref_num = ref_num * 10 + (pattern[i] - '0');
                    }
                    if (ref_num > total_captures) return false;
                    continue;
                }
                if (esc == 'k' and i + 1 < pattern.len and pattern[i + 1] == '<') {
                    const nstart = i + 2;
                    const nend = std.mem.indexOfScalarPos(u8, pattern, nstart, '>') orelse return false;
                    if (!isValidRegexGroupName(pattern[nstart..nend])) return false;
                    has_k_ref = true;
                    i = nend;
                } else if (has_u_or_v and esc == 'u' and i + 1 < pattern.len and pattern[i + 1] == '{') {
                    var j = i + 2;
                    var val: u64 = 0;
                    var digits: usize = 0;
                    while (j < pattern.len and pattern[j] != '}') : (j += 1) {
                        const h = std.fmt.charToDigit(pattern[j], 16) catch return false;
                        if (val <= 0x10FFFF) val = val * 16 + h;
                        digits += 1;
                    }
                    if (digits == 0 or j >= pattern.len or pattern[j] != '}' or val > 0x10FFFF) return false;
                    i = j;
                } else if (has_u_or_v and esc == 'c') {
                    if (i + 1 >= pattern.len or !std.ascii.isAlphabetic(pattern[i + 1])) return false;
                    i += 1;
                } else if (has_u_or_v and std.ascii.isAlphabetic(esc)) {
                    switch (esc) {
                        'b', 'B', 'c', 'd', 'D', 'f', 'k', 'n', 'p', 'P', 'r', 's', 'S', 't', 'u', 'v', 'w', 'W', 'x' => {},
                        else => return false,
                    }
                }
                continue;
            }
            if (c == '[' and has_v) {
                i = endOfClassSet(pattern, i) orelse return false;
                continue;
            }
            if (c == '[') {
                in_class = true;
                var prev_atom: ?u8 = null;
                i += 1;
                if (i < pattern.len and pattern[i] == '^') i += 1;
                while (i < pattern.len) : (i += 1) {
                    const cc = pattern[i];
                    if (cc == ']') {
                        in_class = false;
                        break;
                    }
                    if (cc == '\\') {
                        i += 1;
                        if (i >= pattern.len) return false;
                        const esc = pattern[i];
                        if (has_u_or_v and esc == 'u' and i + 1 < pattern.len and pattern[i + 1] == '{') {
                            var j = i + 2;
                            var val: u64 = 0;
                            var digits: usize = 0;
                            while (j < pattern.len and pattern[j] != '}') : (j += 1) {
                                const h = std.fmt.charToDigit(pattern[j], 16) catch return false;
                                if (val <= 0x10FFFF) val = val * 16 + h;
                                digits += 1;
                            }
                            if (digits == 0 or j >= pattern.len or pattern[j] != '}' or val > 0x10FFFF) return false;
                            i = j;
                        } else if (has_u_or_v and esc == 'c') {
                            if (i + 1 >= pattern.len or !std.ascii.isAlphabetic(pattern[i + 1])) return false;
                            i += 1;
                        } else if (has_u_or_v and std.ascii.isAlphabetic(esc)) {
                            switch (esc) {
                                'b', 'B', 'c', 'd', 'D', 'f', 'n', 'p', 'P', 'r', 's', 'S', 't', 'u', 'v', 'w', 'W', 'x' => {},
                                else => return false,
                            }
                        }
                        if (has_u_or_v and (esc == 'd' or esc == 'D' or esc == 's' or esc == 'S' or esc == 'w' or esc == 'W' or esc == 'p' or esc == 'P')) {
                            if (i + 2 < pattern.len and pattern[i + 1] == '-' and pattern[i + 2] != ']') return false;
                        }
                        prev_atom = null;
                        continue;
                    }
                    if (cc == '-' and prev_atom != null and i + 1 < pattern.len and pattern[i + 1] != ']' and pattern[i + 1] != '\\') {
                        const lo = prev_atom.?;
                        const hi = pattern[i + 1];
                        if (lo > hi) return false;
                        prev_atom = null;
                        i += 1;
                        continue;
                    }
                    prev_atom = cc;
                }
                if (in_class) return false;
                continue;
            }
            if (c == '{' and i + 1 < pattern.len and std.ascii.isDigit(pattern[i + 1])) {
                var j = i + 1;
                var min_val: u64 = 0;
                while (j < pattern.len and std.ascii.isDigit(pattern[j])) : (j += 1) {
                    if (min_val <= 1_000_000_000) min_val = min_val * 10 + (pattern[j] - '0');
                }
                if (j < pattern.len and pattern[j] == ',') {
                    j += 1;
                    if (j < pattern.len and std.ascii.isDigit(pattern[j])) {
                        var max_val: u64 = 0;
                        while (j < pattern.len and std.ascii.isDigit(pattern[j])) : (j += 1) {
                            if (max_val <= 1_000_000_000) max_val = max_val * 10 + (pattern[j] - '0');
                        }
                        if (j < pattern.len and pattern[j] == '}' and min_val > max_val) return false;
                    }
                }
                continue;
            }
            if (c == '(') {
                var pk: u8 = 0;
                if (i + 1 < pattern.len and pattern[i + 1] == '?') {
                    i += 2;
                    if (i >= pattern.len) return false;
                    const ch = pattern[i];
                    if (ch == '=') {
                        pk = 1;
                    } else if (ch == '!') {
                        pk = 1;
                    } else if (ch == ':') {
                        pk = 0;
                    } else if (ch == '<') {
                        if (i + 1 >= pattern.len) return false;
                        if (pattern[i + 1] == '=' or pattern[i + 1] == '!') {
                            pk = 2;
                            i += 1;
                        } else {
                            const nstart = i + 1;
                            const nend = std.mem.indexOfScalarPos(u8, pattern, nstart, '>') orelse return false;
                            const gname = pattern[nstart..nend];
                            if (!isValidRegexGroupName(gname)) return false;
                            // Alternatives can use a name again: `(?<y>a)|(?<y>b)`.
                            if (!has_alternation) for (group_names[0..group_count]) |prev| {
                                if (std.mem.eql(u8, prev, gname)) return false;
                            };
                            if (group_count < group_names.len) {
                                group_names[group_count] = gname;
                                group_count += 1;
                            }
                            i = nend;
                        }
                    } else {
                        // ES2025 RegExp modifier group: (?add-remove:...)
                        var add_mask: u8 = 0;
                        var rem_mask: u8 = 0;
                        var in_rem = false;
                        var saw_colon = false;
                        while (i < pattern.len) : (i += 1) {
                            const m = pattern[i];
                            if (m == ':') {
                                saw_colon = true;
                                break;
                            }
                            if (m == '-') {
                                if (in_rem) return false;
                                in_rem = true;
                                continue;
                            }
                            const bit: u8 = switch (m) {
                                'i' => 1 << 0,
                                'm' => 1 << 1,
                                's' => 1 << 2,
                                else => return false,
                            };
                            if (in_rem) {
                                if ((rem_mask & bit) != 0 or (add_mask & bit) != 0) return false;
                                rem_mask |= bit;
                            } else {
                                if ((add_mask & bit) != 0) return false;
                                add_mask |= bit;
                            }
                        }
                        if (!saw_colon or (add_mask == 0 and rem_mask == 0)) return false;
                    }
                }
                if (paren_depth < paren_kind.len) paren_kind[paren_depth] = pk;
                paren_depth += 1;
                continue;
            }
            if (c == ')') {
                if (paren_depth == 0) return false;
                paren_depth -= 1;
                const pk = if (paren_depth < paren_kind.len) paren_kind[paren_depth] else 0;
                if (pk != 0 and i + 1 < pattern.len) {
                    const nxt = pattern[i + 1];
                    if (nxt == '*' or nxt == '+' or nxt == '?' or nxt == '{') {
                        if (pk == 2 or has_u_or_v) return false;
                    }
                }
                continue;
            }
        }
        if (in_class or paren_depth != 0) return false;
        if (has_k_ref and (group_count > 0 or has_u_or_v)) {
            var ki: usize = 0;
            var k_in_class = false;
            while (ki < pattern.len) : (ki += 1) {
                if (pattern[ki] == '\\') {
                    ki += 1;
                    if (ki < pattern.len and pattern[ki] == 'k' and ki + 1 < pattern.len and pattern[ki + 1] == '<') {
                        const nstart = ki + 2;
                        const nend = std.mem.indexOfScalarPos(u8, pattern, nstart, '>') orelse return false;
                        const rname = pattern[nstart..nend];
                        var found = false;
                        for (group_names[0..group_count]) |gn| {
                            if (std.mem.eql(u8, gn, rname)) {
                                found = true;
                                break;
                            }
                        }
                        if (!found) return false;
                        ki = nend;
                    }
                    continue;
                }
                if (pattern[ki] == '[') {
                    k_in_class = true;
                    continue;
                }
                if (pattern[ki] == ']' and k_in_class) {
                    k_in_class = false;
                    continue;
                }
            }
        }
        return true;
    }

    fn readRegex(self: *Lexer) Token {
        const start = self.pos;
        const sl = self.line;
        const sc = self.col();
        self.advance();

        var in_class = false;
        var closed = false;
        while (self.pos < self.src.len) {
            const c = self.src[self.pos];
            if (c == '\\') {
                if (self.pos + 1 < self.src.len) {
                    const nc = self.src[self.pos + 1];
                    if (nc == '\n' or nc == '\r') break;
                    if (nc == 0xE2 and self.pos + 3 < self.src.len and self.src[self.pos + 2] == 0x80 and (self.src[self.pos + 3] == 0xA8 or self.src[self.pos + 3] == 0xA9)) break;
                    self.pos += 2;
                } else {
                    self.pos += 1;
                }
                continue;
            }
            if (c == '\n' or c == '\r') break;
            if (c == 0xE2 and self.pos + 2 < self.src.len and self.src[self.pos + 1] == 0x80 and (self.src[self.pos + 2] == 0xA8 or self.src[self.pos + 2] == 0xA9)) break;
            if (c == '[') {
                in_class = true;
                self.pos += 1;
                continue;
            }
            if (c == ']' and in_class) {
                in_class = false;
                self.pos += 1;
                continue;
            }
            if (c == '/' and !in_class) {
                const pat_end = self.pos;
                self.pos += 1;
                closed = true;
                const flags_start = self.pos;
                while (self.pos < self.src.len and std.ascii.isAlphabetic(self.src[self.pos])) {
                    self.pos += 1;
                }
                const flags = self.src[flags_start..self.pos];
                const has_v = std.mem.indexOfScalar(u8, flags, 'v') != null;
                const has_u_or_v = has_v or std.mem.indexOfScalar(u8, flags, 'u') != null;
                if (!isValidRegexFlags(flags) or !isValidRegexPattern(self.src[start + 1 .. pat_end], has_u_or_v, has_v)) {
                    return .{
                        .kind = .invalid,
                        .span = self.spanFrom(start, sl, sc),
                        .raw = self.src[start..self.pos],
                    };
                }
                break;
            }
            self.pos += 1;
        }

        if (!closed) {
            self.pos = start + 1;
            return .{
                .kind = .invalid,
                .span = self.spanFrom(start, sl, sc),
                .raw = self.src[start..self.pos],
            };
        }

        return .{
            .kind = .regex,
            .span = self.spanFrom(start, sl, sc),
            .raw = self.src[start..self.pos],
        };
    }

    fn nextInner(self: *Lexer) Token {
        if (self.mode == .jsx) {
            if (self.pos >= self.src.len) {
                return .{ .kind = .eof, .span = .{ .start = self.pos, .end = self.pos }, .raw = "" };
            }
            const c = self.src[self.pos];
            if (c != '<' and c != '{') {
                const start = self.pos;
                const sl = self.line;
                const sc = self.col();
                while (self.pos < self.src.len) {
                    const cc = self.src[self.pos];
                    if (cc == '<' or cc == '{') break;
                    if (cc == '\n') {
                        self.pos += 1;
                        self.line += 1;
                        self.line_start = self.pos;
                        continue;
                    }
                    self.pos += 1;
                }
                if (self.pos > start) {
                    return .{ .kind = .jsx_text, .span = self.spanFrom(start, sl, sc), .raw = self.src[start..self.pos] };
                }
            }
        }

        while (true) {
            if (self.mode != .jsx) self.skipWhitespace();

            if (self.pos >= self.src.len) {
                return .{
                    .kind = .eof,
                    .span = .{ .start = self.pos, .end = self.pos },
                    .raw = "",
                };
            }

            if (self.cur() == '/' and self.peek1() == '/') {
                self.skipLineComment();
                continue;
            }
            if (self.cur() == '/' and self.peek1() == '*') {
                const start = self.pos;
                const sl = self.line;
                const sc = self.col();
                const closed = self.skipBlockComment();
                if (!closed) {
                    self.pos = start + 2;
                    return .{ .kind = .invalid, .span = self.spanFrom(start, sl, sc), .raw = self.src[start..self.pos] };
                }
                continue;
            }

            break;
        }

        const start = self.pos;
        const sl = self.line;
        const sc = self.col();
        const c = self.src[self.pos];

        if (self.mode == .jsx and c == '/') {
            self.advance();
            return .{ .kind = .slash, .span = self.spanFrom(start, sl, sc), .raw = self.src[start..self.pos] };
        }

        if (c == '"' or c == '\'') return self.readString(c);
        if (c == '`') return self.readTemplate();
        if (c == '/' and self.canStartRegex()) return self.readRegex();

        if (std.ascii.isDigit(c) or (c == '.' and self.pos + 1 < self.src.len and std.ascii.isDigit(self.src[self.pos + 1]))) {
            return self.readNumber();
        }

        if (std.ascii.isAlphabetic(c) or c == '_' or c == '$' or c > 127 or (c == '\\' and self.peek1() == 'u')) {
            return self.readIdent();
        }

        if (c == '#' and self.pos + 1 < self.src.len and (std.ascii.isAlphabetic(self.src[self.pos + 1]) or self.src[self.pos + 1] == '_' or self.src[self.pos + 1] == '$' or self.src[self.pos + 1] == '\\' or self.src[self.pos + 1] > 127)) {
            return self.readPrivateName();
        }

        if (c == '}' and self.template_depth > 0 and self.brace_depth == self.template_stack[self.template_depth - 1]) {
            self.template_depth -= 1;
            return self.readTemplateMiddleOrTail();
        }

        self.advance();

        const kind: TokenKind = switch (c) {
            '(' => .lparen,
            ')' => .rparen,
            '{' => blk: {
                self.brace_depth +|= 1;
                break :blk .lbrace;
            },
            '}' => blk: {
                if (self.brace_depth > 0) self.brace_depth -= 1;
                break :blk .rbrace;
            },
            '[' => .lbracket,
            ']' => .rbracket,
            ';' => .semicolon,
            ':' => .colon,
            ',' => .comma,
            '~' => .tilde,
            '@' => .at,
            '.' => blk: {
                if (self.cur() == '.' and self.peek1() == '.') {
                    self.pos += 2;
                    break :blk .dotdotdot;
                }
                break :blk .dot;
            },
            '?' => blk: {
                if (self.cur() == '.' and !(self.pos + 1 < self.src.len and std.ascii.isDigit(self.src[self.pos + 1]))) {
                    self.advance();
                    break :blk .question_dot;
                }
                if (self.cur() == '?') {
                    self.advance();
                    if (self.cur() == '=') {
                        self.advance();
                        break :blk .question2_eq;
                    }
                    break :blk .question2;
                }
                break :blk .question;
            },
            '=' => blk: {
                if (self.cur() == '>') {
                    self.advance();
                    break :blk .arrow;
                }
                if (self.cur() == '=') {
                    self.advance();
                    if (self.cur() == '=') {
                        self.advance();
                        break :blk .eq3;
                    }
                    break :blk .eq2;
                }
                break :blk .eq;
            },
            '!' => blk: {
                if (self.cur() == '=') {
                    self.advance();
                    if (self.cur() == '=') {
                        self.advance();
                        break :blk .bang_eq2;
                    }
                    break :blk .bang_eq;
                }
                break :blk .bang;
            },
            '+' => blk: {
                if (self.cur() == '+') {
                    self.advance();
                    break :blk .plus2;
                }
                if (self.cur() == '=') {
                    self.advance();
                    break :blk .plus_eq;
                }
                break :blk .plus;
            },
            '-' => blk: {
                if (self.cur() == '-') {
                    self.advance();
                    break :blk .minus2;
                }
                if (self.cur() == '=') {
                    self.advance();
                    break :blk .minus_eq;
                }
                break :blk .minus;
            },
            '*' => blk: {
                if (self.cur() == '*') {
                    self.advance();
                    if (self.cur() == '=') {
                        self.advance();
                        break :blk .star2_eq;
                    }
                    break :blk .star2;
                }
                if (self.cur() == '=') {
                    self.advance();
                    break :blk .star_eq;
                }
                break :blk .star;
            },
            '/' => blk: {
                if (self.cur() == '=') {
                    self.advance();
                    break :blk .slash_eq;
                }
                break :blk .slash;
            },
            '%' => blk: {
                if (self.cur() == '=') {
                    self.advance();
                    break :blk .percent_eq;
                }
                break :blk .percent;
            },
            '<' => blk: {
                if (self.cur() == '<') {
                    self.advance();
                    if (self.cur() == '=') {
                        self.advance();
                        break :blk .lt2_eq;
                    }
                    break :blk .lt2;
                }
                if (self.cur() == '=') {
                    self.advance();
                    break :blk .lt_eq;
                }
                break :blk .lt;
            },
            '>' => blk: {
                if (self.cur() == '>') {
                    self.advance();
                    if (self.cur() == '>') {
                        self.advance();
                        if (self.cur() == '=') {
                            self.advance();
                            break :blk .gt3_eq;
                        }
                        break :blk .gt3;
                    }
                    if (self.cur() == '=') {
                        self.advance();
                        break :blk .gt2_eq;
                    }
                    break :blk .gt2;
                }
                if (self.cur() == '=') {
                    self.advance();
                    break :blk .gt_eq;
                }
                break :blk .gt;
            },
            '&' => blk: {
                if (self.cur() == '&') {
                    self.advance();
                    if (self.cur() == '=') {
                        self.advance();
                        break :blk .amp2_eq;
                    }
                    break :blk .amp2;
                }
                if (self.cur() == '=') {
                    self.advance();
                    break :blk .amp_eq;
                }
                break :blk .amp;
            },
            '|' => blk: {
                if (self.cur() == '|') {
                    self.advance();
                    if (self.cur() == '=') {
                        self.advance();
                        break :blk .pipe2_eq;
                    }
                    break :blk .pipe2;
                }
                if (self.cur() == '=') {
                    self.advance();
                    break :blk .pipe_eq;
                }
                break :blk .pipe;
            },
            '^' => blk: {
                if (self.cur() == '=') {
                    self.advance();
                    break :blk .caret_eq;
                }
                break :blk .caret;
            },
            else => .invalid,
        };

        return .{ .kind = kind, .span = self.spanFrom(start, sl, sc), .raw = self.src[start..self.pos] };
    }
};
