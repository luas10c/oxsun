//! Per-file JSX settings from the comments before the first statement:
//! `/** @jsx h */`, `/** @jsxFrag Fragment */`, `/** @jsxImportSource preact */`, `/** @jsxRuntime classic */`.
//! They win over the project's settings. Like in `tsc`, only block comments count and the last pragma wins.
const std = @import("std");
const config = @import("./config.zig");

pub fn apply(source: []const u8, react: *config.ReactTransformConfig) void {
    var runtime: ?[]const u8 = null;
    var import_source: ?[]const u8 = null;

    var comments = LeadingComments{ .source = source };
    while (comments.next()) |comment| {
        var rest = comment;
        while (std.mem.indexOf(u8, rest, "@jsx")) |at| {
            rest = rest[at + 1 ..];
            const name_end = std.mem.indexOfAny(u8, rest, " \t\r\n*") orelse rest.len;
            const name = rest[0..name_end];
            const line_end = std.mem.indexOfAnyPos(u8, rest, name_end, "\r\n") orelse rest.len;
            const line = std.mem.trimStart(u8, rest[name_end..line_end], " \t");
            const value = line[0 .. std.mem.indexOfAny(u8, line, " \t") orelse line.len];
            rest = rest[name_end..];
            if (value.len == 0) continue;
            if (std.mem.eql(u8, name, "jsx")) react.jsx_factory = value;
            if (std.mem.eql(u8, name, "jsxFrag")) react.jsx_fragment = value;
            if (std.mem.eql(u8, name, "jsxRuntime")) runtime = value;
            if (std.mem.eql(u8, name, "jsxImportSource")) import_source = value;
        }
    }

    if (runtime) |r| if (std.mem.eql(u8, r, "classic")) {
        react.jsx_runtime = .classic;
        return;
    };
    if (import_source) |s| react.jsx_import_source = s;
    const wants_automatic = import_source != null or (runtime != null and std.mem.eql(u8, runtime.?, "automatic"));
    if (wants_automatic and react.jsx_runtime == .classic) react.jsx_runtime = .automatic;
}

/// Yields the text inside each block comment that comes before any code.
const LeadingComments = struct {
    source: []const u8,
    pos: usize = 0,

    fn next(self: *LeadingComments) ?[]const u8 {
        if (self.pos == 0 and std.mem.startsWith(u8, self.source, "#!")) self.skipLine();
        while (self.pos < self.source.len) {
            const rest = self.source[self.pos..];
            if (std.ascii.isWhitespace(rest[0])) {
                self.pos += 1;
            } else if (std.mem.startsWith(u8, rest, "//")) {
                self.skipLine();
            } else if (std.mem.startsWith(u8, rest, "/*")) {
                const end = std.mem.indexOfPos(u8, rest, 2, "*/") orelse return null;
                self.pos += end + 2;
                return rest[2..end];
            } else return null;
        }
        return null;
    }

    fn skipLine(self: *LeadingComments) void {
        self.pos = std.mem.indexOfAnyPos(u8, self.source, self.pos, "\r\n") orelse self.source.len;
    }
};
