const std = @import("std");
const ast = @import("ast");
const lexer_mod = @import("lexer");
const diagnostics = @import("diagnostics");
const ops = @import("./ops.zig");
const Parser = @import("./state.zig").Parser;
const TypeSkipper = @import("./type_skipper.zig").TypeSkipper;

fn expr_span(arena: *ast.Arena, id: ast.NodeId) ast.Span {
    return arena.get(id).span();
}
fn left_span(arena: *ast.Arena, id: ast.NodeId) ast.Span {
    return expr_span(arena, id);
}
pub fn skipToSemicolonOrBrace(self: *Parser) void {
    var depth: u32 = 0;
    while (self.cur.kind != .eof and !self.step_budget_exceeded) {
        if (self.cur.kind == .lbrace) depth += 1;
        if (self.cur.kind == .rbrace) {
            if (depth > 0) {
                depth -= 1;
                self.advance();
                continue;
            }
            self.advance();
            continue;
        }
        if (depth == 0 and self.cur.kind == .semicolon) {
            self.advance();
            break;
        }
        self.advance();
    }
}
pub fn skipBalancedBlock(self: *Parser) void {
    var seen_brace = false;
    var depth: u32 = 0;
    while (self.cur.kind != .eof and !self.step_budget_exceeded) {
        if (self.cur.kind == .lbrace) {
            depth += 1;
            seen_brace = true;
            self.advance();
            continue;
        }
        if (self.cur.kind == .rbrace) {
            if (depth > 0) {
                depth -= 1;
                self.advance();
                if (depth == 0 and seen_brace) break;
                continue;
            }
            break;
        }
        if (depth == 0 and self.cur.kind == .semicolon and !seen_brace) {
            self.advance();
            break;
        }
        self.advance();
    }
}
pub fn skipTsConstruct(self: *Parser) void {
    if (self.cur.kind == .kw_interface) return withSkipper(self, TypeSkipper.skipInterface);
    if (self.cur.kind == .kw_type) {
        _ = withSkipper(self, TypeSkipper.skipTypeAlias);
        return;
    }
    if (self.cur.kind == .kw_enum) {
        self.advance();
        if (self.cur.kind == .ident) self.advance();
        if (self.cur.kind == .lbrace) self.skipBalanced(.lbrace, .rbrace);
        return;
    }
    if (self.cur.kind == .kw_namespace or self.cur.kind == .kw_module) {
        self.advance();
        if (self.cur.kind == .ident or self.cur.kind == .string) self.advance();
        if (self.cur.kind == .lbrace) self.skipBalanced(.lbrace, .rbrace);
        return;
    }
    if (self.cur.kind == .kw_declare or self.cur.kind == .kw_abstract) {
        self.advance();
        _ = self.parseStatement() catch @as(@import("ast").NodeId, 0);
        return;
    }
    self.advance();
}

pub fn skipBalanced(self: *Parser, open: lexer_mod.TokenKind, close: lexer_mod.TokenKind) void {
    if (self.cur.kind != open) return;
    var depth: u32 = 0;
    while (self.cur.kind != .eof and !self.step_budget_exceeded) {
        if (self.cur.kind == open) depth += 1;
        if (self.cur.kind == close) {
            depth -= 1;
            self.advance();
            if (depth == 0) break;
            continue;
        }
        self.advance();
    }
}
/// Runs `method` of `TypeSkipper` from the current token and continues parsing where it stopped.
fn withSkipper(self: *Parser, comptime method: anytype) @typeInfo(@TypeOf(method)).@"fn".return_type.? {
    var skipper = typeSkipper(self);
    defer {
        self.step_budget = skipper.steps;
        self.lx = skipper.lx;
        self.cur = skipper.cur;
        self.prev_end = skipper.prev_end;
    }
    return method(&skipper);
}

pub fn typeSkipper(self: *const Parser) TypeSkipper {
    return .{ .lx = self.lx, .cur = self.cur, .prev_end = self.prev_end, .steps = self.step_budget };
}

pub fn skipTypeParams(self: *Parser) void {
    withSkipper(self, TypeSkipper.skipTypeParams);
}

/// Consumes the current `<...>` if it is a list of type arguments, else leaves it alone.
pub fn eatTypeArgs(self: *Parser) bool {
    if (!self.opts.typescript or (self.cur.kind != .lt and self.cur.kind != .lt2)) return false;
    if (self.cur.span.start < self.no_gt_until) return false;
    if (std.mem.indexOfScalarPos(u8, self.src, self.cur.span.end, '>') == null) {
        self.no_gt_until = @intCast(self.src.len);
        return false;
    }
    var skipper = typeSkipper(self);
    if (!skipper.skipTypeArgs()) {
        self.step_budget = skipper.steps;
        return false;
    }
    self.step_budget = skipper.steps;
    self.lx = skipper.lx;
    self.cur = skipper.cur;
    self.prev_end = skipper.prev_end;
    return true;
}

pub fn skipType(self: *Parser) void {
    withSkipper(self, TypeSkipper.skipType);
}

pub fn readSlashAsDivision(self: *Parser) void {
    withSkipper(self, TypeSkipper.readSlashAsDivision);
}

pub fn parseTsType(self: *Parser) anyerror!@import("ast").NodeId {
    const start = self.cur.span;
    self.skipType();
    const sp = @import("ast").Span{ .start = start.start, .end = self.cur.span.start };
    return try self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
}
