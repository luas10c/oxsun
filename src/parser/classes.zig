const std = @import("std");
const Lexer = @import("lexer").Lexer;
const Comment = @import("lexer").Lexer.Comment;
const tok = @import("lexer").token;
const ast = @import("ast");
const diagnostics = @import("diagnostics");
const types_mod = @import("types.zig");

const Token = tok.Token;
const TokenKind = tok.TokenKind;
const NodeId = ast.NodeId;
const NULL_NODE = ast.NULL_NODE;
const Diag = diagnostics;
const Parser = types_mod.Parser;
const ParseOptions = types_mod.ParseOptions;
const DeclKind = types_mod.DeclKind;
const ValueType = types_mod.ValueType;
const FnContext = types_mod.FnContext;
const LabelContext = types_mod.LabelContext;
const Binding = types_mod.Binding;
const Scope = types_mod.Scope;
const ParsedParams = types_mod.ParsedParams;
const ParamModifiers = types_mod.ParamModifiers;
const ImportAttributeClause = types_mod.ImportAttributeClause;
const BinPrec = types_mod.BinPrec;
const MemberModifiers = types_mod.MemberModifiers;
const LexerSnapshot = types_mod.LexerSnapshot;

const errors_mod = @import("errors.zig");
const expr_mod = @import("expressions.zig");
const guards_mod = @import("guards.zig");
const lexer_util = @import("lexer_util.zig");
const pat_mod = @import("patterns.zig");
const scope_mod = @import("scope.zig");
const stmt_mod = @import("statements.zig");
const ts_mod = @import("typescript.zig");

pub fn parseDecoratedClass(self: *Parser) !NodeId {
    const decs = try parseDecorators(self);
    if (lexer_util.check(self, .kw_export)) {
        _ = lexer_util.eat(self);
        const is_default = lexer_util.eatIf(self, .kw_default) != null;
        const class_id = try parseClassDecl(self);
        self.arena.getMut(class_id).class_decl.decorators = decs;
        const class_span = self.arena.get(class_id).span();
        if (is_default) {
            return self.arena.push(.{ .export_decl = .{
                .kind = .{ .default_decl = class_id },
                .span = class_span,
            } });
        }
        return self.arena.push(.{ .export_decl = .{
            .kind = .{ .decl = class_id },
            .span = class_span,
        } });
    }
    const class_id = try parseClassDecl(self);
    self.arena.getMut(class_id).class_decl.decorators = decs;
    return class_id;
}

pub fn parseDecorators(self: *Parser) ![]NodeId {
    var list = std.ArrayListUnmanaged(NodeId).empty;
    while (lexer_util.check(self, .at)) {
        _ = lexer_util.eat(self);
        const expr = try parseDecoratorExpr(self);
        try list.append(self.alloc, expr);
    }
    return list.toOwnedSlice(self.alloc);
}

pub fn parseDecoratorExpr(self: *Parser) !NodeId {
    if (lexer_util.check(self, .lparen)) {
        _ = lexer_util.eat(self);
        const expr = try expr_mod.parseExpr(self);
        _ = try lexer_util.expect(self, .rparen);
        return expr;
    }
    var expr = try expr_mod.parseIdent(self);
    // @Foo.Bar member access
    while (lexer_util.eatIf(self, .dot) != null) {
        const prop = try expr_mod.parseIdent(self);
        const prop_sp = self.arena.get(prop).span();
        const inner_sp = self.arena.get(expr).span();
        const sp = tok.Span{ .start = inner_sp.start, .end = prop_sp.end, .line = inner_sp.line, .col = inner_sp.col };
        expr = try self.arena.push(.{ .member_expr = .{
            .object = expr,
            .prop = prop,
            .computed = false,
            .optional = false,
            .span = sp,
        } });
    }
    // @Foo() or @Foo.Bar() factory call
    if (lexer_util.check(self, .lparen)) {
        const call = try expr_mod.parseCallArgs(self);
        const inner_sp = self.arena.get(expr).span();
        const sp = tok.Span{ .start = inner_sp.start, .end = call.end, .line = inner_sp.line, .col = inner_sp.col };
        expr = try self.arena.push(.{ .call_expr = .{
            .callee = expr,
            .type_args = &.{},
            .args = call.args,
            .optional = false,
            .span = sp,
        } });
    }
    return expr;
}

fn canBeClassIdent(kind: tok.TokenKind) bool {
    return kind == .ident or switch (kind) {
        .kw_abstract, .kw_async, .kw_await, .kw_yield, .kw_type, .kw_declare, .kw_namespace, .kw_module, .kw_from, .kw_as, .kw_of, .kw_get, .kw_set, .kw_let, .kw_static => true,
        else => false,
    };
}

fn validateClassIdent(self: *Parser, id: NodeId) !void {
    const ident = self.arena.get(id).ident;
    if (pat_mod.isEscapedName(ident.name, "let") or
        pat_mod.isEscapedName(ident.name, "static") or
        pat_mod.isEscapedName(ident.name, "yield") or
        pat_mod.isEscapedName(ident.name, "eval") or
        pat_mod.isEscapedName(ident.name, "arguments") or
        pat_mod.isEscapedName(ident.name, "implements") or
        pat_mod.isEscapedName(ident.name, "interface") or
        pat_mod.isEscapedName(ident.name, "package") or
        pat_mod.isEscapedName(ident.name, "private") or
        pat_mod.isEscapedName(ident.name, "protected") or
        pat_mod.isEscapedName(ident.name, "public"))
    {
        try errors_mod.emitErrorAtSpan(self, ident.span, "invalid class name");
        return error.ParseError;
    }
    if (pat_mod.isEscapedName(ident.name, "await")) {
        const in_async = scope_mod.isInsideAsyncContext(self);
        if (in_async or self.opts.source_type == .module or self.static_block_depth > 0) {
            try errors_mod.emitErrorAtSpan(self, ident.span, "'await' cannot be used as class identifier");
            return error.ParseError;
        }
    }
    if (std.mem.indexOf(u8, ident.name, "\\u") != null and pat_mod.isReservedIdentName(ident.name)) {
        try errors_mod.emitErrorAtSpan(self, ident.span, "escaped reserved word cannot be used as class identifier");
        return error.ParseError;
    }
}

pub fn parseClassDecl(self: *Parser) !NodeId {
    self.class_depth += 1;
    defer self.class_depth -= 1;
    const is_abstract = lexer_util.cur(self).kind == .kw_abstract;
    if (is_abstract) _ = lexer_util.eat(self);
    const kw = try lexer_util.expect(self, .kw_class);
    const id: ?NodeId = if (canBeClassIdent(lexer_util.cur(self).kind)) try expr_mod.parseIdentOrKeywordAsIdent(self) else null;
    if (id) |class_id| {
        try validateClassIdent(self, class_id);
    }
    const type_params: []ast.TsTypeParam = if (self.opts.typescript and lexer_util.check(self, .lt)) try ts_mod.parseTsTypeParams(self) else &.{};
    if (id) |class_id| {
        try scope_mod.declareIdentifierNode(self, class_id, .class_decl);
    }
    const super_class: ?NodeId = if (lexer_util.eatIf(self, .kw_extends) != null) blk: {
        const sc = try parseClassHeritageExpr(self);
        if (self.opts.typescript and lexer_util.check(self, .lt)) _ = try ts_mod.parseTsTypeArgs(self);
        break :blk sc;
    } else null;
    if (self.opts.typescript and lexer_util.check(self, .kw_implements)) {
        _ = lexer_util.eat(self);
        _ = try ts_mod.parseTsTypeList(self);
    }
    const body_res = try parseClassBodyWithEnd(self);
    return self.arena.push(.{ .class_decl = .{ .id = id, .type_params = type_params, .super_class = super_class, .body = body_res.members, .decorators = &.{}, .span = .{ .start = kw.span.start, .end = body_res.end, .line = 0, .col = 0 } } });
}

pub fn parseClassExpr(self: *Parser) !NodeId {
    self.class_depth += 1;
    defer self.class_depth -= 1;
    const kw = lexer_util.eat(self);
    const id: ?NodeId = if (canBeClassIdent(lexer_util.cur(self).kind)) try expr_mod.parseIdentOrKeywordAsIdent(self) else null;
    if (id) |class_id| {
        try validateClassIdent(self, class_id);
    }
    const type_params: []ast.TsTypeParam = if (self.opts.typescript and lexer_util.check(self, .lt)) try ts_mod.parseTsTypeParams(self) else &.{};
    const super_class: ?NodeId = if (lexer_util.eatIf(self, .kw_extends) != null) blk: {
        const sc = try parseClassHeritageExpr(self);
        if (self.opts.typescript and lexer_util.check(self, .lt)) _ = try ts_mod.parseTsTypeArgs(self);
        break :blk sc;
    } else null;
    const body_res = try parseClassBodyWithEnd(self);
    return self.arena.push(.{ .class_expr = .{ .id = id, .type_params = type_params, .super_class = super_class, .body = body_res.members, .span = .{ .start = kw.span.start, .end = body_res.end, .line = 0, .col = 0 } } });
}

pub fn parseClassHeritageExpr(self: *Parser) !NodeId {
    return expr_mod.parseCallMember(self);
}

pub fn parseClassBody(self: *Parser) ![]ast.ClassMember {
    const saved_strict = self.opts.is_strict;
    self.opts.is_strict = true;
    defer self.opts.is_strict = saved_strict;

    _ = try lexer_util.expect(self, .lbrace);
    var members = std.ArrayListUnmanaged(ast.ClassMember).empty;
    const SeenClassField = struct {
        name: []const u8,
        is_static: bool,
        kind: ast.ClassMemberKind,
    };
    var seen_fields = std.ArrayListUnmanaged(SeenClassField).empty;
    defer seen_fields.deinit(self.alloc);
    var has_constructor_impl = false;
    while (!lexer_util.check(self, .rbrace) and !lexer_util.check(self, .eof)) {
        try guards_mod.checkIterations(self);
        _ = lexer_util.eatIf(self, .semicolon);
        if (lexer_util.check(self, .rbrace)) break;
        const member = try parseClassMember(self);

        if (member.kind == .constructor and !member.is_static and member.value != null) {
            if (has_constructor_impl) {
                try errors_mod.emitErrorAtSpan(self, member.span, "a class may only have one constructor implementation");
                return error.ParseError;
            }
            has_constructor_impl = true;
        }

        if (classMemberFieldName(self, member)) |field_name| {
            for (seen_fields.items) |seen| {
                if (seen.is_static == member.is_static and std.mem.eql(u8, seen.name, field_name)) {
                    if ((seen.kind == .getter and member.kind == .setter) or (seen.kind == .setter and member.kind == .getter)) {
                        // Valid getter/setter pair
                    } else {
                        try errors_mod.emitErrorAtSpan(self, member.span, "duplicate class field declaration");
                        return error.ParseError;
                    }
                }
            }
            try seen_fields.append(self.alloc, .{ .name = field_name, .is_static = member.is_static, .kind = member.kind });
        }

        try members.append(self.alloc, member);
    }
    _ = try lexer_util.expect(self, .rbrace);
    return members.toOwnedSlice(self.alloc);
}

/// Like `parseClassBody`, but also returns the span of the closing `}`
/// token so class declaration nodes can carry an accurate full span
/// (the `class` keyword alone is too narrow and was causing rules such
/// as `no-use-before-define` to misclassify self-references inside the
/// class body).
pub fn parseClassBodyWithEnd(self: *Parser) !struct { members: []ast.ClassMember, end: u32 } {
    const saved_strict = self.opts.is_strict;
    self.opts.is_strict = true;
    defer self.opts.is_strict = saved_strict;

    _ = try lexer_util.expect(self, .lbrace);
    var members = std.ArrayListUnmanaged(ast.ClassMember).empty;
    const SeenClassField = struct {
        name: []const u8,
        is_static: bool,
        kind: ast.ClassMemberKind,
    };
    var seen_fields = std.ArrayListUnmanaged(SeenClassField).empty;
    defer seen_fields.deinit(self.alloc);
    var has_constructor_impl = false;
    while (!lexer_util.check(self, .rbrace) and !lexer_util.check(self, .eof)) {
        try guards_mod.checkIterations(self);
        while (lexer_util.eatIf(self, .semicolon) != null) {}
        if (lexer_util.check(self, .rbrace) or lexer_util.check(self, .eof)) break;
        const member = try parseClassMember(self);

        if (member.kind == .constructor and !member.is_static and member.value != null) {
            if (has_constructor_impl) {
                try errors_mod.emitErrorAtSpan(self, member.span, "a class may only have one constructor implementation");
                return error.ParseError;
            }
            has_constructor_impl = true;
        }

        if (classMemberFieldName(self, member)) |field_name| {
            for (seen_fields.items) |seen| {
                if (seen.is_static == member.is_static and std.mem.eql(u8, seen.name, field_name)) {
                    if ((seen.kind == .getter and member.kind == .setter) or (seen.kind == .setter and member.kind == .getter)) {
                        // Valid getter/setter pair
                    } else {
                        try errors_mod.emitErrorAtSpan(self, member.span, "duplicate class field declaration");
                        return error.ParseError;
                    }
                }
            }
            try seen_fields.append(self.alloc, .{ .name = field_name, .is_static = member.is_static, .kind = member.kind });
        }

        try members.append(self.alloc, member);
    }
    const rbrace_tok = try lexer_util.expect(self, .rbrace);
    return .{ .members = try members.toOwnedSlice(self.alloc), .end = rbrace_tok.span.end };
}

pub fn classMemberFieldName(self: *Parser, member: ast.ClassMember) ?[]const u8 {
    if (member.is_computed or member.is_declare) return null;
    if (member.key == ast.NULL_NODE or member.key >= self.arena.nodes.items.len) return null;
    return switch (member.kind) {
        .field, .auto_accessor, .method, .getter, .setter => switch (self.arena.get(member.key).*) {
            .ident => |i| if (i.name.len > 0 and i.name[0] == '#') i.name else null,
            else => null,
        },
        else => null,
    };
}

pub fn parseMemberModifiers(self: *Parser) !MemberModifiers {
    var mods = MemberModifiers{};
    if (lexer_util.cur(self).kind == .kw_async and isAsyncAccessorStart(self)) {
        try errors_mod.emitError(self, lexer_util.cur(self), "unexpected token");
        _ = lexer_util.eat(self);
        mods.is_async = true;
    }
    while (true) {
        const raw = lexer_util.cur(self).raw;
        if (std.mem.eql(u8, raw, "static") and shouldConsumeClassModifier(self)) {
            mods.is_static = true;
            _ = lexer_util.eat(self);
        } else if (lexer_util.cur(self).kind == .kw_declare and shouldConsumeClassModifier(self)) {
            mods.is_declare = true;
            _ = lexer_util.eat(self);
        } else if (std.mem.eql(u8, raw, "public") and !isMemberNamePunct(lexer_util.peek2Kind(self))) {
            mods.accessibility = .public;
            _ = lexer_util.eat(self);
        } else if (std.mem.eql(u8, raw, "private") and !isMemberNamePunct(lexer_util.peek2Kind(self))) {
            mods.accessibility = .private;
            _ = lexer_util.eat(self);
        } else if (std.mem.eql(u8, raw, "protected") and !isMemberNamePunct(lexer_util.peek2Kind(self))) {
            mods.accessibility = .protected;
            _ = lexer_util.eat(self);
        } else if (lexer_util.cur(self).kind == .kw_async and (lexer_util.peek2Kind(self) == .star or isAsyncMemberModifier(self))) {
            mods.is_async = true;
            _ = lexer_util.eat(self);
        } else if (lexer_util.cur(self).kind == .kw_abstract and shouldConsumeClassModifier(self)) {
            mods.is_abstract = true;
            _ = lexer_util.eat(self);
        } else if (lexer_util.cur(self).kind == .kw_readonly and shouldConsumeClassModifier(self)) {
            mods.is_readonly = true;
            _ = lexer_util.eat(self);
        } else if (lexer_util.cur(self).kind == .kw_override and shouldConsumeClassModifier(self)) {
            _ = lexer_util.eat(self);
        } else if (lexer_util.cur(self).kind == .kw_accessor and shouldConsumeClassModifier(self)) {
            mods.is_auto_accessor = true;
            _ = lexer_util.eat(self);
        } else break;
    }
    return mods;
}

pub fn parseClassMember(self: *Parser) !ast.ClassMember {
    const member_decs: []NodeId = if (lexer_util.check(self, .at)) try parseDecorators(self) else &.{};

    const mods = try parseMemberModifiers(self);
    var is_generator = false;

    if (mods.is_static and lexer_util.check(self, .lbrace)) {
        self.static_block_depth += 1;
        defer self.static_block_depth -= 1;
        const body = try stmt_mod.parseBlock(self);
        return .{
            .kind = .static_block,
            .key = NULL_NODE,
            .value = body,
            .type_ann = null,
            .is_optional = false,
            .is_declare = false,
            .is_static = true,
            .is_computed = false,
            .accessibility = mods.accessibility,
            .is_abstract = mods.is_abstract,
            .is_readonly = mods.is_readonly,
            .decorators = member_decs,
            .span = self.arena.get(body).span(),
        };
    }

    if (try tryParseTsClassIndexSignature(self, member_decs, mods.is_static, mods.accessibility, mods.is_abstract, mods.is_readonly)) |member| {
        return member;
    }

    const sp = lexer_util.cur(self).span;
    is_generator = lexer_util.eatIf(self, .star) != null;
    var accessor_kind: ?ast.ClassMemberKind = null;
    if (!mods.is_auto_accessor and isClassAccessorPrefix(self)) {
        accessor_kind = if (lexer_util.cur(self).kind == .kw_get) .getter else .setter;
        _ = lexer_util.eat(self);
    }

    const pk = try expr_mod.parsePropKey(self);
    const is_computed = pk.computed;
    const key = pk.key;
    const name = switch (self.arena.get(key).*) {
        .ident => |i| i.name,
        .str_lit => |s| s.value,
        else => "",
    };

    var kind: ast.ClassMemberKind = if (accessor_kind) |ak| ak else if (mods.is_auto_accessor) .auto_accessor else .field;
    var value: ?NodeId = null;
    var type_ann: ?NodeId = null;
    const is_optional = if (self.opts.typescript) lexer_util.eatIf(self, .question) != null else false;
    if (self.opts.typescript and !is_optional) _ = lexer_util.eatIf(self, .bang);

    const type_params: []ast.TsTypeParam = if (self.opts.typescript and lexer_util.check(self, .lt)) try ts_mod.parseTsTypeParams(self) else &.{};

    if (lexer_util.check(self, .lparen)) {
        if (accessor_kind == null) {
            kind = if (std.mem.eql(u8, name, "constructor")) .constructor else .method;
        }
        const parsed_params = try stmt_mod.parseFnParams(self);
        const return_type: ?NodeId = if (self.opts.typescript and lexer_util.check(self, .colon)) blk: {
            _ = lexer_util.eat(self);
            break :blk try ts_mod.parseTsType(self);
        } else null;
        if (!mods.is_abstract and !lexer_util.check(self, .semicolon) and lexer_util.check(self, .lbrace)) {
            const body = try scope_mod.parseFunctionBodyNode(self, mods.is_async, is_generator, false);
            try scope_mod.validateFunctionBodyStrict(self, parsed_params.params, body);
            value = try self.arena.push(.{ .fn_expr = .{ .id = null, .type_params = type_params, .params = parsed_params.params, .param_decorators = parsed_params.param_decorators, .param_types = parsed_params.param_types, .param_defaults = parsed_params.param_defaults, .param_access = parsed_params.param_access, .param_readonly = parsed_params.param_readonly, .body = body, .return_type = return_type, .is_async = mods.is_async, .is_generator = is_generator, .span = sp } });
        } else {
            _ = lexer_util.eatIf(self, .semicolon);
        }
    } else {
        if (self.opts.typescript and lexer_util.check(self, .colon)) {
            _ = lexer_util.eat(self);
            type_ann = try ts_mod.parseTsType(self);
        }
        if (lexer_util.eatIf(self, .eq) != null) {
            value = try expr_mod.parseAssignExpr(self);
        }
        if (lexer_util.eatIf(self, .semicolon) == null and !lexer_util.check(self, .rbrace) and !lexer_util.check(self, .eof)) {
            if (!guards_mod.hasLineTerminatorBefore(self, lexer_util.cur(self))) {
                try errors_mod.emitError(self, lexer_util.cur(self), "expected ';' after class field");
                return error.ParseError;
            }
        }
    }

    if (kind == .field or kind == .auto_accessor) {
        if (!is_computed) {
            if (pat_mod.isEscapedName(name, "constructor")) {
                try errors_mod.emitErrorAtSpan(self, self.arena.get(key).span(), "class field cannot be named 'constructor'");
                return error.ParseError;
            }
            if (mods.is_static and pat_mod.isEscapedName(name, "prototype")) {
                try errors_mod.emitErrorAtSpan(self, self.arena.get(key).span(), "static class field cannot be named 'prototype'");
                return error.ParseError;
            }
        }
        if (value) |val_id| {
            if (nodeContainsArgumentsInField(self.arena, val_id)) {
                try errors_mod.emitErrorAtSpan(self, self.arena.get(val_id).span(), "class field initializer cannot contain 'arguments'");
                return error.ParseError;
            }
            if (nodeContainsSuperCallInField(self.arena, val_id)) {
                try errors_mod.emitErrorAtSpan(self, self.arena.get(val_id).span(), "class field initializer cannot contain 'super()'");
                return error.ParseError;
            }
        }
    }

    return .{
        .kind = kind,
        .key = key,
        .value = value,
        .type_ann = type_ann,
        .is_optional = is_optional,
        .is_declare = mods.is_declare,
        .is_static = mods.is_static,
        .is_computed = is_computed,
        .accessibility = mods.accessibility,
        .is_abstract = mods.is_abstract,
        .is_readonly = mods.is_readonly,
        .decorators = member_decs,
        .span = sp,
    };
}

pub fn tryParseTsClassIndexSignature(
    self: *Parser,
    member_decs: []NodeId,
    is_static: bool,
    accessibility: ?ast.Accessibility,
    is_abstract: bool,
    is_readonly: bool,
) !?ast.ClassMember {
    if (!self.opts.typescript or !lexer_util.check(self, .lbracket)) return null;

    const snap = ts_mod.saveLexer(self);
    const arena_len = self.arena.nodes.items.len;
    const diag_len = self.diags.items.items.len;
    const sp = lexer_util.cur(self).span;

    _ = lexer_util.eat(self);
    if (!lexer_util.check(self, .ident)) {
        ts_mod.restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    }

    const key = expr_mod.parseIdentOrKeywordAsIdent(self) catch {
        ts_mod.restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    };

    if (lexer_util.eatIf(self, .colon) == null) {
        ts_mod.restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    }

    _ = ts_mod.parseTsType(self) catch {
        ts_mod.restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    };

    _ = lexer_util.expect(self, .rbracket) catch {
        ts_mod.restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    };

    var type_ann: ?NodeId = null;
    if (lexer_util.check(self, .colon)) {
        _ = lexer_util.eat(self);
        type_ann = ts_mod.parseTsType(self) catch {
            ts_mod.restoreLexer(self, snap);
            self.arena.nodes.items.len = arena_len;
            self.diags.items.items.len = diag_len;
            return null;
        };
    }

    _ = lexer_util.eatIf(self, .semicolon);
    return .{
        .kind = .field,
        .key = key,
        .value = null,
        .type_ann = type_ann,
        .is_optional = false,
        .is_declare = true,
        .is_static = is_static,
        .is_computed = false,
        .accessibility = accessibility,
        .is_abstract = is_abstract,
        .is_readonly = is_readonly,
        .decorators = member_decs,
        .span = sp,
    };
}

pub fn isClassAccessorPrefix(self: *Parser) bool {
    const accessor = lexer_util.cur(self).kind;
    if (accessor != .kw_get and accessor != .kw_set) return false;

    const snap = ts_mod.saveLexer(self);
    defer ts_mod.restoreLexer(self, snap);

    _ = lexer_util.eat(self);

    // `get()` / `set()` are ordinary methods named "get"/"set".
    if (lexer_util.check(self, .lparen)) return false;

    return isClassMemberNameStart(lexer_util.cur(self).kind);
}

pub fn isClassMemberNameStart(kind: TokenKind) bool {
    return switch (kind) {
        .ident,
        .private_name,
        .string,
        .number,
        .lbracket,
        => true,
        else => expr_mod.isKeyword(kind),
    };
}

pub fn isMemberNamePunct(next: TokenKind) bool {
    return switch (next) {
        .lparen, .bang, .question, .colon, .eq, .semicolon, .rbrace => true,
        else => false,
    };
}

pub fn shouldConsumeClassModifier(self: *Parser) bool {
    const next = lexer_util.peek2Kind(self);
    return next == .lbrace or !isMemberNamePunct(next);
}

pub fn isAsyncAccessorStart(self: *Parser) bool {
    if (lexer_util.cur(self).kind != .kw_async) return false;

    const snap = ts_mod.saveLexer(self);
    defer ts_mod.restoreLexer(self, snap);

    _ = lexer_util.eat(self);

    const accessor = lexer_util.cur(self).kind;
    if (accessor != .kw_get and accessor != .kw_set) return false;

    _ = lexer_util.eat(self);

    // `async get()` / `async set()` are normal async methods named
    // "get"/"set"; only `async get name()` and `async set name(...)`
    // are invalid async accessors.
    if (lexer_util.check(self, .lparen)) return false;

    return switch (lexer_util.cur(self).kind) {
        .ident,
        .private_name,
        .string,
        .number,
        .lbracket,
        => true,
        else => if (expr_mod.isKeyword(lexer_util.cur(self).kind)) true else false,
    };
}

pub fn isAsyncMemberModifier(self: *Parser) bool {
    // Check if we have: async NAME ( or async NAME <
    // Current token is `async`, so check next token is a valid method name,
    // and the token after that is `(` or `<` (for type params)

    // Save full lexer state (like peek2Kind does)
    const saved_peeked = self.lexer.peeked;
    const saved_pos = self.lexer.pos;
    const saved_line = self.lexer.line;
    const saved_line_start = self.lexer.line_start;
    const saved_template_stack = self.lexer.template_stack;
    const saved_template_depth = self.lexer.template_depth;
    const saved_brace_depth = self.lexer.brace_depth;
    const saved_pending_comments_len = self.lexer.pending_comments_len;

    // Get the name token (first token after async)
    // If peeked is set, next() returns it without advancing, so we need to handle that
    if (self.lexer.peeked != null) {
        // Clear peeked so next next() call actually advances
        self.lexer.peeked = null;
    }
    const name_tok = self.lexer.next();
    const is_valid_name = isClassMemberNameStart(name_tok.kind);
    if (!is_valid_name) {
        // Restore state and return
        self.lexer.peeked = saved_peeked;
        self.lexer.pos = saved_pos;
        self.lexer.line = saved_line;
        self.lexer.line_start = saved_line_start;
        self.lexer.template_stack = saved_template_stack;
        self.lexer.template_depth = saved_template_depth;
        self.lexer.brace_depth = saved_brace_depth;
        self.lexer.pending_comments_len = saved_pending_comments_len;
        return false;
    }

    // Now peek at the token after the name (don't consume it). For
    // computed methods (`async [expr]()`), the token immediately after
    // `[` belongs to the expression, so scan until the matching `]` and
    // inspect the following token instead.
    var after_name: TokenKind = undefined;
    if (name_tok.kind == .lbracket) {
        var depth: usize = 1;
        while (depth > 0) {
            const next_tok = self.lexer.next();
            switch (next_tok.kind) {
                .lbracket => depth += 1,
                .rbracket => depth -= 1,
                .eof => break,
                else => {},
            }
        }
        after_name = self.lexer.peek().kind;
    } else {
        after_name = self.lexer.peek().kind;
    }

    // Restore lexer state
    self.lexer.peeked = saved_peeked;
    self.lexer.pos = saved_pos;
    self.lexer.line = saved_line;
    self.lexer.line_start = saved_line_start;
    self.lexer.template_stack = saved_template_stack;
    self.lexer.template_depth = saved_template_depth;
    self.lexer.brace_depth = saved_brace_depth;
    self.lexer.pending_comments_len = saved_pending_comments_len;

    return switch (after_name) {
        .lparen, .lt => true,
        else => false,
    };
}

fn nodeContainsArgumentsInField(arena: *const ast.Arena, node_id: NodeId) bool {
    const node = arena.get(node_id);
    switch (node.*) {
        .ident => |i| return std.mem.eql(u8, i.name, "arguments") or pat_mod.isEscapedName(i.name, "arguments"),
        .arrow_fn => |a| return nodeContainsArgumentsInField(arena, a.body),
        .fn_expr, .fn_decl, .class_expr, .class_decl => return false,
        .call_expr => |c| {
            if (nodeContainsArgumentsInField(arena, c.callee)) return true;
            for (c.args) |arg| {
                if (nodeContainsArgumentsInField(arena, arg.expr)) return true;
            }
            return false;
        },
        .member_expr => |m| return nodeContainsArgumentsInField(arena, m.object) or (m.computed and nodeContainsArgumentsInField(arena, m.prop)),
        .unary_expr => |u| return nodeContainsArgumentsInField(arena, u.operand),
        .update_expr => |u| return nodeContainsArgumentsInField(arena, u.operand),
        .binary_expr => |b| return nodeContainsArgumentsInField(arena, b.left) or nodeContainsArgumentsInField(arena, b.right),
        .assign_expr => |a| return nodeContainsArgumentsInField(arena, a.left) or nodeContainsArgumentsInField(arena, a.right),
        .cond_expr => |c| return nodeContainsArgumentsInField(arena, c.cond) or nodeContainsArgumentsInField(arena, c.consequent) or nodeContainsArgumentsInField(arena, c.alternate),
        .array_expr => |arr| {
            for (arr.elements) |elem| {
                if (elem) |e| if (nodeContainsArgumentsInField(arena, e)) return true;
            }
            return false;
        },
        .object_expr => |obj| {
            for (obj.props) |prop| {
                switch (prop) {
                    .kv => |kv| if ((kv.computed and nodeContainsArgumentsInField(arena, kv.key)) or nodeContainsArgumentsInField(arena, kv.value)) return true,
                    .shorthand => |sh| if (nodeContainsArgumentsInField(arena, sh)) return true,
                    .spread => |sp| if (nodeContainsArgumentsInField(arena, sp)) return true,
                    .method => {},
                }
            }
            return false;
        },
        .seq_expr => |s| {
            for (s.expressions) |expr| {
                if (nodeContainsArgumentsInField(arena, expr)) return true;
            }
            return false;
        },
        .paren_expr => |p| return nodeContainsArgumentsInField(arena, p.expr),
        .await_expr => |a| return nodeContainsArgumentsInField(arena, a.argument),
        .yield_expr => |y| return if (y.argument) |arg| nodeContainsArgumentsInField(arena, arg) else false,
        .template_lit => |t| {
            for (t.expressions) |e| {
                if (nodeContainsArgumentsInField(arena, e)) return true;
            }
            return false;
        },
        .tagged_template => |t| return nodeContainsArgumentsInField(arena, t.tag) or nodeContainsArgumentsInField(arena, t.quasi),
        else => return false,
    }
}

fn nodeContainsSuperCallInField(arena: *const ast.Arena, node_id: NodeId) bool {
    const node = arena.get(node_id);
    switch (node.*) {
        .arrow_fn => |a| return nodeContainsSuperCallInField(arena, a.body),
        .fn_expr, .fn_decl, .class_expr, .class_decl => return false,
        .call_expr => |c| {
            const callee_node = arena.get(c.callee);
            if (callee_node.* == .ident and std.mem.eql(u8, callee_node.ident.name, "super")) return true;
            if (nodeContainsSuperCallInField(arena, c.callee)) return true;
            for (c.args) |arg| {
                if (nodeContainsSuperCallInField(arena, arg.expr)) return true;
            }
            return false;
        },
        .member_expr => |m| return nodeContainsSuperCallInField(arena, m.object) or (m.computed and nodeContainsSuperCallInField(arena, m.prop)),
        .unary_expr => |u| return nodeContainsSuperCallInField(arena, u.operand),
        .update_expr => |u| return nodeContainsSuperCallInField(arena, u.operand),
        .binary_expr => |b| return nodeContainsSuperCallInField(arena, b.left) or nodeContainsSuperCallInField(arena, b.right),
        .assign_expr => |a| return nodeContainsSuperCallInField(arena, a.left) or nodeContainsSuperCallInField(arena, a.right),
        .cond_expr => |c| return nodeContainsSuperCallInField(arena, c.cond) or nodeContainsSuperCallInField(arena, c.consequent) or nodeContainsSuperCallInField(arena, c.alternate),
        .array_expr => |arr| {
            for (arr.elements) |elem| {
                if (elem) |e| if (nodeContainsSuperCallInField(arena, e)) return true;
            }
            return false;
        },
        .object_expr => |obj| {
            for (obj.props) |prop| {
                switch (prop) {
                    .kv => |kv| if ((kv.computed and nodeContainsSuperCallInField(arena, kv.key)) or nodeContainsSuperCallInField(arena, kv.value)) return true,
                    .shorthand => |sh| if (nodeContainsSuperCallInField(arena, sh)) return true,
                    .spread => |sp| if (nodeContainsSuperCallInField(arena, sp)) return true,
                    .method => {},
                }
            }
            return false;
        },
        .seq_expr => |s| {
            for (s.expressions) |expr| {
                if (nodeContainsSuperCallInField(arena, expr)) return true;
            }
            return false;
        },
        .paren_expr => |p| return nodeContainsSuperCallInField(arena, p.expr),
        .await_expr => |a| return nodeContainsSuperCallInField(arena, a.argument),
        .yield_expr => |y| return if (y.argument) |arg| nodeContainsSuperCallInField(arena, arg) else false,
        .template_lit => |t| {
            for (t.expressions) |e| {
                if (nodeContainsSuperCallInField(arena, e)) return true;
            }
            return false;
        },
        .tagged_template => |t| return nodeContainsSuperCallInField(arena, t.tag) or nodeContainsSuperCallInField(arena, t.quasi),
        else => return false,
    }
}
