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

pub fn isTsContextualIdent(kind: TokenKind) bool {
    return switch (kind) {
        .kw_type,
        .kw_namespace,
        .kw_declare,
        .kw_abstract,
        .kw_override,
        .kw_accessor,
        .kw_readonly,
        .kw_satisfies,
        .kw_keyof,
        .kw_infer,
        .kw_never,
        .kw_unknown,
        .kw_is,
        .kw_module,
        => true,
        else => false,
    };
}

pub fn isArrowParamIdent(kind: TokenKind) bool {
    return kind == .ident or kind == .kw_this or kind == .kw_await or kind == .kw_async or isTsContextualIdent(kind) or switch (kind) {
        .kw_from, .kw_as, .kw_get, .kw_set, .kw_of, .kw_type, .kw_interface, .kw_namespace, .kw_module, .kw_declare => true,
        else => false,
    };
}

pub fn parseTsTypeAssertion(self: *Parser) !NodeId {
    const start = lexer_util.cur(self);
    try skipTypeArgs(self);
    const expr = try expr_mod.parseUnary(self);
    const type_ann = try self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = start.span } });
    return self.arena.push(.{ .ts_type_assert = .{ .expr = expr, .type_ann = type_ann, .span = start.span } });
}

pub fn parseTsType(self: *Parser) anyerror!NodeId {
    try guards_mod.checkDepth(self);
    defer self.parse_depth -= 1;
    const base = try parseTsUnionType(self);
    // type predicate: `x is T` or `this is T` (return type annotation)
    if (lexer_util.check(self, .kw_is)) {
        _ = lexer_util.eat(self);
        _ = try parseTsUnionType(self);
        return base;
    }
    // asserts predicate: `asserts value` or `asserts value is T`
    const is_asserts = switch (self.arena.get(base).*) {
        .ident => |id| std.mem.eql(u8, id.name, "asserts"),
        .ts_type_ref => |tr| switch (self.arena.get(tr.name).*) {
            .ident => |id| std.mem.eql(u8, id.name, "asserts"),
            else => false,
        },
        else => false,
    };
    if (is_asserts) {
        if (lexer_util.check(self, .ident) or lexer_util.check(self, .kw_this)) {
            _ = lexer_util.eat(self);
            if (lexer_util.check(self, .kw_is)) {
                _ = lexer_util.eat(self);
                _ = try parseTsUnionType(self);
            }
            return base;
        }
    }
    // conditional type: T extends U ? X : Y
    if (lexer_util.check(self, .kw_extends)) {
        _ = lexer_util.eat(self);
        const saved_in_extends = self.in_ts_extends_type;
        self.in_ts_extends_type = true;
        _ = try parseTsUnionType(self);
        self.in_ts_extends_type = saved_in_extends;
        _ = try lexer_util.expect(self, .question);
        _ = try parseTsType(self);
        _ = try lexer_util.expect(self, .colon);
        _ = try parseTsType(self);
    }
    return base;
}

pub fn parseTsUnionType(self: *Parser) anyerror!NodeId {
    _ = lexer_util.eatIf(self, .pipe);
    const first = try parseTsIntersectionType(self);
    if (!lexer_util.check(self, .pipe)) return first;
    var types = std.ArrayListUnmanaged(NodeId).empty;
    try types.append(self.alloc, first);
    while (lexer_util.eatIf(self, .pipe) != null) try types.append(self.alloc, try parseTsIntersectionType(self));
    return self.arena.push(.{ .ts_union = .{ .types = try types.toOwnedSlice(self.alloc), .span = self.arena.get(first).span() } });
}

pub fn parseTsIntersectionType(self: *Parser) anyerror!NodeId {
    _ = lexer_util.eatIf(self, .amp);
    const first = try parseTsArrayType(self);
    if (!lexer_util.check(self, .amp)) return first;
    var types = std.ArrayListUnmanaged(NodeId).empty;
    try types.append(self.alloc, first);
    while (lexer_util.eatIf(self, .amp) != null) try types.append(self.alloc, try parseTsArrayType(self));
    return self.arena.push(.{ .ts_intersection = .{ .types = try types.toOwnedSlice(self.alloc), .span = self.arena.get(first).span() } });
}

pub fn parseTsArrayType(self: *Parser) anyerror!NodeId {
    var elem = try parseTsPrimaryType(self);
    while (lexer_util.check(self, .lbracket)) {
        if (lexer_util.peek2Kind(self) == .rbracket) {
            // T[] — array type
            _ = lexer_util.eat(self);
            _ = lexer_util.eat(self);
            elem = try self.arena.push(.{ .ts_array_type = .{ .elem = elem, .span = self.arena.get(elem).span() } });
        } else {
            // T[U] — indexed access type, consume and reuse elem
            const elem_node = self.arena.get(elem);
            if (elem_node.* == .ts_keyword and elem_node.ts_keyword.keyword == .intrinsic) {
                try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "type 'intrinsic' cannot be used as an indexed access type", 1005);
                return error.ParseError;
            }
            _ = lexer_util.eat(self);
            _ = try parseTsType(self);
            _ = try lexer_util.expect(self, .rbracket);
        }
    }
    return elem;
}

pub fn parseTsPrimaryType(self: *Parser) anyerror!NodeId {
    const t = lexer_util.cur(self);
    const sp = t.span;
    switch (t.kind) {
        .ident => {
            if (std.mem.eql(u8, t.raw, "intrinsic") and lexer_util.peek2Kind(self) != .dot) {
                _ = lexer_util.eat(self);
                return self.arena.push(.{ .ts_keyword = .{ .keyword = .intrinsic, .span = sp } });
            }
            if (std.mem.eql(u8, t.raw, "abstract") and lexer_util.peek2Kind(self) == .kw_new) {
                _ = lexer_util.eat(self); // eat contextual `abstract` in `abstract new (...) => T`
                return parseTsConstructorType(self);
            }
            if (std.mem.eql(u8, t.raw, "unique")) {
                const snap = saveLexer(self);
                _ = lexer_util.eat(self);
                if (lexer_util.check(self, .ident) and std.mem.eql(u8, lexer_util.cur(self).raw, "symbol")) {
                    _ = lexer_util.eat(self);
                    return self.arena.push(.{ .ts_keyword = .{ .keyword = .symbol, .span = sp } });
                }
                restoreLexer(self, snap);
            }
            if (lexer_util.peek2Kind(self) != .dot) {
                const kw: ?ast.TsKeyword = if (std.mem.eql(u8, t.raw, "any")) .any else if (std.mem.eql(u8, t.raw, "string")) .string else if (std.mem.eql(u8, t.raw, "number")) .number else if (std.mem.eql(u8, t.raw, "boolean")) .boolean else if (std.mem.eql(u8, t.raw, "object")) .object else if (std.mem.eql(u8, t.raw, "symbol")) .symbol else if (std.mem.eql(u8, t.raw, "bigint")) .bigint else null;
                if (kw) |k| {
                    _ = lexer_util.eat(self);
                    return self.arena.push(.{ .ts_keyword = .{ .keyword = k, .span = sp } });
                }
            }
            return parseTsTypeRef(self);
        },
        .kw_never => {
            _ = lexer_util.eat(self);
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .never, .span = sp } });
        },
        .kw_unknown => {
            _ = lexer_util.eat(self);
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .unknown, .span = sp } });
        },
        .kw_infer => {
            _ = lexer_util.eat(self);
            _ = lexer_util.eatIf(self, .ident); // eat bound type variable (e.g. U in `infer U`)
            if (lexer_util.check(self, .kw_extends) and (self.in_ts_extends_type or !hasConditionalQuestionLookahead(self))) {
                _ = lexer_util.eat(self);
                _ = try parseTsType(self);
            }
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
        },
        .kw_readonly => {
            const ro_tok = lexer_util.eat(self);
            if (lexer_util.check(self, .kw_readonly)) {
                try errors_mod.emitErrorWithCode(self, ro_tok, "'readonly' type modifier is only permitted on array and tuple literal types", 1354);
                return error.ParseError;
            }
            const sub = try parseTsArrayType(self);
            const sub_node = self.arena.get(sub);
            if (sub_node.* != .ts_array_type and sub_node.* != .ts_tuple) {
                try errors_mod.emitErrorWithCode(self, ro_tok, "'readonly' type modifier is only permitted on array and tuple literal types", 1354);
                return error.ParseError;
            }
            return sub;
        },
        .kw_keyof => {
            _ = lexer_util.eat(self);
            return parseTsPrimaryType(self);
        },
        .kw_typeof => {
            // typeof in type position: eat `typeof` then consume the operand path
            if (lexer_util.check(self, .kw_import)) {
                try parseTsImportType(self);
                return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
            }

            _ = lexer_util.eat(self);

            if (lexer_util.check(self, .kw_import)) {
                try parseTsImportType(self);
                return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
            }

            if (lexer_util.check(self, .ident) or lexer_util.check(self, .kw_this) or expr_mod.isKeyword(lexer_util.cur(self).kind)) try parseTsTypeQueryPath(self);

            return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
        },
        .kw_import => {
            try parseTsImportType(self);
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
        },
        .kw_abstract => {
            _ = lexer_util.eat(self);
            if (lexer_util.check(self, .kw_new)) return parseTsConstructorType(self);
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
        },
        .kw_new => return parseTsConstructorType(self),
        .kw_void => {
            _ = lexer_util.eat(self);
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .void_kw, .span = sp } });
        },
        .kw_null => {
            _ = lexer_util.eat(self);
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .null_kw, .span = sp } });
        },
        .kw_const => {
            _ = lexer_util.eat(self);
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
        },
        .minus, .plus => {
            _ = lexer_util.eat(self);
            if (lexer_util.check(self, .number)) {
                _ = lexer_util.eat(self);
                return self.arena.push(.{ .ts_keyword = .{ .keyword = .number, .span = sp } });
            }
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
        },
        .lt, .lt2 => {
            // Generic function type: `<T>(params) => ReturnType`
            // Skip type params `<...>` using angle-bracket depth tracking.
            if (lexer_util.check(self, .lt2)) {
                const lt2_tok = lexer_util.eat(self);
                self.lexer.peeked = .{ .kind = .lt, .raw = lt2_tok.raw[1..], .span = .{ .start = lt2_tok.span.start + 1, .end = lt2_tok.span.end, .line = lt2_tok.span.line, .col = lt2_tok.span.col + 1 } };
            } else {
                _ = lexer_util.eat(self);
            }
            var depth: u32 = 1;
            while (depth > 0 and !lexer_util.check(self, .eof)) {
                if (lexer_util.check(self, .lt)) depth += 1;
                if (lexer_util.check(self, .gt)) {
                    depth -= 1;
                    if (depth == 0) break;
                }
                if (lexer_util.check(self, .gt2)) {
                    depth -|= 2;
                    if (depth == 0) break;
                }
                if (lexer_util.check(self, .gt3)) {
                    depth -|= 3;
                    break;
                }
                _ = lexer_util.eat(self);
            }
            // consume closing `>`, `>>`, or `>>>`
            if (lexer_util.check(self, .gt3)) _ = lexer_util.eat(self) else if (lexer_util.check(self, .gt2)) _ = lexer_util.eat(self) else _ = try lexer_util.expect(self, .gt);
            // Now expect `(params) => ReturnType` (same as lparen case below)
            if (lexer_util.check(self, .lparen)) {
                _ = lexer_util.eat(self);
                var pdepth: u32 = 1;
                while (pdepth > 0 and !lexer_util.check(self, .eof)) {
                    if (lexer_util.check(self, .lparen)) pdepth += 1;
                    if (lexer_util.check(self, .rparen)) {
                        pdepth -= 1;
                        if (pdepth == 0) break;
                    }
                    _ = lexer_util.eat(self);
                }
                _ = try lexer_util.expect(self, .rparen);
                if (lexer_util.eatIf(self, .arrow) != null) _ = try parseTsType(self);
            }
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
        },
        .lparen => {
            const saved_in_extends = self.in_ts_extends_type;
            self.in_ts_extends_type = false;
            defer self.in_ts_extends_type = saved_in_extends;

            var scan = self.lexer;
            _ = scan.next(); // consume the opening `(` in scan
            var depth: u32 = 1;
            var is_param_list = false;
            while (depth > 0) {
                const tok_item = scan.next();
                if (tok_item.kind == .eof) break;
                if (tok_item.kind == .lparen or tok_item.kind == .lbracket or tok_item.kind == .lbrace) depth += 1;
                if (tok_item.kind == .rparen or tok_item.kind == .rbracket or tok_item.kind == .rbrace) {
                    depth -= 1;
                    if (depth == 0) {
                        const after_rparen = scan.next();
                        if (after_rparen.kind == .arrow) {
                            is_param_list = true;
                        }
                        break;
                    }
                }
            }

            // A parameter list cannot start with `(` (nested paren type like `((fn) => T)`).
            _ = lexer_util.eat(self); // eat `(`
            if (lexer_util.check(self, .lparen)) is_param_list = false;

            if (is_param_list) {
                while (!lexer_util.check(self, .rparen) and !lexer_util.check(self, .eof)) {
                    if (lexer_util.check(self, .dotdotdot)) _ = lexer_util.eat(self);
                    if (lexer_util.check(self, .ident) or lexer_util.check(self, .kw_this) or expr_mod.isKeyword(lexer_util.cur(self).kind)) {
                        _ = lexer_util.eat(self);
                        _ = lexer_util.eatIf(self, .question);
                        if (lexer_util.check(self, .colon)) {
                            _ = lexer_util.eat(self);
                            _ = try parseTsType(self);
                        }
                    } else if (lexer_util.check(self, .lbrace) or lexer_util.check(self, .lbracket)) {
                        const is_obj = lexer_util.check(self, .lbrace);
                        const close_k: TokenKind = if (is_obj) .rbrace else .rbracket;
                        var pat_depth: u32 = 0;
                        while (!lexer_util.check(self, .eof)) {
                            if (lexer_util.check(self, if (is_obj) .lbrace else .lbracket)) pat_depth += 1;
                            if (lexer_util.check(self, close_k)) {
                                pat_depth -= 1;
                                if (pat_depth == 0) {
                                    _ = lexer_util.eat(self);
                                    break;
                                }
                            }
                            _ = lexer_util.eat(self);
                        }
                        _ = lexer_util.eatIf(self, .question);
                        if (lexer_util.check(self, .colon)) {
                            _ = lexer_util.eat(self);
                            _ = try parseTsType(self);
                        }
                    } else {
                        _ = try parseTsType(self);
                    }
                    if (lexer_util.eatIf(self, .comma) == null) break;
                }
                _ = try lexer_util.expect(self, .rparen);
                if (lexer_util.eatIf(self, .arrow) != null or lexer_util.eatIf(self, .colon) != null) {
                    _ = try parseTsType(self);
                }
                return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
            }

            const inner_type = try parseTsType(self);
            _ = try lexer_util.expect(self, .rparen);
            return inner_type;
        },
        .lbracket => {
            const saved_in_extends = self.in_ts_extends_type;
            self.in_ts_extends_type = false;
            defer self.in_ts_extends_type = saved_in_extends;
            return parseTsTupleType(self);
        },
        .lbrace => {
            const saved_in_extends = self.in_ts_extends_type;
            self.in_ts_extends_type = false;
            defer self.in_ts_extends_type = saved_in_extends;
            return parseTsObjectTypeSkip(self);
        },
        .template_no_sub => {
            _ = lexer_util.eat(self);
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
        },
        .template_head => {
            _ = lexer_util.eat(self); // eat template_head (`` `text${ ``)
            while (true) {
                _ = try parseTsType(self); // parse type inside `${...}`
                const chunk = lexer_util.eat(self); // eat template_middle or template_tail
                if (chunk.kind == .template_tail) break;
                if (chunk.kind != .template_middle) return error.ParseError;
            }
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
        },
        else => {
            _ = lexer_util.eat(self);
            return self.arena.push(.{ .ts_keyword = .{ .keyword = .any, .span = sp } });
        },
    }
}

pub fn parseTsTypeQueryPath(self: *Parser) !void {
    _ = lexer_util.eat(self); // ident | this

    while (lexer_util.eatIf(self, .dot) != null) {
        _ = lexer_util.eat(self); // ident/keyword/private-ish name; best-effort TS type query path
    }

    if (lexer_util.check(self, .lt) or lexer_util.check(self, .lt2)) {
        _ = try parseTsTypeArgs(self);
    }
}

pub fn parseTsImportTypeOptions(self: *Parser) !void {
    _ = try lexer_util.expect(self, .lbrace);
    while (!lexer_util.check(self, .rbrace) and !lexer_util.check(self, .eof)) {
        if (lexer_util.check(self, .dotdotdot)) {
            try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "spread element is not allowed in import type options", 1005);
            return error.ParseError;
        }
        if (lexer_util.check(self, .lbracket)) {
            try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "computed property is not allowed in import type options", 1005);
            return error.ParseError;
        }
        if (lexer_util.check(self, .string)) {
            try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "string literal property is not allowed in import type options", 1005);
            return error.ParseError;
        }
        const tok_key = lexer_util.cur(self);
        if (std.mem.indexOfScalar(u8, tok_key.raw, '\\') != null) {
            try errors_mod.emitErrorWithCode(self, tok_key, "escaped keyword is not allowed in import type options", 1005);
            return error.ParseError;
        }
        _ = try expr_mod.parseIdentOrKeywordAsIdent(self);
        _ = try lexer_util.expect(self, .colon);
        if (lexer_util.check(self, .lbrace)) {
            _ = lexer_util.eat(self);
            while (!lexer_util.check(self, .rbrace) and !lexer_util.check(self, .eof)) {
                if (lexer_util.check(self, .dotdotdot)) {
                    try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "spread element is not allowed in import type attributes", 1005);
                    return error.ParseError;
                }
                if (lexer_util.check(self, .lbracket)) {
                    try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "computed property is not allowed in import type attributes", 1005);
                    return error.ParseError;
                }
                if (lexer_util.check(self, .string)) {
                    _ = lexer_util.eat(self);
                } else {
                    _ = try expr_mod.parseIdentOrKeywordAsIdent(self);
                }
                _ = try lexer_util.expect(self, .colon);
                _ = try expr_mod.parseAssignExpr(self);
                if (lexer_util.eatIf(self, .comma) == null) break;
            }
            _ = try lexer_util.expect(self, .rbrace);
        } else {
            _ = try expr_mod.parseAssignExpr(self);
        }
        if (lexer_util.eatIf(self, .comma) == null) break;
    }
    _ = try lexer_util.expect(self, .rbrace);
}

pub fn parseTsImportType(self: *Parser) !void {
    _ = try lexer_util.expect(self, .kw_import);
    _ = try lexer_util.expect(self, .lparen);

    // import("./mod", { with: ... })
    _ = try lexer_util.expect(self, .string);

    if (lexer_util.eatIf(self, .comma) != null) {
        if (lexer_util.check(self, .lbrace)) {
            try parseTsImportTypeOptions(self);
        } else {
            try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "expected '{' for import type options", 1005);
            return error.ParseError;
        }
    }

    _ = try lexer_util.expect(self, .rparen);

    // import("./mod").Foo.Bar
    while (lexer_util.eatIf(self, .dot) != null) {
        _ = lexer_util.eat(self);
    }

    // import("./mod").Foo<T>
    if (lexer_util.check(self, .lt) or lexer_util.check(self, .lt2)) {
        _ = try parseTsTypeArgs(self);
    }
}

pub fn parseTsQualifiedName(self: *Parser) !NodeId {
    var name = try expr_mod.parseIdentOrKeywordAsIdent(self);
    while (lexer_util.eatIf(self, .dot) != null) {
        const right = try expr_mod.parseIdentOrKeywordAsIdent(self);
        const left_span = self.arena.get(name).span();
        const right_span = self.arena.get(right).span();
        name = try self.arena.push(.{ .ts_qualified_name = .{
            .left = name,
            .right = right,
            .span = .{
                .start = left_span.start,
                .end = right_span.end,
                .line = left_span.line,
                .col = left_span.col,
            },
        } });
    }
    return name;
}

pub fn parseTsTypeRef(self: *Parser) !NodeId {
    const name = try parseTsQualifiedName(self);
    const name_sp = self.arena.get(name).span();
    var type_args: []NodeId = &.{};
    if (lexer_util.check(self, .lt) or lexer_util.check(self, .lt2)) {
        type_args = try parseTsTypeArgs(self);
        const end: u32 = @intCast(self.lexer.pos);
        return self.arena.push(.{ .ts_type_ref = .{ .name = name, .type_args = type_args, .span = .{
            .start = name_sp.start,
            .end = end,
            .line = name_sp.line,
            .col = name_sp.col,
        } } });
    }
    return self.arena.push(.{ .ts_type_ref = .{ .name = name, .type_args = type_args, .span = name_sp } });
}

pub fn parseTsConstructorType(self: *Parser) !NodeId {
    _ = try lexer_util.expect(self, .kw_new);
    if (lexer_util.check(self, .lt)) _ = try parseTsTypeParams(self);
    _ = try lexer_util.expect(self, .lparen);
    while (!lexer_util.check(self, .rparen) and !lexer_util.check(self, .eof)) {
        if (lexer_util.check(self, .dotdotdot)) _ = lexer_util.eat(self);

        if (lexer_util.check(self, .ident) or lexer_util.check(self, .kw_this)) {
            _ = lexer_util.eat(self);
            _ = lexer_util.eatIf(self, .question);
            if (lexer_util.check(self, .colon)) {
                _ = lexer_util.eat(self);
                _ = try parseTsType(self);
            }
        } else {
            _ = try parseTsType(self);
        }

        if (lexer_util.eatIf(self, .comma) == null) break;
    }
    _ = try lexer_util.expect(self, .rparen);
    _ = try lexer_util.expect(self, .arrow);
    return parseTsType(self);
}

pub fn parseTsTypeArgs(self: *Parser) ![]NodeId {
    _ = try lexer_util.eatOpeningLt(self);
    var args = std.ArrayListUnmanaged(NodeId).empty;
    while (!lexer_util.checkClosingGt(self) and !lexer_util.check(self, .eof)) {
        try args.append(self.alloc, try parseTsType(self));
        if (lexer_util.eatIf(self, .comma) == null) break;
    }
    _ = try lexer_util.eatClosingGt(self);
    const owned_args = try args.toOwnedSlice(self.alloc);
    if (owned_args.len == 0) {
        try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "type argument list cannot be empty", 1098);
        return error.ParseError;
    }
    return owned_args;
}

fn isTypeParamModifier(self: *Parser) bool {
    const raw = lexer_util.cur(self).raw;
    const kind = lexer_util.cur(self).kind;
    return kind == .kw_const or
        kind == .kw_in or
        kind == .kw_readonly or
        kind == .kw_override or
        kind == .kw_abstract or
        kind == .kw_static or
        std.mem.eql(u8, raw, "out") or
        std.mem.eql(u8, raw, "public") or
        std.mem.eql(u8, raw, "private") or
        std.mem.eql(u8, raw, "protected");
}

pub fn parseTsTypeParams(self: *Parser) ![]ast.TsTypeParam {
    return parseTsTypeParamsWithConst(self, true);
}

pub fn parseTsTypeParamsWithConst(self: *Parser, allow_const: bool) ![]ast.TsTypeParam {
    _ = try lexer_util.eatOpeningLt(self);
    var params = std.ArrayListUnmanaged(ast.TsTypeParam).empty;
    while (!lexer_util.checkClosingGt(self) and !lexer_util.check(self, .eof)) {
        var had_const = false;
        var const_span: ?tok.Span = null;
        while (true) {
            if (isTypeParamModifier(self)) {
                if (lexer_util.cur(self).kind == .kw_const) {
                    had_const = true;
                    const_span = lexer_util.cur(self).span;
                }
                const snap = saveLexer(self);
                _ = lexer_util.eat(self);
                const next_k = lexer_util.cur(self).kind;
                const next_is_ident_or_mod = next_k == .ident or isTypeParamModifier(self) or expr_mod.isKeyword(next_k);
                if (next_is_ident_or_mod and next_k != .kw_extends and next_k != .eq and next_k != .comma and !lexer_util.isClosingGt(next_k)) {
                    continue;
                } else {
                    restoreLexer(self, snap);
                    break;
                }
            }
            break;
        }
        if (!allow_const and had_const) {
            try errors_mod.emitErrorAtSpanWithCode(self, const_span.?, "'const' type parameters can only be used on function, method, or class declarations.", 1274);
            return error.ParseError;
        }
        const name = try expr_mod.parseIdent(self);
        const constraint: ?NodeId = if (lexer_util.check(self, .kw_extends)) blk: {
            _ = lexer_util.eat(self);
            break :blk try parseTsType(self);
        } else null;
        const default_type: ?NodeId = if (lexer_util.check(self, .eq)) blk: {
            _ = lexer_util.eat(self);
            break :blk try parseTsType(self);
        } else null;
        try params.append(self.alloc, .{
            .name = name,
            .constraint = constraint,
            .default_type = default_type,
            .span = self.arena.get(name).span(),
        });
        if (lexer_util.eatIf(self, .comma) == null) break;
    }
    _ = try lexer_util.eatClosingGt(self);
    const owned_params = try params.toOwnedSlice(self.alloc);
    if (owned_params.len == 0) {
        try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "type parameter list cannot be empty", 1098);
        return error.ParseError;
    }
    try scope_mod.validateTypeParams(self, owned_params);
    return owned_params;
}

pub fn saveLexer(self: *Parser) LexerSnapshot {
    return .{
        .peeked = self.lexer.peeked,
        .pos = self.lexer.pos,
        .line = self.lexer.line,
        .line_start = self.lexer.line_start,
        .last_kind = self.lexer.last_kind,
        .template_stack = self.lexer.template_stack,
        .template_depth = self.lexer.template_depth,
        .brace_depth = self.lexer.brace_depth,
        .pending_comments_len = self.lexer.pending_comments_len,
        .comments_len = self.comments.items.len,
        .mode = self.lexer.mode,
        .had_line_terminator = self.lexer.had_line_terminator,
    };
}

pub fn restoreLexer(self: *Parser, snap: LexerSnapshot) void {
    self.lexer.peeked = snap.peeked;
    self.lexer.pos = snap.pos;
    self.lexer.line = snap.line;
    self.lexer.line_start = snap.line_start;
    self.lexer.last_kind = snap.last_kind;
    self.lexer.template_stack = snap.template_stack;
    self.lexer.template_depth = snap.template_depth;
    self.lexer.brace_depth = snap.brace_depth;
    self.lexer.pending_comments_len = snap.pending_comments_len;
    self.comments.items.len = snap.comments_len;
    self.lexer.mode = snap.mode;
    self.lexer.had_line_terminator = snap.had_line_terminator;
}

pub fn hasConditionalQuestionLookahead(self: *Parser) bool {
    var scan = self.lexer;
    _ = scan.next(); // skip `extends`
    var depth: u32 = 0;
    var found_question = false;
    while (true) {
        const tok_item = scan.next();
        if (tok_item.kind == .eof or tok_item.kind == .semicolon) return false;
        switch (tok_item.kind) {
            .lparen, .lbracket, .lbrace, .lt => depth += 1,
            .rparen, .rbracket => {
                if (depth == 0) return found_question;
                depth -= 1;
            },
            .rbrace, .gt, .gt2, .gt3, .comma => {
                if (depth == 0) return false;
                depth -= 1;
            },
            .question => {
                if (depth == 0) found_question = true;
            },
            else => {},
        }
    }
}

pub fn looksLikeGenericArrowInJsx(self: *Parser) bool {
    const snap = saveLexer(self);
    const diag_len = self.diags.items.items.len;
    defer {
        restoreLexer(self, snap);
        self.diags.items.items.len = diag_len;
    }
    _ = self.lexer.next();
    const after_lt = self.lexer.peek().kind;
    // first token must be an ident (the type param name)
    if (after_lt != .ident) return false;
    _ = self.lexer.next();
    const after_ident = self.lexer.peek().kind;
    return after_ident == .kw_extends or after_ident == .comma or after_ident == .eq;
}

pub fn tryParseGenericArrow(self: *Parser) !?NodeId {
    if (!self.opts.typescript or !lexer_util.check(self, .lt)) return null;
    if (self.opts.jsx and !looksLikeGenericArrowInJsx(self)) return null;

    const snap = saveLexer(self);
    const arena_len = self.arena.nodes.items.len;
    const diag_len = self.diags.items.items.len;

    const start_sp = lexer_util.cur(self).span;
    const type_params = parseTsTypeParams(self) catch {
        restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    };

    const arrow = expr_mod.parseArrowWithTypeParams(self, start_sp, type_params, false) catch {
        restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    };

    return arrow;
}

pub fn tryParseTypeArgsBeforeCall(self: *Parser) !?[]NodeId {
    if (!lexer_util.check(self, .lt) and !lexer_util.check(self, .lt2)) return null;
    const snap = saveLexer(self);
    const arena_len = self.arena.nodes.items.len;
    const diag_len = self.diags.items.items.len;
    const type_args = parseTsTypeArgs(self) catch {
        restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    };
    if (lexer_util.check(self, .lparen)) return type_args;
    if (lexer_util.check(self, .template_head) or lexer_util.check(self, .template_no_sub)) return type_args;
    // `a<b>?.()` is valid instantiation + optional call (tsc accepts,
    // e.g. optionalChainWithInstantiationExpression2). `a<b>?.c`,
    // `a<b>?.[c]`, `a<b>.c` are invalid (Babel: must parenthesize as
    // `(a<b>).c`). Distinguish by peeking past `?.`: only `?.(` allows
    // instantiation; otherwise treat `<...>` as comparison (which will
    // then correctly error on `.c` / `?.c` as invalid syntax).
    if (lexer_util.check(self, .question_dot)) {
        const snap2 = saveLexer(self);
        _ = lexer_util.eat(self); // eat `?.`
        const followed_by_lparen = lexer_util.check(self, .lparen);
        restoreLexer(self, snap2);
        if (followed_by_lparen) return type_args;
        restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    }
    if (self.lexer.had_line_terminator or canFollowTsInstantiationExpr(lexer_util.cur(self).kind)) return type_args;
    restoreLexer(self, snap);
    self.arena.nodes.items.len = arena_len;
    self.diags.items.items.len = diag_len;
    return null;
}

pub fn canFollowTsInstantiationExpr(kind: TokenKind) bool {
    return switch (kind) {
        .ident,
        .number,
        .string,
        .template_no_sub,
        .template_head,
        .kw_true,
        .kw_false,
        .kw_null,
        .kw_this,
        .kw_super,
        .kw_new,
        .kw_function,
        .kw_class,
        .kw_async,
        .kw_yield,
        .lparen,
        .lbrace,
        .lbracket,
        .lt,
        .dot,
        .question_dot,
        .eq,
        .plus_eq,
        .minus_eq,
        .star_eq,
        .slash_eq,
        .percent_eq,
        .star2_eq,
        .lt2_eq,
        .gt2_eq,
        .gt3_eq,
        .amp_eq,
        .pipe_eq,
        .caret_eq,
        .amp2_eq,
        .pipe2_eq,
        .question2_eq,
        => false,
        else => true,
    };
}

pub fn tryParseInstantiationExprTypeArgs(self: *Parser) !?[]NodeId {
    if (!lexer_util.check(self, .lt)) return null;
    const snap = saveLexer(self);
    const arena_len = self.arena.nodes.items.len;
    const diag_len = self.diags.items.items.len;
    const type_args = parseTsTypeArgs(self) catch {
        restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    };
    if (!canFollowTsInstantiationExpr(lexer_util.cur(self).kind)) {
        restoreLexer(self, snap);
        self.arena.nodes.items.len = arena_len;
        self.diags.items.items.len = diag_len;
        return null;
    }
    return type_args;
}

pub fn skipTypeArgs(self: *Parser) !void {
    _ = try lexer_util.eatOpeningLt(self);
    if (lexer_util.checkClosingGt(self)) {
        try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "Type argument list cannot be empty.", 1098);
        return error.ParseError;
    }
    var depth: u32 = 1;
    while (depth > 0 and !lexer_util.check(self, .eof)) {
        if (lexer_util.checkOpeningLt(self)) {
            _ = try lexer_util.eatOpeningLt(self);
            depth += 1;
        } else if (lexer_util.checkClosingGt(self)) {
            _ = try lexer_util.eatClosingGt(self);
            depth -= 1;
        } else {
            _ = lexer_util.eat(self);
        }
    }
}

pub fn parseTsTypeList(self: *Parser) ![]NodeId {
    var list = std.ArrayListUnmanaged(NodeId).empty;
    try list.append(self.alloc, try parseTsType(self));
    while (lexer_util.eatIf(self, .comma) != null) try list.append(self.alloc, try parseTsType(self));
    return list.toOwnedSlice(self.alloc);
}

pub fn parseTsTupleType(self: *Parser) !NodeId {
    const open = lexer_util.eat(self);
    var types = std.ArrayListUnmanaged(NodeId).empty;
    var seen_optional = false;
    while (!lexer_util.check(self, .rbracket) and !lexer_util.check(self, .eof)) {
        const is_rest = lexer_util.eatIf(self, .dotdotdot) != null;
        var is_labeled = false;
        var is_optional = false;
        if (lexer_util.check(self, .ident) or expr_mod.isKeyword(lexer_util.cur(self).kind)) {
            const snap = saveLexer(self);
            _ = lexer_util.eat(self);
            const has_q = lexer_util.eatIf(self, .question) != null;
            if (lexer_util.check(self, .colon)) {
                _ = lexer_util.eat(self);
                is_labeled = true;
                if (has_q) is_optional = true;
            } else {
                restoreLexer(self, snap);
            }
        }
        const ty = try parseTsType(self);
        if (lexer_util.eatIf(self, .question) != null) {
            if (is_labeled) {
                try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "a labeled tuple element cannot declare '?' on type", 5085);
                return error.ParseError;
            }
            is_optional = true;
        }
        if (!is_rest) {
            if (is_optional) {
                seen_optional = true;
            } else if (seen_optional) {
                try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "a required element cannot follow an optional element", 1257);
                return error.ParseError;
            }
        }
        try types.append(self.alloc, ty);
        if (lexer_util.eatIf(self, .comma) == null) break;
    }
    const close = try lexer_util.expect(self, .rbracket);
    return self.arena.push(.{ .ts_tuple = .{ .types = try types.toOwnedSlice(self.alloc), .span = .{ .start = open.span.start, .end = close.span.end, .line = open.span.line, .col = open.span.col } } });
}

pub fn parseTsObjectTypeSkip(self: *Parser) !NodeId {
    const open = lexer_util.eat(self);
    var depth: u32 = 1;
    var paren_depth: u32 = 0;
    var type_param_depth: u32 = 0;
    while (depth > 0 and !lexer_util.check(self, .eof)) {
        const cur_tok = lexer_util.cur(self);
        if (cur_tok.raw.len > 0 and cur_tok.raw[0] == '#') {
            try errors_mod.emitErrorWithCode(self, cur_tok, "an accessibility modifier or private identifier cannot be used in a type literal or interface", 18010);
            return error.ParseError;
        }
        if (depth == 1 and paren_depth == 0 and type_param_depth == 0) {
            if (cur_tok.kind == .eq) {
                try errors_mod.emitErrorWithCode(self, cur_tok, "An interface or type literal member cannot have an initializer.", 1248);
                return error.ParseError;
            }
            if (std.mem.eql(u8, cur_tok.raw, "as") or cur_tok.kind == .kw_as) {
                if (lexer_util.peek2Kind(self) == .rbracket) {
                    try errors_mod.emitErrorWithCode(self, lexer_util.peek2(self), "type expected after 'as'", 1005);
                    return error.ParseError;
                }
            }
            if (std.mem.eql(u8, cur_tok.raw, "private") or std.mem.eql(u8, cur_tok.raw, "public") or std.mem.eql(u8, cur_tok.raw, "protected") or std.mem.eql(u8, cur_tok.raw, "static") or std.mem.eql(u8, cur_tok.raw, "declare") or std.mem.eql(u8, cur_tok.raw, "abstract")) {
                const next_k = lexer_util.peek2Kind(self);
                if ((next_k == .ident or expr_mod.isKeyword(next_k) or next_k == .string) and !guards_mod.hasLineTerminatorBefore(self, lexer_util.peek2(self))) {
                    try errors_mod.emitErrorWithCode(self, cur_tok, "modifier cannot appear on a type member", 1070);
                    return error.ParseError;
                }
            }
            if (std.mem.eql(u8, cur_tok.raw, "readonly")) {
                const snap = saveLexer(self);
                _ = lexer_util.eat(self);
                if (lexer_util.check(self, .ident) or expr_mod.isKeyword(lexer_util.cur(self).kind) or lexer_util.check(self, .string)) {
                    _ = lexer_util.eat(self);
                    if (lexer_util.check(self, .lparen) or lexer_util.check(self, .lt)) {
                        restoreLexer(self, snap);
                        try errors_mod.emitErrorWithCode(self, cur_tok, "'readonly' modifier cannot appear on a method", 1024);
                        return error.ParseError;
                    }
                }
                restoreLexer(self, snap);
            }
            if (std.mem.eql(u8, cur_tok.raw, "get") or std.mem.eql(u8, cur_tok.raw, "set")) {
                const is_get = std.mem.eql(u8, cur_tok.raw, "get");
                const snap = saveLexer(self);
                _ = lexer_util.eat(self);
                if (lexer_util.check(self, .ident) or expr_mod.isKeyword(lexer_util.cur(self).kind) or lexer_util.check(self, .string)) {
                    _ = lexer_util.eat(self);
                    if (lexer_util.check(self, .lt)) {
                        restoreLexer(self, snap);
                        try errors_mod.emitErrorWithCode(self, cur_tok, "An accessor cannot have type parameters.", 1094);
                        return error.ParseError;
                    }
                    if (lexer_util.check(self, .colon)) {
                        restoreLexer(self, snap);
                        try errors_mod.emitErrorWithCode(self, cur_tok, "expected '('", 1005);
                        return error.ParseError;
                    }
                    if (lexer_util.eatIf(self, .lparen) != null) {
                        if (is_get) {
                            if (!lexer_util.check(self, .rparen)) {
                                try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "A 'get' accessor cannot have parameters.", 1054);
                                return error.ParseError;
                            }
                        } else {
                            if (lexer_util.check(self, .rparen)) {
                                try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "A 'set' accessor must have exactly one parameter.", 1049);
                                return error.ParseError;
                            }
                            if (lexer_util.check(self, .dotdotdot)) {
                                try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "A 'set' accessor cannot have rest parameter.", 1049);
                                return error.ParseError;
                            }
                            _ = lexer_util.eat(self); // eat param name
                            if (lexer_util.check(self, .question)) {
                                try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "A 'set' accessor parameter cannot be optional.", 1051);
                                return error.ParseError;
                            }
                            // Skip type annotation if present
                            if (lexer_util.eatIf(self, .colon) != null) {
                                var p_depth: u32 = 0;
                                while (!lexer_util.check(self, .eof)) {
                                    if (lexer_util.check(self, .lparen)) p_depth += 1;
                                    if (lexer_util.check(self, .rparen)) {
                                        if (p_depth == 0) break;
                                        p_depth -= 1;
                                    }
                                    if (lexer_util.check(self, .comma) and p_depth == 0) break;
                                    _ = lexer_util.eat(self);
                                }
                            }
                            if (lexer_util.check(self, .comma)) {
                                try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "A 'set' accessor must have exactly one parameter.", 1049);
                                return error.ParseError;
                            }
                            _ = lexer_util.eatIf(self, .rparen);
                            if (lexer_util.check(self, .colon)) {
                                try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "A 'set' accessor cannot have a return type annotation.", 1095);
                                return error.ParseError;
                            }
                        }
                    }
                }
                restoreLexer(self, snap);
            }
        }
        if (lexer_util.check(self, .lbrace)) depth += 1;
        if (lexer_util.check(self, .rbrace)) depth -= 1;
        if (lexer_util.check(self, .lparen)) paren_depth += 1;
        if (lexer_util.check(self, .rparen)) {
            if (paren_depth > 0) paren_depth -= 1;
        }
        if (lexer_util.check(self, .lt)) type_param_depth += 1;
        if (lexer_util.check(self, .gt)) {
            if (type_param_depth > 0) type_param_depth -= 1;
        }
        _ = lexer_util.eat(self);
    }
    return self.arena.push(.{ .ts_keyword = .{ .keyword = .object, .span = open.span } });
}

pub fn parseTsInterface(self: *Parser) !NodeId {
    const kw = lexer_util.eat(self);
    if (guards_mod.hasLineTerminatorBefore(self, lexer_util.cur(self))) {
        try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "line break not permitted after 'interface'", 1005);
        return error.ParseError;
    }
    const id = try expr_mod.parseIdentOrKeywordAsIdent(self);
    try scope_mod.declareIdentifierNode(self, id, .interface_decl);
    const type_params: []ast.TsTypeParam = if (lexer_util.check(self, .lt)) try parseTsTypeParamsWithConst(self, true) else &.{};
    var extends: []NodeId = &.{};
    if (lexer_util.eatIf(self, .kw_extends) != null) {
        if (lexer_util.check(self, .lbrace)) {
            try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "'extends' list cannot be empty", 1099);
            return error.ParseError;
        }
        extends = try parseTsTypeList(self);
    }
    // Parse `{ ... }` and synthesise body members if there is any non-whitespace
    // content inside. We don't yet structure the members, but tracking "is
    // body empty" via source inspection lets AST-based rules like
    // `no-empty-object-type` and `no-empty-interface` distinguish between
    // `interface I {}` and `interface I { x: number; }`.
    var has_body_content: bool = false;
    var body_end: usize = kw.span.end;
    if (lexer_util.check(self, .lbrace)) {
        const body_start = self.lexer.pos;
        _ = try parseTsObjectTypeSkip(self);
        body_end = self.lexer.pos;
        if (body_end > body_start + 1) {
            // Subtract the closing `}`; if any char between isn't whitespace,
            // the interface has members.
            for (self.src[body_start .. body_end - 1]) |ch| {
                if (!std.ascii.isWhitespace(ch)) {
                    has_body_content = true;
                    break;
                }
            }
        }
    }
    var body: []ast.TsTypeMember = &.{};
    if (has_body_content) {
        body = try self.alloc.alloc(ast.TsTypeMember, 1);
        body[0] = .{ .kind = .{ .prop = .{ .key = id, .type_ann = null, .optional = false, .readonly = false } }, .span = kw.span };
    }
    const full_sp = tok.Span{ .start = kw.span.start, .end = @intCast(body_end), .line = kw.span.line, .col = kw.span.col };
    return self.arena.push(.{ .ts_interface = .{ .id = id, .extends = extends, .body = body, .type_params = type_params, .span = full_sp } });
}

pub fn parseTsTypeAlias(self: *Parser) !NodeId {
    const kw = lexer_util.eat(self);
    return parseTsTypeAliasAfterTypeKeywordWithSpan(self, kw.span);
}

pub fn parseTsTypeAliasAfterTypeKeyword(self: *Parser) !NodeId {
    return parseTsTypeAliasAfterTypeKeywordWithSpan(self, lexer_util.cur(self).span);
}

pub fn parseTsTypeAliasAfterTypeKeywordWithSpan(self: *Parser, span: tok.Span) !NodeId {
    const id = try expr_mod.parseIdentOrKeywordAsIdent(self);
    try scope_mod.declareIdentifierNode(self, id, .type_alias);
    const type_params: []ast.TsTypeParam = if (lexer_util.check(self, .lt)) try parseTsTypeParamsWithConst(self, false) else &.{};
    _ = try lexer_util.expect(self, .eq);
    const type_ann = try parseTsType(self);
    const semi = lexer_util.eatIf(self, .semicolon);
    const end_pos = if (semi) |s| s.span.end else self.arena.get(type_ann).span().end;
    const full_sp = tok.Span{ .start = span.start, .end = end_pos, .line = span.line, .col = span.col };
    return self.arena.push(.{ .ts_type_alias = .{ .id = id, .type_params = type_params, .type_ann = type_ann, .span = full_sp } });
}

pub fn parseTsEnum(self: *Parser) !NodeId {
    const is_const = lexer_util.eatIf(self, .kw_const) != null;
    const kw = try lexer_util.expect(self, .kw_enum);
    const id = try expr_mod.parseIdentOrKeywordAsIdent(self);
    const decl_kind: types_mod.DeclKind = if (is_const) .const_enum_decl else .enum_decl;
    try scope_mod.declareIdentifierNode(self, id, decl_kind);
    _ = try lexer_util.expect(self, .lbrace);
    var members = std.ArrayListUnmanaged(ast.TsEnumMember).empty;
    while (!lexer_util.check(self, .rbrace) and !lexer_util.check(self, .eof)) {
        // TS enum member names may be identifiers, string literals, or computed bracketed keys
        // (e.g. `enum E { "kebab-case" }` or `enum E { ["Content-Type"] = "..." }`).
        const mid: NodeId = if (lexer_util.check(self, .lbracket)) blk: {
            _ = lexer_util.eat(self);
            const inner = try expr_mod.parseAssignExpr(self);
            _ = try lexer_util.expect(self, .rbracket);
            break :blk inner;
        } else if (lexer_util.check(self, .string)) blk: {
            const t = lexer_util.eat(self);
            const inner = if (t.raw.len >= 2) t.raw[1 .. t.raw.len - 1] else t.raw;
            break :blk try self.arena.push(.{ .str_lit = .{ .raw = t.raw, .value = inner, .span = t.span } });
        } else try expr_mod.parseIdentOrKeywordAsIdent(self);
        const init_val: ?NodeId = if (lexer_util.eatIf(self, .eq) != null) try expr_mod.parseAssignExpr(self) else null;
        try members.append(self.alloc, .{ .id = mid, .init = init_val, .span = self.arena.get(mid).span() });

        if (lexer_util.eatIf(self, .comma) != null) continue;
        if (lexer_util.check(self, .rbrace)) break;

        try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "expected ',' between enum members", 1005);
        return error.ParseError;
    }
    _ = try lexer_util.expect(self, .rbrace);
    return self.arena.push(.{ .ts_enum = .{ .id = id, .members = try members.toOwnedSlice(self.alloc), .is_const = is_const, .span = kw.span } });
}

pub fn parseTsGlobal(self: *Parser) !NodeId {
    const kw = lexer_util.eat(self);
    _ = try lexer_util.expect(self, .lbrace);
    while (!lexer_util.check(self, .rbrace) and !lexer_util.check(self, .eof)) {
        _ = try stmt_mod.parseStatement(self);
    }
    _ = try lexer_util.expect(self, .rbrace);
    return self.arena.push(.{ .empty_stmt = .{ .span = kw.span } });
}

pub fn parseTsDeclare(self: *Parser) !NodeId {
    const kw = lexer_util.eat(self);
    const saved_ambient = self.in_ambient_context;
    self.in_ambient_context += 1;
    defer self.in_ambient_context = saved_ambient;

    if (lexer_util.check(self, .ident) and std.mem.eql(u8, lexer_util.cur(self).raw, "global") and lexer_util.peek2Kind(self) == .lbrace) {
        return parseTsGlobal(self);
    }
    if (lexer_util.check(self, .kw_module) and lexer_util.peek2Kind(self) != .string) {
        if (!self.opts.dts) {
            try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "'module ... {}' declarations must have a string name. Use 'namespace ... {}' instead.", 1005);
            return error.ParseError;
        }
    }
    if (lexer_util.check(self, .kw_namespace) or (lexer_util.check(self, .kw_module) and lexer_util.peek2Kind(self) == .ident)) {
        try parseTsAmbientNamespaceLike(self);
        return self.arena.push(.{ .empty_stmt = .{ .span = kw.span } });
    }
    if (lexer_util.check(self, .kw_module) and lexer_util.peek2Kind(self) == .string) {
        try parseTsAmbientExternalModule(self);
        return self.arena.push(.{ .empty_stmt = .{ .span = kw.span } });
    }
    if (lexer_util.check(self, .kw_enum) or (lexer_util.check(self, .kw_const) and lexer_util.peek2Kind(self) == .kw_enum)) {
        return parseTsEnum(self);
    }
    if (lexer_util.check(self, .kw_var) or lexer_util.check(self, .kw_let) or lexer_util.check(self, .kw_const)) {
        try parseTsAmbientVarDecl(self);
        return self.arena.push(.{ .empty_stmt = .{ .span = kw.span } });
    }
    self.in_ambient_context += 1;
    defer self.in_ambient_context -= 1;
    const s = try stmt_mod.parseStatement(self);
    if (self.arena.get(s).* == .expr_stmt) {
        try errors_mod.emitErrorWithCode(self, kw, "expected declaration after 'declare'", 1005);
        return error.ParseError;
    }
    return self.arena.push(.{ .empty_stmt = .{ .span = kw.span } });
}

pub fn parseTsAmbientVarDecl(self: *Parser) !void {
    const k = lexer_util.eat(self).kind;
    const is_const = k == .kw_const;
    while (!lexer_util.check(self, .semicolon) and !lexer_util.check(self, .eof)) {
        _ = try pat_mod.parseBindingPattern(self);
        if (lexer_util.eatIf(self, .bang) != null) {
            try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "definite assignment assertions cannot be used in ambient contexts", 1005);
            return error.ParseError;
        }
        var type_ann: ?NodeId = null;
        if (lexer_util.check(self, .colon)) {
            _ = lexer_util.eat(self);
            type_ann = try parseTsType(self);
        }
        if (lexer_util.eatIf(self, .eq) != null) {
            if (!is_const or type_ann != null) {
                try errors_mod.emitErrorWithCode(self, lexer_util.cur(self), "initializers are not allowed in ambient contexts", 1039);
                return error.ParseError;
            }
            const init_expr = try expr_mod.parseAssignExpr(self);
            if (!isValidAmbientConstInit(self.arena, init_expr)) {
                try errors_mod.emitErrorAtSpanWithCode(self, self.arena.get(init_expr).span(), "A 'const' initializer in an ambient context must be a string or numeric literal or literal enum reference.", 1254);
                return error.ParseError;
            }
        }
        if (lexer_util.eatIf(self, .comma) == null) break;
    }
    _ = lexer_util.eatIf(self, .semicolon);
}

pub fn isValidAmbientConstInit(arena: *const ast.Arena, node_id: NodeId) bool {
    const node = arena.get(node_id);
    return switch (node.*) {
        .str_lit => |s| !s.is_parenthesized,
        .num_lit => |n| !n.is_parenthesized,
        .bool_lit => |b| !b.is_parenthesized,
        .template_lit => |t| t.exprs.len == 0,
        .unary_expr => |u| (u.op == .minus or u.op == .plus) and !u.is_parenthesized and
            arena.get(u.argument).* == .num_lit,
        .member_expr => |m| {
            if (m.is_parenthesized) return false;
            if (!m.computed) return isIdentOrMember(arena, m.object);
            // Allow Enum['prop'], Enum["prop"], Enum[`prop`], Enum[123]
            // which tsc accepts as literal enum references in ambient contexts.
            if (!isIdentOrMember(arena, m.object)) return false;
            const prop = arena.get(m.prop);
            return switch (prop.*) {
                .str_lit => |s| !s.is_parenthesized,
                .num_lit => |n| !n.is_parenthesized,
                .template_lit => |t| t.exprs.len == 0,
                else => false,
            };
        },
        else => false,
    };
}

fn isIdentOrMember(arena: *const ast.Arena, node_id: NodeId) bool {
    const node = arena.get(node_id);
    return switch (node.*) {
        .ident => |i| !i.is_parenthesized,
        .member_expr => |m| !m.is_parenthesized and !m.computed and isIdentOrMember(arena, m.object),
        else => false,
    };
}

pub fn parseTsAmbientNamespaceLike(self: *Parser) !void {
    _ = lexer_util.eat(self);
    _ = try expr_mod.parseIdentOrKeywordAsIdent(self);
    while (lexer_util.eatIf(self, .dot) != null) {
        _ = try expr_mod.parseIdentOrKeywordAsIdent(self);
    }
    if (!lexer_util.check(self, .lbrace)) {
        _ = lexer_util.eatIf(self, .semicolon);
        return;
    }
    _ = try lexer_util.expect(self, .lbrace);
    try scope_mod.pushScope(self);
    defer scope_mod.popScope(self);
    const saved_ambient = self.in_ambient_context;
    self.in_ambient_context += 1;
    defer self.in_ambient_context = saved_ambient;
    self.in_namespace_depth += 1;
    defer self.in_namespace_depth -= 1;
    while (!lexer_util.check(self, .rbrace) and !lexer_util.check(self, .eof)) {
        _ = try stmt_mod.parseStatement(self);
    }
    _ = try lexer_util.expect(self, .rbrace);
}

pub fn parseTsAmbientExternalModule(self: *Parser) !void {
    _ = try lexer_util.expect(self, .kw_module);
    _ = try expr_mod.parseStrLit(self);
    if (!lexer_util.check(self, .lbrace)) {
        _ = lexer_util.eatIf(self, .semicolon);
        return;
    }
    _ = try lexer_util.expect(self, .lbrace);
    try scope_mod.pushScope(self);
    defer scope_mod.popScope(self);
    const saved_ambient = self.in_ambient_context;
    self.in_ambient_context += 1;
    defer self.in_ambient_context = saved_ambient;
    while (!lexer_util.check(self, .rbrace) and !lexer_util.check(self, .eof)) {
        _ = try stmt_mod.parseStatement(self);
    }
    _ = try lexer_util.expect(self, .rbrace);
}

pub fn parseTsNamespace(self: *Parser) !NodeId {
    const kw = lexer_util.eat(self);
    if (kw.kind == .kw_module and !lexer_util.check(self, .string) and !self.opts.dts) {
        try errors_mod.emitErrorWithCode(self, kw, "'module ... {}' declarations must have a string name. Use 'namespace ... {}' instead.", 1005);
        return error.ParseError;
    }
    var ids = std.ArrayListUnmanaged(NodeId).empty;
    defer ids.deinit(self.alloc);

    const first_id = if (lexer_util.check(self, .string))
        try expr_mod.parseStrLit(self)
    else blk: {
        const cur_t = lexer_util.cur(self);
        var buf: [128]u8 = undefined;
        const unescaped = pat_mod.unescapeIdent(cur_t.raw, &buf);
        if (scope_mod.isStrictModeReservedWord(unescaped)) {
            try errors_mod.emitErrorWithCode(self, cur_t, "reserved word cannot be used as identifier", 1100);
            return error.ParseError;
        }
        break :blk try expr_mod.parseIdentOrKeywordAsIdent(self);
    };
    try ids.append(self.alloc, first_id);

    while (lexer_util.eatIf(self, .dot) != null) {
        const cur_t = lexer_util.cur(self);
        var buf: [128]u8 = undefined;
        const unescaped = pat_mod.unescapeIdent(cur_t.raw, &buf);
        if (scope_mod.isStrictModeReservedWord(unescaped)) {
            try errors_mod.emitErrorWithCode(self, cur_t, "reserved word cannot be used as identifier", 1100);
            return error.ParseError;
        }
        const next_id = try expr_mod.parseIdentOrKeywordAsIdent(self);
        try ids.append(self.alloc, next_id);
    }

    if (!lexer_util.check(self, .lbrace)) {
        _ = lexer_util.eatIf(self, .semicolon);
        return self.arena.push(.{ .empty_stmt = .{ .span = kw.span } });
    }

    _ = lexer_util.eat(self);
    try scope_mod.pushScope(self);
    defer scope_mod.popScope(self);
    self.in_namespace_depth += 1;
    defer self.in_namespace_depth -= 1;

    var body = std.ArrayListUnmanaged(NodeId).empty;
    while (!lexer_util.check(self, .rbrace) and !lexer_util.check(self, .eof)) {
        try body.append(self.alloc, try stmt_mod.parseModuleItem(self));
    }
    _ = try lexer_util.expect(self, .rbrace);

    var cur_body = try body.toOwnedSlice(self.alloc);
    var i: usize = ids.items.len;
    while (i > 1) {
        i -= 1;
        const inner_id = ids.items[i];
        const inner_ns = try self.arena.push(.{ .ts_namespace = .{ .id = inner_id, .body = cur_body, .span = kw.span } });
        const exp_inner = try self.arena.push(.{ .export_decl = .{ .kind = .{ .decl = inner_ns }, .span = kw.span } });
        const new_slice = try self.alloc.alloc(NodeId, 1);
        new_slice[0] = exp_inner;
        cur_body = new_slice;
    }

    return self.arena.push(.{ .ts_namespace = .{ .id = ids.items[0], .body = cur_body, .span = kw.span } });
}
