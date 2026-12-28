const std = @import("std");
const ast = @import("ast");
const lexer_mod = @import("lexer");

pub fn isStatementStartKind(k: lexer_mod.TokenKind) bool {
    return switch (k) {
        .kw_var, .kw_let, .kw_const, .kw_function, .kw_class, .kw_interface, .kw_type, .kw_enum, .kw_namespace, .kw_module, .kw_import, .kw_export, .kw_declare, .kw_abstract, .kw_async, .kw_await, .kw_yield, .kw_return, .kw_if, .kw_for, .kw_while, .kw_do, .kw_switch, .kw_try, .kw_throw, .kw_break, .kw_continue, .kw_typeof, .kw_void, .kw_delete, .kw_new, .kw_debugger, .kw_with, .kw_this, .kw_super, .kw_true, .kw_false, .kw_null, .kw_using => true,
        else => false,
    };
}

pub fn typeTokenExpectsOperand(k: lexer_mod.TokenKind) bool {
    return switch (k) {
        .pipe, .amp, .amp2, .caret, .question, .colon, .dot, .comma, .lt, .lt2, .gt2, .gt3, .arrow, .dotdotdot, .minus, .plus, .bang, .tilde, .star, .slash, .percent, .kw_extends, .kw_keyof, .kw_typeof, .kw_infer, .kw_readonly, .kw_is, .kw_new, .kw_in, .kw_of => true,
        else => false,
    };
}

pub fn isTypeContinuationKind(k: lexer_mod.TokenKind) bool {
    return switch (k) {
        .arrow, .pipe, .amp, .amp2, .caret, .question, .colon, .dot, .lbracket, .kw_extends => true,
        else => false,
    };
}

pub fn isParamNameStartKind(k: lexer_mod.TokenKind) bool {
    return isBindingNameKind(k) or k == .private_name or k == .lbrace or k == .lbracket or k == .dotdotdot;
}

pub fn accessibilityFromName(name: []const u8) ?ast.Accessibility {
    if (std.mem.eql(u8, name, "public")) return .public;
    if (std.mem.eql(u8, name, "private")) return .private;
    if (std.mem.eql(u8, name, "protected")) return .protected;
    return null;
}

pub fn infixPrec(kind: lexer_mod.TokenKind) u8 {
    return switch (kind) {
        .eq2, .bang_eq, .eq3, .bang_eq2 => 10,
        .lt, .lt_eq, .gt, .gt_eq, .kw_in, .kw_instanceof => 11,
        .lt2, .gt2, .gt3 => 12,
        .plus, .minus => 13,
        .star, .slash, .percent => 14,
        .star2 => 15,
        .amp => 9,
        .caret => 8,
        .pipe => 7,
        .amp2 => 6,
        .pipe2 => 5,
        .question2 => 5,
        .dot, .lbracket, .lparen, .question_dot => 19,
        .arrow => 0,
        .comma => 1,
        else => 0,
    };
}

pub inline fn isAssignOp(k: lexer_mod.TokenKind) bool {
    return switch (k) {
        .eq, .plus_eq, .minus_eq, .star_eq, .slash_eq, .percent_eq, .amp_eq, .pipe_eq, .caret_eq, .lt2_eq, .gt2_eq, .gt3_eq, .star2_eq, .question2_eq, .amp2_eq, .pipe2_eq => true,
        else => false,
    };
}

pub fn toAssignOp(k: lexer_mod.TokenKind) ast.AssignOp {
    return switch (k) {
        .eq => .eq,
        .plus_eq => .plus_eq,
        .minus_eq => .minus_eq,
        .star_eq => .star_eq,
        .slash_eq => .slash_eq,
        .percent_eq => .percent_eq,
        .amp_eq => .amp_eq,
        .pipe_eq => .pipe_eq,
        .caret_eq => .caret_eq,
        .lt2_eq => .lt2_eq,
        .gt2_eq => .gt2_eq,
        .gt3_eq => .gt3_eq,
        .star2_eq => .star2_eq,
        .question2_eq => .question2_eq,
        .amp2_eq => .amp2_eq,
        .pipe2_eq => .pipe2_eq,
        else => .eq,
    };
}

pub fn toBinOp(k: lexer_mod.TokenKind) ast.BinOp {
    return switch (k) {
        .eq2 => .eq2,
        .eq3 => .eq3,
        .bang_eq => .neq,
        .bang_eq2 => .neq2,
        .lt => .lt,
        .lt_eq => .lte,
        .gt => .gt,
        .gt_eq => .gte,
        .plus => .plus,
        .minus => .minus,
        .star => .star,
        .slash => .slash,
        .percent => .percent,
        .star2 => .star2,
        .amp => .amp,
        .pipe => .pipe,
        .caret => .caret,
        .amp2 => .amp2,
        .pipe2 => .pipe2,
        .question2 => .question2,
        .lt2 => .lt2,
        .gt2 => .gt2,
        .gt3 => .gt3,
        .kw_in => .in,
        .kw_instanceof => .instanceof,
        .comma => .comma,
        else => .plus,
    };
}

pub fn toUnaryOp(k: lexer_mod.TokenKind) ast.UnaryOp {
    return switch (k) {
        .plus => .plus,
        .minus => .minus,
        .bang => .bang,
        .tilde => .tilde,
        .kw_typeof => .typeof,
        .kw_void => .void,
        .kw_delete => .delete,
        else => .plus,
    };
}

pub fn isPropertyNameKind(k: lexer_mod.TokenKind) bool {
    return k == .ident or k == .private_name or keywordName(k).len > 0;
}

pub fn isBindingNameKind(k: lexer_mod.TokenKind) bool {
    if (k == .ident) return true;
    return switch (k) {
        .kw_get, .kw_set, .kw_async, .kw_await, .kw_yield, .kw_let, .kw_type, .kw_interface, .kw_namespace, .kw_declare, .kw_abstract, .kw_override, .kw_implements, .kw_readonly, .kw_satisfies, .kw_keyof, .kw_infer, .kw_never, .kw_unknown, .kw_is, .kw_module, .kw_accessor, .kw_from, .kw_as, .kw_of, .kw_static => true,
        else => false,
    };
}

pub fn keywordName(k: lexer_mod.TokenKind) []const u8 {
    return switch (k) {
        .kw_var => "var",
        .kw_let => "let",
        .kw_const => "const",
        .kw_function => "function",
        .kw_return => "return",
        .kw_if => "if",
        .kw_else => "else",
        .kw_for => "for",
        .kw_while => "while",
        .kw_do => "do",
        .kw_break => "break",
        .kw_continue => "continue",
        .kw_switch => "switch",
        .kw_case => "case",
        .kw_default => "default",
        .kw_throw => "throw",
        .kw_try => "try",
        .kw_catch => "catch",
        .kw_finally => "finally",
        .kw_new => "new",
        .kw_delete => "delete",
        .kw_typeof => "typeof",
        .kw_instanceof => "instanceof",
        .kw_void => "void",
        .kw_in => "in",
        .kw_of => "of",
        .kw_class => "class",
        .kw_extends => "extends",
        .kw_super => "super",
        .kw_this => "this",
        .kw_import => "import",
        .kw_export => "export",
        .kw_from => "from",
        .kw_as => "as",
        .kw_async => "async",
        .kw_await => "await",
        .kw_yield => "yield",
        .kw_static => "static",
        .kw_get => "get",
        .kw_set => "set",
        .kw_true => "true",
        .kw_false => "false",
        .kw_null => "null",
        .kw_with => "with",
        .kw_debugger => "debugger",
        .kw_type => "type",
        .kw_interface => "interface",
        .kw_namespace => "namespace",
        .kw_declare => "declare",
        .kw_abstract => "abstract",
        .kw_override => "override",
        .kw_implements => "implements",
        .kw_readonly => "readonly",
        .kw_satisfies => "satisfies",
        .kw_keyof => "keyof",
        .kw_infer => "infer",
        .kw_never => "never",
        .kw_unknown => "unknown",
        .kw_is => "is",
        .kw_enum => "enum",
        .kw_module => "module",
        .kw_using => "using",
        .kw_accessor => "accessor",
        else => "",
    };
}
