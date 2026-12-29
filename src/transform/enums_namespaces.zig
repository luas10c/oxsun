//! Lowers `enum` and `namespace` declarations to plain JavaScript.
//!
//! The emitted code has the same shape as `tsc`:
//!
//!     var E;
//!     (function (E) { E[E["A"] = 0] = "A"; })(E || (E = {}));
//!
//! Inside these bodies some names do not live in a JavaScript scope: enum members and exported
//! namespace variables are properties of the object being built. The pass therefore walks the program
//! with a scope chain and qualifies every reference to such a name (`x` becomes `N.x`).
const std = @import("std");
const ast = @import("parser").ast;
const bindings = @import("bindings.zig");
const NodeId = ast.NodeId;
const Span = ast.Span;

pub const Options = struct {
    /// Keep `const enum` declarations and references as if they were regular enums.
    preserve_const_enums: bool = false,
};

/// Names of top-level namespaces that only hold types, and so do not exist at runtime, go to `type_names`.
pub fn lower(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    program_id: NodeId,
    type_names: *std.StringHashMapUnmanaged(void),
    opts: Options,
) !void {
    var l = Lowering{ .arena = arena, .alloc = alloc, .type_names = type_names, .opts = opts };
    var scope = Scope{ .parent = null };
    l.scope = &scope;
    const program = arena.get(program_id).program;
    try l.hoistVars(program.body);
    program.body = try l.lowerScopeBody(program.body, .{ .kind = .top, .is_top_level = true });
}

/// A constant enum member, or null when the value is only known at runtime.
const Value = union(enum) { number: f64, string: []const u8 };

const EnumInfo = struct {
    name: []const u8,
    is_const: bool,
    members: std.StringHashMapUnmanaged(?Value) = .empty,
    /// Members that are strings even if the value is unknown, such as `"a" + x`. They have no reverse mapping.
    string_shaped: std.StringHashMapUnmanaged(void) = .empty,
    /// A reference other than an inlined `E.Member` needs the object at runtime.
    needs_object: bool = false,
};

const NamespaceInfo = struct {
    exports: std.StringHashMapUnmanaged(Export) = .empty,
    /// False while only types were declared in it, in which case no object exists at runtime.
    instantiated: bool = false,
};

const Export = struct {
    enum_info: ?*EnumInfo = null,
    namespace: ?*NamespaceInfo = null,
};

/// The function wrapped around an enum or namespace body. Its parameter is named after the declaration
/// unless something inside the body declares the same name.
const Container = struct {
    name: []const u8,
    refs: std.ArrayListUnmanaged(NodeId) = .empty,
    shadowed: bool = false,
    /// Whether the body declares a value, even one that prints nothing such as `export var x: T;`.
    instantiated: bool = false,
};

const Binding = struct {
    /// Set when the name is a property of this object instead of a variable.
    container: ?*Container = null,
    enum_info: ?*EnumInfo = null,
    namespace: ?*NamespaceInfo = null,
    /// Initializer of a `const`, which enum members may use as a constant.
    const_init: ?NodeId = null,
};

const Scope = struct {
    parent: ?*Scope,
    names: std.StringHashMapUnmanaged(Binding) = .empty,
};

const BodyKind = struct {
    kind: enum { top, function, block, namespace },
    container: ?*Container = null,
    namespace: ?*NamespaceInfo = null,
    implicit_exports: bool = false,
    /// The top level, or the inner parts of `namespace A.B.C` there. Declares with `var`, like `tsc`.
    is_top_level: bool = false,
};

const Lowering = struct {
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    type_names: *std.StringHashMapUnmanaged(void),
    opts: Options,
    scope: *Scope = undefined,
    containers: std.ArrayListUnmanaged(*Container) = .empty,
    /// What each enum and namespace declaration contributes to, set when its scope is entered.
    enum_infos: std.AutoHashMapUnmanaged(NodeId, *EnumInfo) = .empty,
    namespace_infos: std.AutoHashMapUnmanaged(NodeId, *NamespaceInfo) = .empty,
    /// Containers of the enum and namespace declarations whose bodies were already visited.
    lowered: std.AutoHashMapUnmanaged(NodeId, *Container) = .empty,
    /// Identifiers created by this pass, which must not be resolved again.
    generated: std.AutoHashMapUnmanaged(NodeId, void) = .empty,

    fn node(self: *Lowering, id: NodeId) ast.Node {
        return self.arena.get(id).*;
    }

    fn identName(self: *Lowering, id: NodeId) []const u8 {
        return switch (self.node(id)) {
            .ident => |i| i.name,
            else => "",
        };
    }

    // ---- scopes ----

    fn pushScope(self: *Lowering, scope: *Scope) void {
        scope.parent = self.scope;
        self.scope = scope;
    }

    fn popScope(self: *Lowering) void {
        self.scope = self.scope.parent.?;
    }

    fn declare(self: *Lowering, name: []const u8, binding: Binding) !void {
        try self.scope.names.put(self.alloc, name, binding);
        if (binding.container != null) return;
        for (self.containers.items) |c| {
            if (std.mem.eql(u8, c.name, name)) c.shadowed = true;
        }
    }

    fn resolve(self: *Lowering, name: []const u8) ?*Binding {
        var scope: ?*Scope = self.scope;
        while (scope) |s| : (scope = s.parent) {
            if (s.names.getPtr(name)) |b| return b;
        }
        return null;
    }

    const Declarer = struct {
        lowering: *Lowering,
        binding: Binding = .{},

        pub fn bind(self: *const Declarer, id: NodeId) !void {
            try self.lowering.declare(self.lowering.identName(id), self.binding);
        }
    };

    fn declarePattern(self: *Lowering, id: NodeId, binding: Binding) !void {
        try bindings.inPattern(self.arena, id, &Declarer{ .lowering = self, .binding = binding });
    }

    fn hoistVars(self: *Lowering, body: []const NodeId) !void {
        try bindings.hoisted(self.arena, body, &Declarer{ .lowering = self });
    }

    fn hoistVarsIn(self: *Lowering, id: NodeId) !void {
        try bindings.hoistedFrom(self.arena, id, &Declarer{ .lowering = self });
    }

    fn declarationOf(self: *Lowering, id: NodeId) NodeId {
        return bindings.declarationOf(self.arena, id);
    }

    fn isExportedIn(self: *Lowering, body: BodyKind, id: NodeId) bool {
        return body.implicit_exports or self.node(id) == .export_decl;
    }

    fn declareLexical(self: *Lowering, body: []const NodeId, kind: BodyKind) anyerror!void {
        for (body) |stmt| {
            const decl = self.declarationOf(stmt);
            const exported = kind.kind == .namespace and self.isExportedIn(kind, stmt);
            switch (self.node(decl)) {
                .var_decl => |v| {
                    if (exported) continue;
                    if (v.kind == .@"var") continue;
                    for (v.declarators) |d| try self.declarePattern(d.id, .{
                        .const_init = if (v.kind == .@"const" and self.node(d.id) == .ident) d.init else null,
                    });
                },
                .fn_decl => |f| if (f.id) |n| try self.declareKeepingInfo(self.identName(n)),
                .class_decl => |c| if (c.id) |n| try self.declareKeepingInfo(self.identName(n)),
                .import_decl => |i| for (i.specifiers) |s| try self.declareKeepingInfo(self.identName(s.local)),
                .ts_enum => |e| {
                    const name = self.identName(e.id);
                    const exp: ?*Export = if (exported) kind.namespace.?.exports.getPtr(name) else null;
                    const existing = self.scope.names.get(name);
                    const shared = if (exp) |x| x.enum_info else if (existing) |b| b.enum_info else null;
                    const info = shared orelse try self.newEnumInfo(name, e.is_const);
                    try self.enum_infos.put(self.alloc, decl, info);
                    try self.declare(name, .{
                        .enum_info = info,
                        .namespace = if (existing) |b| b.namespace else null,
                    });
                },
                .ts_namespace => |n| {
                    const name = self.identName(n.id);
                    const existing = self.scope.names.get(name);
                    const info = if (exported)
                        (kind.namespace.?.exports.get(name) orelse Export{}).namespace orelse try self.newNamespaceInfo()
                    else blk: {
                        const ns = if (existing) |b| b.namespace orelse try self.newNamespaceInfo() else try self.newNamespaceInfo();
                        try self.collectExports(ns, n.body, n.is_dotted);
                        break :blk ns;
                    };
                    try self.namespace_infos.put(self.alloc, decl, info);
                    try self.declare(name, .{ .namespace = info, .enum_info = if (existing) |b| b.enum_info else null });
                },
                else => {},
            }
        }
        for (body) |stmt| if (self.mergeableName(stmt)) |name| {
            if ((self.scope.names.get(name) orelse Binding{}).namespace) |n| n.instantiated = true;
        };
        for (body) |stmt| {
            const decl = self.declarationOf(stmt);
            if (self.enum_infos.get(decl)) |info| try self.evaluateEnum(self.node(decl).ts_enum, info);
        }
    }

    fn declareKeepingInfo(self: *Lowering, name: []const u8) !void {
        if (self.scope.names.contains(name)) return;
        try self.declare(name, .{});
    }

    fn newEnumInfo(self: *Lowering, name: []const u8, is_const: bool) !*EnumInfo {
        const info = try self.alloc.create(EnumInfo);
        info.* = .{ .name = name, .is_const = is_const };
        return info;
    }

    fn newNamespaceInfo(self: *Lowering) !*NamespaceInfo {
        const info = try self.alloc.create(NamespaceInfo);
        info.* = .{};
        return info;
    }

    fn declaresValue(self: *Lowering, body: []const NodeId) bool {
        for (body) |stmt| switch (self.node(self.declarationOf(stmt))) {
            .empty_stmt, .raw_decl => {},
            .var_decl => |v| if (!(v.is_import_alias and v.is_declare)) return true,
            .ts_namespace => |n| if (self.declaresValue(n.body)) return true,
            .ts_enum => |e| if (!e.is_const) return true,
            else => return true,
        };
        return false;
    }

    /// The namespace that `N` or `N.M` names, if it is declared in this file.
    fn namespaceNamed(self: *Lowering, id: NodeId) ?*NamespaceInfo {
        switch (self.node(id)) {
            .ident => |i| return (self.resolve(i.name) orelse return null).namespace,
            .member_expr => |m| {
                const parent = self.namespaceNamed(m.object) orelse return null;
                return (parent.exports.get(self.identName(m.prop)) orelse return null).namespace;
            },
            else => return null,
        }
    }

    fn collectExports(self: *Lowering, info: *NamespaceInfo, body: []const NodeId, implicit: bool) anyerror!void {
        if (self.declaresValue(body)) info.instantiated = true;
        for (body) |stmt| {
            if (!implicit and self.node(stmt) != .export_decl) continue;
            switch (self.node(self.declarationOf(stmt))) {
                .var_decl => |v| for (v.declarators) |d| {
                    try bindings.inPattern(self.arena, d.id, &VarExporter{ .lowering = self, .info = info });
                },
                .fn_decl => |f| if (f.id) |n| try self.addExport(info, self.identName(n), .{}),
                .class_decl => |c| if (c.id) |n| try self.addExport(info, self.identName(n), .{}),
                .ts_enum => |e| {
                    const name = self.identName(e.id);
                    const entry = try info.exports.getOrPutValue(self.alloc, name, .{});
                    if (entry.value_ptr.enum_info == null) entry.value_ptr.enum_info = try self.newEnumInfo(name, e.is_const);
                },
                .ts_namespace => |n| {
                    const name = self.identName(n.id);
                    if (!info.exports.contains(name)) try info.exports.put(self.alloc, name, .{});
                    const nested = info.exports.get(name).?.namespace orelse try self.newNamespaceInfo();
                    info.exports.getPtr(name).?.namespace = nested;
                    try self.collectExports(nested, n.body, n.is_dotted);
                },
                else => {},
            }
        }
        for (body) |stmt| if (self.mergeableName(stmt)) |name| {
            if ((info.exports.get(name) orelse Export{}).namespace) |n| n.instantiated = true;
        };
    }

    /// The name of a function, class or enum, which stays a value when it merges with a namespace of types.
    fn mergeableName(self: *Lowering, stmt: NodeId) ?[]const u8 {
        const id = switch (self.node(self.declarationOf(stmt))) {
            .fn_decl => |f| f.id,
            .class_decl => |c| c.id,
            .ts_enum => |e| e.id,
            else => null,
        };
        return self.identName(id orelse return null);
    }

    /// Whether `N` or `N.M` starts at a namespace that does not exist at runtime.
    fn namesOnlyTypes(self: *Lowering, id: NodeId) bool {
        if (self.namespaceNamed(id)) |n| if (!n.instantiated) return true;
        return switch (self.node(id)) {
            .member_expr => |m| self.namesOnlyTypes(m.object),
            else => false,
        };
    }

    fn addExport(self: *Lowering, info: *NamespaceInfo, name: []const u8, exp: Export) !void {
        const entry = try info.exports.getOrPut(self.alloc, name);
        if (!entry.found_existing) entry.value_ptr.* = exp;
    }

    const VarExporter = struct {
        lowering: *Lowering,
        info: *NamespaceInfo,

        pub fn bind(self: *const VarExporter, id: NodeId) !void {
            try self.lowering.addExport(self.info, self.lowering.identName(id), .{});
        }
    };

    // ---- constant evaluation ----

    fn evaluateEnum(self: *Lowering, e: *ast.TsEnumDecl, info: *EnumInfo) !void {
        var next: ?f64 = 0;
        for (e.members) |m| {
            const value: ?Value = if (m.init) |init| try self.evaluate(init, info) else if (next) |n| .{ .number = n } else null;
            next = if (value) |v| switch (v) {
                .number => |n| n + 1,
                .string => null,
            } else null;
            try info.members.put(self.alloc, self.memberName(m.id), value);
            const is_string = if (value) |v| v == .string else if (m.init) |i| self.isStringShaped(i, info) else false;
            if (is_string) try info.string_shaped.put(self.alloc, self.memberName(m.id), {});
        }
    }

    fn memberName(self: *Lowering, id: NodeId) []const u8 {
        return switch (self.node(id)) {
            .ident => |i| i.name,
            .str_lit => |s| s.value,
            .num_lit => |n| n.raw,
            .template_lit => |t| templateChunk(t, 0),
            else => "",
        };
    }

    fn evaluate(self: *Lowering, id: NodeId, current: ?*EnumInfo) anyerror!?Value {
        switch (self.node(id)) {
            .num_lit => |n| return .{ .number = parseNumber(n.raw) orelse return null },
            .str_lit => |s| return .{ .string = s.value },
            .template_lit => |t| {
                var out: std.ArrayListUnmanaged(u8) = .empty;
                for (0..t.quasis.len) |i| {
                    const chunk = templateChunk(t, i);
                    if (std.mem.indexOfScalar(u8, chunk, '\\') != null) return null;
                    try out.appendSlice(self.alloc, chunk);
                    if (i < t.exprs.len) {
                        const v = try self.evaluate(t.exprs[i], current) orelse return null;
                        try out.appendSlice(self.alloc, try self.valueText(v));
                    }
                }
                return .{ .string = out.items };
            },
            .unary_expr => |u| {
                const x = switch (try self.evaluate(u.argument, current) orelse return null) {
                    .number => |n| n,
                    .string => return null,
                };
                return switch (u.op) {
                    .plus => .{ .number = x },
                    .minus => .{ .number = -x },
                    .tilde => .{ .number = @floatFromInt(~toInt32(x)) },
                    else => null,
                };
            },
            .binary_expr => |b| {
                const left = try self.evaluate(b.left, current) orelse return null;
                const right = try self.evaluate(b.right, current) orelse return null;
                if (left == .number and right == .number) {
                    return .{ .number = evaluateBinary(b.op, left.number, right.number) orelse return null };
                }
                if (b.op != .plus) return null;
                return .{ .string = try std.mem.concat(self.alloc, u8, &.{ try self.valueText(left), try self.valueText(right) }) };
            },
            .seq_expr => |s| return if (s.exprs.len == 1) self.evaluate(s.exprs[0], current) else null,
            .ident => |i| {
                if (current) |c| if (c.members.get(i.name)) |v| return v;
                const binding = self.resolve(i.name) orelse {
                    if (std.mem.eql(u8, i.name, "Infinity")) return .{ .number = std.math.inf(f64) };
                    if (std.mem.eql(u8, i.name, "NaN")) return .{ .number = std.math.nan(f64) };
                    return null;
                };
                const init = binding.const_init orelse return null;
                if (self.arena.get(init).span().start >= i.span.start) return null;
                // Guards against `const a = b, b = a`.
                binding.const_init = null;
                defer if (self.resolve(i.name)) |b| {
                    b.const_init = init;
                };
                return self.evaluate(init, null);
            },
            .member_expr => |m| {
                const name = self.staticMemberName(m) orelse return null;
                if (self.node(m.object) != .ident) return null;
                const binding = self.resolve(self.identName(m.object)) orelse return null;
                const info = binding.enum_info orelse return null;
                return info.members.get(name) orelse null;
            },
            else => return null,
        }
    }

    fn staticMemberName(self: *Lowering, m: ast.MemberExpr) ?[]const u8 {
        if (m.optional) return null;
        return switch (self.node(m.prop)) {
            .ident => |i| if (m.computed) null else i.name,
            .str_lit => |s| if (m.computed) s.value else null,
            .template_lit => |t| if (m.computed and t.exprs.len == 0) templateChunk(t, 0) else null,
            else => null,
        };
    }

    fn valueText(self: *Lowering, v: Value) ![]const u8 {
        return switch (v) {
            .string => |s| s,
            .number => |n| formatNumber(self.alloc, n),
        };
    }

    /// `"" + x` and `` `${x}` `` are always strings, so the member gets no reverse mapping.
    fn isStringShaped(self: *Lowering, id: NodeId, info: *const EnumInfo) bool {
        return switch (self.node(id)) {
            .str_lit, .template_lit => true,
            .binary_expr => |b| b.op == .plus and (self.isStringShaped(b.left, info) or self.isStringShaped(b.right, info)),
            .seq_expr => |s| s.exprs.len == 1 and self.isStringShaped(s.exprs[0], info),
            .ident => |i| info.string_shaped.contains(i.name),
            .member_expr => |m| {
                const name = self.staticMemberName(m) orelse return false;
                return self.node(m.object) == .ident and std.mem.eql(u8, self.identName(m.object), info.name) and info.string_shaped.contains(name);
            },
            else => false,
        };
    }

    // ---- node construction ----

    fn ident(self: *Lowering, name: []const u8, span: Span) !NodeId {
        const id = try self.arena.push(.{ .ident = .{ .name = name, .span = span } });
        try self.generated.put(self.alloc, id, {});
        return id;
    }

    fn containerRef(self: *Lowering, c: *Container, span: Span) !NodeId {
        const id = try self.ident(c.name, span);
        try c.refs.append(self.alloc, id);
        return id;
    }

    fn property(self: *Lowering, c: *Container, name: []const u8, span: Span) !NodeId {
        return self.member(try self.containerRef(c, span), try self.ident(name, span), false, span);
    }

    fn member(self: *Lowering, object: NodeId, prop: NodeId, computed: bool, span: Span) !NodeId {
        return self.arena.push(.{ .member_expr = .{ .object = object, .prop = prop, .computed = computed, .optional = false, .span = span } });
    }

    fn assign(self: *Lowering, left: NodeId, right: NodeId, span: Span) !NodeId {
        return self.arena.push(.{ .assign_expr = .{ .op = .eq, .left = left, .right = right, .span = span } });
    }

    fn exprStmt(self: *Lowering, expr: NodeId, span: Span) !NodeId {
        return self.arena.push(.{ .expr_stmt = .{ .expr = expr, .span = span } });
    }

    fn stringLiteral(self: *Lowering, value: []const u8, span: Span) !NodeId {
        return self.arena.pushStrLit(.{ .raw = try quote(self.alloc, value), .value = value, .span = span });
    }

    fn valueNode(self: *Lowering, v: Value, comment: ?[]const u8, span: Span) !ast.Node {
        switch (v) {
            .string => |s| {
                const lit = try self.alloc.create(ast.StrLit);
                lit.* = .{ .raw = try self.withComment(try quote(self.alloc, s), comment), .value = s, .span = span };
                return .{ .str_lit = lit };
            },
            .number => |n| {
                const raw = try self.withComment(try formatNumber(self.alloc, @abs(n)), comment);
                const lit = ast.Node{ .num_lit = .{ .raw = raw, .span = span } };
                if (n >= 0 or std.math.isNan(n)) return lit;
                return .{ .unary_expr = .{ .op = .minus, .prefix = true, .argument = try self.arena.push(lit), .span = span } };
            },
        }
    }

    fn withComment(self: *Lowering, raw: []const u8, comment: ?[]const u8) ![]const u8 {
        const text = comment orelse return raw;
        if (std.mem.indexOf(u8, text, "*/") != null) return raw;
        return std.fmt.allocPrint(self.alloc, "{s} /* {s} */", .{ raw, text });
    }

    /// `(function (name) { body })(argument);`
    fn wrapBody(self: *Lowering, c: *Container, body: []NodeId, argument: NodeId, span: Span) !NodeId {
        const f = try self.alloc.create(ast.FnExpr);
        f.* = .{
            .id = null,
            .type_params = &.{},
            .params = try self.alloc.dupe(NodeId, &.{try self.containerRef(c, span)}),
            .param_decorators = &.{},
            .param_types = &.{},
            .param_access = &.{},
            .param_readonly = &.{},
            .body = try self.arena.push(.{ .block = .{ .body = body, .span = span } }),
            .return_type = null,
            .is_async = false,
            .is_generator = false,
            .span = span,
        };
        const callee = try self.arena.push(.{ .fn_expr = f });
        const args = try self.alloc.dupe(ast.Argument, &.{.{ .expr = argument, .spread = false }});
        const call = try self.arena.pushCallExpr(.{ .callee = callee, .args = args, .optional = false, .span = span });
        if (c.shadowed) try self.renameContainer(c);
        return self.exprStmt(call, span);
    }

    fn renameContainer(self: *Lowering, c: *Container) !void {
        var suffix: usize = 1;
        const name = while (true) : (suffix += 1) {
            const candidate = try std.fmt.allocPrint(self.alloc, "{s}_{d}", .{ c.name, suffix });
            const taken = for (self.arena.nodes.items) |n| {
                if (n == .ident and std.mem.eql(u8, n.ident.name, candidate)) break true;
            } else false;
            if (!taken) break candidate;
        };
        for (c.refs.items) |id| self.arena.getMut(id).ident.name = name;
    }

    // ---- statements ----

    /// Visits a statement list whose `var`s are already declared, and lowers the enums and namespaces in it.
    fn lowerScopeBody(self: *Lowering, body: []NodeId, kind: BodyKind) anyerror![]NodeId {
        try self.declareLexical(body, kind);
        for (body) |stmt| try self.visitStmt(stmt, kind);
        return self.emitBody(body, kind);
    }

    /// Runs after every reference in the scope was visited, so it is known which const enums can go away.
    fn emitBody(self: *Lowering, body: []NodeId, kind: BodyKind) anyerror![]NodeId {
        const changes = kind.kind == .namespace or for (body) |stmt| {
            switch (self.node(self.declarationOf(stmt))) {
                .ts_enum, .ts_namespace => break true,
                else => {},
            }
        } else false;
        if (!changes) return body;

        var out: std.ArrayListUnmanaged(NodeId) = .empty;
        var declared: std.StringHashMapUnmanaged(void) = .empty;
        // Functions are hoisted and merge with a namespace of the same name wherever it is.
        for (body) |stmt| switch (self.node(self.declarationOf(stmt))) {
            .fn_decl => |f| if (!f.is_declare) if (f.id) |n| try declared.put(self.alloc, self.identName(n), {}),
            .class_decl => |c| if (!c.is_declare) if (c.id) |n| try declared.put(self.alloc, self.identName(n), {}),
            else => {},
        };
        for (body) |stmt| {
            const decl = self.declarationOf(stmt);
            if (self.isAmbient(decl)) continue;
            const span = self.arena.get(stmt).span();
            switch (self.node(decl)) {
                .ts_enum => |e| {
                    const info = self.enum_infos.get(decl).?;
                    const is_exported = self.node(stmt) == .export_decl;
                    if (info.is_const and !self.opts.preserve_const_enums and !is_exported and !info.needs_object) continue;
                    try self.emitObject(&out, &declared, kind, stmt, e.id, try self.enumBody(e, info, self.lowered.get(decl).?), span);
                },
                .ts_namespace => |n| {
                    if (!self.lowered.get(decl).?.instantiated and n.body.len == 0) {
                        if (kind.kind == .top) try self.type_names.put(self.alloc, self.identName(n.id), {});
                        continue;
                    }
                    try self.emitObject(&out, &declared, kind, stmt, n.id, n.body, span);
                },
                else => if (kind.kind == .namespace)
                    try self.emitNamespaceStmt(&out, kind, stmt, decl, span)
                else
                    try out.append(self.alloc, stmt),
            }
        }
        return out.items;
    }

    fn isAmbient(self: *Lowering, decl: NodeId) bool {
        return switch (self.node(decl)) {
            .var_decl => |v| v.is_declare,
            .fn_decl => |f| f.is_declare,
            .class_decl => |c| c.is_declare,
            else => false,
        };
    }

    fn emitObject(
        self: *Lowering,
        out: *std.ArrayListUnmanaged(NodeId),
        declared: *std.StringHashMapUnmanaged(void),
        kind: BodyKind,
        stmt: NodeId,
        id: NodeId,
        body: []NodeId,
        span: Span,
    ) !void {
        const name = self.identName(id);
        const container = self.lowered.get(self.declarationOf(stmt)).?;
        if (!declared.contains(name)) {
            try declared.put(self.alloc, name, {});
            const decl = try self.arena.pushVarDecl(.{
                .kind = if (kind.is_top_level) .@"var" else .let,
                .declarators = try self.alloc.dupe(ast.VarDeclarator, &.{.{ .id = try self.ident(name, span), .init = null, .span = span }}),
                .span = span,
            });
            const exported = kind.kind == .top and self.node(stmt) == .export_decl;
            try out.append(self.alloc, if (exported) try self.arena.pushExportDecl(.{ .kind = .{ .decl = decl }, .span = span }) else decl);
        }
        const empty = try self.arena.push(.{ .object_expr = .{ .props = &.{}, .span = span } });
        const parent = if (kind.kind == .namespace and self.isExportedIn(kind, stmt)) kind.container else null;
        // `N || (N = {})`, or `M = N.M || (N.M = {})` for an export of namespace N.
        const current = if (parent) |p| try self.property(p, name, span) else try self.ident(name, span);
        const target = if (parent) |p| try self.property(p, name, span) else try self.ident(name, span);
        const object = try self.arena.push(.{ .binary_expr = .{
            .op = .pipe2,
            .left = current,
            .right = try self.assign(target, empty, span),
            .span = span,
        } });
        const argument = if (parent != null) try self.assign(try self.ident(name, span), object, span) else object;
        try out.append(self.alloc, try self.wrapBody(container, body, argument, span));
    }

    fn enumBody(self: *Lowering, e: *ast.TsEnumDecl, info: *EnumInfo, c: *Container) ![]NodeId {
        const body = try self.alloc.alloc(NodeId, e.members.len);
        for (e.members, body) |m, *out| {
            const span = self.arena.get(m.id).span();
            const name = self.memberName(m.id);
            const value = info.members.get(name) orelse null;
            const init = if (value) |v|
                try self.arena.push(try self.valueNode(v, null, span))
            else
                m.init orelse try self.arena.push(.{ .unary_expr = .{
                    .op = .void,
                    .prefix = true,
                    .argument = try self.arena.push(.{ .num_lit = .{ .raw = "0", .span = span } }),
                    .span = span,
                } });
            const forward = try self.assign(
                try self.member(try self.containerRef(c, span), try self.stringLiteral(name, span), true, span),
                init,
                span,
            );
            const is_string = info.string_shaped.contains(name);
            const expr = if (is_string) forward else try self.assign(
                try self.member(try self.containerRef(c, span), forward, true, span),
                try self.stringLiteral(name, span),
                span,
            );
            out.* = try self.exprStmt(expr, span);
        }
        return body;
    }

    fn emitNamespaceStmt(self: *Lowering, out: *std.ArrayListUnmanaged(NodeId), kind: BodyKind, stmt: NodeId, decl: NodeId, span: Span) !void {
        const c = kind.container.?;
        const exp = switch (self.node(stmt)) {
            .export_decl => |e| e.kind,
            .empty_stmt => return,
            else => return out.append(self.alloc, stmt),
        };
        switch (exp) {
            .decl => switch (self.node(decl)) {
                .var_decl => |v| for (v.declarators) |d| {
                    const init = d.init orelse continue;
                    const target = switch (self.node(d.id)) {
                        .ident => |i| try self.property(c, i.name, i.span),
                        else => blk: {
                            try self.visitPattern(d.id, true);
                            break :blk d.id;
                        },
                    };
                    try out.append(self.alloc, try self.exprStmt(try self.assign(target, init, d.span), d.span));
                },
                .fn_decl => |f| try self.emitWithExport(out, c, decl, f.id, span),
                .class_decl => |cl| try self.emitWithExport(out, c, decl, cl.id, span),
                .empty_stmt, .raw_decl => {},
                else => try out.append(self.alloc, decl),
            },
            .default_decl => {
                const id = switch (self.node(decl)) {
                    .fn_decl => |f| f.id,
                    .class_decl => |cl| cl.id,
                    .expr_stmt => |e| {
                        const assigned = try self.assign(try self.property(c, "default", span), e.expr, span);
                        return out.append(self.alloc, try self.exprStmt(assigned, span));
                    },
                    else => null,
                };
                try out.append(self.alloc, decl);
                if (id) |n| try self.appendExport(out, c, "default", n, span);
            },
            .default_expr => |e| try out.append(self.alloc, try self.exprStmt(try self.assign(try self.property(c, "default", span), e, span), span)),
            .named => |n| if (n.source == null) {
                for (n.specifiers) |s| try self.appendExport(out, c, self.identName(s.exported), s.local, span);
            },
            .all => {},
        }
    }

    fn emitWithExport(self: *Lowering, out: *std.ArrayListUnmanaged(NodeId), c: *Container, decl: NodeId, id: ?NodeId, span: Span) !void {
        try out.append(self.alloc, decl);
        if (id) |n| try self.appendExport(out, c, self.identName(n), n, span);
    }

    fn appendExport(self: *Lowering, out: *std.ArrayListUnmanaged(NodeId), c: *Container, name: []const u8, local: NodeId, span: Span) !void {
        const value = try self.arena.push(self.node(local));
        try self.generated.put(self.alloc, value, {});
        try out.append(self.alloc, try self.exprStmt(try self.assign(try self.property(c, name, span), value, span), span));
    }

    fn visitEnum(self: *Lowering, id: NodeId, e: *ast.TsEnumDecl) !void {
        const c = try self.alloc.create(Container);
        c.* = .{ .name = self.identName(e.id) };
        try self.lowered.put(self.alloc, id, c);
        const info = self.enum_infos.get(id).?;
        try self.containers.append(self.alloc, c);
        defer _ = self.containers.pop();
        var scope = Scope{ .parent = null };
        self.pushScope(&scope);
        defer self.popScope();
        var it = info.members.keyIterator();
        while (it.next()) |name| try self.declare(name.*, .{ .container = c });
        for (e.members) |m| {
            const constant = (info.members.get(self.memberName(m.id)) orelse null) != null;
            if (m.init) |init| if (!constant) try self.visitExpr(init);
        }
    }

    fn visitNamespace(self: *Lowering, id: NodeId, n: *ast.TsNamespaceDecl, parent: BodyKind) !void {
        const c = try self.alloc.create(Container);
        c.* = .{ .name = self.identName(n.id) };
        c.instantiated = self.declaresValue(n.body);
        try self.lowered.put(self.alloc, id, c);
        const info = self.namespace_infos.get(id).?;
        try self.containers.append(self.alloc, c);
        defer _ = self.containers.pop();

        var exports = Scope{ .parent = null };
        self.pushScope(&exports);
        defer self.popScope();
        var it = info.exports.iterator();
        while (it.next()) |e| try self.declare(e.key_ptr.*, .{
            .container = c,
            .enum_info = e.value_ptr.enum_info,
            .namespace = e.value_ptr.namespace,
        });

        var locals = Scope{ .parent = null };
        self.pushScope(&locals);
        defer self.popScope();
        for (n.body) |stmt| if (self.node(stmt) != .export_decl) try self.hoistVarsIn(stmt);
        n.body = try self.lowerScopeBody(n.body, .{
            .kind = .namespace,
            .container = c,
            .namespace = info,
            .implicit_exports = n.is_dotted,
            .is_top_level = n.is_dotted and parent.is_top_level,
        });
    }

    /// A statement that is the whole body of `if`, a loop or a label.
    fn visitBodyStmt(self: *Lowering, id: NodeId) anyerror!void {
        switch (self.node(id)) {
            // Lowering turns one declaration into two statements, which need a list to live in.
            .ts_enum, .ts_namespace => {
                const span = self.arena.get(id).span();
                const body = try self.alloc.dupe(NodeId, &.{try self.arena.push(self.node(id))});
                self.arena.getMut(id).* = .{ .block = .{ .body = body, .span = span } };
            },
            else => {},
        }
        try self.visitStmt(id, .{ .kind = .block });
    }

    fn visitStmt(self: *Lowering, id: NodeId, kind: BodyKind) anyerror!void {
        if (self.isAmbient(id)) return;
        switch (self.node(id)) {
            .program => {},
            .block => |b| {
                var scope = Scope{ .parent = null };
                self.pushScope(&scope);
                defer self.popScope();
                const body = try self.lowerScopeBody(b.body, .{ .kind = .block });
                self.arena.getMut(id).block.body = body;
            },
            .expr_stmt => |s| try self.visitExpr(s.expr),
            .var_decl => |v| for (v.declarators) |d| {
                if (v.is_import_alias and self.namesOnlyTypes(d.init.?)) {
                    v.is_declare = true;
                    return;
                }
                try self.visitPattern(d.id, false);
                if (d.init) |init| try self.visitExpr(init);
            },
            .fn_decl => |f| {
                try self.visitDecorators(f.param_decorators);
                try self.visitFunction(null, f.params, f.param_defaults, f.body);
            },
            .class_decl => |c| try self.visitClass(null, c.super_class, c.decorators, c.body),
            .return_stmt => |s| if (s.argument) |a| try self.visitExpr(a),
            .throw_stmt => |s| try self.visitExpr(s.argument),
            .if_stmt => |s| {
                try self.visitExpr(s.cond);
                try self.visitBodyStmt(s.consequent);
                if (s.alternate) |a| try self.visitBodyStmt(a);
            },
            .for_stmt => |s| {
                var scope = Scope{ .parent = null };
                self.pushScope(&scope);
                defer self.popScope();
                if (s.init) |init| {
                    if (self.node(init) == .var_decl) {
                        try self.declareLexical(&.{init}, .{ .kind = .block });
                        try self.visitStmt(init, .{ .kind = .block });
                    } else if (s.kind == .plain) {
                        try self.visitExpr(init);
                    } else try self.visitPattern(init, true);
                }
                if (s.cond) |c| try self.visitExpr(c);
                if (s.update) |u| try self.visitExpr(u);
                try self.visitBodyStmt(s.body);
            },
            .while_stmt => |s| {
                try self.visitExpr(s.cond);
                try self.visitBodyStmt(s.body);
            },
            .with_stmt => |s| {
                try self.visitExpr(s.object);
                try self.visitBodyStmt(s.body);
            },
            .labeled_stmt => |s| try self.visitBodyStmt(s.body),
            .switch_stmt => |s| {
                try self.visitExpr(s.disc);
                var scope = Scope{ .parent = null };
                self.pushScope(&scope);
                defer self.popScope();
                for (s.cases) |c| try self.declareLexical(c.body, .{ .kind = .block });
                for (s.cases) |c| {
                    if (c.cond) |cond| try self.visitExpr(cond);
                    for (c.body) |stmt| try self.visitStmt(stmt, .{ .kind = .block });
                }
                for (s.cases) |*c| c.body = try self.emitBody(c.body, .{ .kind = .block });
            },
            .try_stmt => |s| {
                try self.visitBodyStmt(s.block);
                if (s.handler) |h| {
                    var scope = Scope{ .parent = null };
                    self.pushScope(&scope);
                    defer self.popScope();
                    if (h.param) |p| {
                        try self.declarePattern(p, .{});
                        try self.visitPattern(p, false);
                    }
                    try self.visitBodyStmt(h.body);
                }
                if (s.finalizer) |f| try self.visitBodyStmt(f);
            },
            .export_decl => |e| switch (e.kind) {
                .decl, .default_decl => |d| try self.visitStmt(d, kind),
                .default_expr => |x| try self.visitExpr(x),
                .named => |n| if (n.source == null) for (n.specifiers) |*s| {
                    // `export { a }` shares one node between the local and the exported name.
                    if (s.exported == s.local) s.exported = try self.ident(self.identName(s.local), s.span);
                    try self.visitExpr(s.local);
                },
                .all => {},
            },
            .ts_enum => |e| try self.visitEnum(id, e),
            .ts_namespace => |n| try self.visitNamespace(id, n, kind),
            .break_continue, .debugger_stmt, .empty_stmt, .import_decl, .raw_decl => {},
            else => try self.visitExpr(id),
        }
    }

    // ---- expressions ----

    fn visitFunction(self: *Lowering, name: ?NodeId, params: []const NodeId, defaults: []const ?NodeId, body: NodeId) anyerror!void {
        var scope = Scope{ .parent = null };
        self.pushScope(&scope);
        defer self.popScope();
        if (name) |n| try self.declare(self.identName(n), .{});
        for (params) |p| try self.declarePattern(p, .{});
        for (params) |p| try self.visitPattern(p, false);
        for (defaults) |d| if (d) |x| try self.visitExpr(x);
        switch (self.node(body)) {
            .block => |b| {
                try self.hoistVars(b.body);
                const lowered = try self.lowerScopeBody(b.body, .{ .kind = .function });
                self.arena.getMut(body).block.body = lowered;
            },
            else => try self.visitExpr(body),
        }
    }

    fn visitDecorators(self: *Lowering, decorators: []const []const NodeId) !void {
        for (decorators) |list| for (list) |d| try self.visitExpr(d);
    }

    fn visitClass(self: *Lowering, name: ?NodeId, super_class: ?NodeId, decorators: []const NodeId, body: []const ast.ClassMember) anyerror!void {
        for (decorators) |d| try self.visitExpr(d);
        var scope = Scope{ .parent = null };
        self.pushScope(&scope);
        defer self.popScope();
        if (name) |n| try self.declare(self.identName(n), .{});
        if (super_class) |s| try self.visitExpr(s);
        for (body) |m| {
            for (m.decorators) |d| try self.visitExpr(d);
            if (m.is_computed) try self.visitExpr(m.key);
            const value = m.value orelse continue;
            if (self.node(value) == .block) {
                var block_scope = Scope{ .parent = null };
                self.pushScope(&block_scope);
                defer self.popScope();
                try self.hoistVarsIn(value);
                try self.visitBodyStmt(value);
            } else try self.visitExpr(value);
        }
    }

    /// A destructuring pattern. Names are references only when it is an assignment target.
    fn visitPattern(self: *Lowering, id: NodeId, is_target: bool) anyerror!void {
        switch (self.node(id)) {
            .ident => if (is_target) try self.visitExpr(id),
            .assign_pat => |p| {
                try self.visitPattern(p.left, is_target);
                try self.visitExpr(p.right);
            },
            .assign_expr => |p| {
                try self.visitPattern(p.left, is_target);
                try self.visitExpr(p.right);
            },
            .rest_elem => |r| try self.visitPattern(r.argument, is_target),
            .spread_elem => |r| try self.visitPattern(r.argument, is_target),
            .object_pat => |p| {
                for (p.props) |*prop| switch (prop.*) {
                    .assign => |*a| {
                        if (a.computed) try self.visitExpr(a.key);
                        if (is_target and self.isQualified(a.key, a.value orelse a.key)) {
                            if (a.value == null) a.value = a.key;
                            a.key = try self.ident(self.identName(a.key), a.span);
                        }
                        if (a.value) |v| try self.visitPattern(v, is_target);
                    },
                    .rest => |r| try self.visitPattern(r, is_target),
                };
                if (p.rest) |r| try self.visitPattern(r, is_target);
            },
            .array_pat => |p| {
                for (p.elements) |e| if (e) |x| try self.visitPattern(x, is_target);
                if (p.rest) |r| try self.visitPattern(r, is_target);
            },
            .object_expr => |o| for (o.props) |*prop| switch (prop.*) {
                .kv => |*kv| {
                    if (kv.computed) try self.visitExpr(kv.key);
                    if (is_target and self.isQualified(kv.key, kv.value)) kv.key = try self.ident(self.identName(kv.key), kv.span);
                    try self.visitPattern(kv.value, is_target);
                },
                .shorthand => |s| if (is_target) try self.visitShorthand(prop, s),
                .spread => |s| try self.visitPattern(s, is_target),
                .method => |m| try self.visitExpr(m.value),
            },
            .array_expr => |a| for (a.elements) |e| if (e) |x| try self.visitPattern(x, is_target),
            else => try self.visitExpr(id),
        }
    }

    /// Whether `key` doubles as the reference in `{ key }` or `{ key = 1 }` and will be rewritten.
    fn isQualified(self: *Lowering, key: NodeId, value: NodeId) bool {
        const target = switch (self.node(value)) {
            .assign_pat => |p| p.left,
            .assign_expr => |p| p.left,
            else => value,
        };
        if (target != key or self.node(key) != .ident) return false;
        const binding = self.resolve(self.identName(key)) orelse return false;
        return binding.container != null;
    }

    fn visitShorthand(self: *Lowering, prop: *ast.ObjectProp, id: NodeId) !void {
        if (self.isQualified(id, id)) {
            const span = self.arena.get(id).span();
            prop.* = .{ .kv = .{ .key = try self.ident(self.identName(id), span), .value = id, .computed = false, .span = span } };
        }
        try self.visitExpr(id);
    }

    fn visitArgs(self: *Lowering, args: []const ast.Argument) !void {
        for (args) |a| try self.visitExpr(a.expr);
    }

    fn visitExpr(self: *Lowering, id: NodeId) anyerror!void {
        switch (self.node(id)) {
            .ident => |i| {
                if (self.generated.contains(id)) return;
                const binding = self.resolve(i.name) orelse return;
                if (binding.enum_info) |e| e.needs_object = true;
                const c = binding.container orelse return;
                const object = try self.containerRef(c, i.span);
                const prop = try self.ident(i.name, i.span);
                self.arena.getMut(id).* = .{ .member_expr = .{ .object = object, .prop = prop, .computed = false, .optional = false, .span = i.span } };
            },
            .member_expr => |m| {
                if (try self.inlineConstEnumMember(m)) |literal| {
                    self.arena.getMut(id).* = literal;
                    return;
                }
                try self.visitExpr(m.object);
                if (m.computed) try self.visitExpr(m.prop);
            },
            .binary_expr => |e| {
                try self.visitExpr(e.left);
                try self.visitExpr(e.right);
            },
            .unary_expr => |e| try self.visitExpr(e.argument),
            .update_expr => |e| try self.visitExpr(e.argument),
            .assign_expr => |e| {
                try self.visitPattern(e.left, true);
                try self.visitExpr(e.right);
            },
            .call_expr => |e| {
                try self.visitExpr(e.callee);
                try self.visitArgs(e.args);
            },
            .new_expr => |e| {
                try self.visitExpr(e.callee);
                try self.visitArgs(e.args);
            },
            .seq_expr => |e| for (e.exprs) |x| try self.visitExpr(x),
            .cond_expr => |e| {
                try self.visitExpr(e.cond);
                try self.visitExpr(e.consequent);
                try self.visitExpr(e.alternate);
            },
            .arrow_fn => |f| try self.visitFunction(null, f.params, f.param_defaults, f.body),
            .fn_expr => |f| {
                try self.visitDecorators(f.param_decorators);
                try self.visitFunction(f.id, f.params, f.param_defaults, f.body);
            },
            .class_expr => |c| try self.visitClass(c.id, c.super_class, c.decorators, c.body),
            .object_expr => |o| for (o.props) |*prop| switch (prop.*) {
                .kv => |*kv| {
                    if (kv.computed) try self.visitExpr(kv.key);
                    if (self.isQualified(kv.key, kv.value)) kv.key = try self.ident(self.identName(kv.key), kv.span);
                    try self.visitExpr(kv.value);
                },
                .shorthand => |s| try self.visitShorthand(prop, s),
                .spread => |s| try self.visitExpr(s),
                .method => |m| {
                    if (m.computed) try self.visitExpr(m.key);
                    try self.visitExpr(m.value);
                },
            },
            .array_expr => |a| for (a.elements) |e| if (e) |x| try self.visitExpr(x),
            .template_lit => |t| for (t.exprs) |e| try self.visitExpr(e),
            .tagged_template => |t| {
                try self.visitExpr(t.tag);
                try self.visitExpr(t.quasi);
            },
            .spread_elem => |s| try self.visitExpr(s.argument),
            .yield_expr => |y| if (y.argument) |a| try self.visitExpr(a),
            .await_expr => |a| try self.visitExpr(a.argument),
            .import_call => |c| {
                try self.visitExpr(c.source);
                if (c.options) |o| try self.visitExpr(o);
            },
            .assign_pat, .object_pat, .array_pat, .rest_elem => try self.visitPattern(id, true),
            .jsx_element => |e| {
                try self.visitJsxName(e.opening.name);
                if (e.closing) |c| if (c.name != e.opening.name) try self.visitJsxName(c.name);
                for (e.opening.attrs) |attr| switch (attr) {
                    .named => |kv| if (kv.value) |v| try self.visitExpr(v),
                    .spread => |s| try self.visitExpr(s),
                };
                for (e.children) |c| try self.visitExpr(c);
            },
            .jsx_fragment => |f| for (f.children) |c| try self.visitExpr(c),
            .jsx_expr_container => |c| if (c.expr) |e| try self.visitExpr(e),
            .block, .ts_enum, .ts_namespace, .var_decl, .fn_decl, .class_decl => try self.visitStmt(id, .{ .kind = .block }),
            else => {},
        }
    }

    fn visitJsxName(self: *Lowering, id: NodeId) !void {
        switch (self.node(id)) {
            .ident => |i| {
                try self.visitExpr(id);
                switch (self.node(id)) {
                    .member_expr => |m| self.arena.getMut(id).* = .{ .jsx_member_expr = .{ .object = m.object, .prop = m.prop, .span = i.span } },
                    else => {},
                }
            },
            .jsx_member_expr => |m| try self.visitJsxName(m.object),
            else => {},
        }
    }

    fn inlineConstEnumMember(self: *Lowering, m: ast.MemberExpr) !?ast.Node {
        if (self.opts.preserve_const_enums) return null;
        const name = self.staticMemberName(m) orelse return null;
        if (self.node(m.object) != .ident) return null;
        const binding = self.resolve(self.identName(m.object)) orelse return null;
        const info = binding.enum_info orelse return null;
        if (!info.is_const) return null;
        const value = (info.members.get(name) orelse return null) orelse return null;
        return try self.valueNode(value, try std.fmt.allocPrint(self.alloc, "{s}.{s}", .{ info.name, name }), m.span);
    }
};

fn templateChunk(t: *const ast.TemplateLit, i: usize) []const u8 {
    const raw = t.quasis[i].raw;
    const tail: usize = if (i + 1 == t.quasis.len) 1 else 2;
    return if (raw.len >= 1 + tail) raw[1 .. raw.len - tail] else "";
}

fn parseNumber(raw: []const u8) ?f64 {
    if (raw.len == 0 or raw[raw.len - 1] == 'n' or raw.len > 512) return null;
    var buf: [512]u8 = undefined;
    var len: usize = 0;
    for (raw) |c| if (c != '_') {
        buf[len] = c;
        len += 1;
    };
    const digits = buf[0..len];
    if (digits.len > 1 and digits[0] == '0') {
        const base: u8 = switch (digits[1]) {
            'x', 'X' => 16,
            'b', 'B' => 2,
            'o', 'O' => 8,
            '.', 'e', 'E' => 10,
            else => return null,
        };
        if (base != 10) {
            var value: f64 = 0;
            for (digits[2..]) |c| value = value * @as(f64, @floatFromInt(base)) + @as(f64, @floatFromInt(std.fmt.charToDigit(c, base) catch return null));
            return value;
        }
    }
    return std.fmt.parseFloat(f64, digits) catch null;
}

fn toInt32(x: f64) i32 {
    if (!std.math.isFinite(x)) return 0;
    return @bitCast(@as(u32, @intFromFloat(@mod(@trunc(x), 4294967296.0))));
}

fn evaluateBinary(op: ast.BinOp, a: f64, b: f64) ?f64 {
    const shift: u5 = @intCast(@as(u32, @bitCast(toInt32(b))) & 31);
    return switch (op) {
        .plus => a + b,
        .minus => a - b,
        .star => a * b,
        .slash => a / b,
        .percent => if (b == 0 or !std.math.isFinite(a)) std.math.nan(f64) else if (std.math.isInf(b)) a else @rem(a, b),
        .star2 => if (std.math.isNan(b) or (@abs(a) == 1 and std.math.isInf(b))) std.math.nan(f64) else std.math.pow(f64, a, b),
        .amp => @floatFromInt(toInt32(a) & toInt32(b)),
        .pipe => @floatFromInt(toInt32(a) | toInt32(b)),
        .caret => @floatFromInt(toInt32(a) ^ toInt32(b)),
        .lt2 => @floatFromInt(toInt32(a) << shift),
        .gt2 => @floatFromInt(toInt32(a) >> shift),
        .gt3 => @floatFromInt(@as(u32, @bitCast(toInt32(a))) >> shift),
        else => null,
    };
}

/// Formats like JavaScript's `Number.prototype.toString`.
fn formatNumber(alloc: std.mem.Allocator, v: f64) ![]const u8 {
    if (std.math.isNan(v)) return "NaN";
    if (std.math.isInf(v)) return if (v > 0) "Infinity" else "-Infinity";
    if (v == 0) return "0";
    const magnitude = @abs(v);
    if (magnitude >= 1e-6 and magnitude < 1e21) return std.fmt.allocPrint(alloc, "{d}", .{v});
    const text = try std.fmt.allocPrint(alloc, "{e}", .{v});
    const e = std.mem.indexOfScalar(u8, text, 'e') orelse return text;
    if (text[e + 1] == '-') return text;
    return std.fmt.allocPrint(alloc, "{s}e+{s}", .{ text[0..e], text[e + 1 ..] });
}

fn quote(alloc: std.mem.Allocator, s: []const u8) ![]const u8 {
    var out: std.ArrayListUnmanaged(u8) = .empty;
    try out.append(alloc, '"');
    for (s) |c| switch (c) {
        '"' => try out.appendSlice(alloc, "\\\""),
        '\\' => try out.appendSlice(alloc, "\\\\"),
        '\n' => try out.appendSlice(alloc, "\\n"),
        '\r' => try out.appendSlice(alloc, "\\r"),
        '\t' => try out.appendSlice(alloc, "\\t"),
        0...8, 11, 12, 14...31 => try out.appendSlice(alloc, try std.fmt.allocPrint(alloc, "\\x{x:0>2}", .{c})),
        else => try out.append(alloc, c),
    };
    try out.append(alloc, '"');
    return out.items;
}
