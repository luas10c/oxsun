const std = @import("std");

const ast = @import("ast");
const paths = @import("resolver").paths;
const aliases = @import("resolver").aliases;
const class_names = @import("./class_names.zig");
const modules = @import("./modules.zig");
const decorators = @import("./decorators.zig");
const jsx = @import("./jsx.zig");

const strip = @import("strip_types.zig");
const elide = @import("elide_imports.zig");

const NodeId = ast.NodeId;

pub const Target = enum { es2020, es2022, es2024, esnext };

pub const PipelineConfig = struct {
    typescript: bool = true,
    jsx: bool = false,
    jsx_cfg: jsx.JsxConfig = .{},
    src_file: []const u8 = "",
    module_strict: bool = false,
    esmodule_interop: bool = false,
    import_interop: modules.ImportInterop = .node,
    decorators: bool = false,
    legacy_decorator: bool = false,
    decorator_metadata: bool = false,
    aliases_cfg: aliases.AliasConfig = .{},
    paths_cfg: paths.FullPathsConfig = .{},
    remove_comments: bool = true,
    target: Target = .es2024,
    /// Parser presence flags (default true = conservative, run passes).
    has_decorators: bool = true,
    has_module_specifiers: bool = true,
};

pub fn run(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    io: std.Io,
    cfg: PipelineConfig,
    program_id: u32,
) !void {
    // Select legacy lowering when requested; otherwise use Stage 3 lowering.
    if (cfg.decorators and cfg.has_decorators) try decorators.transformDecorators(arena, alloc, .{
        .legacy = cfg.legacy_decorator,
        .emit_metadata = cfg.decorator_metadata,
    }, program_id);
    if (cfg.typescript and cfg.has_module_specifiers) try elide.elideTypeOnlyImports(arena, alloc, program_id);
    var strip_saw_jsx = false;
    var strip_ran = false;
    if (cfg.typescript) {
        // Fused single pass when both applies (the common case).
        strip_ran = true;
        if (cfg.target != .esnext) {
            strip_saw_jsx = try strip.stripTypesAndLowerUsing(arena, alloc);
        } else {
            strip_saw_jsx = try strip.stripTypes(arena, alloc);
        }
    } else if (cfg.target != .esnext) {
        try strip.lowerUsingDecls(arena, alloc);
    }
    // The parser lowers JSX itself (raw_js), so on the strip path the
    // JSX pass is a no-op unless strip actually saw jsx_* nodes.
    if (cfg.jsx and (!strip_ran or strip_saw_jsx)) try jsx.transformJsx(arena, alloc, cfg.jsx_cfg, program_id);
    // Interop must run before alias/path rewriting: that rewrite turns
    // bare specifiers into relative file paths, and the interop pass
    // only considers bare package specifiers — running it afterwards
    // silently skipped every resolvable CJS dependency, leaving named
    // imports that throw at runtime under Node ESM.
    if (cfg.esmodule_interop and cfg.has_module_specifiers) {
        try modules.transformEsmInterop(arena, alloc, io, cfg.src_file, cfg.import_interop, program_id);
    }
    if (cfg.has_module_specifiers) try resolveAliasesAndPaths(arena, alloc, io, cfg.aliases_cfg, cfg.paths_cfg);
    if (cfg.remove_comments) try removeCommentNodes(arena, alloc, program_id);
}

/// Fused single arena scan for alias + full-path specifier rewriting
/// (previously two full scans with identical loop shapes). Per node the
/// order is alias-first, matching the previous sequential passes.
fn resolveAliasesAndPaths(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    io: std.Io,
    aliases_cfg: aliases.AliasConfig,
    paths_cfg: paths.FullPathsConfig,
) !void {
    const aliases_on = aliases_cfg.aliases.len > 0;
    const paths_on = paths_cfg.add_js_extension or paths_cfg.base_url != null;
    if (!aliases_on and !paths_on) return;

    const nodes = arena.nodes.items;
    for (0..nodes.len) |i| {
        switch (nodes[i]) {
            .import_decl => |n| try rewriteOneSpecifier(arena, alloc, io, aliases_cfg, paths_cfg, n.source),
            .export_decl => |n| switch (n.kind) {
                .named => |e| if (e.source) |s| try rewriteOneSpecifier(arena, alloc, io, aliases_cfg, paths_cfg, s),
                .all => |e| try rewriteOneSpecifier(arena, alloc, io, aliases_cfg, paths_cfg, e.source),
                else => {},
            },
            .import_call => |n| try rewriteOneSpecifier(arena, alloc, io, aliases_cfg, paths_cfg, n.source),
            else => {},
        }
    }
}

fn rewriteOneSpecifier(
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    io: std.Io,
    aliases_cfg: aliases.AliasConfig,
    paths_cfg: paths.FullPathsConfig,
    source_id: NodeId,
) !void {
    if (aliases_cfg.aliases.len > 0) try aliases.rewriteSourceAlias(arena, alloc, aliases_cfg, source_id);
    if (paths_cfg.add_js_extension or paths_cfg.base_url != null) try paths.rewriteSourceFullPath(arena, alloc, io, paths_cfg, source_id);
}

fn removeCommentNodes(arena: *ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) !void {
    try removeCommentsFromNode(arena, alloc, program_id);
}

fn removeCommentsFromNode(arena: *ast.Arena, alloc: std.mem.Allocator, node_id: NodeId) anyerror!void {
    switch (arena.getMut(node_id).*) {
        .program => |*program| {
            try removeCommentsFromBody(arena, alloc, &program.body);
        },
        .block => |*block| {
            try removeCommentsFromBody(arena, alloc, &block.body);
        },
        .if_stmt => |stmt| {
            try removeCommentsFromNode(arena, alloc, stmt.consequent);
            if (stmt.alternate) |alt| try removeCommentsFromNode(arena, alloc, alt);
        },
        .for_stmt => |stmt| try removeCommentsFromNode(arena, alloc, stmt.body),
        .while_stmt => |stmt| try removeCommentsFromNode(arena, alloc, stmt.body),
        .switch_stmt => |*stmt| {
            for (stmt.cases) |*case| {
                var filtered = std.ArrayListUnmanaged(NodeId).empty;
                for (case.body) |stmt_id| {
                    try removeCommentsFromNode(arena, alloc, stmt_id);
                    if (!isCommentStatement(arena, stmt_id)) try filtered.append(alloc, stmt_id);
                }
                case.body = try filtered.toOwnedSlice(alloc);
            }
        },
        .try_stmt => |stmt| {
            try removeCommentsFromNode(arena, alloc, stmt.block);
            if (stmt.handler) |handler| try removeCommentsFromNode(arena, alloc, handler.body);
            if (stmt.finalizer) |finalizer| try removeCommentsFromNode(arena, alloc, finalizer);
        },
        .labeled_stmt => |stmt| try removeCommentsFromNode(arena, alloc, stmt.body),
        else => {},
    }
}

fn removeCommentsFromBody(arena: *ast.Arena, alloc: std.mem.Allocator, body: *[]NodeId) anyerror!void {
    var removed = false;
    for (body.*) |stmt_id| {
        try removeCommentsFromNode(arena, alloc, stmt_id);
        if (isCommentStatement(arena, stmt_id)) removed = true;
    }
    if (!removed) return;
    var filtered = std.ArrayListUnmanaged(NodeId).empty;
    for (body.*) |stmt_id| {
        if (!isCommentStatement(arena, stmt_id)) try filtered.append(alloc, stmt_id);
    }
    body.* = try filtered.toOwnedSlice(alloc);
}

fn isCommentStatement(arena: *ast.Arena, node_id: NodeId) bool {
    return switch (arena.get(node_id).*) {
        .raw_js => |raw| std.mem.startsWith(u8, raw.code, "//") or std.mem.startsWith(u8, raw.code, "/*"),
        else => false,
    };
}
