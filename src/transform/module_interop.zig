const std = @import("std");

const ast = @import("ast");
const lexer = @import("lexer");
const parser = @import("parser");
const diagnostics = @import("diagnostics");
const json5 = @import("./json5.zig");

const Span = lexer.token.Span;
const NodeId = ast.NodeId;

pub const ImportInterop = enum { node, none, esm };

fn hasEsModuleFlag(code: []const u8) bool {
    if (std.mem.indexOf(u8, code, "Object.defineProperty(exports, \"__esModule\", { value: true })") != null) return true;
    if (std.mem.indexOf(u8, code, "exports.__esModule = true") != null) return true;
    return false;
}

// Returns true when Node ESM can statically resolve named exports from this CJS file.
// Packages using `exports.name = ...` or `module.exports.name = ...` are resolvable.
// Packages using only `module.exports = { ... }` are not — need interop.
fn hasNamedExports(code: []const u8) bool {
    var i: usize = 0;
    while (i < code.len) {
        // match "exports." but not "module.exports."
        if (std.mem.startsWith(u8, code[i..], "exports.")) {
            // ensure not preceded by "module."
            const preceded_by_module = i >= 7 and std.mem.eql(u8, code[i - 7 .. i], "module.");
            if (!preceded_by_module) return true;
        }
        // match "module.exports." (property assignment, not module.exports = )
        if (std.mem.startsWith(u8, code[i..], "module.exports.")) return true;
        // match "exports[" computed property key access (exports["key"] or exports[expr])
        if (std.mem.startsWith(u8, code[i..], "exports[")) return true;
        i += 1;
    }
    return false;
}

pub const CjsScanResult = struct {
    has_esmodule_flag: bool,
    has_named_exports: bool,
    has_require_calls: bool,
    has_esm_syntax: bool = false,
};

/// Heuristic ESM detection: top-level `export`/`import` statements.
/// CJS files only mention these inside strings, which at worst makes
/// us leave the import untouched (the safe outcome).
fn hasEsmSyntax(code: []const u8) bool {
    var i: usize = 0;
    while (i < code.len) {
        if (std.mem.startsWith(u8, code[i..], "export ") or
            std.mem.startsWith(u8, code[i..], "export{") or
            std.mem.startsWith(u8, code[i..], "export*") or
            std.mem.startsWith(u8, code[i..], "import ") or
            std.mem.startsWith(u8, code[i..], "import{") or
            std.mem.startsWith(u8, code[i..], "import*"))
        {
            return true;
        }
        i += 1;
    }
    return false;
}

/// Detects `require()` calls in CJS code that should be converted to `import()`.
fn hasRequireCalls(code: []const u8) bool {
    var i: usize = 0;
    while (i < code.len) {
        if (code[i] == 'r' and std.mem.startsWith(u8, code[i..], "require(")) return true;
        if (code[i] == 'R' and std.mem.startsWith(u8, code[i..], "require(")) return true;
        i += 1;
    }
    return false;
}

pub const CjsScanner = struct {
    alloc: std.mem.Allocator,
    cache: std.StringHashMap(CjsScanResult),

    pub fn init(alloc: std.mem.Allocator) CjsScanner {
        return .{
            .alloc = alloc,
            .cache = std.StringHashMap(CjsScanResult).init(alloc),
        };
    }

    pub fn deinit(self: *CjsScanner) void {
        var it = self.cache.iterator();
        while (it.next()) |entry| {
            self.alloc.free(entry.key_ptr.*);
        }
        self.cache.deinit();
    }

    pub fn scan(self: *CjsScanner, path: []const u8, io: std.Io) !CjsScanResult {
        if (self.cache.get(path)) |result| return result;

        const code = (try readTextFile(path, io, self.alloc)) orelse {
            return CjsScanResult{
                .has_esmodule_flag = false,
                .has_named_exports = false,
                .has_require_calls = false,
                .has_esm_syntax = std.mem.endsWith(u8, path, ".mjs"),
            };
        };
        defer self.alloc.free(code);

        const result = CjsScanResult{
            .has_esmodule_flag = hasEsModuleFlag(code),
            .has_named_exports = hasNamedExports(code),
            .has_require_calls = hasRequireCalls(code),
            .has_esm_syntax = std.mem.endsWith(u8, path, ".mjs") or hasEsmSyntax(code),
        };

        const path_dup = try self.alloc.dupe(u8, path);
        try self.cache.put(path_dup, result);
        return result;
    }
};

const IMPORT_DEFAULT_HELPER: []const u8 =
    "var __importDefault = function(mod) { return mod && mod.__esModule ? mod : { \"default\": mod }; };";

const IMPORT_STAR_HELPER: []const u8 =
    "var __createBinding = Object.create ? function(o, m, k, k2) { if (k2 === undefined) k2 = k; var desc = Object.getOwnPropertyDescriptor(m, k); if (!desc || (\"get\" in desc ? !m.__esModule : desc.writable || desc.configurable)) desc = { enumerable: true, get: function() { return m[k]; } }; Object.defineProperty(o, k2, desc); } : function(o, m, k, k2) { if (k2 === undefined) k2 = k; o[k2] = m[k]; };\nvar __setModuleDefault = Object.create ? function(o, v) { Object.defineProperty(o, \"default\", { enumerable: true, value: v }); } : function(o, v) { o[\"default\"] = v; };\nvar __importStar = function(mod) { if (mod && mod.__esModule) return mod; var result = {}; if (mod != null) for (var k in mod) if (k !== \"default\" && Object.prototype.hasOwnProperty.call(mod, k)) __createBinding(result, mod, k); __setModuleDefault(result, mod); return result; };";

pub fn ensureUseStrict(arena: *ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) !void {
    if (hasUseStrict(arena, program_id)) return;

    const old_body = arena.getMut(program_id).program.body;
    var new_body = std.ArrayListUnmanaged(NodeId).empty;
    try new_body.append(alloc, try buildUseStrictStmt(arena));
    for (old_body) |stmt_id| {
        try new_body.append(alloc, stmt_id);
    }
    arena.getMut(program_id).program.body = try new_body.toOwnedSlice(alloc);
}

pub fn transformEsmInterop(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    io: std.Io,
    src_file: []const u8,
    mode: ImportInterop,
    program_id: NodeId,
) !void {
    if (src_file.len == 0) return;

    var scanner = CjsScanner.init(alloc);
    defer scanner.deinit();

    const original_body = arena.get(program_id).program.body;
    var new_body = std.ArrayListUnmanaged(NodeId).empty;
    var needs_node_interop_helpers = false;
    var needs_star_helper = false;

    for (original_body) |stmt_id| {
        const node = arena.get(stmt_id);
        switch (node.*) {
            .import_decl => |imp| {
                const rewritten = try rewriteEsmInteropImport(arena, alloc, io, src_file, stmt_id, imp, mode, &scanner);
                if (rewritten) |stmts| {
                    if (try importUsesNodeInterop(arena, io, src_file, imp, mode, alloc, &scanner)) needs_node_interop_helpers = true;
                    for (imp.specifiers) |spec| {
                        if (spec.kind == .namespace) {
                            needs_node_interop_helpers = true;
                            needs_star_helper = true;
                        }
                    }
                    try new_body.appendSlice(alloc, stmts);
                } else {
                    try new_body.append(alloc, stmt_id);
                }
            },
            .export_decl => |exp| {
                const rewritten = try rewriteEsmInteropExport(arena, alloc, io, src_file, exp, mode, &scanner);
                if (rewritten) |stmts| {
                    if (try exportUsesNodeInterop(arena, io, src_file, exp, mode, alloc, &scanner)) needs_node_interop_helpers = true;
                    try new_body.appendSlice(alloc, stmts);
                } else {
                    try new_body.append(alloc, stmt_id);
                }
            },
            else => try new_body.append(alloc, stmt_id),
        }
    }

    if (needs_node_interop_helpers) {
        const zs = Span{ .start = 0, .end = 0, .line = 1, .col = 1 };
        var final_body = std.ArrayListUnmanaged(NodeId).empty;
        try final_body.appendSlice(alloc, try buildNodeInteropHelpers(arena, alloc, zs, needs_star_helper));
        try final_body.appendSlice(alloc, new_body.items);
        arena.getMut(program_id).program.body = try final_body.toOwnedSlice(alloc);
        return;
    }

    arena.getMut(program_id).program.body = try new_body.toOwnedSlice(alloc);
}

fn hasUseStrict(arena: *ast.Arena, program_id: NodeId) bool {
    const body = arena.get(program_id).program.body;
    for (body) |stmt_id| {
        if (isCommentStmt(arena, stmt_id)) continue;
        return isUseStrictStmt(arena, stmt_id);
    }
    return false;
}

fn isUseStrictStmt(arena: *ast.Arena, stmt_id: NodeId) bool {
    const first = arena.get(stmt_id);
    return switch (first.*) {
        .expr_stmt => |stmt| switch (arena.get(stmt.expr).*) {
            .str_lit => |lit| std.mem.eql(u8, lit.value, "use strict"),
            else => false,
        },
        else => false,
    };
}

fn isCommentStmt(arena: *ast.Arena, stmt_id: NodeId) bool {
    return switch (arena.get(stmt_id).*) {
        .raw_js => |raw| std.mem.startsWith(u8, raw.code, "//") or std.mem.startsWith(u8, raw.code, "/*"),
        else => false,
    };
}

fn buildUseStrictStmt(arena: *ast.Arena) !NodeId {
    const zs = Span{ .start = 0, .end = 0, .line = 1, .col = 1 };
    return arena.push(.{ .expr_stmt = .{
        .expr = try arena.push(.{ .str_lit = .{ .raw = "\"use strict\"", .value = "use strict", .span = zs } }),
        .span = zs,
    } });
}

fn buildEsModuleMark(arena: *ast.Arena, alloc: std.mem.Allocator, span: Span) !NodeId {
    const obj = try arena.push(.{ .ident = .{ .name = "Object", .span = span } });
    const def = try arena.push(.{ .ident = .{ .name = "defineProperty", .span = span } });
    const callee = try arena.push(.{ .member_expr = .{ .object = obj, .prop = def, .computed = false, .optional = false, .span = span } });
    const exports_arg = try arena.push(.{ .ident = .{ .name = "exports", .span = span } });
    const key_arg = try arena.push(.{ .str_lit = .{ .raw = "\"__esModule\"", .value = "__esModule", .span = span } });
    const val_key = try arena.push(.{ .ident = .{ .name = "value", .span = span } });
    const val_val = try arena.push(.{ .bool_lit = .{ .value = true, .span = span } });
    const opts_arg = try arena.push(.{ .object_expr = .{
        .props = try alloc.dupe(ast.ObjectProp, &.{.{ .kv = .{ .key = val_key, .value = val_val, .computed = false, .span = span } }}),
        .span = span,
    } });
    var args = try alloc.alloc(ast.Argument, 3);
    args[0] = .{ .expr = exports_arg, .spread = false };
    args[1] = .{ .expr = key_arg, .spread = false };
    args[2] = .{ .expr = opts_arg, .spread = false };
    const call = try arena.push(.{ .call_expr = .{ .callee = callee, .type_args = &.{}, .args = args, .optional = false, .span = span } });
    return arena.push(.{ .expr_stmt = .{ .expr = call, .span = span } });
}

fn rewriteEsmInteropImport(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    io: std.Io,
    src_file: []const u8,
    stmt_id: NodeId,
    imp: ast.ImportDecl,
    mode: ImportInterop,
    scanner: *CjsScanner,
) !?[]NodeId {
    _ = stmt_id;
    if (imp.is_type_only) return null;
    if (imp.specifiers.len == 0) return null;

    const source_val = arena.get(imp.source).str_lit.value;
    if (!isBarePackageSpecifier(source_val)) return null;
    const resolved_mode = try resolveImportInterop(source_val, io, src_file, mode, alloc, scanner);
    if (resolved_mode == .esm) return null;

    var has_named = false;
    var has_namespace = false;
    var default_local: ?NodeId = null;
    for (imp.specifiers) |spec| {
        switch (spec.kind) {
            .default => default_local = spec.local,
            .namespace => has_namespace = true,
            .named => has_named = true,
        }
    }

    if (has_namespace) {
        // Namespace import of a CJS package: Node's ESM namespace has
        // `default` = module.exports always and only lexer-detected
        // named props, which breaks opaque packages and __esModule
        // packages. __importStar(require(...)) matches TS semantics
        // for both. Only when interop is active for this specifier
        // (node mode, or a detected CJS package).
        if (resolved_mode == .node) return rewriteNodeInteropNamespaceImport(arena, alloc, imp);
        if (try scanHasEsModuleFlag(source_val, io, src_file, alloc, scanner)) {
            return rewriteNodeInteropNamespaceImport(arena, alloc, imp);
        }
        return null;
    }

    if (!has_named) return null;

    if (resolved_mode == .node) return rewriteNodeInteropImport(arena, alloc, imp);

    // package has real named exports — leave import as-is
    if (default_local == null) return null;

    const base_local = default_local.?;

    // __esModule packages: TS default-import semantics unwrap
    // `exports.default`; Node's ESM default binding is the whole
    // module.exports. Import into a temp and unwrap via a conditional
    // so the user binding gets TS semantics.
    const unwrap = try scanHasEsModuleFlag(source_val, io, src_file, alloc, scanner);
    const whole_local = if (unwrap) try makeInteropLocal(arena, alloc, source_val, imp.span) else base_local;

    var import_specs = try alloc.alloc(ast.ImportSpecifier, 1);
    import_specs[0] = .{
        .kind = .default,
        .local = whole_local,
        .imported = null,
        .is_type_only = false,
        .span = arena.get(whole_local).span(),
    };

    var stmts = std.ArrayListUnmanaged(NodeId).empty;
    try stmts.append(alloc, try arena.push(.{ .import_decl = .{
        .specifiers = import_specs,
        .source = imp.source,
        .is_type_only = false,
        .attributes = &.{},
        .span = imp.span,
    } }));

    if (unwrap) {
        try stmts.append(alloc, try buildConst(arena, alloc, base_local, try buildEsModuleDefaultUnwrap(arena, whole_local, imp.span), imp.span));
    }

    for (imp.specifiers) |spec| {
        if (spec.kind != .named) continue;

        const imported_name = if (spec.imported) |im| arena.get(im).ident.name else arena.get(spec.local).ident.name;
        const init = if (std.mem.eql(u8, imported_name, "default"))
            (if (unwrap) try buildEsModuleDefaultUnwrap(arena, whole_local, spec.span) else whole_local)
        else
            try arena.push(.{ .member_expr = .{
                .object = whole_local,
                .prop = try arena.push(.{ .ident = .{ .name = imported_name, .span = spec.span } }),
                .computed = false,
                .optional = false,
                .span = spec.span,
            } });

        try stmts.append(alloc, try buildConst(arena, alloc, spec.local, init, spec.span));
    }

    const owned = try stmts.toOwnedSlice(alloc);
    return owned;
}

fn rewriteEsmInteropExport(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    io: std.Io,
    src_file: []const u8,
    exp: ast.ExportDecl,
    mode: ImportInterop,
    scanner: *CjsScanner,
) !?[]NodeId {
    switch (exp.kind) {
        .named => |named| {
            const source = named.source orelse return null;
            if (named.is_type_only or named.specifiers.len == 0) return null;

            const source_val = arena.get(source).str_lit.value;
            if (!try shouldRewriteExportSourceForNodeInterop(source_val, io, src_file, mode, alloc, scanner)) return null;
            return rewriteNodeInteropExport(arena, alloc, io, src_file, exp);
        },
        .all => |all| {
            const source_val = arena.get(all.source).str_lit.value;
            if (!try shouldRewriteExportSourceForNodeInterop(source_val, io, src_file, mode, alloc, scanner)) return null;
            return rewriteNodeInteropExport(arena, alloc, io, src_file, exp);
        },
        else => return null,
    }
}

fn shouldRewriteExportSourceForNodeInterop(
    source_val: []const u8,
    io: std.Io,
    src_file: []const u8,
    mode: ImportInterop,
    alloc: std.mem.Allocator,
    scanner: *CjsScanner,
) !bool {
    if (!isBarePackageSpecifier(source_val)) return false;
    return try resolveImportInterop(source_val, io, src_file, mode, alloc, scanner) == .node;
}

fn scanHasEsModuleFlag(specifier: []const u8, io: std.Io, src_file: []const u8, alloc: std.mem.Allocator, scanner: *CjsScanner) !bool {
    const module_path = try resolvePackageEntryPath(specifier, io, src_file, alloc) orelse return false;
    defer alloc.free(module_path);
    return (try scanner.scan(module_path, io)).has_esmodule_flag;
}

/// `whole && whole.__esModule ? whole.default : whole` — the
/// __importDefault unwrap inline (no helper needed).
fn buildEsModuleDefaultUnwrap(arena: *ast.Arena, whole: NodeId, span: Span) !NodeId {
    const esm_prop = try arena.push(.{ .ident = .{ .name = "__esModule", .span = span } });
    const esm_member = try arena.push(.{ .member_expr = .{ .object = whole, .prop = esm_prop, .computed = false, .optional = false, .span = span } });
    const cond = try arena.push(.{ .binary_expr = .{ .op = .amp2, .left = whole, .right = esm_member, .span = span } });
    const def_prop = try arena.push(.{ .ident = .{ .name = "default", .span = span } });
    const def_member = try arena.push(.{ .member_expr = .{ .object = whole, .prop = def_prop, .computed = false, .optional = false, .span = span } });
    return arena.push(.{ .cond_expr = .{ .cond = cond, .consequent = def_member, .alternate = whole, .span = span } });
}

fn rewriteNodeInteropNamespaceImport(arena: *ast.Arena, alloc: std.mem.Allocator, imp: ast.ImportDecl) !?[]NodeId {
    var local: ?NodeId = null;
    for (imp.specifiers) |spec| {
        if (spec.kind != .namespace) return null;
        local = spec.local;
    }
    const ns_local = local orelse return null;

    const require_ident = try makeNodeRequireIdent(arena, imp.span);
    const require_call = try buildNamedRequireCall(arena, alloc, require_ident, imp.source, imp.span);
    const star_ident = try arena.push(.{ .ident = .{ .name = "__importStar", .span = imp.span } });
    var args = try alloc.alloc(ast.Argument, 1);
    args[0] = .{ .expr = require_call, .spread = false };
    const star_call = try arena.push(.{ .call_expr = .{ .callee = star_ident, .type_args = &.{}, .args = args, .optional = false, .span = imp.span } });

    var stmts = std.ArrayListUnmanaged(NodeId).empty;
    try stmts.append(alloc, try buildConst(arena, alloc, ns_local, star_call, imp.span));
    const owned = try stmts.toOwnedSlice(alloc);
    return owned;
}

fn rewriteNodeInteropImport(arena: *ast.Arena, alloc: std.mem.Allocator, imp: ast.ImportDecl) !?[]NodeId {
    var stmts = std.ArrayListUnmanaged(NodeId).empty;
    const require_ident = try makeNodeRequireIdent(arena, imp.span);
    const require_call = try buildNamedRequireCall(arena, alloc, require_ident, imp.source, imp.span);

    var default_local: ?NodeId = null;
    var named_specs = std.ArrayListUnmanaged(ast.ImportSpecifier).empty;
    defer named_specs.deinit(alloc);

    for (imp.specifiers) |spec| {
        switch (spec.kind) {
            .default => default_local = spec.local,
            .named => try named_specs.append(alloc, spec),
            .namespace => return null,
        }
    }

    if (default_local) |local| {
        try stmts.append(alloc, try buildConst(arena, alloc, local, require_call, imp.span));
    }

    if (named_specs.items.len > 0) {
        const named_init = if (default_local) |local| local else require_call;
        const pattern = try buildObjectPatternFromImportSpecifiers(arena, alloc, named_specs.items, imp.span);
        try stmts.append(alloc, try buildConst(arena, alloc, pattern, named_init, imp.span));
    }

    const owned = try stmts.toOwnedSlice(alloc);
    return owned;
}

fn rewriteNodeInteropExport(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    io: std.Io,
    src_file: []const u8,
    exp: ast.ExportDecl,
) !?[]NodeId {
    switch (exp.kind) {
        .named => |named| {
            const source = named.source orelse return null;
            if (named.is_type_only or named.specifiers.len == 0) return null;

            const source_val = arena.get(source).str_lit.value;
            if (!isBarePackageSpecifier(source_val)) return null;

            var stmts = std.ArrayListUnmanaged(NodeId).empty;
            const require_ident = try makeNodeRequireIdent(arena, exp.span);
            const require_call = try buildNamedRequireCall(arena, alloc, require_ident, source, exp.span);

            var default_local: ?NodeId = null;
            var pattern_specs = std.ArrayListUnmanaged(ast.ExportSpecifier).empty;
            defer pattern_specs.deinit(alloc);
            var out_specs = std.ArrayListUnmanaged(ast.ExportSpecifier).empty;
            defer out_specs.deinit(alloc);

            for (named.specifiers) |spec| {
                const local_name = arena.get(spec.local).ident.name;
                if (std.mem.eql(u8, local_name, "default")) {
                    // `export { default as X }`: bind X (the exported name),
                    // never emit `const default = ...` (SyntaxError).
                    default_local = spec.exported;
                    try out_specs.append(alloc, .{
                        .local = spec.exported,
                        .exported = spec.exported,
                        .is_type_only = spec.is_type_only,
                        .span = spec.span,
                    });
                } else {
                    try pattern_specs.append(alloc, spec);
                    try out_specs.append(alloc, spec);
                }
            }

            if (default_local) |local| {
                try stmts.append(alloc, try buildConst(arena, alloc, local, require_call, exp.span));
            }

            if (pattern_specs.items.len > 0) {
                const pattern_init = if (default_local) |local| local else require_call;
                const pattern = try buildObjectPatternFromExportSpecifiers(arena, alloc, pattern_specs.items, exp.span);
                try stmts.append(alloc, try buildConst(arena, alloc, pattern, pattern_init, exp.span));
            }

            try stmts.append(alloc, try arena.push(.{ .export_decl = .{
                .kind = .{ .named = .{
                    .specifiers = try out_specs.toOwnedSlice(alloc),
                    .source = null,
                    .is_type_only = false,
                } },
                .span = exp.span,
            } }));

            const owned = try stmts.toOwnedSlice(alloc);
            return owned;
        },
        .all => |all| {
            const source_val = arena.get(all.source).str_lit.value;
            if (!isBarePackageSpecifier(source_val)) return null;

            if (all.exported) |exported| {
                const local = try arena.push(.{ .ident = .{ .name = arena.get(exported).ident.name, .span = exp.span } });
                const require_ident = try makeNodeRequireIdent(arena, exp.span);
                const require_call = try buildNamedRequireCall(arena, alloc, require_ident, all.source, exp.span);

                var stmts = std.ArrayListUnmanaged(NodeId).empty;
                try stmts.append(alloc, try buildConst(arena, alloc, local, require_call, exp.span));

                var specs = try alloc.alloc(ast.ExportSpecifier, 1);
                specs[0] = .{ .local = local, .exported = exported, .is_type_only = false, .span = exp.span };
                try stmts.append(alloc, try arena.push(.{ .export_decl = .{
                    .kind = .{ .named = .{
                        .specifiers = specs,
                        .source = null,
                        .is_type_only = false,
                    } },
                    .span = exp.span,
                } }));

                const owned = try stmts.toOwnedSlice(alloc);
                return owned;
            }

            // `export * from "opaque-cjs"`: ESM requires static export names.
            // Parse the resolved CJS entry to statically discover its exported
            // property names and emit `const { k: _pkg_k } = require("pkg"); export { _pkg_k as k };`.
            const entry_path = try resolvePackageEntryPath(source_val, io, src_file, alloc) orelse return null;
            defer alloc.free(entry_path);

            const names = try discoverCjsExportNames(entry_path, io, alloc, 0);
            defer {
                for (names) |n| alloc.free(n);
                alloc.free(names);
            }
            if (names.len == 0) return null;

            const mod_prefix = try makeGeneratedModuleName(source_val, alloc);
            const require_ident = try makeNodeRequireIdent(arena, exp.span);
            const require_call = try buildNamedRequireCall(arena, alloc, require_ident, all.source, exp.span);

            var pat_props = try alloc.alloc(ast.ObjectPatProp, names.len);
            var out_specs = try alloc.alloc(ast.ExportSpecifier, names.len);
            for (names, 0..) |name, i| {
                const name_dup = try alloc.dupe(u8, name);
                const local_name = try std.fmt.allocPrint(alloc, "_{s}_{s}", .{ mod_prefix, name_dup });
                const key_id = try arena.push(.{ .ident = .{ .name = name_dup, .span = exp.span } });
                const local_id = try arena.push(.{ .ident = .{ .name = local_name, .span = exp.span } });
                const exported_id = try arena.push(.{ .ident = .{ .name = name_dup, .span = exp.span } });
                pat_props[i] = .{ .assign = .{
                    .key = key_id,
                    .value = local_id,
                    .computed = false,
                    .span = exp.span,
                } };
                out_specs[i] = .{
                    .local = local_id,
                    .exported = exported_id,
                    .is_type_only = false,
                    .span = exp.span,
                };
            }

            const pattern = try arena.push(.{ .object_pat = .{ .props = pat_props, .rest = null, .span = exp.span } });
            var stmts = std.ArrayListUnmanaged(NodeId).empty;
            try stmts.append(alloc, try buildConst(arena, alloc, pattern, require_call, exp.span));
            try stmts.append(alloc, try arena.push(.{ .export_decl = .{
                .kind = .{ .named = .{
                    .specifiers = out_specs,
                    .source = null,
                    .is_type_only = false,
                } },
                .span = exp.span,
            } }));
            return try stmts.toOwnedSlice(alloc);
        },
        else => return null,
    }
}

fn buildNodeInteropHelpers(arena: *ast.Arena, alloc: std.mem.Allocator, span: Span, include_star_helper: bool) ![]NodeId {
    const create_require_imported = try arena.push(.{ .ident = .{ .name = "createRequire", .span = span } });
    const create_require_local = try arena.push(.{ .ident = .{ .name = "createRequire", .span = span } });
    const module_source = try arena.push(.{ .str_lit = .{ .raw = "\"node:module\"", .value = "node:module", .span = span } });

    var import_specs = try alloc.alloc(ast.ImportSpecifier, 1);
    import_specs[0] = .{
        .kind = .named,
        .local = create_require_local,
        .imported = create_require_imported,
        .is_type_only = false,
        .span = span,
    };

    const import_decl = try arena.push(.{ .import_decl = .{
        .specifiers = import_specs,
        .source = module_source,
        .is_type_only = false,
        .attributes = &.{},
        .span = span,
    } });

    // createRequire expects a filename/URL, not a directory: passing
    // import.meta.dirname makes relative requires resolve against the
    // parent of the output directory. import.meta.url is correct
    // (codegen prints a bare import_meta node without `.url`).
    const import_meta = try arena.push(.{ .import_meta = .{ .span = span } });
    const url_ident = try arena.push(.{ .ident = .{ .name = "url", .span = span } });
    const import_meta_url = try arena.push(.{ .member_expr = .{ .object = import_meta, .prop = url_ident, .computed = false, .optional = false, .span = span } });

    var args = try alloc.alloc(ast.Argument, 1);
    args[0] = .{ .expr = import_meta_url, .spread = false };
    const create_require_call = try arena.push(.{ .call_expr = .{ .callee = create_require_imported, .type_args = &.{}, .args = args, .optional = false, .span = span } });
    const require_ident = try makeNodeRequireIdent(arena, span);
    const require_decl = try buildConst(arena, alloc, require_ident, create_require_call, span);

    if (include_star_helper) {
        const star_helper = try arena.push(.{ .raw_js = .{ .code = IMPORT_STAR_HELPER, .span = span } });
        return alloc.dupe(NodeId, &.{ import_decl, require_decl, star_helper });
    }
    return alloc.dupe(NodeId, &.{ import_decl, require_decl });
}

fn makeNodeRequireIdent(arena: *ast.Arena, span: Span) !NodeId {
    return arena.push(.{ .ident = .{ .name = "require", .span = span } });
}

fn buildNamedRequireCall(arena: *ast.Arena, alloc: std.mem.Allocator, require_ident: NodeId, source: NodeId, span: Span) !NodeId {
    var args = try alloc.alloc(ast.Argument, 1);
    args[0] = .{ .expr = source, .spread = false };
    return arena.push(.{ .call_expr = .{ .callee = require_ident, .type_args = &.{}, .args = args, .optional = false, .span = span } });
}

fn buildObjectPatternFromImportSpecifiers(arena: *ast.Arena, alloc: std.mem.Allocator, specs: []const ast.ImportSpecifier, span: Span) !NodeId {
    var props = try alloc.alloc(ast.ObjectPatProp, specs.len);
    for (specs, 0..) |spec, i| {
        const local_name = arena.get(spec.local).ident.name;
        const key_name = if (spec.imported) |im| arena.get(im).ident.name else local_name;
        const key = try arena.push(.{ .ident = .{ .name = key_name, .span = spec.span } });
        props[i] = .{ .assign = .{
            .key = key,
            .value = if (std.mem.eql(u8, key_name, local_name)) null else spec.local,
            .computed = false,
            .span = spec.span,
        } };
    }
    return arena.push(.{ .object_pat = .{ .props = props, .rest = null, .span = span } });
}

fn buildObjectPatternFromExportSpecifiers(arena: *ast.Arena, alloc: std.mem.Allocator, specs: []const ast.ExportSpecifier, span: Span) !NodeId {
    var props = try alloc.alloc(ast.ObjectPatProp, specs.len);
    for (specs, 0..) |spec, i| {
        const key_name = arena.get(spec.local).ident.name;
        const key = try arena.push(.{ .ident = .{ .name = key_name, .span = spec.span } });
        props[i] = .{ .assign = .{ .key = key, .value = null, .computed = false, .span = spec.span } };
    }
    return arena.push(.{ .object_pat = .{ .props = props, .rest = null, .span = span } });
}

fn makeInteropLocal(arena: *ast.Arena, alloc: std.mem.Allocator, source_val: []const u8, span: Span) !NodeId {
    const name = try makeGeneratedModuleName(source_val, alloc);
    return arena.push(.{ .ident = .{ .name = name, .span = span } });
}

fn buildDefaultImportDecl(arena: *ast.Arena, alloc: std.mem.Allocator, local: NodeId, source: NodeId, span: Span) !NodeId {
    var specs = try alloc.alloc(ast.ImportSpecifier, 1);
    specs[0] = .{
        .kind = .default,
        .local = local,
        .imported = null,
        .is_type_only = false,
        .span = arena.get(local).span(),
    };
    return arena.push(.{ .import_decl = .{
        .specifiers = specs,
        .source = source,
        .is_type_only = false,
        .attributes = &.{},
        .span = span,
    } });
}

fn isBarePackageSpecifier(specifier: []const u8) bool {
    if (specifier.len == 0) return false;
    if (std.mem.startsWith(u8, specifier, "./") or std.mem.startsWith(u8, specifier, "../")) return false;
    if (std.mem.startsWith(u8, specifier, "/")) return false;
    if (std.mem.indexOf(u8, specifier, "://") != null) return false;
    if (std.mem.startsWith(u8, specifier, "node:")) return false;
    return true;
}

fn resolveImportInterop(specifier: []const u8, io: std.Io, src_file: []const u8, configured: ImportInterop, alloc: std.mem.Allocator, scanner: *CjsScanner) !ImportInterop {
    if (!isBarePackageSpecifier(specifier)) return configured;
    const module_path = try resolvePackageEntryPath(specifier, io, src_file, alloc) orelse return .none;
    defer alloc.free(module_path);
    const result = try scanner.scan(module_path, io);
    if (result.has_esm_syntax) return .esm;
    if (result.has_esmodule_flag or result.has_named_exports) return .none;
    return configured;
}

fn importUsesNodeInterop(
    arena: *ast.Arena,
    io: std.Io,
    src_file: []const u8,
    imp: ast.ImportDecl,
    configured: ImportInterop,
    alloc: std.mem.Allocator,
    scanner: *CjsScanner,
) !bool {
    if (imp.is_type_only or imp.specifiers.len == 0) return false;

    var has_named = false;
    var has_namespace = false;
    for (imp.specifiers) |spec| {
        switch (spec.kind) {
            .namespace => has_namespace = true,
            .named => has_named = true,
            else => {},
        }
    }

    if (!has_named or has_namespace) return false;
    return try resolveImportInterop(arena.get(imp.source).str_lit.value, io, src_file, configured, alloc, scanner) == .node;
}

fn exportUsesNodeInterop(
    arena: *ast.Arena,
    io: std.Io,
    src_file: []const u8,
    exp: ast.ExportDecl,
    configured: ImportInterop,
    alloc: std.mem.Allocator,
    scanner: *CjsScanner,
) !bool {
    const source = switch (exp.kind) {
        .named => |named| named.source orelse return false,
        .all => |all| all.source,
        else => return false,
    };

    return try resolveImportInterop(arena.get(source).str_lit.value, io, src_file, configured, alloc, scanner) == .node;
}

fn packageName(specifier: []const u8) []const u8 {
    if (specifier[0] == '@') {
        var slash_count: usize = 0;
        for (specifier, 0..) |c, i| {
            if (c != '/') continue;
            slash_count += 1;
            if (slash_count == 2) return specifier[0..i];
        }
        return specifier;
    }

    const slash = std.mem.indexOfScalar(u8, specifier, '/') orelse return specifier;
    return specifier[0..slash];
}

fn packageSubpath(specifier: []const u8, alloc: std.mem.Allocator) ![]const u8 {
    const pkg = packageName(specifier);
    if (specifier.len == pkg.len) return alloc.dupe(u8, ".");
    return std.fmt.allocPrint(alloc, ".{s}", .{specifier[pkg.len..]});
}

/// Resolve the "." entry of a package.json `exports` field (string
/// shorthand, direct string, or a conditions object). Returns alloc'd
/// path or null when no existing file matches.
fn resolveExportsDot(exports_value: std.json.Value, package_dir: []const u8, io: std.Io, alloc: std.mem.Allocator) !?[]u8 {
    const dot: ?[]const u8 = switch (exports_value) {
        .string => exports_value.string,
        .object => blk: {
            const entry = exports_value.object.get(".") orelse break :blk null;
            switch (entry) {
                .string => break :blk entry.string,
                .object => {
                    for ([_][]const u8{ "import", "default", "node", "require" }) |cond| {
                        if (entry.object.get(cond)) |cv| {
                            if (cv == .string) break :blk cv.string;
                        }
                    }
                    break :blk null;
                },
                else => break :blk null,
            }
        },
        else => null,
    };
    const target = dot orelse return null;
    const entry_path = try std.fs.path.join(alloc, &.{ package_dir, target });
    if (try pathExists(entry_path, io)) return entry_path;
    alloc.free(entry_path);
    return null;
}

fn resolvePackageEntryPath(specifier: []const u8, io: std.Io, src_file: []const u8, alloc: std.mem.Allocator) !?[]const u8 {
    const package_name = packageName(specifier);
    const subpath = try packageSubpath(specifier, alloc);
    defer alloc.free(subpath);
    const package_dir = try findPackageDir(src_file, io, package_name, alloc) orelse return null;
    defer alloc.free(package_dir);

    if (!std.mem.eql(u8, subpath, ".")) {
        const subpath_fs = subpath[2..];
        const exact_path = try std.fs.path.join(alloc, &.{ package_dir, subpath_fs });
        switch (try pathKind(exact_path, io)) {
            .file => return exact_path,
            .directory => {
                if (try resolveDirectoryEntryPath(exact_path, io, alloc)) |entry| {
                    alloc.free(exact_path);
                    return entry;
                }
            },
            .missing => {},
        }
        alloc.free(exact_path);

        if (std.fs.path.extension(subpath_fs).len == 0) {
            const js_path = try std.fmt.allocPrint(alloc, "{s}/{s}.js", .{ package_dir, subpath_fs });
            if (try pathKind(js_path, io) == .file) return js_path;
            alloc.free(js_path);
        }

        return null;
    }

    const package_json_path = try std.fs.path.join(alloc, &.{ package_dir, "package.json" });
    defer alloc.free(package_json_path);
    if (try readJsonFile(package_json_path, io, alloc)) |parsed| {
        defer parsed.deinit();
        if (parsed.value == .object) {
            // `exports` takes precedence over `main` in Node resolution;
            // without it, exports-only packages resolved to null here and
            // were misclassified by the interop scan below.
            if (parsed.value.object.get("exports")) |exports_value| {
                if (try resolveExportsDot(exports_value, package_dir, io, alloc)) |entry| return entry;
            }
            if (parsed.value.object.get("main")) |main_value| {
                if (main_value == .string) {
                    const main_path = try std.fs.path.join(alloc, &.{ package_dir, main_value.string });
                    if (try pathExists(main_path, io)) return main_path;
                    alloc.free(main_path);
                }
            }
        }
    }

    const index_js_path = try std.fs.path.join(alloc, &.{ package_dir, "index.js" });
    if (try pathExists(index_js_path, io)) return index_js_path;
    alloc.free(index_js_path);
    return null;
}

fn findPackageDir(src_file: []const u8, io: std.Io, package_name: []const u8, alloc: std.mem.Allocator) !?[]const u8 {
    var current_dir = try alloc.dupe(u8, std.fs.path.dirname(src_file) orelse ".");
    defer alloc.free(current_dir);
    while (true) {
        const candidate = try std.fs.path.join(alloc, &.{ current_dir, "node_modules", package_name });
        if (try pathExists(candidate, io)) return candidate;
        alloc.free(candidate);

        const parent = std.fs.path.dirname(current_dir) orelse {
            // dirname("src") = null — still need to try CWD "."
            if (std.mem.eql(u8, current_dir, ".")) return null;
            const next_dir = try alloc.dupe(u8, ".");
            alloc.free(current_dir);
            current_dir = next_dir;
            continue;
        };
        if (std.mem.eql(u8, parent, current_dir)) return null;
        const next_dir = try alloc.dupe(u8, parent);
        alloc.free(current_dir);
        current_dir = next_dir;
    }
}

fn pathExists(path: []const u8, io: std.Io) !bool {
    return try pathKind(path, io) != .missing;
}

const PathKind = enum { missing, file, directory };

fn pathKind(path: []const u8, io: std.Io) !PathKind {
    const st = std.Io.Dir.cwd().statFile(io, path, .{}) catch |err| switch (err) {
        error.FileNotFound, error.NotDir => return .missing,
        else => return err,
    };
    return if (st.kind == .directory) .directory else .file;
}

fn readTextFile(path: []const u8, io: std.Io, alloc: std.mem.Allocator) !?[]u8 {
    // Bounded read: interop probes dependency files that must not be
    // materialized without limit (previously .unlimited).
    return std.Io.Dir.cwd().readFileAlloc(io, path, alloc, std.Io.Limit.limited(16 * 1024 * 1024)) catch |err| switch (err) {
        error.FileNotFound, error.IsDir, error.StreamTooLong => null,
        else => return err,
    };
}

fn readJsonFile(path: []const u8, io: std.Io, alloc: std.mem.Allocator) !?std.json.Parsed(std.json.Value) {
    const content = (try readTextFile(path, io, alloc)) orelse return null;
    defer alloc.free(content);
    // A malformed package.json in some dependency must not fail the whole
    // compile: treat it as absent and fall back to index resolution.
    return json5.parse(content, alloc) catch return null;
}

fn resolveDirectoryEntryPath(dir_path: []const u8, io: std.Io, alloc: std.mem.Allocator) !?[]u8 {
    const package_json_path = try std.fs.path.join(alloc, &.{ dir_path, "package.json" });
    defer alloc.free(package_json_path);
    if (try readJsonFile(package_json_path, io, alloc)) |parsed| {
        defer parsed.deinit();
        if (parsed.value == .object) {
            // Modern packages declare entries via "exports" (which Node
            // prioritizes over "main"): string form, "." string, or
            // conditional "." object (import/default/require).
            if (parsed.value.object.get("exports")) |exports_value| {
                var candidates: [4]?[]const u8 = .{ null, null, null, null };
                var n_candidates: usize = 0;
                const add_candidate = struct {
                    fn f(list: *[4]?[]const u8, n: *usize, v: std.json.Value) void {
                        if (v == .string and n.* < 4) {
                            list[n.*] = v.string;
                            n.* += 1;
                        }
                    }
                }.f;
                switch (exports_value) {
                    .string => add_candidate(&candidates, &n_candidates, exports_value),
                    .object => {
                        if (exports_value.object.get(".")) |dot| {
                            add_candidate(&candidates, &n_candidates, dot);
                            if (dot == .object) {
                                for ([_][]const u8{ "import", "default", "require" }) |cond| {
                                    if (dot.object.get(cond)) |cv| add_candidate(&candidates, &n_candidates, cv);
                                }
                            }
                        }
                    },
                    else => {},
                }
                for (candidates[0..n_candidates]) |cand| {
                    const rel = cand.?;
                    var escapes = false;
                    var seg_it = std.mem.splitScalar(u8, rel, '/');
                    while (seg_it.next()) |seg| {
                        if (std.mem.eql(u8, seg, "..")) escapes = true;
                    }
                    if (escapes) continue;
                    const exp_path = try std.fs.path.join(alloc, &.{ dir_path, rel });
                    if (try pathKind(exp_path, io) == .file) return exp_path;
                    alloc.free(exp_path);
                }
            }
            if (parsed.value.object.get("main")) |main_value| {
                if (main_value == .string) {
                    const main_path = try std.fs.path.join(alloc, &.{ dir_path, main_value.string });
                    if (try pathKind(main_path, io) == .file) return main_path;
                    alloc.free(main_path);
                }
            }
        }
    }

    const index_js_path = try std.fs.path.join(alloc, &.{ dir_path, "index.js" });
    if (try pathKind(index_js_path, io) == .file) return index_js_path;
    alloc.free(index_js_path);
    return null;
}

fn buildConst(arena: *ast.Arena, alloc: std.mem.Allocator, id: NodeId, init: NodeId, span: Span) !NodeId {
    return arena.push(.{ .var_decl = .{
        .kind = .@"const",
        .declarators = try alloc.dupe(ast.VarDeclarator, &.{.{ .id = id, .init = init, .type_ann = null, .span = span }}),
        .span = span,
    } });
}

fn makeGeneratedModuleName(source_val: []const u8, alloc: std.mem.Allocator) ![]const u8 {
    var out = std.ArrayListUnmanaged(u8).empty;
    errdefer out.deinit(alloc);

    for (source_val, 0..) |c, i| {
        const is_valid = std.ascii.isAlphanumeric(c) or c == '_' or c == '$';
        if (is_valid) {
            if (out.items.len == 0 and std.ascii.isDigit(c)) try out.append(alloc, '_');
            try out.append(alloc, c);
            continue;
        }

        if (i == 0 and c == '@') continue;
        if (out.items.len == 0 or out.items[out.items.len - 1] == '_') continue;
        try out.append(alloc, '_');
    }

    if (out.items.len == 0) try out.append(alloc, '_');
    if (out.items[out.items.len - 1] == '_' and out.items.len > 1) _ = out.pop();

    return out.toOwnedSlice(alloc);
}

fn isValidExportIdent(name: []const u8) bool {
    if (name.len == 0) return false;
    if (std.mem.eql(u8, name, "default") or std.mem.eql(u8, name, "__esModule")) return false;
    if (!(std.ascii.isAlphabetic(name[0]) or name[0] == '_' or name[0] == '$')) return false;
    for (name[1..]) |c| {
        if (!(std.ascii.isAlphanumeric(c) or c == '_' or c == '$')) return false;
    }
    return true;
}

fn isModuleExportsExpr(arena: *const ast.Arena, id: NodeId) bool {
    return switch (arena.get(id).*) {
        .member_expr => |m| !m.computed and
            arena.get(m.object).* == .ident and std.mem.eql(u8, arena.get(m.object).ident.name, "module") and
            arena.get(m.prop).* == .ident and std.mem.eql(u8, arena.get(m.prop).ident.name, "exports"),
        else => false,
    };
}

fn isExportsTarget(arena: *const ast.Arena, id: NodeId) bool {
    if (isModuleExportsExpr(arena, id)) return true;
    return arena.get(id).* == .ident and std.mem.eql(u8, arena.get(id).ident.name, "exports");
}

fn addExportName(
    alloc: std.mem.Allocator,
    seen: *std.StringHashMapUnmanaged(void),
    out: *std.ArrayListUnmanaged([]u8),
    name: []const u8,
) !void {
    if (!isValidExportIdent(name)) return;
    if (seen.contains(name)) return;
    const dup = try alloc.dupe(u8, name);
    try seen.put(alloc, dup, {});
    try out.append(alloc, dup);
}

fn collectObjectPropNames(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    obj_id: NodeId,
    var_map: *const std.StringHashMapUnmanaged(NodeId),
    seen: *std.StringHashMapUnmanaged(void),
    out: *std.ArrayListUnmanaged([]u8),
    io: std.Io,
    entry_dir: []const u8,
    depth: u8,
) anyerror!void {
    switch (arena.get(obj_id).*) {
        .object_expr => |o| {
            for (o.props) |p| switch (p) {
                .kv => |kv| if (!kv.computed) switch (arena.get(kv.key).*) {
                    .ident => |id| try addExportName(alloc, seen, out, id.name),
                    .str_lit => |s| try addExportName(alloc, seen, out, s.value),
                    else => {},
                },
                .shorthand => |id_node| if (arena.get(id_node).* == .ident) {
                    try addExportName(alloc, seen, out, arena.get(id_node).ident.name);
                },
                .method => |m| if (!m.computed) switch (arena.get(m.key).*) {
                    .ident => |id| try addExportName(alloc, seen, out, id.name),
                    .str_lit => |s| try addExportName(alloc, seen, out, s.value),
                    else => {},
                },
                .spread => |sp| {
                    try collectObjectPropNames(arena, alloc, sp, var_map, seen, out, io, entry_dir, depth);
                },
            };
        },
        .ident => |id| {
            if (var_map.get(id.name)) |rhs| {
                if (rhs != obj_id) {
                    try collectObjectPropNames(arena, alloc, rhs, var_map, seen, out, io, entry_dir, depth);
                }
            }
        },
        .call_expr => |c| {
            // `Object.assign(target, src1, ...)` / `Object.freeze(obj)`
            if (arena.get(c.callee).* == .member_expr) {
                const m = arena.get(c.callee).member_expr;
                if (!m.computed and arena.get(m.object).* == .ident and std.mem.eql(u8, arena.get(m.object).ident.name, "Object") and arena.get(m.prop).* == .ident) {
                    const prop_name = arena.get(m.prop).ident.name;
                    if (std.mem.eql(u8, prop_name, "assign") or std.mem.eql(u8, prop_name, "freeze") or std.mem.eql(u8, prop_name, "seal")) {
                        for (c.args) |a| {
                            if (!a.spread) try collectObjectPropNames(arena, alloc, a.expr, var_map, seen, out, io, entry_dir, depth);
                        }
                        return;
                    }
                }
            }
            // `require("./sub")`
            if (arena.get(c.callee).* == .ident and std.mem.eql(u8, arena.get(c.callee).ident.name, "require") and c.args.len == 1 and !c.args[0].spread) {
                if (arena.get(c.args[0].expr).* == .str_lit and depth < 4) {
                    const req_spec = arena.get(c.args[0].expr).str_lit.value;
                    if (std.mem.startsWith(u8, req_spec, "./") or std.mem.startsWith(u8, req_spec, "../")) {
                        if (try resolveRelativeCjsFile(entry_dir, req_spec, io, alloc)) |sub_path| {
                            defer alloc.free(sub_path);
                            const sub_names = try discoverCjsExportNames(sub_path, io, alloc, depth + 1);
                            defer {
                                for (sub_names) |sn| alloc.free(sn);
                                alloc.free(sub_names);
                            }
                            for (sub_names) |sn| try addExportName(alloc, seen, out, sn);
                        }
                    }
                }
            }
        },
        .assign_expr => |a| {
            // Chained assignment: `module.exports = exports = { ... }`
            if (a.op == .eq) {
                try collectObjectPropNames(arena, alloc, a.right, var_map, seen, out, io, entry_dir, depth);
            }
        },
        else => {},
    }
}

fn resolveRelativeCjsFile(base_dir: []const u8, rel_spec: []const u8, io: std.Io, alloc: std.mem.Allocator) !?[]u8 {
    const joined = try std.fs.path.join(alloc, &.{ base_dir, rel_spec });
    switch (try pathKind(joined, io)) {
        .file => return joined,
        .directory => {
            if (try resolveDirectoryEntryPath(joined, io, alloc)) |entry| {
                alloc.free(joined);
                return entry;
            }
        },
        .missing => {},
    }
    alloc.free(joined);
    for ([_][]const u8{ ".js", ".cjs" }) |ext| {
        const cand = try std.fmt.allocPrint(alloc, "{s}/{s}{s}", .{ base_dir, rel_spec, ext });
        if (try pathKind(cand, io) == .file) return cand;
        alloc.free(cand);
    }
    return null;
}

fn collectCjsExportsFromStmts(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    stmts: []const NodeId,
    var_map: *std.StringHashMapUnmanaged(NodeId),
    seen: *std.StringHashMapUnmanaged(void),
    out: *std.ArrayListUnmanaged([]u8),
    io: std.Io,
    entry_dir: []const u8,
    depth: u8,
) anyerror!void {
    for (stmts) |stmt_id| {
        switch (arena.get(stmt_id).*) {
            .var_decl => |v| {
                for (v.declarators) |d| {
                    if (d.init) |init_id| {
                        if (arena.get(d.id).* == .ident) {
                            try var_map.put(alloc, arena.get(d.id).ident.name, init_id);
                        }
                    }
                }
            },
            .expr_stmt => |es| {
                switch (arena.get(es.expr).*) {
                    .assign_expr => |a| {
                        if (a.op != .eq) continue;
                        if (isExportsTarget(arena, a.left)) {
                            try collectObjectPropNames(arena, alloc, a.right, var_map, seen, out, io, entry_dir, depth);
                        } else if (arena.get(a.left).* == .member_expr) {
                            const m = arena.get(a.left).member_expr;
                            if (isExportsTarget(arena, m.object)) {
                                if (!m.computed and arena.get(m.prop).* == .ident) {
                                    try addExportName(alloc, seen, out, arena.get(m.prop).ident.name);
                                } else if (m.computed and arena.get(m.prop).* == .str_lit) {
                                    try addExportName(alloc, seen, out, arena.get(m.prop).str_lit.value);
                                }
                            }
                        }
                    },
                    .call_expr => |c| {
                        // `Object.assign(module.exports, ...)` / `Object.defineProperty(exports, "k", ...)` / `Object.defineProperties(exports, { ... })`
                        if (arena.get(c.callee).* == .member_expr) {
                            const m = arena.get(c.callee).member_expr;
                            if (!m.computed and arena.get(m.object).* == .ident and std.mem.eql(u8, arena.get(m.object).ident.name, "Object") and arena.get(m.prop).* == .ident) {
                                const fn_name = arena.get(m.prop).ident.name;
                                if (std.mem.eql(u8, fn_name, "assign") and c.args.len >= 2 and !c.args[0].spread and isExportsTarget(arena, c.args[0].expr)) {
                                    for (c.args[1..]) |arg| {
                                        if (!arg.spread) try collectObjectPropNames(arena, alloc, arg.expr, var_map, seen, out, io, entry_dir, depth);
                                    }
                                } else if (std.mem.eql(u8, fn_name, "defineProperty") and c.args.len >= 2 and !c.args[0].spread and isExportsTarget(arena, c.args[0].expr)) {
                                    if (!c.args[1].spread and arena.get(c.args[1].expr).* == .str_lit) {
                                        try addExportName(alloc, seen, out, arena.get(c.args[1].expr).str_lit.value);
                                    }
                                } else if (std.mem.eql(u8, fn_name, "defineProperties") and c.args.len >= 2 and !c.args[0].spread and isExportsTarget(arena, c.args[0].expr)) {
                                    if (!c.args[1].spread) {
                                        try collectObjectPropNames(arena, alloc, c.args[1].expr, var_map, seen, out, io, entry_dir, depth);
                                    }
                                }
                            }
                        }
                        // Unwrap top-level IIFE `(function() { ... })()`
                        if (arena.get(c.callee).* == .fn_expr) {
                            const body = arena.get(c.callee).fn_expr.body;
                            if (arena.get(body).* == .block) {
                                try collectCjsExportsFromStmts(arena, alloc, arena.get(body).block.body, var_map, seen, out, io, entry_dir, depth);
                            }
                        }
                    },
                    else => {},
                }
            },
            .block => |b| {
                try collectCjsExportsFromStmts(arena, alloc, b.body, var_map, seen, out, io, entry_dir, depth);
            },
            else => {},
        }
    }
}

/// Statically discover exportable property names from an opaque CJS file
/// (used to lower `export * from "opaque-cjs"` in ESM output).
fn discoverCjsExportNames(entry_path: []const u8, io: std.Io, alloc: std.mem.Allocator, depth: u8) anyerror![][]u8 {
    const code = (try readTextFile(entry_path, io, alloc)) orelse return &.{};
    defer alloc.free(code);

    var parse_arena_state = std.heap.ArenaAllocator.init(alloc);
    defer parse_arena_state.deinit();
    const pa = parse_arena_state.allocator();

    var node_arena = ast.Arena.init(pa);
    var diags = diagnostics.DiagnosticList{};
    var p = parser.Parser.init(code, entry_path, &node_arena, pa, &diags, .{
        .typescript = false,
        .jsx = false,
        .decorators = false,
    });
    const prog_id = p.parseProgram() catch return &.{};

    var var_map = std.StringHashMapUnmanaged(NodeId).empty;
    defer var_map.deinit(alloc);
    var seen = std.StringHashMapUnmanaged(void).empty;
    defer seen.deinit(alloc);
    var out = std.ArrayListUnmanaged([]u8).empty;
    errdefer {
        for (out.items) |n| alloc.free(n);
        out.deinit(alloc);
    }

    const entry_dir = std.fs.path.dirname(entry_path) orelse ".";
    try collectCjsExportsFromStmts(&node_arena, alloc, node_arena.get(prog_id).program.body, &var_map, &seen, &out, io, entry_dir, depth);
    return try out.toOwnedSlice(alloc);
}
