const std = @import("std");

pub const Severity = enum { err, warn, hint };

pub const Diagnostic = struct {
    severity: Severity,
    message: []const u8,
    filename: []const u8,
    line: u32,
    col: u32,
    source_line: ?[]const u8,
    len: u32,
};

pub const DiagnosticList = struct {
    items: std.ArrayListUnmanaged(Diagnostic) = .empty,

    pub fn add(self: *DiagnosticList, alloc: std.mem.Allocator, d: Diagnostic) !void {
        try self.items.append(alloc, d);
    }

    pub fn hasErrors(self: *const DiagnosticList) bool {
        for (self.items.items) |d| {
            if (d.severity == .err) return true;
        }
        return false;
    }

    pub fn render(self: *const DiagnosticList, writer: anytype) !void {
        try renderDiagnostics(self.items.items, writer);
    }
};

/// The line around `offset`, for `Diagnostic.source_line`. A line that no terminal could show, as in
/// minified files, is null.
pub fn sourceLineAt(src: []const u8, offset: u32) ?[]const u8 {
    const max_len = 2048;
    const pos: usize = @min(@as(usize, offset), src.len);
    const from = pos -| max_len;
    const to = @min(pos + max_len, src.len);
    const start = if (std.mem.lastIndexOfAny(u8, src[from..pos], "\r\n")) |i| from + i + 1 else from;
    const end = std.mem.indexOfAnyPos(u8, src[0..to], pos, "\r\n") orelse to;
    if (start == from and from > 0 or end == to and to < src.len) return null;
    return src[start..end];
}

const Palette = struct {
    reset: []const u8,
    bold_bright: []const u8,
    purple: []const u8,
    purple_light: []const u8,
    purple_deep: []const u8,
    code: []const u8,
};

const purple_palette = Palette{
    .reset = "\x1b[0m",
    .bold_bright = "\x1b[1;38;5;183m",
    .purple = "\x1b[38;5;141m",
    .purple_light = "\x1b[1;38;5;177m",
    .purple_deep = "\x1b[38;5;98m",
    .code = "\x1b[38;5;252m",
};

const plain_palette = Palette{
    .reset = "",
    .bold_bright = "",
    .purple = "",
    .purple_light = "",
    .purple_deep = "",
    .code = "",
};

pub fn colorsEnabled() bool {
    if (std.c.getenv("NO_COLOR")) |val| {
        if (val[0] != 0) return false;
    }
    return true;
}

fn lineNumWidth(line: u32) usize {
    var n = if (line == 0) @as(u32, 1) else line;
    var w: usize = 0;
    while (n > 0) : (n /= 10) w += 1;
    return w;
}

pub fn renderDiagnosticPretty(d: Diagnostic, use_color: bool, writer: anytype) !void {
    const p = if (use_color) purple_palette else plain_palette;
    const icon: []const u8 = switch (d.severity) {
        .err => "×",
        .warn => "⚠",
        .hint => "›",
    };

    const width = lineNumWidth(d.line);

    // Header:   × <message>
    try writer.print("  {s}{s} {s}{s}\n", .{ p.bold_bright, icon, d.message, p.reset });

    // Location:    ╭─[file:line:col]
    for (0..width + 1) |_| try writer.writeByte(' ');
    try writer.print("{s}╭─[{s}{s}:{d}:{d}{s}]{s}\n", .{
        p.purple,
        p.purple_light,
        d.filename,
        d.line,
        d.col,
        p.purple,
        p.reset,
    });

    if (d.source_line) |src_line| {
        // Spacer gutter line
        for (0..width + 1) |_| try writer.writeByte(' ');
        try writer.print("{s}│{s}\n", .{ p.purple, p.reset });

        // Source line:  3 │   <div></div>
        try writer.print("{s}{d}{s} {s}│{s} {s}{s}{s}\n", .{
            p.purple_deep,
            d.line,
            p.reset,
            p.purple,
            p.reset,
            p.code,
            src_line,
            p.reset,
        });

        // Caret line:    ·   ^^^^
        for (0..width + 1) |_| try writer.writeByte(' ');
        try writer.print("{s}·{s} ", .{ p.purple_deep, p.reset });

        const col_offset: usize = if (d.col > 0) d.col - 1 else 0;
        var i: usize = 0;
        while (i < col_offset) : (i += 1) {
            if (i < src_line.len and src_line[i] == '\t') {
                try writer.writeByte('\t');
            } else {
                try writer.writeByte(' ');
            }
        }
        const span_len: usize = @max(@as(usize, d.len), 1);
        try writer.writeAll(p.purple_light);
        for (0..span_len) |_| try writer.writeAll("─");
        try writer.print("{s}\n", .{p.reset});

        // Closing border:    ╰────
        for (0..width + 1) |_| try writer.writeByte(' ');
        try writer.print("{s}╰────{s}\n", .{ p.purple, p.reset });
    } else {
        for (0..width + 1) |_| try writer.writeByte(' ');
        try writer.print("{s}╰────{s}\n", .{ p.purple, p.reset });
    }
}

pub fn printDiagnostics(diagnostics: []const Diagnostic) void {
    const use_color = colorsEnabled();
    var buf: [4096]u8 = undefined;
    var w = std.Io.Writer.fixed(&buf);
    for (diagnostics) |d| {
        w.end = 0;
        renderDiagnosticPretty(d, use_color, &w) catch {
            std.debug.print("{s}:{d}:{d}: {s}\n", .{ d.filename, d.line, d.col, d.message });
            continue;
        };
        std.debug.print("{s}", .{w.buffered()});
    }
}

pub fn renderDiagnostics(diagnostics: []const Diagnostic, writer: anytype) !void {
    const use_color = colorsEnabled();
    for (diagnostics, 0..) |d, i| {
        if (i > 0) try writer.writeByte('\n');
        try renderDiagnosticPretty(d, use_color, writer);
    }
}

pub fn formatErrorSummaryAlloc(alloc: std.mem.Allocator, diagnostics: []const Diagnostic) !?[]u8 {
    var first_err: ?Diagnostic = null;
    var total_errs: usize = 0;
    for (diagnostics) |d| {
        if (d.severity != .err) continue;
        if (first_err == null) first_err = d;
        total_errs += 1;
    }
    const d = first_err orelse return null;

    var aw: std.Io.Writer.Allocating = .init(alloc);
    errdefer aw.deinit();

    const use_color = colorsEnabled();
    const p = if (use_color) purple_palette else plain_palette;

    try aw.writer.writeByte('\n');
    try renderDiagnosticPretty(d, use_color, &aw.writer);
    if (total_errs > 1) {
        try aw.writer.print("  {s}... +{d} more error(s){s}\n", .{ p.purple_deep, total_errs - 1, p.reset });
    }
    return try aw.toOwnedSlice();
}
