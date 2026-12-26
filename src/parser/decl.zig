const std = @import("std");
const ast = @import("ast");
const lexer_mod = @import("lexer");
const diagnostics = @import("diagnostics");
const ops = @import("./ops.zig");
const jsx_helpers = @import("./jsx.zig");
const Parser = @import("./state.zig").Parser;

fn expr_span(arena: *ast.Arena, id: ast.NodeId) ast.Span {
    return arena.get(id).span();
}
fn left_span(arena: *ast.Arena, id: ast.NodeId) ast.Span {
    return expr_span(arena, id);
}
pub fn parseFnDeclStmt(self: *Parser, is_async: bool) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    if (self.cur.kind == .kw_function) self.advance();
    var is_generator = false;
    if (self.cur.kind == .star) {
        is_generator = true;
        self.advance();
    }
    const saved_ctx = self.enterFunctionCtx(is_async, is_generator);
    defer self.restoreFunctionCtx(saved_ctx);
    var id: ?@import("ast").NodeId = null;
    if (ops.isBindingNameKind(self.cur.kind)) {
        if (!self.opts.typescript and saved_ctx.await_ctx and self.cur.kind == .kw_await) {
            return self.reportError(self.cur.span, "Cannot use 'await' as an identifier in an async context");
        }
        id = try self.parseIdentExpr();
    }
    if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
    try self.expect(.lparen);
    const params = try self.parseFnParams();
    try self.expect(.rparen);
    var return_type: ?@import("ast").NodeId = null;
    if (self.opts.typescript and self.cur.kind == .colon) {
        self.advance();
        return_type = try self.parseTsType();
    }
    var is_ambient = false;
    const body: @import("ast").NodeId = blk: {
        if (self.opts.typescript and self.cur.kind != .lbrace) {
            if (self.cur.kind == .semicolon) self.advance();
            is_ambient = true;
            break :blk try self.arena.push(.{ .block = .{ .body = &.{}, .span = self.cur.span } });
        }
        break :blk try self.parseBlock();
    };
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start};
    return try self.pushFnDecl(.{
        .id = id,
        .type_params = &.{},
        .params = params.ids,
        .param_decorators = params.decorators,
        .param_types = params.types,
        .param_defaults = params.defaults,
        .param_access = params.access,
        .param_readonly = params.readonly,
        .body = body,
        .return_type = return_type,
        .is_async = is_async,
        .is_generator = is_generator,
        .is_declare = is_ambient,
        .span = sp,
    });
}
pub fn parseFunctionExpression(self: *Parser, is_async: bool, sp0: @import("ast").Span) anyerror!@import("ast").NodeId {
    var is_generator = false;
    if (self.cur.kind == .star) {
        is_generator = true;
        self.advance();
    }
    const saved_ctx = self.enterFunctionCtx(is_async, is_generator);
    defer self.restoreFunctionCtx(saved_ctx);
    var id: ?@import("ast").NodeId = null;
    if (ops.isBindingNameKind(self.cur.kind)) {
        if (is_async and self.cur.kind == .kw_await) {
            return self.reportError(self.cur.span, "Cannot use 'await' as an identifier in an async context");
        }
        id = try self.parseIdentExpr();
    }
    if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
    try self.expect(.lparen);
    const params = try self.parseFnParams();
    try self.expect(.rparen);
    var return_type: ?@import("ast").NodeId = null;
    if (self.opts.typescript and self.cur.kind == .colon) {
        self.advance();
        return_type = try self.parseTsType();
    }
    const body = try self.parseBlock();
    return try self.pushFnExpr(.{
        .id = id,
        .type_params = &.{},
        .params = params.ids,
        .param_decorators = params.decorators,
        .param_types = params.types,
        .param_defaults = params.defaults,
        .param_access = params.access,
        .param_readonly = params.readonly,
        .body = body,
        .return_type = return_type,
        .is_async = is_async,
        .is_generator = is_generator,
        .span = sp0,
    });
}

pub fn parseClassDeclStmt(self: *Parser) anyerror!@import("ast").NodeId {
    return self.parseClassDeclStmtWithDecorators(&.{});
}

pub fn bracketGroupFollowedByMethodParams(self: *Parser) bool {
    var lx = self.lx;
    var depth: u32 = 1;
    var scanned: u32 = 0;
    while (scanned < 8192) : (scanned += 1) {
        switch (lx.next().kind) {
            .lbracket => depth += 1,
            .rbracket => {
                depth -= 1;
                if (depth == 0) {
                    if (lx.next().kind != .lparen) return false;
                    var pdepth: u32 = 1;
                    var scanned2: u32 = 0;
                    while (scanned2 < 8192) : (scanned2 += 1) {
                        switch (lx.next().kind) {
                            .lparen => pdepth += 1,
                            .rparen => {
                                pdepth -= 1;
                                if (pdepth == 0) {
                                    const n = lx.next().kind;
                                    return n == .colon or n == .lbrace;
                                }
                            },
                            .eof => return false,
                            else => {},
                        }
                    }
                    return false;
                }
            },
            .eof => return false,
            else => {},
        }
    }
    return false;
}

pub fn bracketGroupFollowedByColon(self: *Parser) bool {
    var lx = self.lx;
    var depth: u32 = 1;
    var scanned: u32 = 0;
    while (scanned < 8192) : (scanned += 1) {
        switch (lx.next().kind) {
            .lbracket => depth += 1,
            .rbracket => {
                depth -= 1;
                if (depth == 0) return lx.next().kind == .colon;
            },
            .eof => return false,
            else => {},
        }
    }
    return false;
}

pub fn bracketFollowedByMemberEnd(self: *Parser) bool {
    var lx = self.lx;
    var depth: u32 = 1;
    var scanned: u32 = 0;
    while (scanned < 8192) : (scanned += 1) {
        switch (lx.next().kind) {
            .lbracket => depth += 1,
            .rbracket => {
                depth -= 1;
                if (depth == 0) {
                    return switch (lx.next().kind) {
                        .lparen, .eq, .colon, .semicolon, .lbrace => true,
                        else => false,
                    };
                }
            },
            .eof => return false,
            else => {},
        }
    }
    return false;
}

pub fn parseDecoratorList(self: *Parser) anyerror![]@import("ast").NodeId {
    if (self.cur.kind == .at) self.saw_decorators = true;
    const saved_in_decorator = self.in_decorator;
    self.in_decorator = true;
    defer self.in_decorator = saved_in_decorator;
    var decorators = std.ArrayListUnmanaged(@import("ast").NodeId).empty;
    while (self.cur.kind == .at) {
        self.advance();
        const dec = if (self.cur.kind == .kw_await or self.cur.kind == .kw_yield)
            try self.parsePostfix()
        else
            try self.parseUnary();
        try decorators.append(self.alloc, dec);
        if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
    }
    return decorators.toOwnedSlice(self.alloc);
}

pub fn peekIsIndexSignature(self: *Parser) bool {
    var lx = self.lx;
    if (lx.next().kind != .ident) return false;
    var t = lx.next().kind;
    if (t == .question) t = lx.next().kind;
    return t == .colon;
}

pub fn ltStartsTypeArgsCall(self: *Parser) bool {
    var lx = self.lx;
    var depth: u32 = 1; // the current `<`
    var scanned: u32 = 0;
    while (scanned < 4096) : (scanned += 1) {
        const t = lx.next();
        switch (t.kind) {
            .lt => depth += 1,
            .gt => {
                depth -= 1;
                if (depth == 0) {
                    const n = lx.next().kind;
                    return n == .lparen or n == .question_dot or n == .template_no_sub or n == .template_head or (self.in_decorator and n == .rparen);
                }
            },
            .gt2, .gt2_eq => {
                depth -= @min(depth, 2);
                if (depth == 0) {
                    const n = lx.next().kind;
                    return n == .lparen or n == .question_dot or n == .template_no_sub or n == .template_head or (self.in_decorator and n == .rparen);
                }
            },
            .gt3, .gt3_eq => {
                depth -= @min(depth, 3);
                if (depth == 0) {
                    const n = lx.next().kind;
                    return n == .lparen or n == .question_dot or n == .template_no_sub or n == .template_head or (self.in_decorator and n == .rparen);
                }
            },
            .eof => return false,
            else => {},
        }
    }
    return false;
}

pub fn parseClassDeclStmtWithDecorators(self: *Parser, decorators: []@import("ast").NodeId) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    self.advance(); // class
    var id: ?@import("ast").NodeId = null;
    if (ops.isBindingNameKind(self.cur.kind)) id = try self.parseIdentExpr();
    if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
    var super_class: ?@import("ast").NodeId = null;
    if (self.cur.kind == .kw_extends) {
        self.advance();
        super_class = try self.parseUnary();
        if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();
        if (self.cur.kind == .comma) self.advance();
    }
    if (self.opts.typescript and self.cur.kind == .kw_implements) {
        self.advance();
        while (self.cur.kind != .lbrace and self.cur.kind != .eof) {
            const before = self.cur.span.start;
            _ = try self.parseTsType();
            if (self.cur.kind == .comma) {
                self.advance();
            } else if (self.cur.span.start == before) {
                return error.ParseError;
            }
        }
    }
    const body = try self.parseClassBody();
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start};
    return try self.pushClassDecl(.{ .id = id, .type_params = &.{}, .super_class = super_class, .body = body, .decorators = decorators, .span = sp });
}

pub const FnParams = struct {
    ids: []@import("ast").NodeId,
    types: []?@import("ast").NodeId,
    defaults: []?@import("ast").NodeId,
    decorators: []const []const @import("ast").NodeId,
    access: []?@import("ast").Accessibility,
    readonly: []bool,
};
pub fn parseFnParams(self: *Parser) anyerror!FnParams {
    var ids: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
    var types: std.ArrayListUnmanaged(?@import("ast").NodeId) = .empty;
    var defaults: std.ArrayListUnmanaged(?@import("ast").NodeId) = .empty;
    var decorators: std.ArrayListUnmanaged([]const @import("ast").NodeId) = .empty;
    var access: std.ArrayListUnmanaged(?@import("ast").Accessibility) = .empty;
    var readonly: std.ArrayListUnmanaged(bool) = .empty;

    while (self.cur.kind != .rparen and self.cur.kind != .eof) {
        if (self.eat(.comma)) continue;
        const param_decorators = if (self.opts.decorators)
            try self.parseDecoratorList()
        else
            &.{};

        var param_access: ?@import("ast").Accessibility = null;
        var param_readonly = false;
        if (self.opts.typescript) {
            while (true) {
                switch (self.cur.kind) {
                    .kw_readonly => {
                        param_readonly = true;
                        self.advance();
                    },
                    .kw_override, .kw_abstract, .kw_declare, .kw_static => {
                        if (!ops.isParamNameStartKind(self.lx.peek().kind)) break;
                        self.advance();
                    },
                    .ident => {
                        const maybe_access = ops.accessibilityFromName(self.cur.raw);
                        if (maybe_access == null or !ops.isParamNameStartKind(self.lx.peek().kind)) break;
                        param_access = maybe_access;
                        self.advance();
                    },
                    else => break,
                }
            }
        }

        if (self.eat(.dotdotdot)) {
            const id = try self.parseBindingPattern();
            const rest = try self.arena.push(.{ .rest_elem = .{
                .argument = id,
                .span = self.arena.get(id).span(),
            } });
            try ids.append(self.alloc, rest);
            try types.append(self.alloc, null);
            if (self.cur.kind == .question) self.advance();
            if (self.cur.kind == .colon and self.opts.typescript) {
                self.advance();
                _ = try self.parseTsType();
            }
            if (self.cur.kind == .eq) {
                if (!self.opts.typescript) {
                    return self.reportError(self.cur.span, "Rest parameter may not have a default initializer");
                }
                self.advance();
                _ = try self.parseAssign();
            }
            try defaults.append(self.alloc, null);
            try decorators.append(self.alloc, param_decorators);
            try access.append(self.alloc, param_access);
            try readonly.append(self.alloc, param_readonly);
            if (self.cur.kind == .comma and !self.opts.typescript) {
                return self.reportError(self.cur.span, "Rest parameter must be last formal parameter");
            }
            if (!self.eat(.comma)) break;
            continue;
        }

        if (ids.items.len == 0 and self.cur.kind == .kw_this) {
            self.advance();
            if (self.cur.kind == .question) self.advance();
            if (self.cur.kind == .bang) self.advance();
            if (self.opts.typescript and self.cur.kind == .colon) {
                self.advance();
                _ = try self.parseTsType();
            }
            if (self.cur.kind == .eq) {
                self.advance();
                _ = try self.parseAssign();
            }
            if (!self.eat(.comma)) break;
            continue;
        }

        const id = try self.parseBindingPattern();
        if (self.await_ctx) {
            const pnode = self.arena.get(id).*;
            if (pnode == .ident and std.mem.eql(u8, pnode.ident.name, "await")) {
                return self.reportError(pnode.ident.span, "Cannot use 'await' as an identifier in an async context");
            }
        }
        try ids.append(self.alloc, id);
        var t: ?@import("ast").NodeId = null;
        if (self.opts.typescript and self.cur.kind == .bang) self.advance();
        if (self.cur.kind == .question) self.advance();
        if (self.cur.kind == .colon and self.opts.typescript) {
            self.advance();
            t = try self.parseTsType();
        }
        var default_node: ?@import("ast").NodeId = null;
        if (self.cur.kind == .eq) {
            self.advance();
            default_node = try self.parseAssign();
        }
        try types.append(self.alloc, t);
        try defaults.append(self.alloc, default_node);
        try decorators.append(self.alloc, param_decorators);
        try access.append(self.alloc, param_access);
        try readonly.append(self.alloc, param_readonly);
        if (!self.eat(.comma)) break;
    }
    return .{
        .ids = try ids.toOwnedSlice(self.alloc),
        .types = try types.toOwnedSlice(self.alloc),
        .defaults = try defaults.toOwnedSlice(self.alloc),
        .decorators = try decorators.toOwnedSlice(self.alloc),
        .access = try access.toOwnedSlice(self.alloc),
        .readonly = try readonly.toOwnedSlice(self.alloc),
    };
}

const isParamNameStartKind = ops.isParamNameStartKind;
const accessibilityFromName = ops.accessibilityFromName;

pub fn parseClassBody(self: *Parser) anyerror![]@import("ast").ClassMember {
    try self.expect(.lbrace);
    var members: std.ArrayListUnmanaged(@import("ast").ClassMember) = .empty;
    while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
        if (self.eat(.semicolon)) continue;

        var member_decorators: []@import("ast").NodeId = &.{};
        if (self.opts.decorators) {
            self.decorator_stop_at_computed = true;
            member_decorators = self.parseDecoratorList() catch |err| {
                self.decorator_stop_at_computed = false;
                return err;
            };
            self.decorator_stop_at_computed = false;
        }

        if (self.cur.kind == .kw_static and self.lx.peek().kind == .lbrace) {
            const key_span = self.cur.span;
            self.advance();
            const key = try self.arena.push(.{ .ident = .{ .name = "static", .span = key_span } });
            const body = try self.parseBlock();
            try members.append(self.alloc, .{
                .kind = .static_block,
                .key = key,
                .value = body,
                .type_ann = null,
                .is_declare = false,
                .is_static = true,
                .is_computed = false,
                .accessibility = null,
                .is_abstract = false,
                .is_readonly = false,
                .decorators = member_decorators,
                .span = key_span,
            });
            continue;
        }

        var is_static = false;
        var is_async = false;
        var is_generator = false;
        var is_readonly = false;
        var is_declare = false;
        var is_abstract = false;
        var is_accessor = false;
        var accessibility: ?@import("ast").Accessibility = null;
        var explicit_kind: ?@import("ast").ClassMemberKind = null;

        while (true) {
            switch (self.cur.kind) {
                .kw_static => {
                    if (!self.nextCanStartMemberName()) break;
                    is_static = true;
                    self.advance();
                },
                .kw_async => {
                    if (!self.nextCanStartMemberName()) break;
                    is_async = true;
                    self.advance();
                },
                .kw_get, .kw_set => {
                    if (!self.nextCanStartMemberName()) break;
                    if (self.opts.typescript and self.lx.peek().kind == .lt) break;
                    explicit_kind = if (self.cur.kind == .kw_get) .getter else .setter;
                    self.advance();
                },
                .kw_readonly => {
                    if (!self.nextCanStartMemberName()) break;
                    is_readonly = true;
                    self.advance();
                },
                .kw_abstract => {
                    if (!self.nextCanStartMemberName()) break;
                    is_abstract = true;
                    self.advance();
                },
                .kw_declare => {
                    if (!self.nextCanStartMemberName()) break;
                    is_declare = true;
                    self.advance();
                },
                .kw_override => {
                    if (!self.nextCanStartMemberName()) break;
                    self.advance();
                },
                .kw_accessor => {
                    if (!self.nextCanStartMemberName()) break;
                    is_accessor = true;
                    self.advance();
                },
                .star => {
                    is_generator = true;
                    self.advance();
                },
                .ident => {
                    const access = ops.accessibilityFromName(self.cur.raw) orelse break;
                    if (!self.nextCanStartMemberName()) break;
                    if (self.opts.typescript) {
                        switch (self.lx.peek().kind) {
                            .lt, .lparen, .eq, .colon, .question => break,
                            else => {},
                        }
                    }
                    accessibility = access;
                    self.advance();
                },
                else => break,
            }
        }

        if (self.eat(.semicolon)) continue;
        if (self.cur.kind == .rbrace) break;

        if (self.opts.typescript and self.cur.kind == .lbracket and self.peekIsIndexSignature()) {
            self.advance(); // [
            self.advance(); // parameter name
            if (self.cur.kind == .question) self.advance();
            self.advance(); // :
            self.skipType();
            try self.expect(.rbracket);
            if (self.cur.kind == .colon) {
                self.advance();
                self.skipType();
            }
            _ = self.eat(.semicolon);
            continue;
        }

        var key: @import("ast").NodeId = 0;
        var is_constructor = false;
        if (!is_static and explicit_kind == null and
            self.cur.kind == .ident and std.mem.eql(u8, self.cur.raw, "constructor") and
            self.lx.peek().kind == .lparen)
        {
            is_constructor = true;
            const sp = self.cur.span;
            key = try self.arena.push(.{ .ident = .{ .name = "constructor", .span = sp } });
            self.advance();
        } else if (self.cur.kind == .lparen and is_generator) {
            key = try self.arena.push(.{ .ident = .{ .name = "", .span = self.cur.span } });
        } else {
            key = try self.parsePropKey();
        }
        const key_is_computed = self.last_prop_key_computed;

        var member_optional = false;
        if (self.cur.kind == .question) {
            member_optional = true;
            self.advance();
        }
        if (self.opts.typescript and self.cur.kind == .bang) self.advance();
        if (self.opts.typescript and self.cur.kind == .lt) self.skipTypeParams();

        var value: ?@import("ast").NodeId = null;
        var field_type: ?@import("ast").NodeId = null;
        var kind: @import("ast").ClassMemberKind = if (is_constructor)
            .constructor
        else if (explicit_kind) |k|
            k
        else if (is_accessor)
            .auto_accessor
        else
            .field;

        if (self.cur.kind == .lparen) {
            if (is_async and is_constructor) {
                return self.reportError(self.arena.get(key).span(), "Constructor can't be an async method");
            }
            if (is_async and (explicit_kind == .getter or explicit_kind == .setter)) {
                return self.reportError(self.arena.get(key).span(), "'async' modifier cannot be used here.");
            }
            if (is_abstract and is_constructor) {
                return self.reportError(self.arena.get(key).span(), "'abstract' modifier can only appear on a class, method, or property declaration.");
            }
            if (is_abstract and accessibility == .private) {
                return self.reportError(self.arena.get(key).span(), "'private' modifier cannot be used with 'abstract' modifier.");
            }
            self.advance();
            const saved_await_ctx = self.enterFunctionCtx(is_async, is_generator);
            errdefer self.restoreFunctionCtx(saved_await_ctx);
            const pp = try self.parseFnParams();
            try self.expect(.rparen);
            var return_type: ?@import("ast").NodeId = null;
            if (self.opts.typescript and self.cur.kind == .colon) {
                self.advance();
                return_type = try self.parseTsType();
            }
            if (self.cur.kind == .lbrace) {
                if (is_abstract) {
                    const msg = if (explicit_kind == .getter or explicit_kind == .setter)
                        "Accessor cannot have an implementation because it is marked abstract."
                    else
                        "Method cannot have an implementation because it is marked abstract.";
                    return self.reportError(self.arena.get(key).span(), msg);
                }
                const body = try self.parseBlock();
                value = try self.pushFnExpr(.{
                    .id = null,
                    .type_params = &.{},
                    .params = pp.ids,
                    .param_decorators = pp.decorators,
                    .param_types = pp.types,
                    .param_defaults = pp.defaults,
                    .param_access = pp.access,
                    .param_readonly = pp.readonly,
                    .body = body,
                    .return_type = return_type,
                    .is_async = is_async,
                    .is_generator = is_generator,
                    .span = self.arena.get(key).span(),
                });
                if (!is_constructor and explicit_kind == null) kind = .method;
            } else {
                _ = self.eat(.semicolon);
                if (!is_constructor and explicit_kind == null) kind = .method;
            }
            self.restoreFunctionCtx(saved_await_ctx);
        } else {
            if (self.cur.kind == .colon) {
                self.advance();
                field_type = try self.parseTsType();
            }
            if (self.cur.kind == .eq) {
                self.advance();
                value = try self.parseAssign();
            }
            try self.eatSemicolonOrASI();
        }

        try members.append(self.alloc, .{
            .kind = kind,
            .key = key,
            .value = value,
            .type_ann = field_type,
            .is_optional = member_optional,
            .is_declare = is_declare,
            .is_static = is_static,
            .is_computed = key_is_computed,
            .accessibility = accessibility,
            .is_abstract = is_abstract,
            .is_readonly = is_readonly,
            .decorators = member_decorators,
            .span = self.arena.get(key).span(),
        });
    }
    try self.expect(.rbrace);
    return try members.toOwnedSlice(self.alloc);
}

pub fn nextCanStartMemberName(self: *Parser) bool {
    return switch (self.lx.peek().kind) {
        .lparen, .semicolon, .eq, .colon, .question, .rbrace => false,
        else => true,
    };
}


pub fn parseEnumDeclStmt(self: *Parser, is_const: bool) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    self.advance(); // enum
    var id: @import("ast").NodeId = 0;
    if (ops.isBindingNameKind(self.cur.kind)) id = try self.parseIdentExpr();
    if (self.cur.kind == .lbrace) {
        self.advance();
        var members: std.ArrayListUnmanaged(@import("ast").TsEnumMember) = .empty;
        while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
            const mid = switch (self.cur.kind) {
                .ident => try self.parseIdentExpr(),
                .string => blk: {
                    const raw = self.cur.raw;
                    const sp = self.cur.span;
                    self.advance();
                    break :blk try self.arena.pushStrLit(.{
                        .raw = raw,
                        .value = try self.stringValue(raw),
                        .span = sp,
                    });
                },
                .number => blk: {
                    const raw = self.cur.raw;
                    const sp = self.cur.span;
                    self.advance();
                    break :blk try self.arena.push(.{ .num_lit = .{ .raw = raw, .span = sp } });
                },
                else => if (ops.keywordName(self.cur.kind).len > 0) try self.parseIdentExpr() else return error.ParseError,
            };
            var initv: ?@import("ast").NodeId = null;
            if (self.cur.kind == .eq) {
                self.advance();
                initv = try self.parseCond(1);
            }
            const msp = @import("ast").Span{ .start = 0, .end = 0};
            try members.append(self.alloc, .{ .id = mid, .init = initv, .span = msp });
            if (!self.eat(.comma) and self.cur.kind != .rbrace) return error.ParseError;
        }
        try self.expect(.rbrace);
        const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start};
        return try self.arena.pushTsEnum(.{ .id = id, .members = try members.toOwnedSlice(self.alloc), .is_const = is_const, .span = sp });
    }
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start};
    return try self.arena.pushTsEnum(.{ .id = id, .members = &.{}, .is_const = is_const, .span = sp });
}
pub fn parseNamespaceDeclStmt(self: *Parser) anyerror!@import("ast").NodeId {
    const start_pos = self.cur.span.start;
    self.advance(); // namespace/module
    var id: ?@import("ast").NodeId = null;
    var dotted: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
    if (self.cur.kind == .ident or self.cur.kind == .string) {
        if (ops.isBindingNameKind(self.cur.kind)) id = try self.parseIdentExpr() else {
            const raw = self.cur.raw;
            const sp = self.cur.span;
            self.advance();
            id = try self.arena.pushStrLit(.{ .raw = raw, .value = try self.stringValue(raw), .span = sp });
        }
    }
    if (id) |first_id| {
        try dotted.append(self.alloc, first_id);
        while (self.eat(.dot)) {
            if (self.cur.kind != .ident) return error.ParseError;
            try dotted.append(self.alloc, try self.parseIdentExpr());
        }
    }
    var body: []@import("ast").NodeId = &.{};
    if (self.cur.kind == .lbrace) {
        self.advance();
        var stmts: std.ArrayListUnmanaged(@import("ast").NodeId) = .empty;
        while (self.cur.kind != .rbrace and self.cur.kind != .eof) {
            try stmts.append(self.alloc, try self.parseStatement());
        }
        try self.expect(.rbrace);
        body = try stmts.toOwnedSlice(self.alloc);
    }
    const sp = @import("ast").Span{ .start = start_pos, .end = self.cur.span.start};
    if (dotted.items.len > 1) {
        var current_body = body;
        var idx = dotted.items.len;
        var result: @import("ast").NodeId = 0;
        while (idx > 0) {
            idx -= 1;
            result = try self.arena.pushTsNamespace(.{ .id = dotted.items[idx], .body = current_body, .span = sp });
            current_body = try self.alloc.dupe(@import("ast").NodeId, &.{result});
        }
        return result;
    }
    const idnode = if (id) |i| i else try self.arena.push(.{ .ident = .{ .name = "ns", .span = sp } });
    return try self.arena.pushTsNamespace(.{ .id = idnode, .body = body, .span = sp });
}

