const diagnostics = @import("diagnostics");
const ast = @import("ast");
const Parser = @import("./state.zig").Parser;
const std = @import("std");
const lexer_mod = @import("lexer");
const ops = @import("./ops.zig");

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

pub fn scanBraceExpr(src: []const u8, i: *usize) []const u8 {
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
            if (i.* < src.len) i.* += 1;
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
                    _ = scanBraceExpr(src, i);
                    continue;
                }
                i.* += 1;
            }
            if (i.* < src.len) i.* += 1;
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
                if (i.* + 1 < src.len) i.* += 2;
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
            if (depth == 0) break;
            i.* += 1;
            continue;
        }
        i.* += 1;
    }
    const expr_src = src[start..i.*];
    if (i.* < src.len and src[i.*] == '}') i.* += 1;
    return expr_src;
}

pub fn skipTypeTokens(lx: *lexer_mod.Lexer, stop_at_final_arrow: bool) usize {
    var depth: u32 = 0;
    var expecting = true;
    var pending_cond = false;
    var asserts_mode = false;
    var prev_kind: ?lexer_mod.TokenKind = null;
    var end: usize = 0;
    var scanned: u32 = 0;
    const started_with_paren = lx.peek().kind == .lparen;
    var initial_paren_closed = false;
    while (scanned < 16384) : (scanned += 1) {
        const tok = lx.next();
        const k = tok.kind;
        if (k == .eof) break;
        defer prev_kind = k;
        if (k == .gt2 or k == .gt2_eq or k == .gt3 or k == .gt3_eq) {
            if (depth > 0) {
                depth -= @min(depth, if (k == .gt2 or k == .gt2_eq) @as(u32, 2) else 3);
                expecting = false;
                end = tok.span.end;
                if (depth == 0 and !typeContinues(lx)) break;
                continue;
            }
            lx.peeked = tok;
            break;
        }
        if (k == .rparen or k == .gt or k == .rbrace or k == .rbracket) {
            if (depth > 0) {
                depth -= 1;
                expecting = false;
                if (depth == 0 and k == .rparen and started_with_paren) initial_paren_closed = true;
                end = tok.span.end;
                if (depth == 0 and !typeContinues(lx)) break;
                continue;
            }
            lx.peeked = tok;
            break;
        }
        if (depth == 0) {
            if (k == .comma or k == .eq or k == .semicolon) {
                lx.peeked = tok;
                break;
            }
            if (k == .colon and !pending_cond) {
                lx.peeked = tok;
                break;
            }
            if ((k == .kw_as or k == .kw_satisfies) and !expecting) {
                lx.peeked = tok;
                break;
            }
            if (k == .question) pending_cond = true;
            if (k == .arrow and prev_kind != .rparen) {
                lx.peeked = tok;
                break;
            }
            if (stop_at_final_arrow and k == .arrow and prev_kind == .rparen and initial_paren_closed) {
                var sub = lx.*;
                _ = skipTypeTokens(&sub, false);
                if (sub.next().kind == .arrow) {
                    expecting = true;
                    end = tok.span.end;
                    continue;
                }
                lx.peeked = tok;
                break;
            }
            if (!expecting and k == .lbrace) {
                lx.peeked = tok;
                break;
            }
            if (!expecting and k == .ident and !asserts_mode) {
                lx.peeked = tok;
                break;
            }
            if (!expecting and (k == .number or k == .string or k == .template_no_sub or k == .template_head)) {
                lx.peeked = tok;
                break;
            }
        }
        if (k == .template_head) {
            depth += 1;
            expecting = true;
            end = tok.span.end;
            continue;
        }
        if (k == .template_middle) {
            expecting = true;
            end = tok.span.end;
            continue;
        }
        if (k == .template_tail) {
            if (depth > 0) {
                depth -= 1;
                expecting = false;
                end = tok.span.end;
                if (depth == 0 and !typeContinues(lx)) break;
                continue;
            }
            lx.peeked = tok;
            break;
        }
        if (k == .template_no_sub) {
            expecting = false;
            end = tok.span.end;
            continue;
        }
        if (k == .lparen or k == .lt or k == .lbracket or k == .lbrace) {
            depth += 1;
            expecting = true;
            end = tok.span.end;
            continue;
        }
        if (k == .ident and expecting and std.mem.eql(u8, tok.raw, "asserts")) asserts_mode = true;
        if (k == .lbracket and !expecting and !pending_cond and bracketFollowedByColon(lx)) {
            lx.peeked = tok;
            break;
        }
        expecting = ops.typeTokenExpectsOperand(k);
        end = tok.span.end;
    }
    return end;
}

pub fn typeContinues(lx: *lexer_mod.Lexer) bool {
    const k = lx.peek().kind;
    if (ops.isTypeContinuationKind(k)) return true;
    if (k != .lparen) return false;
    var clone = lx.*;
    _ = clone.next();
    var depth: u32 = 1;
    var scanned: u32 = 0;
    while (scanned < 4096) : (scanned += 1) {
        switch (clone.next().kind) {
            .lparen => depth += 1,
            .rparen => {
                depth -= 1;
                if (depth == 0) return clone.next().kind == .arrow;
            },
            .eof => return false,
            else => {},
        }
    }
    return false;
}

pub fn bracketFollowedByColon(lx: *lexer_mod.Lexer) bool {
    var clone = lx.*;
    var depth: u32 = 1;
    var scanned: u32 = 0;
    while (scanned < 4096) : (scanned += 1) {
        switch (clone.next().kind) {
            .lbracket => depth += 1,
            .rbracket => {
                depth -= 1;
                if (depth == 0) return clone.next().kind == .colon;
            },
            .eof => return false,
            else => {},
        }
    }
    return false;
}

pub fn escapeString(alloc: std.mem.Allocator, s: []const u8) ![]const u8 {
    var out: std.ArrayListUnmanaged(u8) = .empty;
    try out.ensureTotalCapacity(alloc, s.len);
    for (s) |c| switch (c) {
        '\\' => try out.appendSlice(alloc, "\\\\"),
        '"' => try out.appendSlice(alloc, "\\\""),
        '\n' => try out.appendSlice(alloc, "\\n"),
        '\r' => try out.appendSlice(alloc, "\\r"),
        '\t' => try out.appendSlice(alloc, "\\t"),
        else => try out.append(alloc, c),
    };
    return out.toOwnedSlice(alloc);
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
pub fn consumeJsxRaw(self: *Parser) []const u8 {
    const start = self.cur.span.start;
    var i: usize = start;
    var in_str: u8 = 0;
    var brace: u32 = 0;
    var depth: i32 = 0;
    while (i < self.src.len) {
        const c = self.src[i];
        if (in_str != 0) {
            if (c == '\\') {
                i += 2;
                continue;
            }
            if (c == in_str) in_str = 0;
            i += 1;
            continue;
        }
        if (c == '"' or c == '\'' or c == '`') {
            in_str = c;
            i += 1;
            continue;
        }
        if (c == '{') {
            brace += 1;
            i += 1;
            continue;
        }
        if (c == '}') {
            if (brace > 0) brace -= 1;
            i += 1;
            continue;
        }
        if (brace > 0) {
            i += 1;
            continue;
        }
        if (c == '<') {
            if (i + 1 < self.src.len and self.src[i + 1] == '/') {
                depth -= 1;
                i += 2;
                while (i < self.src.len and self.src[i] != '>') {
                    i += 1;
                }
                if (i < self.src.len) i += 1; // >
                if (depth <= 0) break;
                continue;
            }
            depth += 1;
            i += 1;
            var in_s: u8 = 0;
            while (i < self.src.len) {
                const cc = self.src[i];
                if (in_s != 0) {
                    if (cc == '\\') {
                        i += 2;
                        continue;
                    }
                    if (cc == in_s) in_s = 0;
                    i += 1;
                    continue;
                }
                if (cc == '"' or cc == '\'' or cc == '`') {
                    in_s = cc;
                    i += 1;
                    continue;
                }
                if (cc == '/' and i + 1 < self.src.len) {
                    if (self.src[i + 1] == '/') {
                        i += 2;
                        while (i < self.src.len and self.src[i] != '\n' and self.src[i] != '\r') i += 1;
                        continue;
                    }
                    if (self.src[i + 1] == '*') {
                        i += 2;
                        while (i + 1 < self.src.len and !(self.src[i] == '*' and self.src[i + 1] == '/')) i += 1;
                        if (i + 1 < self.src.len) i += 2;
                        continue;
                    }
                }
                if (cc == '{') { // consume balanced brace expr
                    var b: u32 = 1;
                    i += 1;
                    var ins: u8 = 0;
                    while (i < self.src.len and b > 0) {
                        const ccc = self.src[i];
                        if (ins != 0) {
                            if (ccc == '\\') {
                                i += 2;
                                continue;
                            }
                            if (ccc == ins) ins = 0;
                            i += 1;
                            continue;
                        }
                        if (ccc == '"' or ccc == '\'' or ccc == '`') {
                            ins = ccc;
                            i += 1;
                            continue;
                        }
                        if (ccc == '{') b += 1;
                        if (ccc == '}') b -= 1;
                        i += 1;
                    }
                    continue;
                }
                if (cc == '>') {
                    if (i > 0 and self.src[i - 1] == '/') {
                        depth -= 1;
                    }
                    i += 1;
                    break;
                }
                i += 1;
            }
            if (depth <= 0) break;
            continue;
        }
        i += 1;
    }
    const raw = self.src[start..i];
    while (self.cur.span.start < i and self.cur.kind != .eof) self.advance();
    return raw;
}


pub fn makeJsxRuntimeImport(self: *Parser) anyerror!@import("ast").NodeId {
    const zero_sp = @import("ast").Span{ .start = 0, .end = 0};
    const base: []const u8 = if (self.opts.jsx_import_source.len > 0) self.opts.jsx_import_source else "react";
    const suffix: []const u8 = if (self.opts.jsx_dev) "/jsx-dev-runtime" else "/jsx-runtime";
    const source_text = try std.fmt.allocPrint(self.alloc, "{s}{s}", .{ base, suffix });
    const quoted = try std.fmt.allocPrint(self.alloc, "\"{s}\"", .{source_text});
    const source_node = try self.arena.pushStrLit(.{ .raw = quoted, .value = source_text, .span = zero_sp });

    var specs = std.ArrayListUnmanaged(@import("ast").ImportSpecifier).empty;
    const wanted = [_]struct { imported: []const u8, local: []const u8, needed: bool }{
        .{ .imported = "jsxDEV", .local = "_jsxDEV", .needed = self.jsx_uses_jsxdev },
        .{ .imported = "jsx", .local = "_jsx", .needed = self.jsx_uses_jsx },
        .{ .imported = "jsxs", .local = "_jsxs", .needed = self.jsx_uses_jsxs },
        .{ .imported = "Fragment", .local = "_Fragment", .needed = self.jsx_uses_fragment },
    };
    for (wanted) |w| {
        if (!w.needed) continue;
        const imported_id = try self.arena.push(.{ .ident = .{ .name = w.imported, .span = zero_sp } });
        const local_id = try self.arena.push(.{ .ident = .{ .name = w.local, .span = zero_sp } });
        try specs.append(self.alloc, .{
            .kind = .named,
            .local = local_id,
            .imported = imported_id,
            .is_type_only = false,
            .span = zero_sp,
        });
    }
    return try self.arena.pushImportDecl(.{
        .specifiers = try specs.toOwnedSlice(self.alloc),
        .source = source_node,
        .is_type_only = false,
        .attributes = &.{},
        .span = zero_sp,
    });
}

pub fn transformJsxToAst(self: *Parser, src: []const u8, span: @import("ast").Span) anyerror!@import("ast").NodeId {
    var i: usize = 0;
    return self.jsxParseElementNode(src, &i, span);
}


pub fn jsxReadName(self: *Parser, src: []const u8, i: *usize) []const u8 {
    _ = self;
    const start = i.*;
    while (i.* < src.len) {
        const c = src[i.*];
        if (std.ascii.isAlphanumeric(c) or c == '_' or c == '$' or c == '.' or c == '-' or c == ':') {
            i.* += 1;
        } else break;
    }
    if (i.* == start) return "";
    return src[start..i.*];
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

pub fn jsxNameToNode(self: *Parser, name: []const u8, span: @import("ast").Span) anyerror!@import("ast").NodeId {
    if (name.len == 0) {
        return self.arena.pushStrLit(.{ .raw = "\"\"", .value = "", .span = span });
    }
    const has_colon = std.mem.indexOfScalar(u8, name, ':') != null;
    const is_intrinsic = name[0] >= 'a' and name[0] <= 'z' and std.mem.indexOfScalar(u8, name, '.') == null;
    if (is_intrinsic or has_colon) {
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


pub fn jsxParseEmbeddedExpr(self: *Parser, expr_src: []const u8, fallback_span: @import("ast").Span) anyerror!?@import("ast").NodeId {
    const trimmed = std.mem.trim(u8, expr_src, " \t\n\r");
    if (trimmed.len == 0) return null;
    if (isValidIdent(trimmed)) {
        if (std.mem.eql(u8, trimmed, "true")) return try self.arena.push(.{ .bool_lit = .{ .value = true, .span = fallback_span } });
        if (std.mem.eql(u8, trimmed, "false")) return try self.arena.push(.{ .bool_lit = .{ .value = false, .span = fallback_span } });
        if (std.mem.eql(u8, trimmed, "null")) return try self.arena.push(.{ .null_lit = .{ .span = fallback_span } });
        if (!std.mem.eql(u8, trimmed, "this") and !std.mem.eql(u8, trimmed, "await") and !std.mem.eql(u8, trimmed, "yield")) {
            return try self.arena.push(.{ .ident = .{ .name = trimmed, .span = fallback_span } });
        }
    }
    var sub_diags = diagnostics.DiagnosticList{};
    var sub = Parser.init(expr_src, self.filename, self.arena, self.alloc, &sub_diags, self.opts);
    sub.expr_depth = self.expr_depth + 1;
    sub.stmt_depth = self.stmt_depth + 1;
    sub.await_ctx = self.await_ctx;
    sub.gen_ctx = self.gen_ctx;
    if (sub.cur.kind == .eof) return null;
    const parsed = sub.parseExpr() catch {
        return try self.arena.push(.{ .raw_js = .{ .code = expr_src, .span = fallback_span } });
    };
    if (sub.cur.kind != .eof or sub_diags.hasErrors()) {
        return try self.arena.push(.{ .raw_js = .{ .code = expr_src, .span = fallback_span } });
    }
    self.jsx_uses_jsx = self.jsx_uses_jsx or sub.jsx_uses_jsx;
    self.jsx_uses_jsxs = self.jsx_uses_jsxs or sub.jsx_uses_jsxs;
    self.jsx_uses_jsxdev = self.jsx_uses_jsxdev or sub.jsx_uses_jsxdev;
    self.jsx_uses_fragment = self.jsx_uses_fragment or sub.jsx_uses_fragment;
    self.saw_decorators = self.saw_decorators or sub.saw_decorators;
    self.saw_imports = self.saw_imports or sub.saw_imports;
    self.saw_module_specifier = self.saw_module_specifier or sub.saw_module_specifier;
    return parsed;
}

pub fn jsxBuildCallNode(
    self: *Parser,
    tag_node: @import("ast").NodeId,
    props_list: *std.ArrayListUnmanaged(@import("ast").ObjectProp),
    children: []const @import("ast").NodeId,
    span: @import("ast").Span,
) anyerror!@import("ast").NodeId {
    if (self.opts.jsx_automatic) {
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
        const is_static_children = children.len > 1;
        if (children.len == 1) {
            const key = try self.arena.push(.{ .ident = .{ .name = "children", .span = span } });
            try props_list.append(self.alloc, .{ .kv = .{ .key = key, .value = children[0], .computed = false, .span = span } });
        } else if (children.len > 1) {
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
            const lc = lexer_mod.token.lineColAt(self.lx.src, span.start);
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
    const callee = try self.jsxDottedExprToNode(self.jsxFactoryExpr(), span);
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

pub fn jsxParseElementNode(self: *Parser, src: []const u8, i: *usize, span: @import("ast").Span) anyerror!@import("ast").NodeId {
    skipWs(src, i);
    if (i.* >= src.len or src[i.*] != '<') {
        return self.arena.push(.{ .null_lit = .{ .span = span } });
    }
    i.* += 1; // <
    var props: std.ArrayListUnmanaged(@import("ast").ObjectProp) = .empty;
    if (i.* < src.len and src[i.*] == '>') {
        i.* += 1; // >
        const children = try self.jsxParseChildrenNodes(src, i, span);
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
    const name = self.jsxReadName(src, i);
    const tag_node = try self.jsxNameToNode(name, span);
    skipWs(src, i);
    if (self.opts.typescript and i.* < src.len and src[i.*] == '<') {
        var depth: u32 = 1;
        i.* += 1;
        while (i.* < src.len and depth > 0) {
            const c = src[i.*];
            if (c == '<') depth += 1 else if (c == '>') depth -= 1;
            i.* += 1;
        }
    }
    try self.jsxParseAttrsNodes(src, i, &props, span);
    skipWs(src, i);
    var self_closing = false;
    if (i.* + 1 < src.len and src[i.*] == '/' and src[i.* + 1] == '>') {
        self_closing = true;
        i.* += 2;
    } else if (i.* < src.len and src[i.*] == '>') {
        i.* += 1;
    }
    if (self_closing) {
        return self.jsxBuildCallNode(tag_node, &props, &.{}, span);
    }
    const children = try self.jsxParseChildrenNodes(src, i, span);
    skipWs(src, i);
    if (i.* < src.len and src[i.*] == '<') {
        i.* += 1;
        if (i.* < src.len and src[i.*] == '/') i.* += 1;
        while (i.* < src.len and (std.ascii.isAlphanumeric(src[i.*]) or src[i.*] == '.' or src[i.*] == '_' or src[i.*] == '$' or src[i.*] == '-' or src[i.*] == ':')) i.* += 1;
        skipWs(src, i);
        if (i.* < src.len and src[i.*] == '>') i.* += 1;
    }
    return self.jsxBuildCallNode(tag_node, &props, children, span);
}

pub fn jsxParseAttrsNodes(
    self: *Parser,
    src: []const u8,
    i: *usize,
    props: *std.ArrayListUnmanaged(@import("ast").ObjectProp),
    span: @import("ast").Span,
) anyerror!void {
    while (true) {
        skipWs(src, i);
        if (i.* >= src.len) break;
        if (src[i.*] == '>' or src[i.*] == '/') break;
        if (src[i.*] == '{') {
            i.* += 1; // {
            const expr_src = scanBraceExpr(src, i);
            const trimmed = std.mem.trimStart(u8, expr_src, " \t\n\r");
            if (std.mem.startsWith(u8, trimmed, "...")) {
                const spread_src = trimmed[3..];
                if (try self.jsxParseEmbeddedExpr(spread_src, span)) |spread_node| {
                    try props.append(self.alloc, .{ .spread = spread_node });
                }
            }
            continue;
        }
        const name = self.jsxReadName(src, i);
        if (name.len == 0) {
            i.* += 1;
            continue;
        }
        const key = if (isValidIdent(name))
            try self.arena.push(.{ .ident = .{ .name = name, .span = span } })
        else blk: {
            const raw_key = try std.fmt.allocPrint(self.alloc, "\"{s}\"", .{name});
            break :blk try self.arena.pushStrLit(.{ .raw = raw_key, .value = name, .span = span });
        };
        skipWs(src, i);
        if (i.* < src.len and src[i.*] == '=') {
            i.* += 1;
            skipWs(src, i);
            var val_node: @import("ast").NodeId = undefined;
            if (i.* < src.len and (src[i.*] == '"' or src[i.*] == '\'')) {
                const q = src[i.*];
                i.* += 1;
                const vstart = i.*;
                while (i.* < src.len and src[i.*] != q) i.* += 1;
                const vraw = src[vstart..i.*];
                if (i.* < src.len) i.* += 1;
                const escaped = try escapeString(self.alloc, vraw);
                const raw_lit = try std.fmt.allocPrint(self.alloc, "\"{s}\"", .{escaped});
                val_node = try self.arena.pushStrLit(.{ .raw = raw_lit, .value = vraw, .span = span });
            } else if (i.* < src.len and src[i.*] == '{') {
                i.* += 1;
                const expr_src = scanBraceExpr(src, i);
                val_node = (try self.jsxParseEmbeddedExpr(expr_src, span)) orelse
                    try self.arena.push(.{ .bool_lit = .{ .value = true, .span = span } });
            } else if (i.* < src.len and src[i.*] == '<') {
                val_node = try self.jsxParseElementNode(src, i, span);
            } else {
                val_node = try self.arena.push(.{ .bool_lit = .{ .value = true, .span = span } });
            }
            try props.append(self.alloc, .{ .kv = .{ .key = key, .value = val_node, .computed = false, .span = span } });
        } else {
            const val_node = try self.arena.push(.{ .bool_lit = .{ .value = true, .span = span } });
            try props.append(self.alloc, .{ .kv = .{ .key = key, .value = val_node, .computed = false, .span = span } });
        }
    }
}

pub fn jsxParseChildrenNodes(self: *Parser, src: []const u8, i: *usize, span: @import("ast").Span) anyerror![]@import("ast").NodeId {
    var children: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
    while (i.* < src.len) {
        skipWs(src, i);
        if (i.* >= src.len) break;
        if (src[i.*] == '<' and i.* + 1 < src.len and src[i.* + 1] == '/') break;
        if (src[i.*] == '<') {
            const child = try self.jsxParseElementNode(src, i, span);
            try children.append(self.alloc, child);
            continue;
        }
        if (src[i.*] == '{') {
            i.* += 1;
            const expr_src = scanBraceExpr(src, i);
            const trimmed = std.mem.trimStart(u8, expr_src, " \t\n\r");
            if (std.mem.startsWith(u8, trimmed, "...")) {
                if (try self.jsxParseEmbeddedExpr(trimmed[3..], span)) |spread_node| {
                    try children.append(self.alloc, try self.arena.push(.{ .spread_elem = .{ .argument = spread_node, .span = span } }));
                }
            } else if (try self.jsxParseEmbeddedExpr(expr_src, span)) |expr_node| {
                try children.append(self.alloc, expr_node);
            }
            continue;
        }
        const start = i.*;
        while (i.* < src.len) {
            const c = src[i.*];
            if (c == '<' or c == '{') break;
            i.* += 1;
        }
        if (i.* > start) {
            const text = src[start..i.*];
            const trimmed = std.mem.trim(u8, text, " \t\n\r");
            if (trimmed.len > 0) {
                const escaped = try escapeString(self.alloc, trimmed);
                const raw_lit = try std.fmt.allocPrint(self.alloc, "\"{s}\"", .{escaped});
                const lit = try self.arena.pushStrLit(.{ .raw = raw_lit, .value = trimmed, .span = span });
                try children.append(self.alloc, lit);
            }
        }
    }
    return children.toOwnedSlice(self.alloc);
}


