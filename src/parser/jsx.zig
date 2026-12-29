const ast = @import("ast");
const Parser = @import("./state.zig").Parser;
const std = @import("std");
const lexer_mod = @import("lexer");
const ops = @import("./ops.zig");
const html_entities = @import("./html_entities.zig").map;

pub fn skipWs(src: []const u8, i: *usize) void {
    while (i.* < src.len) {
        const c = src[i.*];
        if (c == ' ' or c == '\t' or c == '\n' or c == '\r') {
            i.* += 1;
            continue;
        }
        if (c == '/' and i.* + 1 < src.len) {
            if (src[i.* + 1] == '/') {
                i.* += 2;
                while (i.* < src.len and src[i.*] != '\n' and src[i.*] != '\r') i.* += 1;
                continue;
            }
            if (src[i.* + 1] == '*') {
                i.* += 2;
                while (i.* + 1 < src.len and !(src[i.*] == '*' and src[i.* + 1] == '/')) i.* += 1;
                if (i.* + 1 < src.len) i.* += 2;
                continue;
            }
        }
        break;
    }
}

pub fn escapeString(alloc: std.mem.Allocator, s: []const u8) ![]const u8 {
    var out: std.ArrayListUnmanaged(u8) = .empty;
    try out.ensureTotalCapacity(alloc, s.len);
    try appendEscaped(&out, alloc, s);
    return out.toOwnedSlice(alloc);
}

/// Appends `s` as the inside of a double-quoted string.
pub fn appendEscaped(out: *std.ArrayListUnmanaged(u8), alloc: std.mem.Allocator, s: []const u8) !void {
    var rest = s;
    while (std.mem.indexOfAny(u8, rest, "\\\"\n\r\t")) |at| {
        try out.appendSlice(alloc, rest[0..at]);
        try out.appendSlice(alloc, switch (rest[at]) {
            '\\' => "\\\\",
            '"' => "\\\"",
            '\n' => "\\n",
            '\r' => "\\r",
            else => "\\t",
        });
        rest = rest[at + 1 ..];
    }
    try out.appendSlice(alloc, rest);
}

pub fn isValidIdent(name: []const u8) bool {
    if (name.len == 0) return false;
    if (!(std.ascii.isAlphabetic(name[0]) or name[0] == '_' or name[0] == '$')) return false;
    for (name[1..]) |c| {
        if (!(std.ascii.isAlphanumeric(c) or c == '_' or c == '$')) return false;
    }
    return true;
}

pub fn jsxEnabled(self: *const Parser) bool {
    if (!self.opts.jsx) return false;
    return std.mem.endsWith(u8, self.filename, ".tsx") or
        std.mem.endsWith(u8, self.filename, ".jsx");
}

pub fn peekNextIsJsxTag(self: *Parser) bool {
    const t = self.lx.peek();
    if (t.kind == .gt) return true; // <>
    if (t.kind == .slash) return true; // </
    if (self.opts.typescript and t.kind == .kw_const) return false; // <const T,>() => ...
    if (t.kind == .ident or ops.keywordName(t.kind).len > 0) {
        if (self.opts.typescript) {
            var lk = self.lx;
            _ = lk.next();
            const t2 = lk.next().kind;
            if (t2 == .kw_extends or t2 == .comma) return false;
        }
        return true;
    }
    return false;
}
/// Imports what the automatic runtime needs, at the top of `body`.
pub fn insertJsxRuntimeImports(self: *Parser, body: *std.ArrayListUnmanaged(@import("ast").NodeId)) anyerror!void {
    const base: []const u8 = if (self.opts.jsx_import_source.len > 0) self.opts.jsx_import_source else "react";
    const suffix: []const u8 = if (self.opts.jsx_dev) "/jsx-dev-runtime" else "/jsx-runtime";
    if (self.jsx_uses_create_element) {
        try body.insert(self.alloc, 0, try makeImport(self, base, &.{.{ "createElement", "_createElement" }}));
    }
    var names: std.ArrayListUnmanaged([2][]const u8) = .empty;
    if (self.jsx_uses_jsxdev) try names.append(self.alloc, .{ "jsxDEV", "_jsxDEV" });
    if (self.jsx_uses_jsx) try names.append(self.alloc, .{ "jsx", "_jsx" });
    if (self.jsx_uses_jsxs) try names.append(self.alloc, .{ "jsxs", "_jsxs" });
    if (self.jsx_uses_fragment) try names.append(self.alloc, .{ "Fragment", "_Fragment" });
    if (names.items.len == 0) return;
    const source = try std.fmt.allocPrint(self.alloc, "{s}{s}", .{ base, suffix });
    try body.insert(self.alloc, 0, try makeImport(self, source, names.items));
}

fn makeImport(self: *Parser, source: []const u8, names: []const [2][]const u8) anyerror!@import("ast").NodeId {
    const zero_sp = @import("ast").Span{ .start = 0, .end = 0 };
    const quoted = try std.fmt.allocPrint(self.alloc, "\"{s}\"", .{source});
    const specifiers = try self.alloc.alloc(@import("ast").ImportSpecifier, names.len);
    for (names, specifiers) |name, *specifier| specifier.* = .{
        .kind = .named,
        .imported = try self.arena.push(.{ .ident = .{ .name = name[0], .span = zero_sp } }),
        .local = try self.arena.push(.{ .ident = .{ .name = name[1], .span = zero_sp } }),
        .is_type_only = false,
        .span = zero_sp,
    };
    return try self.arena.pushImportDecl(.{
        .specifiers = specifiers,
        .source = try self.arena.pushStrLit(.{ .raw = quoted, .value = source, .span = zero_sp }),
        .is_type_only = false,
        .attributes = &.{},
        .span = zero_sp,
    });
}

/// Reads `name`, `a.b` or `a:b`. Spaces and comments may surround the `.` and `:`.
pub fn jsxReadName(self: *Parser, src: []const u8, i: *usize) ![]const u8 {
    const start = i.*;
    skipNameChars(src, i);
    var name = src[start..i.*];
    while (name.len > 0) {
        var next = i.*;
        skipWs(src, &next);
        if (next >= src.len or (src[next] != '.' and src[next] != ':')) break;
        const separator = src[next .. next + 1];
        next += 1;
        skipWs(src, &next);
        const part = next;
        skipNameChars(src, &next);
        name = try std.mem.concat(self.alloc, u8, &.{ name, separator, src[part..next] });
        i.* = next;
    }
    return name;
}

fn skipNameChars(src: []const u8, i: *usize) void {
    while (i.* < src.len) : (i.* += 1) switch (src[i.*]) {
        'a'...'z', 'A'...'Z', '0'...'9', '_', '$', '-', 0x80...0xFF => {},
        else => return,
    };
}

pub fn jsxDottedExprToNode(self: *Parser, name: []const u8, span: @import("ast").Span) anyerror!@import("ast").NodeId {
    var it = std.mem.splitScalar(u8, name, '.');
    const first = it.next().?;
    var node = try self.arena.push(.{ .ident = .{ .name = first, .span = span } });
    while (it.next()) |part| {
        const prop = try self.arena.push(.{ .ident = .{ .name = part, .span = span } });
        node = try self.arena.push(.{ .member_expr = .{
            .object = node,
            .prop = prop,
            .computed = false,
            .optional = false,
            .span = span,
        } });
    }
    return node;
}

/// Whether a tag stands for an element such as `div` rather than a component in scope.
pub fn isIntrinsicName(name: []const u8) bool {
    if (std.mem.indexOfAny(u8, name, ":-") != null) return true;
    return name[0] >= 'a' and name[0] <= 'z' and std.mem.indexOfScalar(u8, name, '.') == null and !std.mem.eql(u8, name, "this");
}

pub fn jsxNameToNode(self: *Parser, name: []const u8, span: @import("ast").Span) anyerror!@import("ast").NodeId {
    if (name.len == 0) {
        return self.arena.pushStrLit(.{ .raw = "\"\"", .value = "", .span = span });
    }
    if (isIntrinsicName(name)) {
        const raw = try self.alloc.alloc(u8, name.len + 2);
        raw[0] = '"';
        @memcpy(raw[1 .. 1 + name.len], name);
        raw[1 + name.len] = '"';
        return self.arena.pushStrLit(.{ .raw = raw, .value = name, .span = span });
    }
    return self.jsxDottedExprToNode(name, span);
}

pub fn jsxFactoryExpr(self: *Parser) []const u8 {
    return if (self.opts.jsx_factory.len > 0) self.opts.jsx_factory else "React.createElement";
}

pub fn jsxFragmentExpr(self: *Parser) []const u8 {
    return if (self.opts.jsx_fragment.len > 0) self.opts.jsx_fragment else "React.Fragment";
}

pub const JsxBraces = struct { expr: @import("ast").NodeId, spread: bool };

/// Parses `expr }` or `...expr }` with the parser's own lexer. `i` starts just past the `{`
/// and ends just past the `}`. Null when there is only whitespace or comments.
pub fn jsxParseBraces(self: *Parser, i: *usize) anyerror!?JsxBraces {
    const saved_no_in = self.no_in_operator;
    const saved_in_decorator = self.in_decorator;
    const saved_stop_at_computed = self.decorator_stop_at_computed;
    self.no_in_operator = false;
    self.in_decorator = false;
    self.decorator_stop_at_computed = false;
    defer {
        self.no_in_operator = saved_no_in;
        self.in_decorator = saved_in_decorator;
        self.decorator_stop_at_computed = saved_stop_at_computed;
    }

    self.lx.pos = @intCast(i.*);
    self.lx.peeked = null;
    self.lx.last_kind = .lbrace;
    self.lx.brace_depth +|= 1;
    self.advance();
    const spread = self.eat(.dotdotdot);
    var result: ?JsxBraces = null;
    if (self.cur.kind != .rbrace) result = .{ .expr = try self.parseExpr(), .spread = spread };
    if (self.cur.kind != .rbrace) return error.ParseError;
    i.* = self.cur.span.end;
    return result;
}

/// In `<a {...props} key="k" />` the explicit key wins, but `_jsx(a, props, "k")` prefers `props.key`.
pub fn hasKeyAfterSpread(self: *Parser, props: []const @import("ast").ObjectProp) bool {
    var seen_spread = false;
    for (props) |prop| switch (prop) {
        .spread => seen_spread = true,
        .kv => |kv| {
            const key = self.arena.get(kv.key).*;
            if (seen_spread and key == .ident and std.mem.eql(u8, key.ident.name, "key")) return true;
        },
        else => {},
    };
    return false;
}

pub fn jsxBuildCallNode(
    self: *Parser,
    tag_node: @import("ast").NodeId,
    props_list: *std.ArrayListUnmanaged(@import("ast").ObjectProp),
    children: []const @import("ast").NodeId,
    span: @import("ast").Span,
) anyerror!@import("ast").NodeId {
    const key_after_spread = self.opts.jsx_automatic and self.hasKeyAfterSpread(props_list.items);
    if (self.opts.jsx_automatic and !key_after_spread) {
        var key_node: ?@import("ast").NodeId = null;
        var dst: usize = 0;
        for (props_list.items) |prop| {
            switch (prop) {
                .kv => |kv| {
                    const kn = self.arena.get(kv.key);
                    if (!kv.computed and kn.* == .ident and std.mem.eql(u8, kn.ident.name, "key")) {
                        key_node = kv.value;
                        continue;
                    }
                },
                else => {},
            }
            props_list.items[dst] = prop;
            dst += 1;
        }
        props_list.items.len = dst;
        const is_static_children = children.len > 1 or
            (children.len == 1 and self.arena.get(children[0]).* == .spread_elem);
        if (children.len == 1 and !is_static_children) {
            const key = try self.arena.push(.{ .ident = .{ .name = "children", .span = span } });
            try props_list.append(self.alloc, .{ .kv = .{ .key = key, .value = children[0], .computed = false, .span = span } });
        } else if (is_static_children) {
            const elems = try self.alloc.alloc(?@import("ast").NodeId, children.len);
            for (children, 0..) |c, idx| elems[idx] = c;
            const arr = try self.arena.push(.{ .array_expr = .{ .elements = elems, .span = span } });
            const key = try self.arena.push(.{ .ident = .{ .name = "children", .span = span } });
            try props_list.append(self.alloc, .{ .kv = .{ .key = key, .value = arr, .computed = false, .span = span } });
        }
        const props_node = try self.arena.push(.{ .object_expr = .{
            .props = try props_list.toOwnedSlice(self.alloc),
            .span = span,
        } });
        if (self.opts.jsx_dev) {
            self.jsx_uses_jsxdev = true;
            const callee = try self.arena.push(.{ .ident = .{ .name = "_jsxDEV", .span = span } });
            const key_arg = key_node orelse try self.arena.push(.{ .undefined_ref = .{ .span = span } });
            const static_arg = try self.arena.push(.{ .bool_lit = .{ .value = is_static_children, .span = span } });
            const fn_escaped = try escapeString(self.alloc, self.filename);
            const fn_raw = try std.fmt.allocPrint(self.alloc, "\"{s}\"", .{fn_escaped});
            const fn_val = try self.arena.pushStrLit(.{ .raw = fn_raw, .value = self.filename, .span = span });
            const lc = self.lineCol(span.start);
            const line_raw = try std.fmt.allocPrint(self.alloc, "{d}", .{lc.line});
            const line_val = try self.arena.push(.{ .num_lit = .{ .raw = line_raw, .span = span } });
            const col_raw = try std.fmt.allocPrint(self.alloc, "{d}", .{lc.col});
            const col_val = try self.arena.push(.{ .num_lit = .{ .raw = col_raw, .span = span } });
            const loc_props = try self.alloc.alloc(@import("ast").ObjectProp, 3);
            loc_props[0] = .{ .kv = .{ .key = try self.arena.push(.{ .ident = .{ .name = "fileName", .span = span } }), .value = fn_val, .computed = false, .span = span } };
            loc_props[1] = .{ .kv = .{ .key = try self.arena.push(.{ .ident = .{ .name = "lineNumber", .span = span } }), .value = line_val, .computed = false, .span = span } };
            loc_props[2] = .{ .kv = .{ .key = try self.arena.push(.{ .ident = .{ .name = "columnNumber", .span = span } }), .value = col_val, .computed = false, .span = span } };
            const loc_obj = try self.arena.push(.{ .object_expr = .{ .props = loc_props, .span = span } });
            const this_arg = try self.arena.push(.{ .ident = .{ .name = "this", .span = span } });
            const args = try self.alloc.alloc(@import("ast").Argument, 6);
            args[0] = .{ .expr = tag_node, .spread = false };
            args[1] = .{ .expr = props_node, .spread = false };
            args[2] = .{ .expr = key_arg, .spread = false };
            args[3] = .{ .expr = static_arg, .spread = false };
            args[4] = .{ .expr = loc_obj, .spread = false };
            args[5] = .{ .expr = this_arg, .spread = false };
            return self.arena.pushCallExpr(.{
                .callee = callee,
                .args = args,
                .optional = false,
                .span = span,
            });
        }
        const factory_name: []const u8 = if (is_static_children) blk: {
            self.jsx_uses_jsxs = true;
            break :blk "_jsxs";
        } else blk: {
            self.jsx_uses_jsx = true;
            break :blk "_jsx";
        };
        const callee = try self.arena.push(.{ .ident = .{ .name = factory_name, .span = span } });
        const arg_count: usize = if (key_node != null) 3 else 2;
        const args = try self.alloc.alloc(@import("ast").Argument, arg_count);
        args[0] = .{ .expr = tag_node, .spread = false };
        args[1] = .{ .expr = props_node, .spread = false };
        if (key_node) |k| args[2] = .{ .expr = k, .spread = false };
        return self.arena.pushCallExpr(.{
            .callee = callee,
            .args = args,
            .optional = false,
            .span = span,
        });
    }

    const props_node = if (props_list.items.len == 0)
        try self.arena.push(.{ .null_lit = .{ .span = span } })
    else
        try self.arena.push(.{ .object_expr = .{
            .props = try props_list.toOwnedSlice(self.alloc),
            .span = span,
        } });
    const callee = if (key_after_spread) blk: {
        self.jsx_uses_create_element = true;
        break :blk try self.arena.push(.{ .ident = .{ .name = "_createElement", .span = span } });
    } else try self.jsxDottedExprToNode(self.jsxFactoryExpr(), span);
    const args = try self.alloc.alloc(@import("ast").Argument, 2 + children.len);
    args[0] = .{ .expr = tag_node, .spread = false };
    args[1] = .{ .expr = props_node, .spread = false };
    for (children, 0..) |c, idx| args[2 + idx] = .{ .expr = c, .spread = false };
    return self.arena.pushCallExpr(.{
        .callee = callee,
        .args = args,
        .optional = false,
        .span = span,
    });
}

pub fn jsxParseElementNode(self: *Parser, i: *usize) anyerror!@import("ast").NodeId {
    try self.enterExpr();
    defer self.leaveExpr();
    const src = self.src;
    skipWs(src, i);
    const span = @import("ast").Span{ .start = @intCast(i.*), .end = @intCast(@min(i.* + 1, src.len)) };
    if (i.* >= src.len or src[i.*] != '<') {
        return self.arena.push(.{ .null_lit = .{ .span = span } });
    }
    i.* += 1; // <
    skipWs(src, i);
    var props: std.ArrayListUnmanaged(@import("ast").ObjectProp) = .empty;
    if (i.* < src.len and src[i.*] == '>') {
        i.* += 1; // >
        const children = try self.jsxParseChildrenNodes(i);
        if (i.* + 1 < src.len and src[i.*] == '<' and src[i.* + 1] == '/') {
            i.* += 2;
            while (i.* < src.len and src[i.*] != '>') i.* += 1;
            if (i.* < src.len) i.* += 1;
        }
        const tag_node = if (self.opts.jsx_automatic) blk: {
            self.jsx_uses_fragment = true;
            break :blk try self.arena.push(.{ .ident = .{ .name = "_Fragment", .span = span } });
        } else try self.jsxDottedExprToNode(self.jsxFragmentExpr(), span);
        return self.jsxBuildCallNode(tag_node, &props, children, span);
    }
    const name = try self.jsxReadName(src, i);
    const tag_node = try self.jsxNameToNode(name, span);
    skipWs(src, i);
    if (self.opts.typescript and i.* < src.len and src[i.*] == '<') {
        self.lx.pos = @intCast(i.*);
        self.lx.peeked = null;
        self.advance();
        self.skipTypeParams();
        i.* = self.prev_end;
    }
    try self.jsxParseAttrsNodes(i, &props);
    skipWs(src, i);
    var self_closing = false;
    if (i.* < src.len and src[i.*] == '/') {
        self_closing = true;
        i.* += 1;
        skipWs(src, i);
    }
    if (i.* < src.len and src[i.*] == '>') i.* += 1;
    if (self_closing) {
        return self.jsxBuildCallNode(tag_node, &props, &.{}, span);
    }
    const children = try self.jsxParseChildrenNodes(i);
    if (i.* < src.len and src[i.*] == '<') {
        i.* += 1;
        skipWs(src, i);
        if (i.* < src.len and src[i.*] == '/') i.* += 1;
        skipWs(src, i);
        _ = try self.jsxReadName(src, i);
        skipWs(src, i);
        if (i.* < src.len and src[i.*] == '>') i.* += 1;
    }
    return self.jsxBuildCallNode(tag_node, &props, children, span);
}

fn jsxStringNode(self: *Parser, value: []const u8, span: @import("ast").Span) !@import("ast").NodeId {
    const raw = try std.fmt.allocPrint(self.alloc, "\"{s}\"", .{try escapeString(self.alloc, value)});
    return self.arena.pushStrLit(.{ .raw = raw, .value = value, .span = span });
}

pub fn jsxParseAttrsNodes(
    self: *Parser,
    i: *usize,
    props: *std.ArrayListUnmanaged(@import("ast").ObjectProp),
) anyerror!void {
    const src = self.src;
    while (true) {
        skipWs(src, i);
        if (i.* >= src.len) break;
        if (src[i.*] == '>' or src[i.*] == '/') break;
        if (src[i.*] == '{') {
            i.* += 1; // {
            if (try self.jsxParseBraces(i)) |braces| {
                if (!braces.spread) return error.ParseError;
                try props.append(self.alloc, .{ .spread = braces.expr });
            }
            continue;
        }
        const name_start = i.*;
        const name = try self.jsxReadName(src, i);
        if (name.len == 0) {
            i.* += 1;
            continue;
        }
        const span = @import("ast").Span{ .start = @intCast(name_start), .end = @intCast(i.*) };
        const key = if (isValidIdent(name))
            try self.arena.push(.{ .ident = .{ .name = name, .span = span } })
        else blk: {
            const raw_key = try std.fmt.allocPrint(self.alloc, "\"{s}\"", .{name});
            break :blk try self.arena.pushStrLit(.{ .raw = raw_key, .value = name, .span = span });
        };
        skipWs(src, i);
        var val_node: ?@import("ast").NodeId = null;
        if (i.* < src.len and src[i.*] == '=') {
            i.* += 1;
            skipWs(src, i);
            if (i.* < src.len and (src[i.*] == '"' or src[i.*] == '\'')) {
                const q = src[i.*];
                i.* += 1;
                const vstart = i.*;
                while (i.* < src.len and src[i.*] != q) i.* += 1;
                const vraw = src[vstart..i.*];
                if (i.* < src.len) i.* += 1;
                val_node = try jsxStringNode(self, try decodeEntities(self.alloc, vraw), span);
            } else if (i.* < src.len and src[i.*] == '{') {
                i.* += 1;
                if (try self.jsxParseBraces(i)) |braces| val_node = braces.expr;
            } else if (i.* < src.len and src[i.*] == '<') {
                val_node = try self.jsxParseElementNode(i);
            }
        }
        const value = val_node orelse try self.arena.push(.{ .bool_lit = .{ .value = true, .span = span } });
        try props.append(self.alloc, .{ .kv = .{ .key = key, .value = value, .computed = false, .span = span } });
    }
}

pub fn jsxParseChildrenNodes(self: *Parser, i: *usize) anyerror![]@import("ast").NodeId {
    const src = self.src;
    var children: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
    while (i.* < src.len) {
        const start = i.*;
        const span = @import("ast").Span{ .start = @intCast(start), .end = @intCast(start + 1) };
        if (src[start] == '<') {
            var after = start + 1;
            skipWs(src, &after);
            if (after < src.len and src[after] == '/') break;
            try children.append(self.alloc, try self.jsxParseElementNode(i));
            continue;
        }
        if (src[start] == '{') {
            i.* += 1;
            if (try self.jsxParseBraces(i)) |braces| {
                try children.append(self.alloc, if (braces.spread)
                    try self.arena.push(.{ .spread_elem = .{ .argument = braces.expr, .span = span } })
                else
                    braces.expr);
            }
            continue;
        }
        i.* = std.mem.indexOfAnyPos(u8, src, start, "<{") orelse src.len;
        if (try textValue(self.alloc, src[start..i.*])) |text| {
            try children.append(self.alloc, try jsxStringNode(self, text, span));
        }
    }
    return children.toOwnedSlice(self.alloc);
}

/// The string a run of JSX text stands for: lines are trimmed where they break, blank lines
/// drop out and the rest is joined with a space. Null when nothing is left.
pub fn textValue(alloc: std.mem.Allocator, raw: []const u8) !?[]const u8 {
    if (raw.len > 0 and std.mem.indexOfAny(u8, raw, "&\r\n") == null) return raw;
    var out: std.ArrayListUnmanaged(u8) = .empty;
    var lines = std.mem.splitAny(u8, raw, "\r\n");
    var is_first = true;
    while (lines.next()) |full_line| {
        var line = full_line;
        if (!is_first) line = std.mem.trimStart(u8, line, " \t");
        if (lines.peek() != null) line = std.mem.trimEnd(u8, line, " \t");
        is_first = false;
        if (line.len == 0) continue;
        if (out.items.len > 0) try out.append(alloc, ' ');
        try out.appendSlice(alloc, try decodeEntities(alloc, line));
    }
    return if (out.items.len == 0) null else out.items;
}

/// Replaces `&name;`, `&#123;` and `&#x1F;`. Anything else stays as written.
pub fn decodeEntities(alloc: std.mem.Allocator, raw: []const u8) ![]const u8 {
    if (std.mem.indexOfScalar(u8, raw, '&') == null) return raw;
    var out: std.ArrayListUnmanaged(u8) = .empty;
    var rest = raw;
    while (std.mem.indexOfScalar(u8, rest, '&')) |amp| {
        try out.appendSlice(alloc, rest[0..amp]);
        rest = rest[amp..];
        const code_point: ?u21 = blk: {
            const end = std.mem.indexOfScalar(u8, rest, ';') orelse break :blk null;
            const name = rest[1..end];
            if (!std.mem.startsWith(u8, name, "#")) break :blk html_entities.get(name);
            if (std.mem.startsWith(u8, name, "#x")) break :blk std.fmt.parseInt(u21, name[2..], 16) catch null;
            break :blk std.fmt.parseInt(u21, name[1..], 10) catch null;
        };
        var buf: [4]u8 = undefined;
        const len = if (code_point) |c| std.unicode.utf8Encode(c, &buf) catch 0 else 0;
        if (len == 0) {
            try out.append(alloc, '&');
            rest = rest[1..];
            continue;
        }
        try out.appendSlice(alloc, buf[0..len]);
        rest = rest[std.mem.indexOfScalar(u8, rest, ';').? + 1 ..];
    }
    try out.appendSlice(alloc, rest);
    return out.items;
}
