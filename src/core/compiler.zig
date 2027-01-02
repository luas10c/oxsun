const std = @import("std");

const parser = @import("parser");
const LazyLineIndex = @import("lexer").token.LazyLineIndex;
const ast = @import("ast");
const pipeline = @import("transform").pipeline;
const class_names = @import("transform").class_names;
const jsx = @import("transform").jsx;
const modules = @import("transform").modules;
const codegen = @import("codegen");
const diagnostics = @import("diagnostics");
const declarations = @import("codegen").declarations;
const fast_strip = @import("./fast_strip.zig");
const jsx_pragma = @import("./jsx_pragma.zig");
const checker = @import("./checker.zig");
const aliases = @import("resolver").aliases;

const Diagnostic = diagnostics.Diagnostic;
const DiagnosticList = diagnostics.DiagnosticList;

pub const Config = @import("./config.zig").Config;
pub const PathAlias = @import("./config.zig").PathAlias;
pub const config = @import("./config.zig");

pub const CompileResult = struct {
    code: []const u8,
    map: ?[]const u8,
    declarations: ?[]const u8,
    diagnostics: []const Diagnostic,

    pub fn deinit(self: CompileResult, alloc: std.mem.Allocator) void {
        alloc.free(self.code);
        if (self.map) |m| alloc.free(m);
        if (self.declarations) |d| alloc.free(d);
        for (self.diagnostics) |d| {
            alloc.free(d.message);
            alloc.free(d.filename);
            if (d.source_line) |line| alloc.free(line);
        }
        alloc.free(self.diagnostics);
    }
};

pub fn writeCompileResultFiles(
    io: std.Io,
    alloc: std.mem.Allocator,
    js_path: []const u8,
    result: CompileResult,
) !void {
    try writeFileCreatingParents(io, js_path, result.code);

    if (result.map) |map| {
        const map_path = try std.fmt.allocPrint(alloc, "{s}.map", .{js_path});
        defer alloc.free(map_path);
        try writeFileCreatingParents(io, map_path, map);
    }

    if (result.declarations) |dts| {
        const dts_path = try declarationPathFromJsPath(alloc, js_path);
        defer alloc.free(dts_path);
        try writeFileCreatingParents(io, dts_path, dts);
    }
}

pub fn declarationPathFromJsPath(alloc: std.mem.Allocator, js_path: []const u8) ![]const u8 {
    var stem = js_path;
    if (std.mem.endsWith(u8, stem, ".js")) stem = stem[0 .. stem.len - 3];
    if (std.mem.endsWith(u8, stem, ".mjs")) stem = stem[0 .. stem.len - 4];
    if (std.mem.endsWith(u8, stem, ".cjs")) stem = stem[0 .. stem.len - 4];
    return std.fmt.allocPrint(alloc, "{s}.d.ts", .{stem});
}

fn writeFileCreatingParents(io: std.Io, path: []const u8, bytes: []const u8) !void {
    if (std.fs.path.dirname(path)) |dir| {
        try std.Io.Dir.cwd().createDirPath(io, dir);
    }
    if (std.Io.Dir.cwd().statFile(io, path, .{ .follow_symlinks = false })) |st| {
        if (st.kind == .sym_link) return error.RefusesToFollowSymlink;
    } else |err| switch (err) {
        error.FileNotFound => {},
        else => return err,
    }
    try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = path, .data = bytes });
}

pub fn compileFile(
    path: []const u8,
    cfg: Config,
    io: std.Io,
    alloc: std.mem.Allocator,
) !CompileResult {
    const source = try readSourceFile(path, io, alloc);
    defer alloc.free(source);
    return compile(source, path, cfg, io, alloc);
}

pub fn dupeDiags(list: *std.ArrayListUnmanaged(Diagnostic), alloc: std.mem.Allocator) ![]const Diagnostic {
    if (list.items.len == 0) return &.{};

    var out = try alloc.alloc(Diagnostic, list.items.len);
    errdefer alloc.free(out);

    var initialized: usize = 0;
    errdefer {
        for (out[0..initialized]) |d| {
            alloc.free(d.message);
            alloc.free(d.filename);
            if (d.source_line) |line| alloc.free(line);
        }
    }

    for (list.items, 0..) |d, i| {
        out[i] = .{
            .severity = d.severity,
            .message = try alloc.dupe(u8, d.message),
            .filename = try alloc.dupe(u8, d.filename),
            .line = d.line,
            .col = d.col,
            .source_line = if (d.source_line) |line| try alloc.dupe(u8, line) else null,
            .len = d.len,
        };
        initialized += 1;
    }

    return out;
}

fn readSourceFile(path: []const u8, io: std.Io, alloc: std.mem.Allocator) ![]u8 {
    if (pathIsDir(path, io)) return error.IsDir;

    return std.Io.Dir.cwd().readFileAlloc(io, path, alloc, std.Io.Limit.limited(64 * 1024 * 1024)) catch |err| switch (err) {
        error.StreamTooLong => error.FileTooLarge,
        else => err,
    };
}

fn pathIsDir(path: []const u8, io: std.Io) bool {
    const st = std.Io.Dir.cwd().statFile(io, path, .{}) catch return false;
    return st.kind == .directory;
}

fn validateImportAttributeTarget(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    source: []const u8,
    filename: []const u8,
    target: config.Target,
    keep_import_attributes: bool,
    program_id: ast.NodeId,
    diags: *DiagnosticList,
    lines: *LazyLineIndex,
) !void {
    const program = arena.get(program_id).program;
    for (program.body) |stmt_id| {
        try validateImportAttributeTargetNode(arena, alloc, source, filename, target, keep_import_attributes, stmt_id, diags, lines);
    }
}

fn validateImportAttributeTargetNode(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    source: []const u8,
    filename: []const u8,
    target: config.Target,
    keep_import_attributes: bool,
    node_id: ast.NodeId,
    diags: *DiagnosticList,
    lines: *LazyLineIndex,
) !void {
    const node = arena.get(node_id).*;
    switch (node) {
        .import_decl => |imp| {
            if (imp.attributes.len > 0) {
                try validateImportAttributeSyntax(alloc, source, filename, target, keep_import_attributes, imp.attribute_syntax, imp.span, diags, lines);
            }
        },
        .export_decl => |exp| switch (exp.kind) {
            .named => |n| {
                if (n.attributes.len > 0) {
                    try validateImportAttributeSyntax(alloc, source, filename, target, keep_import_attributes, n.attribute_syntax, exp.span, diags, lines);
                }
            },
            .all => |a| {
                if (a.attributes.len > 0) {
                    try validateImportAttributeSyntax(alloc, source, filename, target, keep_import_attributes, a.attribute_syntax, exp.span, diags, lines);
                }
            },
            else => {},
        },
        else => {},
    }
}

fn validateImportAttributeSyntax(
    alloc: std.mem.Allocator,
    source: []const u8,
    filename: []const u8,
    target: config.Target,
    keep_import_attributes: bool,
    syntax: ast.ImportAttributeSyntax,
    span: ast.Span,
    diags: *DiagnosticList,
    lines: *LazyLineIndex,
) !void {
    const msg: ?[]const u8 = switch (target) {
        .es2020, .es2022 => if (syntax == .with)
            "import attributes with `with` require target es2024 or esnext; use `assert` or raise the target"
        else
            null,
        .es2024, .esnext => if (syntax == .assert)
            "import assertions with `assert` are not supported for target es2024/esnext; use `with`"
        else
            null,
    };

    if (msg) |m| {
        const lc = lines.lookup(alloc, source, span.start);
        try diags.add(alloc, .{
            .severity = .err,
            .message = m,
            .filename = filename,
            .line = lc.line,
            .col = lc.col,
            .source_line = diagnostics.sourceLineAt(source, span.start),
            .len = span.len(),
        });
        return;
    }

    if (!keep_import_attributes) {
        const lc = lines.lookup(alloc, source, span.start);
        try diags.add(alloc, .{
            .severity = .warn,
            .message = "import attributes will be removed because `keepImportAttributes` is false; hint: set `keepImportAttributes: true` to preserve them",
            .filename = filename,
            .line = lc.line,
            .col = lc.col,
            .source_line = diagnostics.sourceLineAt(source, span.start),
            .len = span.len(),
        });
    }
}

fn addDuplicateIdentifierDiagnostic(
    alloc: std.mem.Allocator,
    source: []const u8,
    filename: []const u8,
    name: []const u8,
    span: ast.Span,
    diags: *DiagnosticList,
    lines: *LazyLineIndex,
) !void {
    const msg = try std.fmt.allocPrint(alloc, "Duplicate identifier '{s}'", .{name});
    const lc = lines.lookup(alloc, source, span.start);

    try diags.add(alloc, .{
        .severity = .err,
        .message = msg,
        .filename = filename,
        .line = lc.line,
        .col = lc.col,
        .source_line = diagnostics.sourceLineAt(source, span.start),
        .len = span.len(),
    });
}

fn validateDuplicateImportBindings(
    arena: *const ast.Arena,
    alloc: std.mem.Allocator,
    source: []const u8,
    filename: []const u8,
    program_id: ast.NodeId,
    diags: *DiagnosticList,
    lines: *LazyLineIndex,
) !void {
    var seen = std.StringHashMap(ast.Span).init(alloc);
    defer seen.deinit();

    const program = arena.get(program_id).program;

    for (program.body) |stmt_id| {
        switch (arena.get(stmt_id).*) {
            .import_decl => |imp| {
                for (imp.specifiers) |spec| {
                    if (spec.is_type_only) continue;

                    const local_node = arena.get(spec.local).*;
                    if (local_node != .ident) continue;

                    const name = local_node.ident.name;
                    const span = local_node.ident.span;

                    if (seen.contains(name)) {
                        try addDuplicateIdentifierDiagnostic(
                            alloc,
                            source,
                            filename,
                            name,
                            span,
                            diags,
                            lines,
                        );
                    } else {
                        try seen.put(name, span);
                    }
                }
            },
            else => {},
        }
    }
}

pub fn compile(
    source_in: []const u8,
    filename: []const u8,
    cfg: Config,
    io: std.Io,
    alloc: std.mem.Allocator,
) !CompileResult {
    var arena_backing = std.heap.ArenaAllocator.init(alloc);
    defer arena_backing.deinit();
    return compileWithArena(source_in, filename, cfg, io, alloc, &arena_backing);
}

fn shebangLine(source: []const u8) []const u8 {
    if (!std.mem.startsWith(u8, source, "#!")) return "";
    return source[0 .. std.mem.indexOfAny(u8, source, "\r\n") orelse source.len];
}

fn resolvePathsBaseDir(
    cfg: Config,
    io: std.Io,
    alloc: std.mem.Allocator,
) !?[]const u8 {
    if (cfg.paths.len == 0) return null;

    if (cfg.base_url) |bu| {
        if (bu.len > 0) {
            if (aliases.isAbsPath(bu)) return try alloc.dupe(u8, bu);
            const anchor: ?[]const u8 = if (cfg.root_dir) |rd|
                if (rd.len > 0) rd else null
            else
                std.process.currentPathAlloc(io, alloc) catch null;
            if (anchor) |a| {
                return try std.fs.path.join(alloc, &.{ a, bu });
            }
            return try alloc.dupe(u8, bu);
        }
    }

    if (cfg.root_dir) |rd| {
        if (rd.len > 0) return try alloc.dupe(u8, rd);
    }

    return std.process.currentPathAlloc(io, alloc) catch null;
}

pub fn compileWithArena(
    source_in: []const u8,
    filename: []const u8,
    project_cfg: Config,
    io: std.Io,
    alloc: std.mem.Allocator,
    arena_backing: *std.heap.ArenaAllocator,
) !CompileResult {
    var source = source_in;
    var decoded_source: ?[]u8 = null;
    defer {
        if (decoded_source) |s| alloc.free(s);
    }
    if (source.len >= 2 and ((source[0] == 0xFF and source[1] == 0xFE) or (source[0] == 0xFE and source[1] == 0xFF))) {
        const endian: std.builtin.Endian = if (source[0] == 0xFF) .little else .big;
        const body = source[2..];
        var decoded = std.ArrayListUnmanaged(u8).empty;
        errdefer decoded.deinit(alloc);
        var i: usize = 0;
        while (i + 1 < body.len) : (i += 2) {
            const first = std.mem.readInt(u16, body[i..][0..2], endian);
            var cp: u21 = undefined;
            if (first >= 0xD800 and first <= 0xDBFF and i + 3 < body.len) {
                const second = std.mem.readInt(u16, body[i + 2 ..][0..2], endian);
                if (second >= 0xDC00 and second <= 0xDFFF) {
                    cp = 0x10000 + ((@as(u21, first - 0xD800) << 10) | (second - 0xDC00));
                    i += 2;
                } else {
                    cp = 0xFFFD;
                }
            } else if (first >= 0xD800 and first <= 0xDFFF) {
                cp = 0xFFFD;
            } else {
                cp = first;
            }
            var buf: [4]u8 = undefined;
            const len = std.unicode.utf8Encode(cp, &buf) catch continue;
            try decoded.appendSlice(alloc, buf[0..len]);
        }
        decoded_source = try decoded.toOwnedSlice(alloc);
        source = decoded_source.?;
    } else if (source.len >= 3 and source[0] == 0xEF and source[1] == 0xBB and source[2] == 0xBF) {
        source = source[3..];
    }

    var cfg = project_cfg;
    if (cfg.parser.jsx) jsx_pragma.apply(source, &cfg.transform.react);
    const typescript = cfg.parser.syntax == .typescript;

    if (!cfg.source_maps and !cfg.inline_source_map and !cfg.declaration and !cfg.minify and
        !cfg.check and !cfg.remove_comments and !cfg.transform.treat_const_enum_as_enum and
        !cfg.keep_class_names and !cfg.transform.react.refresh and
        (cfg.transform.react.compiler == null or !cfg.transform.react.compiler.?.enabled) and
        cfg.paths.len == 0 and cfg.base_url == null and cfg.defines.len == 0)
    {
        const fast_code: ?[]u8 = if (!cfg.parser.jsx)
            if (typescript)
                try fast_strip.tryFastTsStrip(source, alloc)
            else
                try fast_strip.tryFastJs(source, alloc)
        else if (cfg.transform.react.jsx_runtime == .automatic)
            try fast_strip.tryFastTsxStrip(source, typescript, cfg.transform.react.jsx_import_source, alloc)
        else
            null;
        if (fast_code) |code| {
            return CompileResult{
                .code = code,
                .map = null,
                .declarations = null,
                .diagnostics = &.{},
            };
        }
    }

    defer {
        _ = arena_backing.reset(.{ .retain_with_limit = 16 * 1024 * 1024 });
    }
    const a = arena_backing.allocator();

    var diags = DiagnosticList{};
    var node_arena = ast.Arena.init(a);
    const node_estimate = @min(source.len / 6, 1_000_000);
    if (node_estimate > 1024) {
        node_arena.nodes.ensureTotalCapacity(a, node_estimate) catch {};
    }

    const parse_opts = parser.ParseOptions{
        .typescript = typescript,
        .jsx = cfg.parser.jsx,
        .decorators = cfg.parser.decorators,
        .source_type = .module,
        .check = cfg.check,
        .jsx_factory = cfg.transform.react.jsx_factory,
        .jsx_fragment = cfg.transform.react.jsx_fragment,
        .jsx_automatic = cfg.transform.react.jsx_runtime == .automatic or cfg.transform.react.jsx_runtime == .automatic_dev,
        .jsx_dev = cfg.transform.react.jsx_runtime == .automatic_dev,
        .jsx_import_source = cfg.transform.react.jsx_import_source,
    };

    var p = parser.Parser.init(source, filename, &node_arena, a, &diags, parse_opts);
    const program_id = p.parseProgram() catch |err| {
        if (err == error.ParseError) {
            return CompileResult{
                .code = try alloc.dupe(u8, ""),
                .map = null,
                .declarations = null,
                .diagnostics = try dupeDiags(&diags.items, alloc),
            };
        }
        return err;
    };

    if (p.saw_imports) try validateDuplicateImportBindings(&node_arena, a, source, filename, program_id, &diags, &p.lines);
    if (diags.hasErrors()) {
        return CompileResult{
            .code = try alloc.dupe(u8, ""),
            .map = null,
            .declarations = null,
            .diagnostics = try dupeDiags(&diags.items, alloc),
        };
    }

    if (p.saw_imports) try validateImportAttributeTarget(&node_arena, a, source, filename, cfg.target, cfg.keep_import_attributes, program_id, &diags, &p.lines);
    if (diags.hasErrors()) {
        return CompileResult{
            .code = try alloc.dupe(u8, ""),
            .map = null,
            .declarations = null,
            .diagnostics = try dupeDiags(&diags.items, alloc),
        };
    }

    if (cfg.check) {
        try checker.check(&node_arena, a, source, filename, io, program_id, &diags);
        if (diags.hasErrors()) {
            return CompileResult{
                .code = try alloc.dupe(u8, ""),
                .map = null,
                .declarations = null,
                .diagnostics = try dupeDiags(&diags.items, alloc),
            };
        }
    }

    const declaration_code: ?[]const u8 = if (cfg.declaration and typescript)
        try declarations.generate(&node_arena, alloc, source, program_id)
    else
        null;
    errdefer if (declaration_code) |d| alloc.free(d);

    if (cfg.keep_class_names) {
        try class_names.keepClassNames(&node_arena, a, filename, program_id);
    }

    const paths_base_dir = if (p.saw_module_specifier and cfg.paths.len > 0)
        try resolvePathsBaseDir(cfg, io, a)
    else
        null;

    try pipeline.run(&node_arena, a, io, .{
        .typescript = typescript,
        .jsx = cfg.parser.jsx,
        .jsx_cfg = .{
            .runtime = cfg.transform.react.jsx_runtime,
            .factory = cfg.transform.react.jsx_factory,
            .fragment = cfg.transform.react.jsx_fragment,
            .import_source = cfg.transform.react.jsx_import_source,
        },
        .react_compiler_19 = if (cfg.transform.react.compiler) |rc| rc.enabled and rc.target == .@"19" else false,
        .react_refresh = cfg.transform.react.refresh,
        .minify = cfg.minify,
        .src_file = filename,
        .module_strict = cfg.module.strict,
        .esmodule_interop = cfg.module.es_module_interop,
        .import_interop = cfg.module.import_interop,
        .decorators = cfg.parser.decorators,
        .legacy_decorator = cfg.transform.legacy_decorator,
        .decorator_metadata = cfg.transform.decorator_metadata,
        .treat_const_enum_as_enum = cfg.transform.treat_const_enum_as_enum,
        .defines = cfg.defines,
        .aliases_cfg = .{
            .aliases = cfg.paths,
            .src_file = filename,
            .base_dir = paths_base_dir,
        },
        .paths_cfg = .{
            .add_js_extension = cfg.module.resolve_full_paths,
            .src_file = filename,
            .src_dir = std.fs.path.dirname(filename) orelse ".",
            .base_url = cfg.base_url,
        },
        .remove_comments = cfg.remove_comments,
        .has_decorators = p.saw_decorators,
        .has_module_specifiers = p.saw_module_specifier,
        .target = switch (cfg.target) {
            .es2020 => .es2020,
            .es2022 => .es2022,
            .es2024 => .es2024,
            .esnext => .esnext,
        },
    }, program_id);

    if (cfg.module.strict) {
        try modules.ensureUseStrict(&node_arena, a, program_id);
    }

    var cwd_buf: [std.fs.max_path_bytes]u8 = undefined;
    const source_root: ?[]const u8 = if (cfg.source_maps) blk: {
        const len = std.process.currentPath(io, &cwd_buf) catch break :blk null;
        break :blk cwd_buf[0..len];
    } else null;

    var cg = try codegen.codegen.Codegen.init(&node_arena, a, .{
        .pretty = !cfg.minify,
        .cjs_output = false,
        .source_map = cfg.source_maps or cfg.inline_source_map,
        .source_name = filename,
        .source_root = source_root,
        .source_content = if (cfg.inline_sources) source else null,
        .source_text = if (cfg.source_maps or cfg.inline_source_map) source else null,
        .keep_import_attributes = cfg.keep_import_attributes,
        .import_attribute_syntax = switch (cfg.target) {
            .es2020, .es2022 => .assert,
            .es2024, .esnext => .with,
        },
        .remove_comments = cfg.remove_comments,
        .comments = p.comments.items,
        .shebang = shebangLine(source),
        .initial_buffer_capacity = source.len,
        .buf_alloc = alloc,
    });
    errdefer cg.buf.deinit(alloc);
    try cg.gen(program_id);
    const code_raw = try cg.finish();
    errdefer alloc.free(code_raw);
    const map_raw = try cg.finishSourceMap();
    const out_diags = try dupeDiags(&diags.items, alloc);
    errdefer {
        for (out_diags) |d| {
            alloc.free(d.message);
            alloc.free(d.filename);
            if (d.source_line) |line| alloc.free(line);
        }
        alloc.free(out_diags);
    }

    if (cfg.inline_source_map) {
        if (map_raw) |m| {
            const prefix = "\n//# sourceMappingURL=data:application/json;charset=utf-8;base64,";
            const enc_len = std.base64.standard.Encoder.calcSize(m.len);
            const combined = try alloc.alloc(u8, code_raw.len + prefix.len + enc_len);
            @memcpy(combined[0..code_raw.len], code_raw);
            @memcpy(combined[code_raw.len..][0..prefix.len], prefix);
            _ = std.base64.standard.Encoder.encode(combined[code_raw.len + prefix.len ..], m);
            alloc.free(code_raw);
            return CompileResult{
                .code = combined,
                .map = null,
                .declarations = declaration_code,
                .diagnostics = out_diags,
            };
        }
    }

    return CompileResult{
        .code = code_raw,
        .map = if (map_raw) |m| try alloc.dupe(u8, m) else null,
        .declarations = declaration_code,
        .diagnostics = out_diags,
    };
}
