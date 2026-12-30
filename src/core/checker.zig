const std = @import("std");
const ast = @import("ast");
const lexer = @import("lexer");
const parser = @import("parser");
const diagnostics = @import("diagnostics");

const NodeId = ast.NodeId;
const Span = ast.Span;
const DiagnosticList = diagnostics.DiagnosticList;

pub const Type = union(enum) {
    any,
    unknown,
    never,
    void_t,
    null_t,
    undefined_t,
    boolean,
    number,
    string,
    bigint,
    symbol,
    object,
    array: *const Type,
    fn_t: *const FnSig,
    obj_shape: *const ObjShape,
    union_t: []const Type,
    tuple: []const Type,
};

pub const ParamSig = struct {
    ty: Type,
    optional: bool = false,
};

pub const FnSig = struct {
    params: []const ParamSig,
    ret: Type,
    min_args: usize,
};

pub const FieldSig = struct {
    name: []const u8,
    ty: Type,
    optional: bool = false,
    readonly: bool = false,
};

pub const ObjShape = struct {
    name: ?[]const u8 = null,
    fields: []const FieldSig,
};

const BindingKind = enum {
    var_b,
    let_b,
    const_b,
    fn_b,
    class_b,
    param_b,
    import_b,
    enum_b,
    namespace_b,
};

const Binding = struct {
    kind: BindingKind,
    ty: Type,
    span: Span,
};

const Scope = struct {
    parent: ?*Scope,
    bindings: std.StringHashMapUnmanaged(Binding) = .empty,
    types: std.StringHashMapUnmanaged(Type) = .empty,
    in_fn: bool = false,
    fn_return_type: ?Type = null,

    fn lookup(self: *const Scope, name: []const u8) ?Binding {
        var cur: ?*const Scope = self;
        while (cur) |s| {
            if (s.bindings.get(name)) |b| return b;
            cur = s.parent;
        }
        return null;
    }

    fn lookupType(self: *const Scope, name: []const u8) ?Type {
        var cur: ?*const Scope = self;
        while (cur) |s| {
            if (s.types.get(name)) |t| return t;
            cur = s.parent;
        }
        return null;
    }

    fn currentReturnType(self: *const Scope) ?Type {
        var cur: ?*const Scope = self;
        while (cur) |s| {
            if (s.in_fn) return s.fn_return_type;
            cur = s.parent;
        }
        return null;
    }
};

const ModuleExports = struct {
    values: std.StringHashMapUnmanaged(Type) = .empty,
    types: std.StringHashMapUnmanaged(Type) = .empty,
    default_value: ?Type = null,
    has_unresolved_star: bool = false,
};

pub const Checker = struct {
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    source: []const u8,
    filename: []const u8,
    io: ?std.Io,
    diags: *DiagnosticList,
    module_cache: std.StringHashMapUnmanaged(ModuleExports) = .empty,
    shared_cache: ?*std.StringHashMapUnmanaged(ModuleExports) = null,
    depth: u8 = 0,
    files_loaded: usize = 0,
    shared_files_loaded: ?*usize = null,
    /// Built on the first report so files without errors don't pay for it.
    lines: lexer.token.LazyLineIndex = .{},
    type_depth: u32 = 0,
    assign_steps: u32 = 0,

    const MAX_IMPORT_DEPTH: u8 = 8;
    const MAX_IMPORTED_FILES: usize = 64;
    const MAX_TYPE_DEPTH: u32 = 64;
    const MAX_ASSIGN_STEPS: u32 = 4096;

    pub fn init(
        arena: *const ast.Arena,
        alloc: std.mem.Allocator,
        source: []const u8,
        filename: []const u8,
        io: ?std.Io,
        diags: *DiagnosticList,
    ) Checker {
        return .{
            .arena = arena,
            .alloc = alloc,
            .source = source,
            .filename = filename,
            .io = io,
            .diags = diags,
        };
    }

    pub fn checkProgram(self: *Checker, program_id: NodeId) !void {
        const program = self.arena.get(program_id).program;
        var root = Scope{ .parent = null };

        // Pass 1: hoist declarations & resolve imports
        try self.hoistBody(program.body, &root, true);

        // Pass 2: check statements & expressions
        for (program.body) |stmt_id| {
            try self.checkStmt(stmt_id, &root);
        }
    }

    fn report(self: *Checker, span: Span, comptime fmt: []const u8, args: anytype) !void {
        const msg = try std.fmt.allocPrint(self.alloc, fmt, args);
        const lc = self.lines.lookup(self.alloc, self.source, span.start);
        try self.diags.add(self.alloc, .{
            .severity = .err,
            .message = msg,
            .filename = self.filename,
            .line = lc.line,
            .col = lc.col,
            .source_line = diagnostics.sourceLineAt(self.source, span.start),
            .len = @max(span.len(), 1),
        });
    }

    fn boxType(self: *Checker, ty: Type) !*const Type {
        const ptr = try self.alloc.create(Type);
        ptr.* = ty;
        return ptr;
    }

    fn formatType(self: *Checker, ty: Type) ![]const u8 {
        if (self.type_depth >= MAX_TYPE_DEPTH) return "...";
        self.type_depth += 1;
        defer self.type_depth -= 1;
        return switch (ty) {
            .any => "any",
            .unknown => "unknown",
            .never => "never",
            .void_t => "void",
            .null_t => "null",
            .undefined_t => "undefined",
            .boolean => "boolean",
            .number => "number",
            .string => "string",
            .bigint => "bigint",
            .symbol => "symbol",
            .object => "object",
            .array => |elem| try std.fmt.allocPrint(self.alloc, "{s}[]", .{try self.formatType(elem.*)}),
            .fn_t => "Function",
            .obj_shape => |shape| {
                if (shape.name) |n| return n;
                var aw: std.Io.Writer.Allocating = .init(self.alloc);
                try aw.writer.writeAll("{ ");
                for (shape.fields, 0..) |f, i| {
                    if (i > 0) try aw.writer.writeAll("; ");
                    try aw.writer.print("{s}: {s}", .{ f.name, try self.formatType(f.ty) });
                }
                try aw.writer.writeAll(" }");
                return try aw.toOwnedSlice();
            },
            .union_t => |members| {
                var aw: std.Io.Writer.Allocating = .init(self.alloc);
                for (members, 0..) |m, i| {
                    if (i > 0) try aw.writer.writeAll(" | ");
                    try aw.writer.writeAll(try self.formatType(m));
                }
                return try aw.toOwnedSlice();
            },
            .tuple => |items| {
                var aw: std.Io.Writer.Allocating = .init(self.alloc);
                try aw.writer.writeByte('[');
                for (items, 0..) |m, i| {
                    if (i > 0) try aw.writer.writeAll(", ");
                    try aw.writer.writeAll(try self.formatType(m));
                }
                try aw.writer.writeByte(']');
                return try aw.toOwnedSlice();
            },
        };
    }

    fn isAssignable(self: *Checker, src: Type, dst: Type) bool {
        if (self.type_depth >= MAX_TYPE_DEPTH or self.assign_steps >= MAX_ASSIGN_STEPS) return true;
        self.type_depth += 1;
        self.assign_steps += 1;
        defer self.type_depth -= 1;
        if (src == .any or dst == .any) return true;
        if (dst == .unknown) return true;
        if (src == .never) return true;

        // If dst is a union, src must be assignable to at least one member
        if (dst == .union_t) {
            if (src == .union_t) {
                for (src.union_t) |sm| {
                    if (!self.isAssignable(sm, dst)) return false;
                }
                return true;
            }
            for (dst.union_t) |dm| {
                if (self.isAssignable(src, dm)) return true;
            }
            return false;
        }

        // If src is a union, every member must be assignable to dst
        if (src == .union_t) {
            for (src.union_t) |sm| {
                if (!self.isAssignable(sm, dst)) return false;
            }
            return true;
        }

        return switch (dst) {
            .void_t => src == .void_t or src == .undefined_t,
            .undefined_t => src == .undefined_t,
            .null_t => src == .null_t,
            .boolean => src == .boolean,
            .number => src == .number,
            .string => src == .string,
            .bigint => src == .bigint,
            .symbol => src == .symbol,
            .never => false,
            .object => src == .object or src == .obj_shape or src == .array or src == .tuple or src == .fn_t,
            .array => |dst_elem| switch (src) {
                .array => |src_elem| self.isAssignable(src_elem.*, dst_elem.*),
                .tuple => |items| {
                    for (items) |it| {
                        if (!self.isAssignable(it, dst_elem.*)) return false;
                    }
                    return true;
                },
                else => false,
            },
            .tuple => |dst_items| switch (src) {
                .tuple => |src_items| {
                    if (src_items.len != dst_items.len) return false;
                    for (src_items, dst_items) |s, d| {
                        if (!self.isAssignable(s, d)) return false;
                    }
                    return true;
                },
                else => false,
            },
            .obj_shape => |dst_shape| switch (src) {
                .obj_shape => |src_shape| {
                    for (dst_shape.fields) |df| {
                        var found: ?FieldSig = null;
                        for (src_shape.fields) |sf| {
                            if (std.mem.eql(u8, sf.name, df.name)) {
                                found = sf;
                                break;
                            }
                        }
                        if (found) |sf| {
                            if (!self.isAssignable(sf.ty, df.ty)) return false;
                        } else if (!df.optional) {
                            return false;
                        }
                    }
                    return true;
                },
                else => false,
            },
            .fn_t => src == .fn_t,
            else => true,
        };
    }

    fn stripNullish(self: *Checker, ty: Type) !Type {
        return switch (ty) {
            .null_t, .undefined_t => .never,
            .union_t => |members| {
                var out = std.ArrayListUnmanaged(Type).empty;
                for (members) |m| {
                    if (m == .null_t or m == .undefined_t) continue;
                    try out.append(self.alloc, m);
                }
                if (out.items.len == 0) return .never;
                if (out.items.len == 1) return out.items[0];
                return .{ .union_t = try out.toOwnedSlice(self.alloc) };
            },
            else => ty,
        };
    }

    fn makeUnion(self: *Checker, a: Type, b: Type) !Type {
        if (a == .any or b == .any) return .any;
        if (self.isAssignable(a, b)) return b;
        if (self.isAssignable(b, a)) return a;
        var out = std.ArrayListUnmanaged(Type).empty;
        if (a == .union_t) {
            try out.appendSlice(self.alloc, a.union_t);
        } else {
            try out.append(self.alloc, a);
        }
        if (b == .union_t) {
            for (b.union_t) |bm| {
                var exists = false;
                for (out.items) |existing| {
                    if (self.isAssignable(bm, existing) and self.isAssignable(existing, bm)) {
                        exists = true;
                        break;
                    }
                }
                if (!exists) try out.append(self.alloc, bm);
            }
        } else {
            try out.append(self.alloc, b);
        }
        if (out.items.len == 1) return out.items[0];
        return .{ .union_t = try out.toOwnedSlice(self.alloc) };
    }

    fn declareBinding(self: *Checker, scope: *Scope, name: []const u8, kind: BindingKind, ty: Type, span: Span, check_redecl: bool) !void {
        if (check_redecl) {
            if (scope.bindings.get(name)) |existing| {
                const is_block_scoped = (kind == .let_b or kind == .const_b or kind == .class_b) and
                    (existing.kind == .let_b or existing.kind == .const_b or existing.kind == .class_b);
                if (is_block_scoped) {
                    try self.report(span, "Cannot redeclare block-scoped variable '{s}'", .{name});
                    return;
                }
            }
        }
        try scope.bindings.put(self.alloc, name, .{
            .kind = kind,
            .ty = ty,
            .span = span,
        });
    }

    fn hoistBody(self: *Checker, body: []const NodeId, scope: *Scope, is_top_level: bool) anyerror!void {
        // First hoist type declarations (interfaces, type aliases, enums) so annotations can reference them
        for (body) |stmt_id| {
            const inner_id = switch (self.arena.get(stmt_id).*) {
                .export_decl => |exp| switch (exp.kind) {
                    .decl => |d| d,
                    .default_decl => |d| d,
                    else => continue,
                },
                else => stmt_id,
            };
            switch (self.arena.get(inner_id).*) {
                .ts_interface => |iface| {
                    const name = self.identName(iface.id) orelse continue;
                    const shape = try self.resolveInterfaceShape(iface, scope);
                    try scope.types.put(self.alloc, name, .{ .obj_shape = shape });
                },
                .ts_type_alias => |alias| {
                    const name = self.identName(alias.id) orelse continue;
                    const ty = try self.resolveTypeNode(alias.type_ann, scope);
                    try scope.types.put(self.alloc, name, ty);
                },
                .ts_enum => |en| {
                    const name = self.identName(en.id) orelse continue;
                    try scope.types.put(self.alloc, name, .number);
                    try self.declareBinding(scope, name, .enum_b, .object, en.span, false);
                },
                .ts_namespace => |ns| {
                    const name = self.identName(ns.id) orelse continue;
                    try self.declareBinding(scope, name, .namespace_b, .object, ns.span, false);
                },
                .raw_decl => |rd| {
                    try self.parseRawDecl(rd.kind, rd.span, scope);
                },
                else => {},
            }
        }

        // Next hoist imports, functions, classes, and `var` declarations
        for (body) |stmt_id| {
            switch (self.arena.get(stmt_id).*) {
                .import_decl => |imp| {
                    if (is_top_level) try self.hoistImport(imp, scope);
                },
                .export_decl => |exp| switch (exp.kind) {
                    .decl => |d| try self.hoistValueDecl(d, scope),
                    .default_decl => |d| try self.hoistValueDecl(d, scope),
                    else => {},
                },
                else => try self.hoistValueDecl(stmt_id, scope),
            }
        }
    }

    fn hoistValueDecl(self: *Checker, stmt_id: NodeId, scope: *Scope) anyerror!void {
        switch (self.arena.get(stmt_id).*) {
            .fn_decl => |f| {
                const name = if (f.id) |id| self.identName(id) else null;
                if (name) |n| {
                    const sig = try self.buildFnSig(f.params, f.param_types, f.param_defaults, f.return_type, scope);
                    try self.declareBinding(scope, n, .fn_b, .{ .fn_t = sig }, f.span, false);
                }
            },
            .class_decl => |cls| {
                const name = if (cls.id) |id| self.identName(id) else null;
                if (name) |n| {
                    try scope.types.put(self.alloc, n, .object);
                    try self.declareBinding(scope, n, .class_b, .object, cls.span, true);
                }
            },
            .var_decl => |vd| {
                if (vd.kind == .@"var") {
                    for (vd.declarators) |d| {
                        const ty = if (d.type_ann) |ta| try self.resolveTypeNode(ta, scope) else Type.any;
                        try self.declarePattern(scope, d.id, .var_b, ty, false);
                    }
                }
            },
            else => {},
        }
    }

    fn hoistImport(self: *Checker, imp: *const ast.ImportDecl, scope: *Scope) !void {
        const source_node = self.arena.get(imp.source).*;
        const specifier: ?[]const u8 = if (source_node == .str_lit) source_node.str_lit.value else null;

        var resolved_exports: ?ModuleExports = null;
        if (specifier) |spec| {
            if (isRelativeSpecifier(spec)) {
                resolved_exports = self.loadModuleExports(spec);
            }
        }

        for (imp.specifiers) |spec| {
            const local_name = self.identName(spec.local) orelse continue;
            const local_span = self.arena.get(spec.local).span();
            const is_type_only = imp.is_type_only or spec.is_type_only;

            var resolved_ty: Type = .any;
            if (resolved_exports) |exports| {
                switch (spec.kind) {
                    .named => {
                        const imported_name = if (spec.imported) |imp_id|
                            self.identName(imp_id) orelse local_name
                        else
                            local_name;
                        if (is_type_only) {
                            if (exports.types.get(imported_name)) |t| {
                                try scope.types.put(self.alloc, local_name, t);
                                continue;
                            } else if (exports.values.get(imported_name) == null and !exports.has_unresolved_star) {
                                try self.report(local_span, "Module '{s}' has no exported member '{s}'", .{ specifier orelse "", imported_name });
                            }
                        } else {
                            if (exports.values.get(imported_name)) |v| {
                                resolved_ty = v;
                            } else if (exports.types.get(imported_name)) |t| {
                                try scope.types.put(self.alloc, local_name, t);
                                resolved_ty = .any;
                            } else if (!exports.has_unresolved_star) {
                                try self.report(local_span, "Module '{s}' has no exported member '{s}'", .{ specifier orelse "", imported_name });
                            }
                        }
                    },
                    .default => {
                        if (exports.default_value) |dv| {
                            resolved_ty = dv;
                        }
                    },
                    .namespace => {
                        resolved_ty = .object;
                    },
                }
            }

            if (is_type_only) {
                try scope.types.put(self.alloc, local_name, resolved_ty);
            } else {
                try self.declareBinding(scope, local_name, .import_b, resolved_ty, local_span, false);
            }
        }
    }

    fn loadModuleExports(self: *Checker, specifier: []const u8) ?ModuleExports {
        const io = self.io orelse return null;
        const cache = self.shared_cache orelse &self.module_cache;
        const files_loaded = self.shared_files_loaded orelse &self.files_loaded;
        if (self.depth >= MAX_IMPORT_DEPTH or files_loaded.* >= MAX_IMPORTED_FILES) return null;
        if (self.filename.len == 0) return null;

        const base_dir = std.fs.path.dirname(self.filename) orelse ".";
        const candidate_base = std.fs.path.resolve(self.alloc, &.{ base_dir, specifier }) catch
            (std.fs.path.join(self.alloc, &.{ base_dir, specifier }) catch return null);

        // Prevent path traversal outside the current workspace root.
        if (std.mem.eql(u8, candidate_base, "..") or
            std.mem.startsWith(u8, candidate_base, ".." ++ std.fs.path.sep_str))
        {
            return null;
        }
        // If filename is relative, reject absolute resolved targets (e.g. `../../../etc/passwd`).
        if (!std.fs.path.isAbsolute(self.filename) and std.fs.path.isAbsolute(candidate_base)) {
            return null;
        }

        if (cache.get(candidate_base)) |cached| return cached;

        const has_known_ext = std.mem.endsWith(u8, candidate_base, ".ts") or
            std.mem.endsWith(u8, candidate_base, ".tsx") or
            std.mem.endsWith(u8, candidate_base, ".mts") or
            std.mem.endsWith(u8, candidate_base, ".cts") or
            std.mem.endsWith(u8, candidate_base, ".js") or
            std.mem.endsWith(u8, candidate_base, ".jsx");
        const exts = [_][]const u8{ "", ".ts", ".tsx", ".mts", ".cts", "/index.ts", "/index.tsx" };
        var found_path: ?[]const u8 = null;
        var file_bytes: ?[]u8 = null;
        for (exts) |ext| {
            if (ext.len == 0 and !has_known_ext) continue;
            const path = if (ext.len == 0)
                candidate_base
            else
                std.fmt.allocPrint(self.alloc, "{s}{s}", .{ candidate_base, ext }) catch continue;
            const st = std.Io.Dir.cwd().statFile(io, path, .{}) catch continue;
            if (st.kind != .file) continue;
            const bytes = std.Io.Dir.cwd().readFileAlloc(io, path, self.alloc, std.Io.Limit.limited(4 * 1024 * 1024)) catch continue;
            found_path = path;
            file_bytes = bytes;
            break;
        }
        const mod_path = found_path orelse return null;
        const mod_src = file_bytes orelse return null;

        files_loaded.* += 1;

        // Guard against circular imports / re-exports before recursing.
        cache.put(self.alloc, candidate_base, .{ .has_unresolved_star = true }) catch {};

        var mod_arena = ast.Arena.init(self.alloc);
        var mod_diags = DiagnosticList{};
        const is_tsx = std.mem.endsWith(u8, mod_path, ".tsx") or std.mem.endsWith(u8, mod_path, ".jsx");
        const is_ts = !std.mem.endsWith(u8, mod_path, ".js") and !std.mem.endsWith(u8, mod_path, ".jsx");
        var p = parser.Parser.init(mod_src, mod_path, &mod_arena, self.alloc, &mod_diags, .{
            .typescript = is_ts,
            .jsx = is_tsx,
            .decorators = true,
            .source_type = .module,
        });
        const prog_id = p.parseProgram() catch return null;

        var sub = Checker{
            .arena = &mod_arena,
            .alloc = self.alloc,
            .source = mod_src,
            .filename = mod_path,
            .io = self.io,
            .diags = &mod_diags,
            .shared_cache = cache,
            .shared_files_loaded = files_loaded,
            .depth = self.depth + 1,
        };

        var mod_scope = Scope{ .parent = null };
        sub.hoistBody(mod_arena.get(prog_id).program.body, &mod_scope, true) catch return null;

        var exports = ModuleExports{};
        for (mod_arena.get(prog_id).program.body) |stmt_id| {
            switch (mod_arena.get(stmt_id).*) {
                .export_decl => |exp| switch (exp.kind) {
                    .decl => |d| sub.collectExportedDecl(d, &mod_scope, &exports),
                    .default_decl => |d| {
                        exports.default_value = sub.inferDeclType(d, &mod_scope);
                    },
                    .default_expr => |e| {
                        exports.default_value = sub.inferExpr(e, &mod_scope) catch .any;
                    },
                    .named => |n| {
                        if (n.source) |src_id| {
                            const re_spec: ?[]const u8 = switch (mod_arena.get(src_id).*) {
                                .str_lit => |sl| sl.value,
                                else => null,
                            };
                            const re_exports: ?ModuleExports = if (re_spec != null and isRelativeSpecifier(re_spec.?))
                                sub.loadModuleExports(re_spec.?)
                            else
                                null;
                            for (n.specifiers) |sp| {
                                const local_n = sub.identName(sp.local) orelse continue;
                                const exp_n = sub.identName(sp.exported) orelse local_n;
                                const sp_type_only = n.is_type_only or sp.is_type_only;
                                if (re_exports) |rx| {
                                    if (sp_type_only) {
                                        if (rx.types.get(local_n)) |t| {
                                            exports.types.put(self.alloc, exp_n, t) catch {};
                                        } else if (rx.values.get(local_n) != null or rx.has_unresolved_star) {
                                            exports.types.put(self.alloc, exp_n, .any) catch {};
                                        }
                                    } else if (std.mem.eql(u8, local_n, "default")) {
                                        if (rx.default_value) |dv| {
                                            exports.values.put(self.alloc, exp_n, dv) catch {};
                                        } else if (rx.has_unresolved_star) {
                                            exports.values.put(self.alloc, exp_n, .any) catch {};
                                        }
                                    } else {
                                        const found_val = rx.values.get(local_n);
                                        const found_ty = rx.types.get(local_n);
                                        if (found_val) |v| {
                                            exports.values.put(self.alloc, exp_n, v) catch {};
                                        }
                                        if (found_ty) |t| {
                                            exports.types.put(self.alloc, exp_n, t) catch {};
                                        }
                                        if (found_val == null and found_ty == null and rx.has_unresolved_star) {
                                            exports.values.put(self.alloc, exp_n, .any) catch {};
                                            exports.types.put(self.alloc, exp_n, .any) catch {};
                                        }
                                    }
                                } else {
                                    // Unresolved re-export source (external package, path alias, depth limit)
                                    if (sp_type_only) {
                                        exports.types.put(self.alloc, exp_n, .any) catch {};
                                    } else {
                                        exports.values.put(self.alloc, exp_n, .any) catch {};
                                        exports.types.put(self.alloc, exp_n, .any) catch {};
                                    }
                                }
                            }
                        } else {
                            for (n.specifiers) |sp| {
                                const local_n = sub.identName(sp.local) orelse continue;
                                const exp_n = sub.identName(sp.exported) orelse local_n;
                                if (mod_scope.bindings.get(local_n)) |b| {
                                    exports.values.put(self.alloc, exp_n, b.ty) catch {};
                                    if (std.mem.eql(u8, exp_n, "default")) {
                                        exports.default_value = b.ty;
                                    }
                                }
                                if (mod_scope.types.get(local_n)) |t| {
                                    exports.types.put(self.alloc, exp_n, t) catch {};
                                }
                            }
                        }
                    },
                    .all => |a| {
                        const re_spec: ?[]const u8 = switch (mod_arena.get(a.source).*) {
                            .str_lit => |sl| sl.value,
                            else => null,
                        };
                        if (a.exported) |ns_id| {
                            if (sub.identName(ns_id)) |ns_name| {
                                if (a.is_type_only) {
                                    exports.types.put(self.alloc, ns_name, .object) catch {};
                                } else {
                                    exports.values.put(self.alloc, ns_name, .object) catch {};
                                    exports.types.put(self.alloc, ns_name, .object) catch {};
                                }
                            }
                        } else if (re_spec != null and isRelativeSpecifier(re_spec.?)) {
                            if (sub.loadModuleExports(re_spec.?)) |rx| {
                                var tit = rx.types.iterator();
                                while (tit.next()) |entry| {
                                    exports.types.put(self.alloc, entry.key_ptr.*, entry.value_ptr.*) catch {};
                                }
                                if (!a.is_type_only) {
                                    var vit = rx.values.iterator();
                                    while (vit.next()) |entry| {
                                        exports.values.put(self.alloc, entry.key_ptr.*, entry.value_ptr.*) catch {};
                                    }
                                }
                                if (rx.has_unresolved_star) exports.has_unresolved_star = true;
                            } else {
                                exports.has_unresolved_star = true;
                            }
                        } else {
                            exports.has_unresolved_star = true;
                        }
                    },
                },
                else => {},
            }
        }

        cache.put(self.alloc, candidate_base, exports) catch {};
        return exports;
    }

    fn collectExportedDecl(self: *Checker, decl_id: NodeId, scope: *Scope, exports: *ModuleExports) void {
        switch (self.arena.get(decl_id).*) {
            .var_decl => |vd| {
                for (vd.declarators) |d| {
                    const name = self.identName(d.id) orelse continue;
                    const ty: Type = if (d.type_ann) |ta|
                        self.resolveTypeNode(ta, scope) catch .any
                    else if (d.init) |init_id|
                        self.inferExpr(init_id, scope) catch .any
                    else
                        .any;
                    exports.values.put(self.alloc, name, ty) catch {};
                }
            },
            .fn_decl => |f| {
                const name = if (f.id) |id| self.identName(id) else return;
                if (name) |n| {
                    const sig = self.buildFnSig(f.params, f.param_types, f.param_defaults, f.return_type, scope) catch return;
                    exports.values.put(self.alloc, n, .{ .fn_t = sig }) catch {};
                }
            },
            .class_decl => |cls| {
                const name = if (cls.id) |id| self.identName(id) else return;
                if (name) |n| {
                    exports.values.put(self.alloc, n, .object) catch {};
                    exports.types.put(self.alloc, n, .object) catch {};
                }
            },
            .ts_interface => |iface| {
                const name = self.identName(iface.id) orelse return;
                if (scope.types.get(name)) |t| {
                    exports.types.put(self.alloc, name, t) catch {};
                }
            },
            .ts_type_alias => |alias| {
                const name = self.identName(alias.id) orelse return;
                if (scope.types.get(name)) |t| {
                    exports.types.put(self.alloc, name, t) catch {};
                }
            },
            .ts_enum => |en| {
                const name = self.identName(en.id) orelse return;
                exports.values.put(self.alloc, name, .object) catch {};
                exports.types.put(self.alloc, name, .number) catch {};
            },
            .ts_namespace => |ns| {
                const name = self.identName(ns.id) orelse return;
                exports.values.put(self.alloc, name, .object) catch {};
                exports.types.put(self.alloc, name, .object) catch {};
            },
            .raw_decl => |rd| {
                const name = self.rawDeclName(rd.kind, rd.span) orelse return;
                const ty: Type = scope.types.get(name) orelse .any;
                exports.types.put(self.alloc, name, ty) catch {};
            },
            else => {},
        }
    }

    fn inferDeclType(self: *Checker, decl_id: NodeId, scope: *Scope) Type {
        return switch (self.arena.get(decl_id).*) {
            .fn_decl => |f| blk: {
                const sig = self.buildFnSig(f.params, f.param_types, f.param_defaults, f.return_type, scope) catch break :blk .any;
                break :blk .{ .fn_t = sig };
            },
            .class_decl => .object,
            else => .any,
        };
    }

    fn buildFnSig(
        self: *Checker,
        params: []const NodeId,
        param_types: []const ?NodeId,
        param_defaults: []const ?NodeId,
        return_type: ?NodeId,
        scope: *Scope,
    ) !*const FnSig {
        var sig_params = try self.alloc.alloc(ParamSig, params.len);
        var min_args: usize = 0;
        var saw_optional = false;
        for (params, 0..) |pid, i| {
            const p_ty = if (i < param_types.len and param_types[i] != null)
                try self.resolveTypeNode(param_types[i].?, scope)
            else
                Type.any;
            const has_default = i < param_defaults.len and param_defaults[i] != null;
            const is_rest = self.arena.get(pid).* == .rest_elem;
            const optional = has_default or is_rest;
            if (!optional and !saw_optional) min_args += 1 else saw_optional = true;
            sig_params[i] = .{ .ty = p_ty, .optional = optional };
        }
        const ret: Type = if (return_type) |rt| try self.resolveTypeNode(rt, scope) else .any;
        const sig = try self.alloc.create(FnSig);
        sig.* = .{
            .params = sig_params,
            .ret = ret,
            .min_args = min_args,
        };
        return sig;
    }

    fn resolveInterfaceShape(self: *Checker, iface: *const ast.TsInterfaceDecl, scope: *Scope) !*const ObjShape {
        var fields = std.ArrayListUnmanaged(FieldSig).empty;
        for (iface.body) |member| {
            switch (member.kind) {
                .prop => |p| {
                    const name = self.propKeyName(p.key) orelse continue;
                    const ty: Type = if (p.type_ann) |ta| try self.resolveTypeNode(ta, scope) else .any;
                    try fields.append(self.alloc, .{
                        .name = name,
                        .ty = ty,
                        .optional = p.optional,
                        .readonly = p.readonly,
                    });
                },
                .method => |m| {
                    const name = self.propKeyName(m.key) orelse continue;
                    const ret: Type = if (m.ret) |rt| try self.resolveTypeNode(rt, scope) else .any;
                    const sig = try self.alloc.create(FnSig);
                    sig.* = .{ .params = &.{}, .ret = ret, .min_args = 0 };
                    try fields.append(self.alloc, .{
                        .name = name,
                        .ty = .{ .fn_t = sig },
                    });
                },
                .index => {},
            }
        }
        const shape = try self.alloc.create(ObjShape);
        shape.* = .{
            .name = self.identName(iface.id),
            .fields = try fields.toOwnedSlice(self.alloc),
        };
        return shape;
    }

    fn resolveTypeNode(self: *Checker, node_id: NodeId, scope: *Scope) anyerror!Type {
        return switch (self.arena.get(node_id).*) {
            .ts_type_annotation => |ta| try self.resolveTypeNode(ta.type_node, scope),
            .ts_keyword => |kw| blk: {
                if (kw.keyword != .any) {
                    break :blk switch (kw.keyword) {
                        .any => .any,
                        .unknown => .unknown,
                        .never => .never,
                        .void_kw => .void_t,
                        .undefined_kw => .undefined_t,
                        .null_kw => .null_t,
                        .boolean => .boolean,
                        .number => .number,
                        .string => .string,
                        .bigint => .bigint,
                        .symbol => .symbol,
                        .object => .object,
                    };
                }
                const slice = self.spanSlice(kw.span);
                if (slice.len == 0) break :blk .any;
                break :blk try self.parseTypeText(slice, scope);
            },
            .ts_array_type => |arr| .{ .array = try self.boxType(try self.resolveTypeNode(arr.elem, scope)) },
            .ts_union => |u| blk: {
                var members = try self.alloc.alloc(Type, u.types.len);
                for (u.types, 0..) |tid, i| {
                    members[i] = try self.resolveTypeNode(tid, scope);
                }
                break :blk .{ .union_t = members };
            },
            .ts_tuple => |t| blk: {
                var items = try self.alloc.alloc(Type, t.types.len);
                for (t.types, 0..) |tid, i| {
                    items[i] = try self.resolveTypeNode(tid, scope);
                }
                break :blk .{ .tuple = items };
            },
            .ts_type_ref => |r| blk: {
                const name = self.identName(r.name) orelse break :blk .any;
                if (scope.lookupType(name)) |t| break :blk t;
                if (std.mem.eql(u8, name, "Array") or std.mem.eql(u8, name, "ReadonlyArray")) {
                    const elem: Type = if (r.type_args.len > 0) try self.resolveTypeNode(r.type_args[0], scope) else .any;
                    break :blk .{ .array = try self.boxType(elem) };
                }
                break :blk .any;
            },
            .null_lit => .null_t,
            .undefined_ref => .undefined_t,
            .num_lit => |n| if (n.raw.len > 0 and n.raw[n.raw.len - 1] == 'n') .bigint else .number,
            .str_lit => .string,
            .bool_lit => .boolean,
            else => .any,
        };
    }

    fn declarePattern(self: *Checker, scope: *Scope, pat_id: NodeId, kind: BindingKind, ty: Type, check_redecl: bool) anyerror!void {
        switch (self.arena.get(pat_id).*) {
            .ident => |id| try self.declareBinding(scope, id.name, kind, ty, id.span, check_redecl),
            .assign_pat => |ap| try self.declarePattern(scope, ap.left, kind, ty, check_redecl),
            .rest_elem => |re| try self.declarePattern(scope, re.argument, kind, .any, check_redecl),
            .object_pat => |op| {
                for (op.props) |prop| {
                    switch (prop) {
                        .assign => |a| {
                            const field_name = self.propKeyName(a.key);
                            var field_ty: Type = .any;
                            if (ty == .obj_shape and field_name != null) {
                                for (ty.obj_shape.fields) |f| {
                                    if (std.mem.eql(u8, f.name, field_name.?)) {
                                        field_ty = f.ty;
                                        break;
                                    }
                                }
                            }
                            if (a.value) |v| {
                                try self.declarePattern(scope, v, kind, field_ty, check_redecl);
                            } else if (field_name) |fn_name| {
                                try self.declareBinding(scope, fn_name, kind, field_ty, a.span, check_redecl);
                            }
                        },
                        .rest => |r| try self.declarePattern(scope, r, kind, .object, check_redecl),
                    }
                }
                if (op.rest) |r| try self.declarePattern(scope, r, kind, .object, check_redecl);
            },
            .array_pat => |ap| {
                const elem_ty: Type = if (ty == .array) ty.array.* else .any;
                for (ap.elements) |el| {
                    if (el) |eid| try self.declarePattern(scope, eid, kind, elem_ty, check_redecl);
                }
                if (ap.rest) |r| try self.declarePattern(scope, r, kind, .any, check_redecl);
            },
            else => {},
        }
    }

    fn checkStmt(self: *Checker, stmt_id: NodeId, scope: *Scope) anyerror!void {
        switch (self.arena.get(stmt_id).*) {
            .block => |b| {
                var child = Scope{ .parent = scope };
                try self.hoistBody(b.body, &child, false);
                try self.checkBlockBody(b.body, &child);
            },
            .expr_stmt => |es| {
                _ = try self.inferExpr(es.expr, scope);
            },
            .var_decl => |vd| {
                if (vd.is_declare) return;
                const kind: BindingKind = switch (vd.kind) {
                    .@"var" => .var_b,
                    .let => .let_b,
                    .@"const", .using => .const_b,
                };
                for (vd.declarators) |d| {
                    const ann_ty: ?Type = if (d.type_ann) |ta| try self.resolveTypeNode(ta, scope) else null;
                    var init_ty: ?Type = null;
                    if (d.init) |init_id| {
                        init_ty = try self.inferExpr(init_id, scope);
                        if (ann_ty) |expected| {
                            if (!self.isAssignable(init_ty.?, expected)) {
                                const src_s = try self.formatType(init_ty.?);
                                const dst_s = try self.formatType(expected);
                                try self.report(self.arena.get(init_id).span(), "Type '{s}' is not assignable to type '{s}'", .{ src_s, dst_s });
                            }
                        }
                    }
                    const final_ty: Type = ann_ty orelse init_ty orelse .any;
                    if (vd.kind != .@"var") {
                        try self.declarePattern(scope, d.id, kind, final_ty, true);
                    } else if (init_ty != null or ann_ty != null) {
                        // Update hoisted var binding type
                        try self.declarePattern(scope, d.id, kind, final_ty, false);
                    }
                }
            },
            .fn_decl => |f| {
                if (f.is_declare) return;
                const ret_ty: ?Type = if (f.return_type) |rt| try self.resolveTypeNode(rt, scope) else null;
                var fn_scope = Scope{
                    .parent = scope,
                    .in_fn = true,
                    .fn_return_type = ret_ty,
                };
                for (f.params, 0..) |pid, i| {
                    const p_ty: Type = if (i < f.param_types.len and f.param_types[i] != null)
                        try self.resolveTypeNode(f.param_types[i].?, scope)
                    else
                        .any;
                    try self.declarePattern(&fn_scope, pid, .param_b, p_ty, false);
                }
                const body_node = self.arena.get(f.body).*;
                if (body_node == .block) {
                    try self.hoistBody(body_node.block.body, &fn_scope, false);
                    try self.checkBlockBody(body_node.block.body, &fn_scope);
                }
            },
            .class_decl => |cls| {
                if (cls.is_declare) return;
                if (cls.super_class) |sc| _ = try self.inferExpr(sc, scope);
                for (cls.body) |m| {
                    if (m.is_computed) _ = try self.inferExpr(m.key, scope);
                    if (m.value) |v| _ = try self.inferExpr(v, scope);
                }
            },
            .return_stmt => |rs| {
                const actual_ty: Type = if (rs.argument) |arg| try self.inferExpr(arg, scope) else .void_t;
                if (scope.currentReturnType()) |expected| {
                    if (!self.isAssignable(actual_ty, expected)) {
                        const src_s = try self.formatType(actual_ty);
                        const dst_s = try self.formatType(expected);
                        const sp = if (rs.argument) |arg| self.arena.get(arg).span() else rs.span;
                        try self.report(sp, "Type '{s}' is not assignable to type '{s}'", .{ src_s, dst_s });
                    }
                }
            },
            .if_stmt => |is| {
                _ = try self.inferExpr(is.cond, scope);
                var then_scope = try self.narrowScope(scope, is.cond, true);
                try self.checkStmt(is.consequent, &then_scope);
                if (is.alternate) |alt| {
                    var else_scope = try self.narrowScope(scope, is.cond, false);
                    try self.checkStmt(alt, &else_scope);
                }
            },
            .for_stmt => |fs| {
                var loop_scope = Scope{ .parent = scope };
                if (fs.init) |init_id| {
                    switch (self.arena.get(init_id).*) {
                        .var_decl => try self.checkStmt(init_id, &loop_scope),
                        else => _ = try self.inferExpr(init_id, &loop_scope),
                    }
                }
                if (fs.cond) |c| _ = try self.inferExpr(c, &loop_scope);
                if (fs.update) |u| _ = try self.inferExpr(u, &loop_scope);
                try self.checkStmt(fs.body, &loop_scope);
            },
            .while_stmt => |ws| {
                _ = try self.inferExpr(ws.cond, scope);
                try self.checkStmt(ws.body, scope);
            },
            // Names in the body may be properties of the object, so nothing can be said about them.
            .with_stmt => |ws| _ = try self.inferExpr(ws.object, scope),
            .switch_stmt => |ss| {
                _ = try self.inferExpr(ss.disc, scope);
                var sw_scope = Scope{ .parent = scope };
                for (ss.cases) |cs| {
                    if (cs.cond) |c| _ = try self.inferExpr(c, &sw_scope);
                    for (cs.body) |s| try self.checkStmt(s, &sw_scope);
                }
            },
            .try_stmt => |ts| {
                try self.checkStmt(ts.block, scope);
                if (ts.handler) |h| {
                    var catch_scope = Scope{ .parent = scope };
                    if (h.param) |p| try self.declarePattern(&catch_scope, p, .let_b, .unknown, false);
                    try self.checkStmt(h.body, &catch_scope);
                }
                if (ts.finalizer) |fin| try self.checkStmt(fin, scope);
            },
            .throw_stmt => |ts| {
                _ = try self.inferExpr(ts.argument, scope);
            },
            .labeled_stmt => |ls| {
                try self.checkStmt(ls.body, scope);
            },
            .export_decl => |exp| switch (exp.kind) {
                .decl => |d| try self.checkStmt(d, scope),
                .default_decl => |d| try self.checkStmt(d, scope),
                .default_expr => |e| _ = try self.inferExpr(e, scope),
                .named => |n| {
                    if (n.source == null) {
                        for (n.specifiers) |sp| {
                            if (sp.is_type_only or n.is_type_only) continue;
                            if (self.identName(sp.local)) |name| {
                                if (scope.lookup(name) == null and scope.lookupType(name) == null and !isGlobal(name)) {
                                    try self.report(self.arena.get(sp.local).span(), "Cannot find name '{s}'", .{name});
                                }
                            }
                        }
                    }
                },
                .all => {},
            },
            else => {},
        }
    }

    fn inferExpr(self: *Checker, expr_id: NodeId, scope: *Scope) anyerror!Type {
        return switch (self.arena.get(expr_id).*) {
            .num_lit => |n| if (n.raw.len > 0 and n.raw[n.raw.len - 1] == 'n') .bigint else .number,
            .str_lit => .string,
            .template_lit => |tl| {
                for (tl.exprs) |e| _ = try self.inferExpr(e, scope);
                return .string;
            },
            .bool_lit => .boolean,
            .null_lit => .null_t,
            .undefined_ref => .undefined_t,
            .regex_lit => .object,
            .ident => |id| {
                if (scope.lookup(id.name)) |b| return b.ty;
                if (isGlobal(id.name)) return .any;
                try self.report(id.span, "Cannot find name '{s}'", .{id.name});
                return .any;
            },
            .binary_expr => |be| {
                const lt = try self.inferExpr(be.left, scope);
                const rt = if (be.op == .amp2) blk: {
                    var rhs_scope = try self.narrowScope(scope, be.left, true);
                    break :blk try self.inferExpr(be.right, &rhs_scope);
                } else if (be.op == .pipe2) blk: {
                    var rhs_scope = try self.narrowScope(scope, be.left, false);
                    break :blk try self.inferExpr(be.right, &rhs_scope);
                } else try self.inferExpr(be.right, scope);
                const has_bigint = (lt == .bigint or rt == .bigint);
                const both_bigint_or_any = (lt == .bigint or lt == .any) and (rt == .bigint or rt == .any);
                return switch (be.op) {
                    .eq2, .eq3, .neq, .neq2, .lt, .lte, .gt, .gte, .in, .instanceof => .boolean,
                    .minus, .star, .slash, .percent, .star2, .amp, .pipe, .caret, .lt2, .gt2, .gt3 => if (has_bigint and both_bigint_or_any) .bigint else .number,
                    .plus => if (lt == .string or rt == .string) .string else if (has_bigint and both_bigint_or_any) .bigint else if (lt == .number and rt == .number) .number else .any,
                    .amp2, .pipe2, .question2 => try self.makeUnion(lt, rt),
                    .comma => rt,
                };
            },
            .unary_expr => |ue| {
                if (ue.op == .typeof) {
                    // `typeof undeclaredVar` is valid in JS/TS
                    if (self.arena.get(ue.argument).* != .ident) {
                        _ = try self.inferExpr(ue.argument, scope);
                    }
                    return .string;
                }
                const arg_ty = try self.inferExpr(ue.argument, scope);
                return switch (ue.op) {
                    .bang, .delete => .boolean,
                    .plus => .number,
                    .minus, .tilde => if (arg_ty == .bigint) .bigint else .number,
                    .void => .undefined_t,
                    .typeof => .string,
                };
            },
            .update_expr => |ue| {
                if (self.arena.get(ue.argument).* == .ident) {
                    const id = self.arena.get(ue.argument).ident;
                    if (scope.lookup(id.name)) |b| {
                        if (b.kind == .const_b) {
                            try self.report(id.span, "Cannot assign to '{s}' because it is a constant", .{id.name});
                        }
                        if (b.ty == .bigint) return .bigint;
                    } else if (!isGlobal(id.name)) {
                        try self.report(id.span, "Cannot find name '{s}'", .{id.name});
                    }
                } else {
                    const at = try self.inferExpr(ue.argument, scope);
                    if (at == .bigint) return .bigint;
                }
                return .number;
            },
            .assign_expr => |ae| {
                const rt = try self.inferExpr(ae.right, scope);
                if (self.arena.get(ae.left).* == .ident) {
                    const id = self.arena.get(ae.left).ident;
                    if (scope.lookup(id.name)) |b| {
                        if (b.kind == .const_b) {
                            try self.report(id.span, "Cannot assign to '{s}' because it is a constant", .{id.name});
                        } else if (ae.op == .eq and !self.isAssignable(rt, b.ty)) {
                            const src_s = try self.formatType(rt);
                            const dst_s = try self.formatType(b.ty);
                            try self.report(ae.span, "Type '{s}' is not assignable to type '{s}'", .{ src_s, dst_s });
                        }
                    } else if (!isGlobal(id.name)) {
                        try self.report(id.span, "Cannot find name '{s}'", .{id.name});
                    }
                } else {
                    _ = try self.inferExpr(ae.left, scope);
                }
                return rt;
            },
            .call_expr => |ce| {
                const callee_ty = try self.inferExpr(ce.callee, scope);
                var has_spread = false;
                var arg_types = try self.alloc.alloc(Type, ce.args.len);
                for (ce.args, 0..) |arg, i| {
                    if (arg.spread) has_spread = true;
                    arg_types[i] = try self.inferExpr(arg.expr, scope);
                }
                if (callee_ty == .fn_t) {
                    const sig = callee_ty.fn_t;
                    if (!has_spread) {
                        if (ce.args.len < sig.min_args) {
                            try self.report(ce.span, "Expected at least {d} arguments, but got {d}", .{ sig.min_args, ce.args.len });
                        } else if (sig.params.len > 0 and ce.args.len > sig.params.len and sig.min_args == sig.params.len) {
                            try self.report(ce.span, "Expected {d} arguments, but got {d}", .{ sig.params.len, ce.args.len });
                        }
                        const n = @min(arg_types.len, sig.params.len);
                        for (0..n) |i| {
                            const expected = sig.params[i].ty;
                            const actual = arg_types[i];
                            if (!self.isAssignable(actual, expected)) {
                                const src_s = try self.formatType(actual);
                                const dst_s = try self.formatType(expected);
                                try self.report(self.arena.get(ce.args[i].expr).span(), "Argument of type '{s}' is not assignable to parameter of type '{s}'", .{ src_s, dst_s });
                            }
                        }
                    }
                    return sig.ret;
                }
                return .any;
            },
            .new_expr => |ne| {
                _ = try self.inferExpr(ne.callee, scope);
                for (ne.args) |arg| _ = try self.inferExpr(arg.expr, scope);
                return .object;
            },
            .member_expr => |me| {
                const obj_ty = try self.inferExpr(me.object, scope);
                if (me.computed) {
                    _ = try self.inferExpr(me.prop, scope);
                    return if (obj_ty == .array) obj_ty.array.* else .any;
                }
                const prop_name = self.identName(me.prop) orelse return .any;
                if (obj_ty == .obj_shape) {
                    for (obj_ty.obj_shape.fields) |f| {
                        if (std.mem.eql(u8, f.name, prop_name)) return f.ty;
                    }
                    const type_name = try self.formatType(obj_ty);
                    try self.report(self.arena.get(me.prop).span(), "Property '{s}' does not exist on type '{s}'", .{ prop_name, type_name });
                }
                return .any;
            },
            .seq_expr => |se| {
                var last: Type = .any;
                for (se.exprs) |e| last = try self.inferExpr(e, scope);
                return last;
            },
            .cond_expr => |ce| {
                _ = try self.inferExpr(ce.cond, scope);
                var then_scope = try self.narrowScope(scope, ce.cond, true);
                const ct = try self.inferExpr(ce.consequent, &then_scope);
                var else_scope = try self.narrowScope(scope, ce.cond, false);
                const at = try self.inferExpr(ce.alternate, &else_scope);
                return try self.makeUnion(ct, at);
            },
            .arrow_fn => |af| {
                var fn_scope = Scope{ .parent = scope, .in_fn = true, .fn_return_type = null };
                var sig_params = try self.alloc.alloc(ParamSig, af.params.len);
                var min_args: usize = 0;
                for (af.params, 0..) |pid, i| {
                    const p_ty: Type = if (i < af.param_types.len and af.param_types[i] != null)
                        try self.resolveTypeNode(af.param_types[i].?, scope)
                    else
                        .any;
                    sig_params[i] = .{ .ty = p_ty, .optional = i < af.param_defaults.len and af.param_defaults[i] != null };
                    if (!sig_params[i].optional) min_args += 1;
                    try self.declarePattern(&fn_scope, pid, .param_b, p_ty, false);
                }
                const ret: Type = if (af.is_expr_body)
                    try self.inferExpr(af.body, &fn_scope)
                else blk: {
                    const b = self.arena.get(af.body).*;
                    if (b == .block) {
                        try self.hoistBody(b.block.body, &fn_scope, false);
                        try self.checkBlockBody(b.block.body, &fn_scope);
                    }
                    break :blk .any;
                };
                const sig = try self.alloc.create(FnSig);
                sig.* = .{ .params = sig_params, .ret = ret, .min_args = min_args };
                return .{ .fn_t = sig };
            },
            .fn_expr => |f| {
                const ret_ty: ?Type = if (f.return_type) |rt| try self.resolveTypeNode(rt, scope) else null;
                var fn_scope = Scope{ .parent = scope, .in_fn = true, .fn_return_type = ret_ty };
                if (f.id) |id| {
                    if (self.identName(id)) |n| {
                        try self.declareBinding(&fn_scope, n, .fn_b, .any, id_span(self.arena, id), false);
                    }
                }
                for (f.params, 0..) |pid, i| {
                    const p_ty: Type = if (i < f.param_types.len and f.param_types[i] != null)
                        try self.resolveTypeNode(f.param_types[i].?, scope)
                    else
                        .any;
                    try self.declarePattern(&fn_scope, pid, .param_b, p_ty, false);
                }
                const b = self.arena.get(f.body).*;
                if (b == .block) {
                    try self.hoistBody(b.block.body, &fn_scope, false);
                    try self.checkBlockBody(b.block.body, &fn_scope);
                }
                const sig = try self.buildFnSig(f.params, f.param_types, f.param_defaults, f.return_type, scope);
                return .{ .fn_t = sig };
            },
            .object_expr => |oe| {
                var fields = std.ArrayListUnmanaged(FieldSig).empty;
                var has_spread = false;
                for (oe.props) |prop| {
                    switch (prop) {
                        .kv => |kv| {
                            const val_ty = try self.inferExpr(kv.value, scope);
                            if (!kv.computed) {
                                if (self.propKeyName(kv.key)) |kname| {
                                    try fields.append(self.alloc, .{ .name = kname, .ty = val_ty });
                                }
                            } else {
                                _ = try self.inferExpr(kv.key, scope);
                            }
                        },
                        .shorthand => |id| {
                            const ty = try self.inferExpr(id, scope);
                            if (self.identName(id)) |kname| {
                                try fields.append(self.alloc, .{ .name = kname, .ty = ty });
                            }
                        },
                        .spread => |s| {
                            has_spread = true;
                            _ = try self.inferExpr(s, scope);
                        },
                        .method => |m| {
                            if (m.computed) _ = try self.inferExpr(m.key, scope);
                            const ty = try self.inferExpr(m.value, scope);
                            if (!m.computed) {
                                if (self.propKeyName(m.key)) |kname| {
                                    try fields.append(self.alloc, .{ .name = kname, .ty = ty });
                                }
                            }
                        },
                    }
                }
                if (has_spread) return .object;
                const shape = try self.alloc.create(ObjShape);
                shape.* = .{ .fields = try fields.toOwnedSlice(self.alloc) };
                return .{ .obj_shape = shape };
            },
            .array_expr => |ae| {
                var elem_ty: ?Type = null;
                for (ae.elements) |el| {
                    if (el) |eid| {
                        const t = try self.inferExpr(eid, scope);
                        elem_ty = if (elem_ty) |prev| try self.makeUnion(prev, t) else t;
                    }
                }
                return .{ .array = try self.boxType(elem_ty orelse .any) };
            },
            .ts_as_expr => |a| {
                _ = try self.inferExpr(a.expr, scope);
                return try self.resolveTypeNode(a.type_ann, scope);
            },
            .ts_type_assert => |a| {
                _ = try self.inferExpr(a.expr, scope);
                return try self.resolveTypeNode(a.type_ann, scope);
            },
            .ts_satisfies => |s| {
                const expr_ty = try self.inferExpr(s.expr, scope);
                const expected = try self.resolveTypeNode(s.type_ann, scope);
                if (!self.isAssignable(expr_ty, expected)) {
                    const src_s = try self.formatType(expr_ty);
                    const dst_s = try self.formatType(expected);
                    try self.report(self.arena.get(s.expr).span(), "Type '{s}' does not satisfy the expected type '{s}'", .{ src_s, dst_s });
                }
                return expr_ty;
            },
            .ts_non_null => |nn| {
                const t = try self.inferExpr(nn.expr, scope);
                return try self.stripNullish(t);
            },
            .await_expr => |aw| {
                _ = try self.inferExpr(aw.argument, scope);
                return .any;
            },
            .yield_expr => |ye| {
                if (ye.argument) |a| _ = try self.inferExpr(a, scope);
                return .any;
            },
            .spread_elem => |se| return try self.inferExpr(se.argument, scope),
            .tagged_template => |tt| {
                _ = try self.inferExpr(tt.tag, scope);
                _ = try self.inferExpr(tt.quasi, scope);
                return .any;
            },
            .jsx_element => |el| {
                // Only check uppercase component names (lowercase are intrinsic HTML tags)
                if (self.arena.get(el.opening.name).* == .jsx_name) {
                    const name = self.arena.get(el.opening.name).jsx_name.name;
                    if (name.len > 0 and name[0] >= 'A' and name[0] <= 'Z') {
                        if (scope.lookup(name) == null and !isGlobal(name)) {
                            try self.report(self.arena.get(el.opening.name).jsx_name.span, "Cannot find name '{s}'", .{name});
                        }
                    }
                }
                for (el.opening.attrs) |attr| {
                    switch (attr) {
                        .named => |n| if (n.value) |v| {
                            _ = try self.inferExpr(v, scope);
                        },
                        .spread => |s| _ = try self.inferExpr(s, scope),
                    }
                }
                for (el.children) |ch| _ = try self.inferExpr(ch, scope);
                return .object;
            },
            .jsx_fragment => |f| {
                for (f.children) |ch| _ = try self.inferExpr(ch, scope);
                return .object;
            },
            .jsx_expr_container => |c| {
                if (c.expr) |e| _ = try self.inferExpr(e, scope);
                return .any;
            },
            else => .any,
        };
    }

    fn identName(self: *const Checker, id: NodeId) ?[]const u8 {
        return switch (self.arena.get(id).*) {
            .ident => |x| x.name,
            else => null,
        };
    }

    fn propKeyName(self: *const Checker, id: NodeId) ?[]const u8 {
        return switch (self.arena.get(id).*) {
            .ident => |x| x.name,
            .str_lit => |s| s.value,
            .num_lit => |n| n.raw,
            else => null,
        };
    }

    fn spanSlice(self: *const Checker, sp: Span) []const u8 {
        const start = @min(@as(usize, sp.start), self.source.len);
        const end = @min(@as(usize, sp.end), self.source.len);
        if (end <= start) return "";
        return self.source[start..end];
    }

    const TypeGuard = struct {
        name: []const u8,
        typeof_tag: []const u8,
        is_eq: bool,
    };

    fn checkBlockBody(self: *Checker, body: []const NodeId, scope: *Scope) anyerror!void {
        for (body) |s| {
            try self.checkStmt(s, scope);
            if (self.arena.get(s).* == .if_stmt) {
                const is = self.arena.get(s).if_stmt;
                if (is.alternate == null and self.alwaysTerminates(is.consequent)) {
                    var false_guards = std.ArrayListUnmanaged(TypeGuard).empty;
                    self.collectGuards(is.cond, false, &false_guards);
                    for (false_guards.items) |g| {
                        if (scope.lookup(g.name)) |existing| {
                            const narrowed = try self.narrowByTypeof(existing.ty, g.typeof_tag, g.is_eq);
                            try scope.bindings.put(self.alloc, g.name, .{
                                .kind = existing.kind,
                                .ty = narrowed,
                                .span = existing.span,
                            });
                        }
                    }
                }
            }
        }
    }

    fn alwaysTerminates(self: *const Checker, stmt_id: NodeId) bool {
        return switch (self.arena.get(stmt_id).*) {
            .return_stmt, .throw_stmt => true,
            .block => |b| blk: {
                if (b.body.len == 0) break :blk false;
                break :blk self.alwaysTerminates(b.body[b.body.len - 1]);
            },
            else => false,
        };
    }

    fn collectGuards(self: *Checker, expr_id: NodeId, want_true: bool, out: *std.ArrayListUnmanaged(TypeGuard)) void {
        switch (self.arena.get(expr_id).*) {
            .unary_expr => |ue| {
                if (ue.op == .bang) self.collectGuards(ue.argument, !want_true, out);
            },
            .binary_expr => |be| {
                if (be.op == .amp2 and want_true) {
                    self.collectGuards(be.left, true, out);
                    self.collectGuards(be.right, true, out);
                    return;
                }
                if (be.op == .pipe2 and !want_true) {
                    self.collectGuards(be.left, false, out);
                    self.collectGuards(be.right, false, out);
                    return;
                }
                const is_eq_op: ?bool = switch (be.op) {
                    .eq2, .eq3 => true,
                    .neq, .neq2 => false,
                    else => null,
                };
                if (is_eq_op) |eq_val| {
                    const effective_eq = if (want_true) eq_val else !eq_val;
                    if (self.matchTypeofComparison(be.left, be.right)) |m| {
                        out.append(self.alloc, .{
                            .name = m.name,
                            .typeof_tag = m.tag,
                            .is_eq = effective_eq,
                        }) catch {};
                    } else if (self.matchTypeofComparison(be.right, be.left)) |m| {
                        out.append(self.alloc, .{
                            .name = m.name,
                            .typeof_tag = m.tag,
                            .is_eq = effective_eq,
                        }) catch {};
                    }
                }
            },
            else => {},
        }
    }

    fn matchTypeofComparison(self: *const Checker, lhs: NodeId, rhs: NodeId) ?struct { name: []const u8, tag: []const u8 } {
        const lnode = self.arena.get(lhs).*;
        const rnode = self.arena.get(rhs).*;
        if (lnode != .unary_expr or lnode.unary_expr.op != .typeof) return null;
        if (rnode != .str_lit) return null;
        const arg_name = self.identName(lnode.unary_expr.argument) orelse return null;
        return .{ .name = arg_name, .tag = rnode.str_lit.value };
    }

    fn matchesTypeof(ty: Type, tag: []const u8) bool {
        if (std.mem.eql(u8, tag, "string")) return ty == .string;
        if (std.mem.eql(u8, tag, "number")) return ty == .number;
        if (std.mem.eql(u8, tag, "boolean")) return ty == .boolean;
        if (std.mem.eql(u8, tag, "bigint")) return ty == .bigint;
        if (std.mem.eql(u8, tag, "symbol")) return ty == .symbol;
        if (std.mem.eql(u8, tag, "undefined")) return ty == .undefined_t or ty == .void_t;
        if (std.mem.eql(u8, tag, "function")) return ty == .fn_t;
        if (std.mem.eql(u8, tag, "object")) return ty == .object or ty == .obj_shape or ty == .array or ty == .tuple or ty == .null_t;
        return true;
    }

    fn typeofTagToType(tag: []const u8) ?Type {
        if (std.mem.eql(u8, tag, "string")) return .string;
        if (std.mem.eql(u8, tag, "number")) return .number;
        if (std.mem.eql(u8, tag, "boolean")) return .boolean;
        if (std.mem.eql(u8, tag, "bigint")) return .bigint;
        if (std.mem.eql(u8, tag, "symbol")) return .symbol;
        if (std.mem.eql(u8, tag, "undefined")) return .undefined_t;
        return null;
    }

    fn narrowByTypeof(self: *Checker, ty: Type, tag: []const u8, is_eq: bool) !Type {
        if (ty == .union_t) {
            var out = std.ArrayListUnmanaged(Type).empty;
            for (ty.union_t) |m| {
                if (m == .any or m == .unknown) {
                    if (is_eq) {
                        if (typeofTagToType(tag)) |nt| {
                            try out.append(self.alloc, nt);
                        } else {
                            try out.append(self.alloc, m);
                        }
                    } else {
                        try out.append(self.alloc, m);
                    }
                    continue;
                }
                const matches = matchesTypeof(m, tag);
                if (matches == is_eq) {
                    try out.append(self.alloc, m);
                }
            }
            if (out.items.len == 0) return .never;
            if (out.items.len == 1) return out.items[0];
            return .{ .union_t = try out.toOwnedSlice(self.alloc) };
        }
        if (ty == .any or ty == .unknown) {
            if (is_eq) {
                if (typeofTagToType(tag)) |nt| return nt;
            }
            return ty;
        }
        const matches = matchesTypeof(ty, tag);
        if (matches == is_eq) return ty;
        return .never;
    }

    fn narrowScope(self: *Checker, parent: *Scope, cond_id: NodeId, want_true: bool) !Scope {
        var child = Scope{ .parent = parent };
        var guards = std.ArrayListUnmanaged(TypeGuard).empty;
        self.collectGuards(cond_id, want_true, &guards);
        for (guards.items) |g| {
            const existing = child.lookup(g.name) orelse continue;
            const narrowed = try self.narrowByTypeof(existing.ty, g.typeof_tag, g.is_eq);
            try child.bindings.put(self.alloc, g.name, .{
                .kind = existing.kind,
                .ty = narrowed,
                .span = existing.span,
            });
        }
        return child;
    }

    fn rawDeclName(self: *const Checker, kind: ast.RawDeclKind, sp: Span) ?[]const u8 {
        const text = self.spanSlice(sp);
        if (text.len == 0) return null;
        var lx = lexer.Lexer.init(text);
        var tok = lx.next();
        while (tok.kind == .kw_export or tok.kind == .kw_default or tok.kind == .kw_declare) {
            tok = lx.next();
        }
        const expected_kw: lexer.token.TokenKind = switch (kind) {
            .interface => .kw_interface,
            .type_alias => .kw_type,
        };
        if (tok.kind != expected_kw) return null;
        tok = lx.next();
        if (tok.kind != .ident) return null;
        return text[tok.span.start..tok.span.end];
    }

    fn parseRawDecl(self: *Checker, kind: ast.RawDeclKind, sp: Span, scope: *Scope) !void {
        const text = self.spanSlice(sp);
        if (text.len == 0) return;
        var lx = lexer.Lexer.init(text);
        var tok = lx.next();
        // Skip optional `export` / `default` / `declare`
        while (tok.kind == .kw_export or tok.kind == .kw_default or tok.kind == .kw_declare) {
            tok = lx.next();
        }
        switch (kind) {
            .interface => {
                if (tok.kind != .kw_interface) return;
                tok = lx.next();
                if (tok.kind != .ident) return;
                const name = text[tok.span.start..tok.span.end];
                // Skip type params / extends until `{`
                while (tok.kind != .eof and tok.kind != .lbrace) tok = lx.next();
                if (tok.kind != .lbrace) return;
                const body_start = tok.span.start;
                const body_end = text.len;
                if (try self.parseObjectTypeText(text[body_start..body_end], name, scope)) |shape| {
                    try scope.types.put(self.alloc, name, .{ .obj_shape = shape });
                }
            },
            .type_alias => {
                if (tok.kind != .kw_type) return;
                tok = lx.next();
                if (tok.kind != .ident) return;
                const name = text[tok.span.start..tok.span.end];
                // Skip type params (respecting angle bracket nesting) until top-level `=`
                var angle_depth: u32 = 0;
                while (tok.kind != .eof) {
                    if (tok.kind == .lt) {
                        angle_depth += 1;
                    } else if (tok.kind == .gt) {
                        if (angle_depth > 0) angle_depth -= 1;
                    } else if (tok.kind == .gt2) {
                        angle_depth -|= 2;
                    } else if (tok.kind == .gt3) {
                        angle_depth -|= 3;
                    } else if (tok.kind == .eq and angle_depth == 0) {
                        break;
                    }
                    tok = lx.next();
                }
                if (tok.kind != .eq) return;
                const eq_end = tok.span.end;
                if (eq_end >= text.len) return;
                const ty = try self.parseTypeText(text[eq_end..], scope);
                try scope.types.put(self.alloc, name, ty);
            },
        }
    }

    fn parseTypeText(self: *Checker, text: []const u8, scope: *Scope) anyerror!Type {
        var lx = lexer.Lexer.init(text);
        return try self.parseUnionTypeLex(&lx, text, scope);
    }

    fn parseUnionTypeLex(self: *Checker, lx: *lexer.Lexer, text: []const u8, scope: *Scope) anyerror!Type {
        if (self.type_depth >= MAX_TYPE_DEPTH) return .any;
        self.type_depth += 1;
        defer self.type_depth -= 1;
        var members = std.ArrayListUnmanaged(Type).empty;
        while (true) {
            var tok = lx.next();
            if (tok.kind == .pipe) tok = lx.next();
            if (tok.kind == .eof or tok.kind == .semicolon or tok.kind == .rbrace or tok.kind == .comma or tok.kind == .rparen) break;
            const part = try self.parsePrimaryTypeLex(tok, lx, text, scope);
            try members.append(self.alloc, part);
            const next_tok = lx.peek();
            if (next_tok.kind == .pipe) {
                _ = lx.next();
                continue;
            }
            break;
        }
        if (members.items.len == 0) return .any;
        if (members.items.len == 1) return members.items[0];
        return .{ .union_t = try members.toOwnedSlice(self.alloc) };
    }

    fn parsePrimaryTypeLex(self: *Checker, first: lexer.token.Token, lx: *lexer.Lexer, text: []const u8, scope: *Scope) anyerror!Type {
        var base: Type = switch (first.kind) {
            .kw_new => blk: {
                // Constructor type: `new (...args: any[]) => T`
                var paren_depth: u32 = 0;
                var angle_depth: u32 = 0;
                var bracket_depth: u32 = 0;
                var brace_depth: u32 = 0;
                while (true) {
                    const p = lx.peek();
                    if (p.kind == .eof) break;
                    if (paren_depth == 0 and angle_depth == 0 and bracket_depth == 0 and brace_depth == 0 and
                        (p.kind == .pipe or p.kind == .semicolon or p.kind == .comma or p.kind == .rbrace or p.kind == .rparen or p.kind == .rbracket))
                    {
                        break;
                    }
                    const t = lx.next();
                    switch (t.kind) {
                        .lparen => paren_depth += 1,
                        .rparen => if (paren_depth > 0) {
                            paren_depth -= 1;
                        },
                        .lt => angle_depth += 1,
                        .gt => if (angle_depth > 0) {
                            angle_depth -= 1;
                        },
                        .lbracket => bracket_depth += 1,
                        .rbracket => if (bracket_depth > 0) {
                            bracket_depth -= 1;
                        },
                        .lbrace => brace_depth += 1,
                        .rbrace => if (brace_depth > 0) {
                            brace_depth -= 1;
                        },
                        else => {},
                    }
                }
                const sig = try self.alloc.create(FnSig);
                sig.* = .{ .params = &.{}, .ret = .any, .min_args = 0 };
                break :blk .{ .fn_t = sig };
            },
            .kw_void => .void_t,
            .kw_null => .null_t,
            .string => .string,
            .number => .number,
            .kw_true, .kw_false => .boolean,
            .lbrace => blk: {
                const start = first.span.start;
                var depth: u32 = 1;
                var end: usize = first.span.end;
                while (depth > 0) {
                    const t = lx.next();
                    if (t.kind == .eof) break;
                    if (t.kind == .lbrace) depth += 1;
                    if (t.kind == .rbrace) depth -= 1;
                    end = t.span.end;
                }
                if (try self.parseObjectTypeText(text[start..end], null, scope)) |shape| {
                    break :blk .{ .obj_shape = shape };
                }
                break :blk .object;
            },
            .lbracket => blk: {
                var items = std.ArrayListUnmanaged(Type).empty;
                while (true) {
                    const p = lx.peek();
                    if (p.kind == .eof or p.kind == .rbracket) {
                        _ = lx.next();
                        break;
                    }
                    if (p.kind == .comma) {
                        _ = lx.next();
                        continue;
                    }
                    try items.append(self.alloc, try self.parseUnionTypeLex(lx, text, scope));
                }
                break :blk .{ .tuple = try items.toOwnedSlice(self.alloc) };
            },
            .lparen => blk: {
                const inner = try self.parseUnionTypeLex(lx, text, scope);
                if (lx.peek().kind == .rparen) _ = lx.next();
                break :blk inner;
            },
            .ident => blk: {
                const name = text[first.span.start..first.span.end];
                if (std.mem.eql(u8, name, "string")) break :blk .string;
                if (std.mem.eql(u8, name, "number")) break :blk .number;
                if (std.mem.eql(u8, name, "boolean")) break :blk .boolean;
                if (std.mem.eql(u8, name, "bigint")) break :blk .bigint;
                if (std.mem.eql(u8, name, "symbol")) break :blk .symbol;
                if (std.mem.eql(u8, name, "void")) break :blk .void_t;
                if (std.mem.eql(u8, name, "null")) break :blk .null_t;
                if (std.mem.eql(u8, name, "undefined")) break :blk .undefined_t;
                if (std.mem.eql(u8, name, "any")) break :blk .any;
                if (std.mem.eql(u8, name, "unknown")) break :blk .unknown;
                if (std.mem.eql(u8, name, "never")) break :blk .never;
                if (std.mem.eql(u8, name, "object")) break :blk .object;
                if (std.mem.eql(u8, name, "Array") or std.mem.eql(u8, name, "ReadonlyArray")) {
                    if (lx.peek().kind == .lt) {
                        _ = lx.next();
                        const elem = try self.parseUnionTypeLex(lx, text, scope);
                        if (lx.peek().kind == .gt) _ = lx.next();
                        break :blk .{ .array = try self.boxType(elem) };
                    }
                    break :blk .{ .array = try self.boxType(.any) };
                }
                if (scope.lookupType(name)) |t| break :blk t;
                break :blk .any;
            },
            else => .any,
        };

        // Trailing array suffixes: T[]
        while (lx.peek().kind == .lbracket) {
            const save = lx.*;
            _ = lx.next();
            if (lx.peek().kind == .rbracket) {
                _ = lx.next();
                // Boxed first: the assignment writes the new tag before it evaluates its payload.
                const elem = try self.boxType(base);
                base = .{ .array = elem };
            } else {
                lx.* = save;
                break;
            }
        }
        return base;
    }

    fn parseObjectTypeText(self: *Checker, text: []const u8, name: ?[]const u8, scope: *Scope) anyerror!?*const ObjShape {
        var lx = lexer.Lexer.init(text);
        const open = lx.next();
        if (open.kind != .lbrace) return null;

        var fields = std.ArrayListUnmanaged(FieldSig).empty;
        while (true) {
            var tok = lx.next();
            while (tok.kind == .semicolon or tok.kind == .comma) tok = lx.next();
            if (tok.kind == .eof or tok.kind == .rbrace) break;
            // Skip `readonly` modifier
            var readonly = false;
            if (tok.kind == .ident and std.mem.eql(u8, text[tok.span.start..tok.span.end], "readonly")) {
                readonly = true;
                tok = lx.next();
            }
            if (tok.kind != .ident and tok.kind != .string) {
                while (tok.kind != .eof and tok.kind != .semicolon and tok.kind != .rbrace) tok = lx.next();
                if (tok.kind == .rbrace or tok.kind == .eof) break;
                continue;
            }
            const field_name = if (tok.kind == .string)
                std.mem.trim(u8, text[tok.span.start..tok.span.end], "\"'`")
            else
                text[tok.span.start..tok.span.end];
            var optional = false;
            if (lx.peek().kind == .question) {
                optional = true;
                _ = lx.next();
            }
            if (lx.peek().kind == .colon) {
                _ = lx.next();
                const fty = try self.parseUnionTypeLex(&lx, text, scope);
                try fields.append(self.alloc, .{
                    .name = field_name,
                    .ty = fty,
                    .optional = optional,
                    .readonly = readonly,
                });
            } else {
                // Skip method signatures or unknown member forms
                var depth: u32 = 0;
                while (true) {
                    const t = lx.next();
                    if (t.kind == .eof) break;
                    if (t.kind == .lparen or t.kind == .lbrace) depth += 1;
                    if (t.kind == .rparen) {
                        if (depth > 0) depth -= 1;
                    } else if (t.kind == .rbrace) {
                        if (depth == 0) break;
                        depth -= 1;
                    } else if (depth == 0 and (t.kind == .semicolon or t.kind == .comma)) {
                        break;
                    }
                }
            }
        }
        const shape = try self.alloc.create(ObjShape);
        shape.* = .{
            .name = name,
            .fields = try fields.toOwnedSlice(self.alloc),
        };
        return shape;
    }
};

fn id_span(arena: *const ast.Arena, id: NodeId) Span {
    return arena.get(id).span();
}

fn isRelativeSpecifier(spec: []const u8) bool {
    return std.mem.startsWith(u8, spec, "./") or std.mem.startsWith(u8, spec, "../");
}

const globals_map = std.StaticStringMap(void).initComptime(.{
    // JS language / keywords
    .{ "this", {} },
    .{ "super", {} },
    .{ "arguments", {} },
    .{ "undefined", {} },
    .{ "NaN", {} },
    .{ "Infinity", {} },
    .{ "globalThis", {} },
    // Standard ES built-ins
    .{ "Object", {} },
    .{ "Array", {} },
    .{ "String", {} },
    .{ "Number", {} },
    .{ "Boolean", {} },
    .{ "Symbol", {} },
    .{ "BigInt", {} },
    .{ "Function", {} },
    .{ "Math", {} },
    .{ "Date", {} },
    .{ "RegExp", {} },
    .{ "Error", {} },
    .{ "TypeError", {} },
    .{ "RangeError", {} },
    .{ "SyntaxError", {} },
    .{ "ReferenceError", {} },
    .{ "URIError", {} },
    .{ "EvalError", {} },
    .{ "AggregateError", {} },
    .{ "Promise", {} },
    .{ "Map", {} },
    .{ "Set", {} },
    .{ "WeakMap", {} },
    .{ "WeakSet", {} },
    .{ "WeakRef", {} },
    .{ "FinalizationRegistry", {} },
    .{ "Proxy", {} },
    .{ "Reflect", {} },
    .{ "JSON", {} },
    .{ "Intl", {} },
    .{ "ArrayBuffer", {} },
    .{ "SharedArrayBuffer", {} },
    .{ "DataView", {} },
    .{ "Int8Array", {} },
    .{ "Uint8Array", {} },
    .{ "Uint8ClampedArray", {} },
    .{ "Int16Array", {} },
    .{ "Uint16Array", {} },
    .{ "Int32Array", {} },
    .{ "Uint32Array", {} },
    .{ "Float32Array", {} },
    .{ "Float64Array", {} },
    .{ "BigInt64Array", {} },
    .{ "BigUint64Array", {} },
    .{ "isNaN", {} },
    .{ "isFinite", {} },
    .{ "parseInt", {} },
    .{ "parseFloat", {} },
    .{ "encodeURI", {} },
    .{ "decodeURI", {} },
    .{ "encodeURIComponent", {} },
    .{ "decodeURIComponent", {} },
    .{ "eval", {} },
    .{ "structuredClone", {} },
    .{ "queueMicrotask", {} },
    .{ "atob", {} },
    .{ "btoa", {} },
    // Node.js & Web common globals
    .{ "console", {} },
    .{ "process", {} },
    .{ "Buffer", {} },
    .{ "global", {} },
    .{ "require", {} },
    .{ "module", {} },
    .{ "exports", {} },
    .{ "__dirname", {} },
    .{ "__filename", {} },
    .{ "setTimeout", {} },
    .{ "clearTimeout", {} },
    .{ "setInterval", {} },
    .{ "clearInterval", {} },
    .{ "setImmediate", {} },
    .{ "clearImmediate", {} },
    .{ "URL", {} },
    .{ "URLSearchParams", {} },
    .{ "TextEncoder", {} },
    .{ "TextDecoder", {} },
    .{ "fetch", {} },
    .{ "Headers", {} },
    .{ "Request", {} },
    .{ "Response", {} },
    .{ "AbortController", {} },
    .{ "AbortSignal", {} },
    .{ "Event", {} },
    .{ "EventTarget", {} },
    .{ "CustomEvent", {} },
    .{ "crypto", {} },
    .{ "performance", {} },
    .{ "WebAssembly", {} },
    // DOM
    .{ "window", {} },
    .{ "document", {} },
    .{ "navigator", {} },
    .{ "location", {} },
    .{ "history", {} },
    .{ "localStorage", {} },
    .{ "sessionStorage", {} },
    .{ "HTMLElement", {} },
    .{ "Element", {} },
    .{ "Node", {} },
    .{ "MutationObserver", {} },
    .{ "IntersectionObserver", {} },
    .{ "ResizeObserver", {} },
    .{ "requestAnimationFrame", {} },
    .{ "cancelAnimationFrame", {} },
    // React
    .{ "React", {} },
});

fn isGlobal(name: []const u8) bool {
    return globals_map.has(name);
}

pub fn check(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    source: []const u8,
    filename: []const u8,
    io: ?std.Io,
    program_id: NodeId,
    diags: *DiagnosticList,
) !void {
    var checker = Checker.init(arena, alloc, source, filename, io, diags);
    try checker.checkProgram(program_id);
}
