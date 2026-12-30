const std = @import("std");
const lexer_mod = @import("lexer");
const parser = @import("parser");
const ops = parser.ops;
const jsx = parser.jsx;
const Lexer = lexer_mod.Lexer;
const TokenKind = lexer_mod.TokenKind;
const TypeSkipper = parser.TypeSkipper;

/// Returns the source of a plain JavaScript file, or null when it needs the full parser.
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

/// Strips the types of a TypeScript file, or returns null when it needs the full parser.
pub fn tryFastTsStrip(src: []const u8, alloc: std.mem.Allocator) !?[]u8 {
    var scanner = Scanner.init(src, alloc, .{ .is_ts = true, .is_jsx = false });
    defer scanner.deinit();
    scanner.run() catch |err| switch (err) {
        error.Unsupported => return null,
        error.OutOfMemory => return error.OutOfMemory,
    };
    return try scanner.out.toOwnedSlice(alloc);
}

/// Strips types and lowers JSX to the automatic runtime, or returns null when the file needs the full parser.
pub fn tryFastTsxStrip(src: []const u8, is_ts: bool, import_source: []const u8, alloc: std.mem.Allocator) !?[]u8 {
    var scanner = Scanner.init(src, alloc, .{ .is_ts = is_ts, .is_jsx = true });
    defer scanner.deinit();
    scanner.run() catch |err| switch (err) {
        error.Unsupported => return null,
        error.OutOfMemory => return error.OutOfMemory,
    };
    if (!scanner.used_jsx and !scanner.used_jsxs and !scanner.used_fragment) return try scanner.out.toOwnedSlice(alloc);
    // The import would push the shebang off the first line.
    if (std.mem.startsWith(u8, src, "#!")) return null;

    var hdr_stack: [256]u8 = undefined;
    var hdr_len: usize = 0;
    const names = [_]struct { used: bool, text: []const u8 }{
        .{ .used = scanner.used_jsx, .text = "jsx as _jsx" },
        .{ .used = scanner.used_jsxs, .text = "jsxs as _jsxs" },
        .{ .used = scanner.used_fragment, .text = "Fragment as _Fragment" },
    };
    const need_heap = import_source.len > 140 or std.mem.indexOfAny(u8, import_source, "\"\\\r\n") != null;
    if (!need_heap) {
        for (names) |name| {
            if (!name.used) continue;
            const prefix: []const u8 = if (hdr_len == 0) "import { " else ", ";
            @memcpy(hdr_stack[hdr_len..][0..prefix.len], prefix);
            hdr_len += prefix.len;
            @memcpy(hdr_stack[hdr_len..][0..name.text.len], name.text);
            hdr_len += name.text.len;
        }
        const mid = " } from \"";
        const tail = "/jsx-runtime\";\n";
        @memcpy(hdr_stack[hdr_len..][0..mid.len], mid);
        hdr_len += mid.len;
        @memcpy(hdr_stack[hdr_len..][0..import_source.len], import_source);
        hdr_len += import_source.len;
        @memcpy(hdr_stack[hdr_len..][0..tail.len], tail);
        hdr_len += tail.len;
        const combined = try alloc.alloc(u8, hdr_len + scanner.out.items.len);
        @memcpy(combined[0..hdr_len], hdr_stack[0..hdr_len]);
        @memcpy(combined[hdr_len..], scanner.out.items);
        return combined;
    }

    var header: std.ArrayListUnmanaged(u8) = .empty;
    defer header.deinit(alloc);
    for (names) |name| {
        if (!name.used) continue;
        try header.appendSlice(alloc, if (header.items.len == 0) "import { " else ", ");
        try header.appendSlice(alloc, name.text);
    }
    try header.appendSlice(alloc, " } from \"");
    for (import_source) |ch| switch (ch) {
        '"' => try header.appendSlice(alloc, "\\\""),
        '\\' => try header.appendSlice(alloc, "\\\\"),
        '\n' => try header.appendSlice(alloc, "\\n"),
        '\r' => try header.appendSlice(alloc, "\\r"),
        else => try header.append(alloc, ch),
    };
    try header.appendSlice(alloc, "/jsx-runtime\";\n");
    return try std.mem.concat(alloc, u8, &.{ header.items, scanner.out.items });
}

const Error = error{ Unsupported, OutOfMemory };

const Scanner = struct {
    src: []const u8,
    alloc: std.mem.Allocator,
    /// The current token. Types are skipped with its own methods.
    cursor: TypeSkipper,
    syntax: Syntax,

    out: std.ArrayListUnmanaged(u8) = .empty,
    /// Everything before this offset was copied or left out.
    copied: usize = 0,

    depth: u32 = 0,
    no_gt_until: u32 = 0,
    /// How many `a ? b` without their `:` enclose the current token, not looking past brackets.
    open_conditionals: u32 = 0,
    paren_ends: ParenEnds = .{},
    /// For strings that do not outlive the scan.
    scratch: std.heap.ArenaAllocator,

    used_jsx: bool = false,
    used_jsxs: bool = false,
    used_fragment: bool = false,
    /// `export { x }` has to drop `x` when it is a type, which the full parser takes care of.
    dropped_type_name: bool = false,
    exports_name: bool = false,

    const Syntax = struct { is_ts: bool, is_jsx: bool };

    const MAX_DEPTH = 200;

    fn init(src: []const u8, alloc: std.mem.Allocator, syntax: Syntax) Scanner {
        var cursor = TypeSkipper.init(Lexer.init(src));
        cursor.steps = src.len *| 16 +| 8192;
        return .{ .src = src, .alloc = alloc, .cursor = cursor, .syntax = syntax, .scratch = .init(alloc) };
    }

    fn deinit(self: *Scanner) void {
        self.out.deinit(self.alloc);
        self.paren_ends.deinit(self.alloc);
        self.scratch.deinit();
    }

    fn run(self: *Scanner) Error!void {
        try self.out.ensureTotalCapacity(self.alloc, self.src.len + self.src.len / 8);
        while (self.kind() != .eof) try self.statement(.in_list);
        if (self.dropped_type_name and self.exports_name) return error.Unsupported;
        try self.copyTo(self.src.len);
    }

    // ---- tokens ----

    fn kind(self: *const Scanner) TokenKind {
        return self.cursor.cur.kind;
    }

    fn start(self: *const Scanner) usize {
        return self.cursor.cur.span.start;
    }

    fn peek(self: *Scanner) TokenKind {
        return self.cursor.lx.peek().kind;
    }

    fn nextOnSameLine(self: *Scanner) bool {
        return !lexer_mod.token.hasNewlineBetween(self.src, self.cursor.cur.span.end, self.cursor.lx.peek().span.start);
    }

    fn advance(self: *Scanner) void {
        self.cursor.advance();
    }

    fn eat(self: *Scanner, k: TokenKind) bool {
        return self.cursor.eat(k);
    }

    fn expect(self: *Scanner, k: TokenKind) Error!void {
        if (!self.cursor.eat(k)) return error.Unsupported;
    }

    fn enter(self: *Scanner) Error!void {
        if (self.depth >= MAX_DEPTH) return error.Unsupported;
        self.depth += 1;
    }

    fn leave(self: *Scanner) void {
        self.depth -= 1;
    }

    // ---- output ----

    fn copyTo(self: *Scanner, end: usize) Error!void {
        if (end > self.copied) try self.out.appendSlice(self.alloc, self.src[self.copied..end]);
        self.copied = @max(self.copied, end);
    }

    fn leaveOut(self: *Scanner, from: usize, to: usize) Error!void {
        try self.copyTo(from);
        self.copied = to;
    }

    fn precededByNewline(self: *const Scanner, pos: usize) bool {
        var i = pos;
        while (i > 0 and (self.src[i - 1] == ' ' or self.src[i - 1] == '\t')) i -= 1;
        return i > 0 and (self.src[i - 1] == '\n' or self.src[i - 1] == '\r');
    }

    /// Leaves out what lies between `from` and the current token's predecessor, when that is where a type ends.
    /// Without the type, a next line such as `(x)` could be read as part of this one.
    fn leaveOutBefore(self: *Scanner, from: usize) Error!void {
        try self.leaveOut(from, self.cursor.prev_end);
        if (self.cursor.onSameLine() and !self.precededByNewline(from)) return;
        switch (self.kind()) {
            .lparen, .lbracket, .template_no_sub, .template_head, .plus, .minus, .star, .slash, .slash_eq, .percent, .regex, .lt, .kw_in, .kw_instanceof => return error.Unsupported,
            else => {},
        }
    }

    const Mark = struct { start: usize, out_len: usize, copied: usize };

    fn mark(self: *const Scanner) Mark {
        return .{ .start = self.start(), .out_len = self.out.items.len, .copied = self.copied };
    }

    /// Leaves out everything since `m`.
    fn leaveOutSince(self: *Scanner, m: Mark) Error!void {
        self.out.items.len = m.out_len;
        self.copied = m.copied;
        try self.leaveOutBefore(m.start);
    }

    fn skipType(self: *Scanner) Error!void {
        const before = self.start();
        self.cursor.skipType();
        if (self.start() == before) return error.Unsupported;
    }

    fn annotation(self: *Scanner) Error!void {
        if (!self.syntax.is_ts or self.kind() != .colon) return;
        const from = self.start();
        self.advance();
        try self.skipType();
        try self.leaveOutBefore(from);
    }

    fn typeParams(self: *Scanner) Error!void {
        if (!self.syntax.is_ts or (self.kind() != .lt and self.kind() != .lt2)) return;
        const from = self.start();
        self.cursor.skipTypeParams();
        if (self.src[self.cursor.prev_end - 1] != '>') return error.Unsupported;
        try self.leaveOut(from, self.cursor.prev_end);
    }

    fn typeArgs(self: *Scanner) Error!bool {
        if (!self.syntax.is_ts) return false;
        const from = self.start();
        if (from < self.no_gt_until) return false;
        if (std.mem.indexOfScalarPos(u8, self.src, self.cursor.cur.span.end, '>') == null) {
            self.no_gt_until = @intCast(self.src.len);
            return false;
        }
        var ahead = self.cursor;
        if (!ahead.skipTypeArgs()) {
            self.cursor.steps = ahead.steps;
            if (self.cursor.steps == 0) return error.Unsupported;
            return false;
        }
        self.cursor = ahead;
        try self.leaveOut(from, self.cursor.prev_end);
        return true;
    }

    const Position = enum {
        /// In a list, where a declaration of a type can go away.
        in_list,
        /// The body of `if`, a loop or a label, which has to stay.
        body,
    };

    fn statement(self: *Scanner, position: Position) Error!void {
        try self.enter();
        defer self.leave();
        const m = self.mark();
        switch (self.kind()) {
            .lbrace => try self.block(),
            .semicolon => self.advance(),
            .kw_var, .kw_const => try self.variables(),
            .kw_let => switch (self.peek()) {
                .lbrace, .lbracket => try self.variables(),
                else => |k| if (ops.isBindingNameKind(k)) try self.variables() else try self.expressionStatement(),
            },
            .kw_function => try self.functionDeclaration(m, position),
            .kw_async => if (self.peek() == .kw_function and self.nextOnSameLine()) {
                self.advance();
                try self.functionDeclaration(m, position);
            } else try self.nameStatement(),
            .kw_class => try self.class(),
            .kw_if => {
                self.advance();
                try self.parenthesized();
                try self.statement(.body);
                if (self.eat(.kw_else)) try self.statement(.body);
            },
            .kw_while, .kw_with => {
                self.advance();
                try self.parenthesized();
                try self.statement(.body);
            },
            .kw_do => {
                self.advance();
                try self.statement(.body);
                try self.expect(.kw_while);
                try self.parenthesized();
                _ = self.eat(.semicolon);
            },
            .kw_for => try self.forStatement(),
            .kw_try => {
                self.advance();
                try self.block();
                if (self.eat(.kw_catch)) {
                    if (self.eat(.lparen)) {
                        try self.bindingTarget();
                        try self.annotation();
                        try self.expect(.rparen);
                    }
                    try self.block();
                }
                if (self.eat(.kw_finally)) try self.block();
            },
            .kw_switch => try self.switchStatement(),
            .kw_return, .kw_throw => {
                self.advance();
                if (!self.atStatementEnd()) try self.expression(.{ .comma = true });
                try self.statementEnd();
            },
            .kw_break, .kw_continue => {
                self.advance();
                if (!self.atStatementEnd() and ops.isBindingNameKind(self.kind())) self.advance();
                try self.statementEnd();
            },
            .kw_debugger => {
                self.advance();
                try self.statementEnd();
            },
            .kw_import => switch (self.peek()) {
                .lparen, .dot => try self.expressionStatement(),
                else => return error.Unsupported,
            },
            .kw_export => {
                if (position != .in_list) return error.Unsupported;
                try self.exportStatement(m);
            },
            .kw_interface, .kw_type => if (self.syntax.is_ts and self.startsTypeDeclaration())
                try self.typeDeclaration(m, position)
            else
                try self.nameStatement(),
            .kw_abstract => if (self.syntax.is_ts and self.peek() == .kw_class) {
                try self.leaveOut(self.start(), self.cursor.lx.peek().span.start);
                self.advance();
                try self.class();
            } else try self.nameStatement(),
            .kw_declare, .kw_namespace, .kw_module => {
                const next = self.peek();
                if (self.nextOnSameLine() and (ops.isPropertyNameKind(next) or next == .string)) return error.Unsupported;
                try self.nameStatement();
            },
            else => try self.nameStatement(),
        }
    }

    fn nameStatement(self: *Scanner) Error!void {
        if (ops.isBindingNameKind(self.kind()) and self.peek() == .colon) {
            self.advance();
            self.advance();
            return self.statement(.body);
        }
        try self.expressionStatement();
    }

    fn expressionStatement(self: *Scanner) Error!void {
        try self.expression(.{ .comma = true });
        try self.statementEnd();
    }

    fn atStatementEnd(self: *const Scanner) bool {
        return switch (self.kind()) {
            .semicolon, .rbrace, .eof => true,
            else => !self.cursor.onSameLine(),
        };
    }

    fn statementEnd(self: *Scanner) Error!void {
        if (!self.atStatementEnd()) return error.Unsupported;
        _ = self.eat(.semicolon);
    }

    fn block(self: *Scanner) Error!void {
        const outer = self.open_conditionals;
        self.open_conditionals = 0;
        defer self.open_conditionals = outer;
        try self.expect(.lbrace);
        while (self.kind() != .rbrace) {
            if (self.kind() == .eof) return error.Unsupported;
            try self.statement(.in_list);
        }
        self.advance();
    }

    fn parenthesized(self: *Scanner) Error!void {
        try self.expect(.lparen);
        try self.expression(.{ .comma = true });
        try self.expect(.rparen);
    }

    fn variables(self: *Scanner) Error!void {
        self.advance();
        try self.declarators(false);
        try self.statementEnd();
    }

    fn declarators(self: *Scanner, no_in: bool) Error!void {
        while (true) {
            try self.bindingTarget();
            if (self.syntax.is_ts and self.kind() == .bang and self.cursor.onSameLine()) {
                try self.leaveOut(self.start(), self.cursor.cur.span.end);
                self.advance();
            }
            try self.annotation();
            if (self.eat(.eq)) try self.expression(.{ .no_in = no_in });
            if (!self.eat(.comma)) return;
        }
    }

    fn forStatement(self: *Scanner) Error!void {
        self.advance();
        _ = self.eat(.kw_await);
        try self.expect(.lparen);
        switch (self.kind()) {
            .kw_var, .kw_let, .kw_const => {
                self.advance();
                try self.declarators(true);
            },
            .semicolon => {},
            else => try self.expression(.{ .comma = true, .no_in = true }),
        }
        if (self.eat(.kw_of) or self.eat(.kw_in)) {
            try self.expression(.{ .comma = true });
        } else {
            try self.expect(.semicolon);
            if (self.kind() != .semicolon) try self.expression(.{ .comma = true });
            try self.expect(.semicolon);
            if (self.kind() != .rparen) try self.expression(.{ .comma = true });
        }
        try self.expect(.rparen);
        try self.statement(.body);
    }

    fn switchStatement(self: *Scanner) Error!void {
        self.advance();
        try self.parenthesized();
        try self.expect(.lbrace);
        while (!self.eat(.rbrace)) {
            if (self.eat(.kw_case)) {
                try self.expression(.{ .comma = true });
            } else try self.expect(.kw_default);
            try self.expect(.colon);
            while (true) switch (self.kind()) {
                .kw_case, .kw_default, .rbrace => break,
                .eof => return error.Unsupported,
                else => try self.statement(.in_list),
            };
        }
    }

    fn startsTypeDeclaration(self: *Scanner) bool {
        return ops.isTypeNameKind(self.peek()) and self.nextOnSameLine();
    }

    fn typeDeclaration(self: *Scanner, m: Mark, position: Position) Error!void {
        if (position != .in_list) return error.Unsupported;
        if (self.kind() == .kw_interface) {
            self.cursor.skipInterface();
            if (self.src[self.cursor.prev_end - 1] != '}') return error.Unsupported;
        } else {
            if (!self.cursor.skipTypeAlias()) return error.Unsupported;
            if (!self.atStatementEnd() and self.src[self.cursor.prev_end - 1] != ';') return error.Unsupported;
        }
        self.dropped_type_name = true;
        try self.leaveOutSince(m);
    }

    fn exportStatement(self: *Scanner, m: Mark) Error!void {
        self.advance();
        switch (self.kind()) {
            .kw_var, .kw_let, .kw_const => try self.variables(),
            .kw_function => try self.functionDeclaration(m, .in_list),
            .kw_async => {
                self.advance();
                try self.functionDeclaration(m, .in_list);
            },
            .kw_class => try self.class(),
            .kw_abstract => {
                if (!self.syntax.is_ts or self.peek() != .kw_class) return error.Unsupported;
                try self.leaveOut(self.start(), self.cursor.lx.peek().span.start);
                self.advance();
                try self.class();
            },
            .kw_interface => {
                if (!self.syntax.is_ts) return error.Unsupported;
                try self.typeDeclaration(m, .in_list);
            },
            .kw_type => {
                if (!self.syntax.is_ts) return error.Unsupported;
                if (self.peek() != .lbrace and self.peek() != .star) return self.typeDeclaration(m, .in_list);
                self.advance();
                if (self.kind() == .lbrace) self.cursor.skipBalanced(.lbrace, .rbrace);
                if (self.eat(.star) and self.eat(.kw_as)) self.advance();
                if (self.eat(.kw_from)) try self.expect(.string);
                try self.statementEnd();
                try self.leaveOutSince(m);
            },
            .star => {
                self.advance();
                if (self.eat(.kw_as)) try self.moduleExportName();
                try self.expect(.kw_from);
                try self.expect(.string);
                try self.statementEnd();
            },
            .lbrace => {
                self.advance();
                while (self.kind() != .rbrace) {
                    if (self.syntax.is_ts and self.kind() == .kw_type and self.peek() != .comma and self.peek() != .rbrace) return error.Unsupported;
                    try self.moduleExportName();
                    if (self.eat(.kw_as)) try self.moduleExportName();
                    if (!self.eat(.comma)) break;
                }
                try self.expect(.rbrace);
                if (self.eat(.kw_from)) try self.expect(.string) else self.exports_name = true;
                try self.statementEnd();
            },
            .kw_default => {
                self.advance();
                switch (self.kind()) {
                    .kw_function => return self.functionDeclaration(m, .in_list),
                    .kw_async => if (self.peek() == .kw_function and self.nextOnSameLine()) {
                        self.advance();
                        return self.functionDeclaration(m, .in_list);
                    },
                    .kw_class => return self.class(),
                    .kw_abstract, .kw_interface, .kw_enum => return error.Unsupported,
                    else => {},
                }
                if (ops.isBindingNameKind(self.kind())) self.exports_name = true;
                try self.expressionStatement();
            },
            else => return error.Unsupported,
        }
    }

    fn moduleExportName(self: *Scanner) Error!void {
        if (self.kind() != .string and !ops.isPropertyNameKind(self.kind())) return error.Unsupported;
        self.advance();
    }

    fn functionDeclaration(self: *Scanner, m: Mark, position: Position) Error!void {
        if (self.kind() != .kw_function) return error.Unsupported;
        try self.functionHead();
        if (self.kind() == .lbrace) return self.block();
        // An overload.
        if (!self.syntax.is_ts or position != .in_list) return error.Unsupported;
        try self.statementEnd();
        try self.leaveOutSince(m);
    }

    fn functionHead(self: *Scanner) Error!void {
        self.advance();
        _ = self.eat(.star);
        if (ops.isBindingNameKind(self.kind())) self.advance();
        try self.signature();
    }

    fn signature(self: *Scanner) Error!void {
        try self.typeParams();
        try self.parameters();
        try self.annotation();
    }

    fn parameters(self: *Scanner) Error!void {
        try self.expect(.lparen);
        while (self.kind() != .rparen) {
            if (self.syntax.is_ts and self.kind() == .kw_this) {
                const from = self.start();
                self.advance();
                if (self.eat(.colon)) try self.skipType();
                _ = self.eat(.comma);
                try self.leaveOut(from, self.start());
                continue;
            }
            // `constructor(private x: T)` also declares a field.
            const is_modifier = self.kind() == .kw_readonly or self.kind() == .kw_override or
                (self.kind() == .ident and ops.accessibilityFromName(self.cursor.cur.raw) != null);
            if (is_modifier and (ops.isParamNameStartKind(self.peek()))) return error.Unsupported;

            _ = self.eat(.dotdotdot);
            try self.bindingTarget();
            if (self.syntax.is_ts and self.kind() == .question) {
                const from = self.start();
                self.advance();
                if (self.eat(.colon)) try self.skipType();
                try self.leaveOutBefore(from);
            } else try self.annotation();
            if (self.eat(.eq)) try self.expression(.{});
            if (!self.eat(.comma)) break;
        }
        try self.expect(.rparen);
    }

    fn bindingTarget(self: *Scanner) Error!void {
        try self.enter();
        defer self.leave();
        switch (self.kind()) {
            .lbrace => {
                self.advance();
                while (self.kind() != .rbrace) {
                    if (self.eat(.dotdotdot)) {
                        try self.bindingTarget();
                    } else {
                        try self.propertyKey();
                        if (self.eat(.colon)) try self.bindingTarget();
                        if (self.eat(.eq)) try self.expression(.{});
                    }
                    if (!self.eat(.comma)) break;
                }
                try self.expect(.rbrace);
            },
            .lbracket => {
                self.advance();
                while (self.kind() != .rbracket) {
                    if (self.eat(.comma)) continue;
                    _ = self.eat(.dotdotdot);
                    try self.bindingTarget();
                    if (self.eat(.eq)) try self.expression(.{});
                    if (!self.eat(.comma)) break;
                }
                try self.expect(.rbracket);
            },
            else => {
                if (!ops.isBindingNameKind(self.kind())) return error.Unsupported;
                self.advance();
            },
        }
    }

    fn propertyKey(self: *Scanner) Error!void {
        switch (self.kind()) {
            .string, .number => self.advance(),
            .lbracket => try self.index(),
            else => {
                if (!ops.isPropertyNameKind(self.kind())) return error.Unsupported;
                self.advance();
            },
        }
    }

    fn class(self: *Scanner) Error!void {
        try self.enter();
        defer self.leave();
        self.advance();
        if (ops.isBindingNameKind(self.kind()) and !(self.kind() == .kw_implements and self.peek() != .lbrace)) self.advance();
        try self.typeParams();
        if (self.eat(.kw_extends)) {
            _ = try self.operand(.{});
            try self.typeParams();
        }
        if (self.syntax.is_ts and self.kind() == .kw_implements) {
            const from = self.cursor.prev_end;
            while (true) {
                self.advance();
                try self.skipType();
                if (self.kind() != .comma) break;
            }
            try self.leaveOut(from, self.cursor.prev_end);
        }
        try self.expect(.lbrace);
        while (!self.eat(.rbrace)) try self.classMember();
    }

    fn classMember(self: *Scanner) Error!void {
        if (self.eat(.semicolon)) return;
        const m = self.mark();
        const is_type_only = try self.memberModifiers();
        if (self.kind() == .lbrace) return self.block();

        if (self.syntax.is_ts and self.kind() == .lbracket and self.startsIndexSignature()) {
            self.cursor.skipBalanced(.lbracket, .rbracket);
            if (self.eat(.colon)) try self.skipType();
            try self.statementEnd();
            return self.leaveOutSince(m);
        }

        const joins_next_line = switch (self.kind()) {
            .kw_get, .kw_set, .kw_static => true,
            else => false,
        };
        try self.propertyKey();
        const key_end = self.cursor.prev_end;
        if (self.syntax.is_ts and (self.kind() == .question or self.kind() == .bang)) {
            try self.leaveOut(self.start(), self.cursor.cur.span.end);
            self.advance();
        }
        const is_method = self.kind() == .lparen or self.kind() == .lt;
        if (is_method) {
            try self.signature();
            if (self.kind() == .lbrace) {
                if (is_type_only) return error.Unsupported;
                return self.block();
            }
            if (!self.syntax.is_ts) return error.Unsupported;
        } else {
            try self.annotation();
            const has_value = self.eat(.eq);
            if (has_value) try self.expression(.{});
            // Without its type, a field named `get` would modify the member on the next line.
            if (joins_next_line and !has_value and self.copied > key_end and self.kind() != .semicolon) return error.Unsupported;
        }
        try self.statementEnd();
        if (is_method or is_type_only) try self.leaveOutSince(m);
    }

    fn memberModifiers(self: *Scanner) Error!bool {
        var is_type_only = false;
        while (true) {
            const is_ts_modifier = switch (self.kind()) {
                .star => {
                    self.advance();
                    return is_type_only;
                },
                .kw_static, .kw_async, .kw_get, .kw_set => false,
                .kw_accessor => if (self.modifiesMember()) return error.Unsupported else return is_type_only,
                .kw_readonly, .kw_override, .kw_declare, .kw_abstract => true,
                .ident => ops.accessibilityFromName(self.cursor.cur.raw) != null,
                else => return is_type_only,
            };
            if (!self.modifiesMember()) return is_type_only;
            if (is_ts_modifier) {
                if (!self.syntax.is_ts) return error.Unsupported;
                if (self.kind() == .kw_declare or self.kind() == .kw_abstract) is_type_only = true;
                try self.leaveOut(self.start(), self.cursor.lx.peek().span.start);
            }
            self.advance();
        }
    }

    fn modifiesMember(self: *Scanner) bool {
        return switch (self.peek()) {
            .lparen, .lt, .semicolon, .eq, .colon, .question, .bang, .comma, .rbrace, .eof => false,
            else => switch (self.kind()) {
                .kw_static, .kw_get, .kw_set => true,
                else => self.nextOnSameLine(),
            },
        };
    }

    fn startsIndexSignature(self: *Scanner) bool {
        var lx = self.cursor.lx;
        return ops.isBindingNameKind(lx.next().kind) and lx.next().kind == .colon;
    }

    const Context = struct {
        /// Whether `a, b` is one expression here.
        comma: bool = false,
        /// Whether `in` ends the expression, as in `for (x in y)`.
        no_in: bool = false,
    };

    fn expression(self: *Scanner, context: Context) Error!void {
        try self.enter();
        defer self.leave();
        while (true) {
            // `() => {}` takes no operators.
            const is_arrow = try self.operand(context);
            while (true) {
                const k = self.kind();
                if (k == .comma) {
                    if (!context.comma) return;
                    self.advance();
                    break;
                }
                if (is_arrow) return;
                switch (k) {
                    .question => {
                        self.advance();
                        self.open_conditionals += 1;
                        try self.expression(.{});
                        self.open_conditionals -= 1;
                        try self.expect(.colon);
                        break;
                    },
                    .kw_as, .kw_satisfies => {
                        if (!self.syntax.is_ts or !self.cursor.onSameLine()) return;
                        const from = self.cursor.prev_end;
                        self.advance();
                        try self.skipType();
                        self.cursor.readSlashAsDivision();
                        try self.leaveOutBefore(from);
                        // `a + b as T * c` is `(a + b) * c`.
                        if (ops.infixPrec(self.kind()) > ops.infixPrec(.lt)) return error.Unsupported;
                    },
                    .kw_in => {
                        if (context.no_in) return;
                        self.advance();
                        break;
                    },
                    else => {
                        if (ops.infixPrec(k) == 0 and !ops.isAssignOp(k)) return;
                        self.advance();
                        break;
                    },
                }
            }
        }
    }

    fn operand(self: *Scanner, context: Context) Error!bool {
        while (true) switch (self.kind()) {
            .bang, .tilde, .plus, .minus, .plus2, .minus2, .kw_typeof, .kw_void, .kw_delete => self.advance(),
            .kw_new => {
                self.advance();
                if (self.eat(.dot)) {
                    self.advance();
                    try self.suffixes();
                    return false;
                }
            },
            .kw_await => {
                self.advance();
                if (self.kind() == .kw_using) return error.Unsupported;
                if (!ops.startsExpression(self.kind())) {
                    try self.suffixes();
                    return false;
                }
            },
            .kw_yield => {
                self.advance();
                const is_delegate = self.eat(.star);
                if (!is_delegate and (!self.cursor.onSameLine() or !ops.startsExpression(self.kind()))) return false;
            },
            else => break,
        };

        switch (self.kind()) {
            .number, .string, .regex, .template_no_sub, .private_name, .kw_this, .kw_super, .kw_null, .kw_true, .kw_false => self.advance(),
            .template_head => try self.template(),
            .lparen => {
                if (try self.startsArrow()) {
                    try self.arrow(context);
                    return true;
                }
                const outer = self.open_conditionals;
                self.open_conditionals = 0;
                try self.parenthesized();
                self.open_conditionals = outer;
            },
            .lbracket => {
                self.advance();
                try self.list(.rbracket);
            },
            .lbrace => try self.object(),
            .kw_function => {
                try self.functionHead();
                try self.block();
            },
            .kw_class => try self.class(),
            .kw_import => {
                self.advance();
                if (self.eat(.dot)) {
                    if (!std.mem.eql(u8, self.cursor.cur.raw, "meta")) return error.Unsupported;
                    self.advance();
                } else if (self.kind() != .lparen) return error.Unsupported;
            },
            .kw_async => {
                const same_line = self.nextOnSameLine();
                switch (self.peek()) {
                    .kw_function => if (same_line) {
                        self.advance();
                        try self.functionHead();
                        try self.block();
                        try self.suffixes();
                        return false;
                    },
                    // `async <T>(x) => x`
                    .lt, .lt2 => return error.Unsupported,
                    .lparen => if (same_line) {
                        self.advance();
                        if (try self.startsArrow()) {
                            try self.arrow(context);
                            return true;
                        }
                        try self.suffixes();
                        return false;
                    },
                    else => |next| if (same_line and ops.isBindingNameKind(next)) self.advance(),
                }
                return self.name(context);
            },
            .lt => {
                if (self.syntax.is_jsx and !self.startsGenericArrow()) {
                    try self.jsxElement();
                } else {
                    if (!self.syntax.is_ts) return error.Unsupported;
                    try self.typeParams();
                    try self.arrow(context);
                    return true;
                }
            },
            else => {
                if (!ops.isBindingNameKind(self.kind())) return error.Unsupported;
                return self.name(context);
            },
        }
        try self.suffixes();
        return false;
    }

    fn name(self: *Scanner, context: Context) Error!bool {
        self.advance();
        if (self.kind() == .arrow and self.cursor.onSameLine()) {
            try self.arrowBody(context);
            return true;
        }
        try self.suffixes();
        return false;
    }

    fn suffixes(self: *Scanner) Error!void {
        while (true) switch (self.kind()) {
            .dot => {
                self.advance();
                if (!ops.isPropertyNameKind(self.kind())) return error.Unsupported;
                self.advance();
            },
            .question_dot => {
                self.advance();
                switch (self.kind()) {
                    .lbracket, .lparen => {},
                    .lt => if (!try self.typeArgs() or self.kind() != .lparen) return error.Unsupported,
                    else => {
                        if (!ops.isPropertyNameKind(self.kind())) return error.Unsupported;
                        self.advance();
                    },
                }
            },
            .lbracket => try self.index(),
            .lparen => {
                self.advance();
                try self.list(.rparen);
            },
            .template_no_sub => self.advance(),
            .template_head => try self.template(),
            .bang => {
                if (!self.syntax.is_ts or !self.cursor.onSameLine()) return;
                // A `/` after `x!` divides, while after a prefix `!` it would open a regex.
                if (self.cursor.lx.peeked) |next| if (next.kind == .regex) {
                    self.cursor.lx.pos = next.span.start;
                    self.cursor.lx.peeked = null;
                };
                self.cursor.lx.last_kind = .rparen;
                try self.leaveOut(self.start(), self.cursor.cur.span.end);
                self.advance();
            },
            .plus2, .minus2 => {
                if (self.cursor.onSameLine()) self.advance();
                return;
            },
            .lt, .lt2 => if (!try self.typeArgs()) return,
            else => return,
        };
    }

    fn index(self: *Scanner) Error!void {
        const outer = self.open_conditionals;
        self.open_conditionals = 0;
        defer self.open_conditionals = outer;
        try self.expect(.lbracket);
        try self.expression(.{ .comma = true });
        try self.expect(.rbracket);
    }

    fn list(self: *Scanner, close: TokenKind) Error!void {
        const outer = self.open_conditionals;
        self.open_conditionals = 0;
        defer self.open_conditionals = outer;
        while (self.kind() != close) {
            if (close == .rbracket and self.eat(.comma)) continue;
            _ = self.eat(.dotdotdot);
            try self.expression(.{});
            if (!self.eat(.comma)) break;
        }
        try self.expect(close);
    }

    fn template(self: *Scanner) Error!void {
        const outer = self.open_conditionals;
        self.open_conditionals = 0;
        defer self.open_conditionals = outer;
        while (true) {
            self.advance();
            try self.expression(.{ .comma = true });
            switch (self.kind()) {
                .template_middle => {},
                .template_tail => return self.advance(),
                else => return error.Unsupported,
            }
        }
    }

    fn object(self: *Scanner) Error!void {
        const outer = self.open_conditionals;
        self.open_conditionals = 0;
        defer self.open_conditionals = outer;
        self.advance();
        while (self.kind() != .rbrace) {
            if (self.eat(.dotdotdot)) {
                try self.expression(.{});
            } else {
                switch (self.kind()) {
                    .kw_get, .kw_set, .kw_async => if (self.modifiesMember()) self.advance(),
                    else => {},
                }
                _ = self.eat(.star);
                try self.propertyKey();
                switch (self.kind()) {
                    .lparen, .lt => {
                        try self.signature();
                        try self.block();
                    },
                    // `=` is a default in a pattern such as `({ a = 1 } = x)`.
                    .colon, .eq => {
                        self.advance();
                        try self.expression(.{});
                    },
                    else => {},
                }
            }
            if (!self.eat(.comma)) break;
        }
        try self.expect(.rbrace);
    }

    fn arrow(self: *Scanner, context: Context) Error!void {
        try self.parameters();
        try self.annotation();
        if (self.kind() != .arrow or !self.cursor.onSameLine()) return error.Unsupported;
        try self.arrowBody(context);
    }

    fn arrowBody(self: *Scanner, context: Context) Error!void {
        self.advance();
        if (self.kind() == .lbrace) return self.block();
        try self.expression(.{ .no_in = context.no_in });
    }

    fn startsArrow(self: *Scanner) Error!bool {
        var lx = self.cursor.lx;
        switch (lx.next().kind) {
            .rparen, .dotdotdot => return true,
            .lbrace, .lbracket => {},
            .kw_this => return self.syntax.is_ts and lx.next().kind == .colon,
            else => |k| {
                if (!ops.isBindingNameKind(k)) return false;
                switch (lx.next().kind) {
                    .colon => return self.syntax.is_ts,
                    .question => return self.syntax.is_ts and switch (lx.next().kind) {
                        .colon, .comma, .rparen, .eq => true,
                        else => false,
                    },
                    .comma, .eq, .rparen => {},
                    else => return false,
                }
            },
        }
        // Fast inline scan for non-nested `(...)` so simple arrow params avoid `ParenEnds` allocations.
        var scan_lx = self.cursor.lx;
        var fast_close: ?ParenEnds.Close = null;
        var steps: u32 = 0;
        while (steps < 24) : (steps += 1) {
            const t = scan_lx.next();
            switch (t.kind) {
                .lparen => break,
                .rparen => {
                    fast_close = .{ .start = @intCast(self.start()), .end = t.span.end, .next = scan_lx.peek().kind };
                    break;
                },
                .eof => {
                    fast_close = .{ .start = @intCast(self.start()), .end = t.span.end, .next = .eof };
                    break;
                },
                else => {},
            }
        }
        const close = fast_close orelse try self.paren_ends.find(self.alloc, self.cursor.lx, @intCast(self.start()));
        if (close.next == .arrow) return true;
        if (close.next != .colon or !self.syntax.is_ts) return false;

        // `(a): T => b`, unless the `:` belongs to a conditional.
        var rest = self.cursor;
        rest.lx.pos = close.end;
        rest.lx.peeked = null;
        rest.lx.last_kind = .rparen;
        rest.advance();
        rest.advance();
        rest.skipType();
        if (rest.cur.kind != .arrow) return false;
        if (self.open_conditionals > 0) return error.Unsupported;
        return true;
    }

    /// Tells `<T,>(x: T) => x` from `<T>text</T>` in a file with JSX.
    fn startsGenericArrow(self: *Scanner) bool {
        if (!self.syntax.is_ts) return false;
        var lx = self.cursor.lx;
        const first = lx.next().kind;
        if (first == .kw_const) return true;
        if (!ops.isTypeNameKind(first)) return false;
        return switch (lx.next().kind) {
            .kw_extends, .comma => true,
            else => false,
        };
    }

    fn jsxElement(self: *Scanner) Error!void {
        try self.copyTo(self.start());
        var pos = self.start();
        try self.jsxElementAt(&pos);
        self.copied = pos;
        self.resumeAt(pos, .gt);
    }

    fn resumeAt(self: *Scanner, pos: usize, last_kind: TokenKind) void {
        self.cursor.lx.pos = @intCast(pos);
        self.cursor.lx.peeked = null;
        self.cursor.lx.last_kind = last_kind;
        self.cursor.cur.span.end = @intCast(pos);
        self.cursor.advance();
    }

    fn byteAt(self: *const Scanner, pos: usize) u8 {
        return if (pos < self.src.len) self.src[pos] else 0;
    }

    fn emit(self: *Scanner, text: []const u8) Error!void {
        try self.out.appendSlice(self.alloc, text);
    }

    fn jsxElementAt(self: *Scanner, pos: *usize) Error!void {
        try self.enter();
        defer self.leave();
        const src = self.src;
        const call = self.out.items.len;
        try self.emit("_jsx(");

        pos.* += 1;
        const tag = self.jsxName(pos);
        if (tag.len == 0) {
            if (self.byteAt(pos.*) != '>') return error.Unsupported;
            self.used_fragment = true;
            try self.emit("_Fragment");
        } else if (jsx.isIntrinsicName(tag)) {
            try self.jsxString(tag);
        } else try self.emit(tag);
        try self.emit(", {");

        var has_props = false;
        var has_spread = false;
        var key_stack: [64]u8 = undefined;
        var key: []const u8 = "";
        while (true) {
            jsx.skipWs(src, pos);
            switch (self.byteAt(pos.*)) {
                '>' => break,
                '/' => break,
                '{' => {
                    pos.* += 1;
                    try self.emit(if (has_props) ", " else " ");
                    if (try self.jsxBraces(pos) != .spread) return error.Unsupported;
                    has_spread = true;
                    has_props = true;
                },
                else => {
                    const attribute = self.jsxName(pos);
                    if (attribute.len == 0) return error.Unsupported;
                    const is_key = std.mem.eql(u8, attribute, "key");
                    const at = self.out.items.len;
                    if (!is_key) {
                        try self.emit(if (has_props) ", " else " ");
                        if (jsx.isValidIdent(attribute)) try self.emit(attribute) else try self.jsxString(attribute);
                        try self.emit(": ");
                        has_props = true;
                    }
                    try self.jsxAttributeValue(pos);
                    if (is_key) {
                        // The explicit key wins over one in the spread, which takes another call.
                        if (has_spread or key.len > 0) return error.Unsupported;
                        const kslice = self.out.items[at..];
                        if (kslice.len <= key_stack.len) {
                            @memcpy(key_stack[0..kslice.len], kslice);
                            key = key_stack[0..kslice.len];
                        } else {
                            key = try self.scratch.allocator().dupe(u8, kslice);
                        }
                        self.out.items.len = at;
                    }
                },
            }
        }

        if (self.byteAt(pos.*) == '/') {
            pos.* += 1;
            jsx.skipWs(src, pos);
            if (self.byteAt(pos.*) != '>') return error.Unsupported;
            pos.* += 1;
            self.used_jsx = true;
        } else {
            pos.* += 1;
            const before = self.out.items.len;
            try self.emit(if (has_props) ", children: " else " children: ");
            const children = self.out.items.len;
            const count = try self.jsxChildren(pos, tag);
            if (count == 0) self.out.items.len = before else has_props = true;
            if (count > 1) {
                self.used_jsxs = true;
                const old_len = self.out.items.len;
                const s_pos = call + "_jsx".len;
                try self.out.resize(self.alloc, old_len + 3);
                const items = self.out.items;
                std.mem.copyBackwards(u8, items[children + 2 .. old_len + 2], items[children..old_len]);
                std.mem.copyBackwards(u8, items[s_pos + 1 .. children + 1], items[s_pos..children]);
                items[s_pos] = 's';
                items[children + 1] = '[';
                items[old_len + 2] = ']';
            } else self.used_jsx = true;
        }

        try self.emit(if (has_props) " }" else "}");
        if (key.len > 0) {
            try self.emit(", ");
            try self.emit(key);
        }
        try self.emit(")");
    }

    fn jsxAttributeValue(self: *Scanner, pos: *usize) Error!void {
        const src = self.src;
        jsx.skipWs(src, pos);
        if (self.byteAt(pos.*) != '=') return self.emit("true");
        pos.* += 1;
        jsx.skipWs(src, pos);
        switch (self.byteAt(pos.*)) {
            '"', '\'' => |quote| {
                const end = std.mem.indexOfScalarPos(u8, src, pos.* + 1, quote) orelse return error.Unsupported;
                const text = src[pos.* + 1 .. end];
                if (std.mem.indexOfAny(u8, text, "&\\\r\n") == null)
                    try self.emit(src[pos.* .. end + 1])
                else
                    try self.jsxString(try jsx.decodeEntities(self.scratch.allocator(), text));
                pos.* = end + 1;
            },
            '{' => {
                pos.* += 1;
                if (try self.jsxBraces(pos) != .expression) return error.Unsupported;
            },
            '<' => try self.jsxElementAt(pos),
            else => return error.Unsupported,
        }
    }

    fn jsxChildren(self: *Scanner, pos: *usize, tag: []const u8) Error!usize {
        const src = self.src;
        var count: usize = 0;
        while (true) {
            if (pos.* >= src.len) return error.Unsupported;
            const before = self.out.items.len;
            if (count > 0) try self.emit(", ");
            const has_child = switch (src[pos.*]) {
                '<' => blk: {
                    var next = pos.* + 1;
                    jsx.skipWs(src, &next);
                    if (self.byteAt(next) != '/') {
                        try self.jsxElementAt(pos);
                        break :blk true;
                    }
                    next += 1;
                    jsx.skipWs(src, &next);
                    if (!std.mem.eql(u8, self.jsxName(&next), tag)) return error.Unsupported;
                    jsx.skipWs(src, &next);
                    if (self.byteAt(next) != '>') return error.Unsupported;
                    pos.* = next + 1;
                    self.out.items.len = before;
                    return count;
                },
                '{' => blk: {
                    pos.* += 1;
                    break :blk switch (try self.jsxBraces(pos)) {
                        .empty => false,
                        .expression => true,
                        .spread => return error.Unsupported,
                    };
                },
                else => blk: {
                    const end = std.mem.indexOfAnyPos(u8, src, pos.*, "<{") orelse return error.Unsupported;
                    const raw = src[pos.*..end];
                    pos.* = end;
                    const text = try jsx.textValue(self.scratch.allocator(), raw) orelse break :blk false;
                    try self.jsxString(text);
                    break :blk true;
                },
            };
            if (has_child) count += 1 else self.out.items.len = before;
        }
    }

    const Braces = enum { empty, expression, spread };

    fn jsxBraces(self: *Scanner, pos: *usize) Error!Braces {
        const outer = self.open_conditionals;
        self.open_conditionals = 0;
        defer self.open_conditionals = outer;
        self.cursor.lx.brace_depth +|= 1;
        self.resumeAt(pos.*, .lbrace);
        var result = Braces.empty;
        if (self.kind() != .rbrace) {
            self.copied = self.start();
            result = if (self.eat(.dotdotdot)) .spread else .expression;
            try self.expression(.{});
            if (self.kind() != .rbrace) return error.Unsupported;
            try self.copyTo(self.cursor.prev_end);
        }
        pos.* = self.cursor.cur.span.end;
        return result;
    }

    fn jsxName(self: *const Scanner, pos: *usize) []const u8 {
        const from = pos.*;
        while (pos.* < self.src.len) : (pos.* += 1) switch (self.src[pos.*]) {
            'a'...'z', 'A'...'Z', '0'...'9', '_', '$', '-', '.', ':', 0x80...0xFF => {},
            else => break,
        };
        return self.src[from..pos.*];
    }

    fn jsxString(self: *Scanner, text: []const u8) Error!void {
        try self.emit("\"");
        try jsx.appendEscaped(&self.out, self.alloc, text);
        try self.emit("\"");
    }
};

/// Finds where the group opened by a `(` ends and what follows it.
/// One search from an outer `(` records the answer for every `(` nested in it, so none is searched twice.
const ParenEnds = struct {
    const Close = struct { start: u32, end: u32 = 0, next: TokenKind = .eof };

    /// Ordered by `start`.
    closes: std.ArrayListUnmanaged(Close) = .empty,
    open: std.ArrayListUnmanaged(usize) = .empty,
    cursor: usize = 0,

    fn deinit(self: *ParenEnds, alloc: std.mem.Allocator) void {
        self.closes.deinit(alloc);
        self.open.deinit(alloc);
    }

    /// `after` must be positioned right after the `(` that starts at `start`.
    fn find(self: *ParenEnds, alloc: std.mem.Allocator, after: Lexer, start: u32) !Close {
        while (self.cursor < self.closes.items.len) : (self.cursor += 1) {
            const close = self.closes.items[self.cursor];
            if (close.start == start) return close;
            if (close.start > start) break;
        }
        var lx = after;
        self.closes.clearRetainingCapacity();
        self.open.clearRetainingCapacity();
        self.cursor = 0;
        try self.closes.append(alloc, .{ .start = start });
        try self.open.append(alloc, 0);
        while (self.open.items.len > 0) {
            const t = lx.next();
            switch (t.kind) {
                .eof, .invalid => break,
                .lparen => {
                    try self.open.append(alloc, self.closes.items.len);
                    try self.closes.append(alloc, .{ .start = t.span.start });
                },
                .rparen => {
                    const close = &self.closes.items[self.open.pop().?];
                    close.end = t.span.end;
                    close.next = lx.peek().kind;
                },
                else => {},
            }
        }
        return self.closes.items[0];
    }
};
