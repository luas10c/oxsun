const std = @import("std");
const core = @import("core");
const diagnostics = @import("diagnostics");
const config = core.config;

pub const c = @import("node_api.zig");

const napi_env = c.napi_env;
const napi_value = c.napi_value;
const napi_status = c.napi_status;

const MAX_STRING_BYTES: usize = 64 * 1024 * 1024;

fn ok(status: napi_status) bool {
    return status == c.napi_ok;
}

fn throwError(env: napi_env, msg: []const u8) napi_value {
    var buf: [1024]u8 = undefined;
    const slice = std.fmt.bufPrint(&buf, "{s}", .{msg}) catch buf[0..@min(msg.len, buf.len)];
    var zbuf: [1025]u8 = undefined;
    @memcpy(zbuf[0..slice.len], slice);
    zbuf[slice.len] = 0;
    _ = c.napi_throw_error(env, null, zbuf[0..slice.len].ptr);
    return null;
}

fn throwErrorAlloc(env: napi_env, alloc: std.mem.Allocator, msg: []const u8) napi_value {
    const z = alloc.alloc(u8, msg.len + 1) catch return throwError(env, "out of memory");
    @memcpy(z[0..msg.len], msg);
    z[msg.len] = 0;
    defer alloc.free(z);
    _ = c.napi_throw_error(env, null, z.ptr);
    return null;
}

const OwnedString = struct {
    bytes: []const u8,
    alloc_len: usize,

    fn deinit(self: OwnedString, alloc: std.mem.Allocator) void {
        if (self.alloc_len == 0) return;
        alloc.free(self.bytes.ptr[0..self.alloc_len]);
    }
};

const ArgError = error{ NotString, TooLarge, OutOfMemory, NapiFailed };

fn getArgString(env: napi_env, val: napi_value, alloc: std.mem.Allocator) ArgError!OwnedString {
    var ty: c.napi_valuetype = undefined;
    if (!ok(c.napi_typeof(env, val, &ty))) return error.NapiFailed;
    if (ty != c.napi_string) return error.NotString;

    var len: usize = 0;
    if (!ok(c.napi_get_value_string_utf8(env, val, null, 0, &len))) return error.NapiFailed;
    if (len > MAX_STRING_BYTES) return error.TooLarge;

    const buf = alloc.alloc(u8, len + 1) catch return error.OutOfMemory;
    errdefer alloc.free(buf);
    var written: usize = 0;
    if (!ok(c.napi_get_value_string_utf8(env, val, buf.ptr, len + 1, &written))) return error.NapiFailed;
    return .{ .bytes = buf[0..written], .alloc_len = buf.len };
}

fn getProp(env: napi_env, obj: napi_value, name: [:0]const u8) ?napi_value {
    var ty: c.napi_valuetype = undefined;
    if (!ok(c.napi_typeof(env, obj, &ty))) return null;
    if (ty != c.napi_object and ty != c.napi_function) return null;
    var v: napi_value = null;
    if (!ok(c.napi_get_named_property(env, obj, name.ptr, &v))) return null;
    var v_ty: c.napi_valuetype = undefined;
    if (!ok(c.napi_typeof(env, v, &v_ty))) return null;
    if (v_ty == c.napi_undefined or v_ty == c.napi_null) return null;
    return v;
}

fn getBoolProp(env: napi_env, obj: napi_value, name: [:0]const u8) ?bool {
    const v = getProp(env, obj, name) orelse return null;
    var ty: c.napi_valuetype = undefined;
    if (!ok(c.napi_typeof(env, v, &ty)) or ty != c.napi_boolean) return null;
    var b: bool = false;
    if (!ok(c.napi_get_value_bool(env, v, &b))) return null;
    return b;
}

fn getStringProp(env: napi_env, obj: napi_value, name: [:0]const u8, alloc: std.mem.Allocator) ?OwnedString {
    const v = getProp(env, obj, name) orelse return null;
    return getArgString(env, v, alloc) catch null;
}

fn parsePaths(
    env: napi_env,
    obj: napi_value,
    alloc: std.mem.Allocator,
    owned_strings: *std.ArrayListUnmanaged([]u8),
    owned_paths: *std.ArrayListUnmanaged(config.PathAlias),
) void {
    var ty: c.napi_valuetype = undefined;
    if (!ok(c.napi_typeof(env, obj, &ty)) or ty != c.napi_object) return;

    var keys: napi_value = null;
    if (!ok(c.napi_get_property_names(env, obj, &keys))) return;
    var len: u32 = 0;
    if (!ok(c.napi_get_array_length(env, keys, &len))) return;

    var i: u32 = 0;
    while (i < len) : (i += 1) {
        var key_val: napi_value = null;
        if (!ok(c.napi_get_element(env, keys, i, &key_val))) continue;
        const key = getArgString(env, key_val, alloc) catch continue;
        defer key.deinit(alloc);

        var entry_val: napi_value = null;
        if (!ok(c.napi_get_named_property(env, obj, @ptrCast(key.bytes.ptr), &entry_val))) continue;

        var is_arr: bool = false;
        var target_val: napi_value = entry_val;
        if (ok(c.napi_is_array(env, entry_val, &is_arr)) and is_arr) {
            var arr_len: u32 = 0;
            if (!ok(c.napi_get_array_length(env, entry_val, &arr_len)) or arr_len == 0) continue;
            if (!ok(c.napi_get_element(env, entry_val, 0, &target_val))) continue;
        }
        const target = getArgString(env, target_val, alloc) catch continue;
        defer target.deinit(alloc);

        const is_wildcard = std.mem.indexOfScalar(u8, key.bytes, '*') != null;
        const raw_prefix = if (is_wildcard)
            key.bytes[0..std.mem.indexOfScalar(u8, key.bytes, '*').?]
        else
            key.bytes;
        const raw_repl = if (std.mem.indexOfScalar(u8, target.bytes, '*')) |star|
            target.bytes[0..star]
        else
            target.bytes;

        const prefix = dupeRecorded(alloc, raw_prefix, owned_strings) orelse continue;
        const repl = dupeRecorded(alloc, raw_repl, owned_strings) orelse continue;
        owned_paths.append(alloc, .{
            .prefix = prefix,
            .replacement = repl,
            .is_wildcard = is_wildcard,
        }) catch {};
    }
}

fn parseDefines(
    env: napi_env,
    obj: napi_value,
    alloc: std.mem.Allocator,
    owned_strings: *std.ArrayListUnmanaged([]u8),
    owned_defines: *std.ArrayListUnmanaged(config.DefineEntry),
) void {
    var ty: c.napi_valuetype = undefined;
    if (!ok(c.napi_typeof(env, obj, &ty)) or ty != c.napi_object) return;

    var keys: napi_value = null;
    if (!ok(c.napi_get_property_names(env, obj, &keys))) return;
    var len: u32 = 0;
    if (!ok(c.napi_get_array_length(env, keys, &len))) return;

    var i: u32 = 0;
    while (i < len) : (i += 1) {
        var key_val: napi_value = null;
        if (!ok(c.napi_get_element(env, keys, i, &key_val))) continue;
        const key = getArgString(env, key_val, alloc) catch continue;
        defer key.deinit(alloc);

        var val_node: napi_value = null;
        if (!ok(c.napi_get_named_property(env, obj, @ptrCast(key.bytes.ptr), &val_node))) continue;
        const val = getArgString(env, val_node, alloc) catch continue;
        defer val.deinit(alloc);

        const k = dupeRecorded(alloc, key.bytes, owned_strings) orelse continue;
        const v = dupeRecorded(alloc, val.bytes, owned_strings) orelse continue;
        owned_defines.append(alloc, .{ .key = k, .value = v }) catch {};
    }
}

fn parseOptions(
    env: napi_env,
    val: napi_value,
    alloc: std.mem.Allocator,
    owned: *std.ArrayListUnmanaged([]u8),
    owned_paths: *std.ArrayListUnmanaged(config.PathAlias),
    owned_defines: *std.ArrayListUnmanaged(config.DefineEntry),
) config.Config {
    var cfg = config.Config{};
    var ty: c.napi_valuetype = undefined;
    if (!ok(c.napi_typeof(env, val, &ty)) or ty != c.napi_object) return cfg;

    if (getBoolProp(env, val, "sourcemap")) |sm| cfg.source_maps = sm;
    if (getBoolProp(env, val, "inlineSourceMap")) |ism| cfg.inline_source_map = ism;
    if (getBoolProp(env, val, "inlineSources")) |isrc| cfg.inline_sources = isrc;
    if (getBoolProp(env, val, "keepImportAttributes")) |kia| cfg.keep_import_attributes = kia;
    if (getBoolProp(env, val, "minify")) |m| cfg.minify = m;
    if (getBoolProp(env, val, "removeComments")) |rc| cfg.remove_comments = rc;
    if (getStringProp(env, val, "rootDir", alloc)) |rd| {
        defer rd.deinit(alloc);
        if (dupeRecorded(alloc, rd.bytes, owned)) |d| cfg.root_dir = d;
    }
    if (getProp(env, val, "define")) |def_obj| {
        parseDefines(env, def_obj, alloc, owned, owned_defines);
        cfg.defines = owned_defines.items;
    }

    if (getProp(env, val, "jsc")) |jsc| {
        if (getBoolProp(env, jsc, "declaration")) |d| cfg.declaration = d;
        if (getBoolProp(env, jsc, "emitDeclarationOnly")) |edo| cfg.emit_declaration_only = edo;
        if (getBoolProp(env, jsc, "check")) |chk| cfg.check = chk;
        if (getBoolProp(env, jsc, "keepClassNames")) |kcn| cfg.keep_class_names = kcn;
        if (getStringProp(env, jsc, "baseUrl", alloc)) |bu| {
            defer bu.deinit(alloc);
            if (dupeRecorded(alloc, bu.bytes, owned)) |d| cfg.base_url = d;
        }
        if (getProp(env, jsc, "paths")) |paths_obj| {
            parsePaths(env, paths_obj, alloc, owned, owned_paths);
            cfg.paths = owned_paths.items;
        }
        if (getStringProp(env, jsc, "target", alloc)) |t| {
            defer t.deinit(alloc);
            if (std.mem.eql(u8, t.bytes, "es2020")) cfg.target = .es2020 else if (std.mem.eql(u8, t.bytes, "es2022")) cfg.target = .es2022 else if (std.mem.eql(u8, t.bytes, "es2024")) cfg.target = .es2024 else if (std.mem.eql(u8, t.bytes, "esnext")) cfg.target = .esnext;
        }
        if (getProp(env, jsc, "parser")) |parser| {
            if (getStringProp(env, parser, "syntax", alloc)) |syntax| {
                defer syntax.deinit(alloc);
                if (std.mem.eql(u8, syntax.bytes, "ecmascript")) cfg.parser.syntax = .ecmascript else if (std.mem.eql(u8, syntax.bytes, "typescript")) cfg.parser.syntax = .typescript;
            }
            switch (cfg.parser.syntax) {
                .typescript => if (getBoolProp(env, parser, "tsx")) |tsx| {
                    cfg.parser.jsx = tsx;
                },
                .ecmascript => if (getBoolProp(env, parser, "jsx")) |jsx| {
                    cfg.parser.jsx = jsx;
                },
            }
            if (getBoolProp(env, parser, "decorators")) |dec| cfg.parser.decorators = dec;
        }
        if (getProp(env, jsc, "transform")) |tr| {
            if (getBoolProp(env, tr, "legacyDecorator")) |legacy| cfg.transform.legacy_decorator = legacy;
            if (getBoolProp(env, tr, "decoratorMetadata")) |meta| cfg.transform.decorator_metadata = meta;
            if (getBoolProp(env, tr, "treatConstEnumAsEnum")) |tce| cfg.transform.treat_const_enum_as_enum = tce;
            if (getProp(env, tr, "react")) |react| {
                if (getStringProp(env, react, "runtime", alloc)) |rt| {
                    defer rt.deinit(alloc);
                    if (std.mem.eql(u8, rt.bytes, "automatic_dev") or std.mem.eql(u8, rt.bytes, "jsxdev")) {
                        cfg.transform.react.jsx_runtime = .automatic_dev;
                    } else if (std.mem.eql(u8, rt.bytes, "automatic")) {
                        cfg.transform.react.jsx_runtime = .automatic;
                    } else if (std.mem.eql(u8, rt.bytes, "classic")) {
                        cfg.transform.react.jsx_runtime = .classic;
                    }
                }
                if (getBoolProp(env, react, "refresh")) |rf| cfg.transform.react.refresh = rf;
                if (getBoolProp(env, react, "compiler")) |enabled| {
                    cfg.transform.react.compiler = .{ .enabled = enabled, .target = .@"19" };
                } else if (getProp(env, react, "compiler")) |rc| {
                    var rc_cfg = core.config.ReactCompilerConfig{ .enabled = true, .target = .@"19" };
                    if (getBoolProp(env, rc, "enabled")) |en| rc_cfg.enabled = en;
                    if (getStringProp(env, rc, "target", alloc)) |t| {
                        defer t.deinit(alloc);
                        if (std.mem.eql(u8, t.bytes, "17")) rc_cfg.target = .@"17" else if (std.mem.eql(u8, t.bytes, "18")) rc_cfg.target = .@"18" else if (std.mem.eql(u8, t.bytes, "19")) rc_cfg.target = .@"19";
                    }
                    cfg.transform.react.compiler = rc_cfg;
                }
                if (getStringProp(env, react, "factory", alloc)) |f| {
                    defer f.deinit(alloc);
                    if (dupeRecorded(alloc, f.bytes, owned)) |d| cfg.transform.react.jsx_factory = d;
                }
                if (getStringProp(env, react, "fragment", alloc)) |f| {
                    defer f.deinit(alloc);
                    if (dupeRecorded(alloc, f.bytes, owned)) |d| cfg.transform.react.jsx_fragment = d;
                }
                if (getStringProp(env, react, "importSource", alloc)) |f| {
                    defer f.deinit(alloc);
                    if (dupeRecorded(alloc, f.bytes, owned)) |d| cfg.transform.react.jsx_import_source = d;
                }
            }
        }
    }

    if (getProp(env, val, "module")) |module| {
        if (getStringProp(env, module, "type", alloc)) |mt| {
            defer mt.deinit(alloc);
            if (std.mem.eql(u8, mt.bytes, "esm")) {
                cfg.module.target = .esm;
            }
        }
        if (getBoolProp(env, module, "strict")) |strict| cfg.module.strict = strict;
        if (getBoolProp(env, module, "noInterop")) |no_interop| cfg.module.es_module_interop = !no_interop;
    }

    return cfg;
}

var io_state: std.atomic.Value(u8) = .init(0); // 0 = uninit, 2 = initializing, 1 = ready
var io_threaded: ?std.Io.Threaded = null;

fn getIo() std.Io {
    if (io_state.load(.acquire) == 1) return io_threaded.?.io();
    while (true) {
        if (io_state.cmpxchgWeak(0, 2, .acq_rel, .acquire) == null) break;
        if (io_state.load(.acquire) == 1) return io_threaded.?.io();
        std.atomic.spinLoopHint();
    }
    io_threaded = std.Io.Threaded.init(std.heap.c_allocator, .{});
    io_state.store(1, .release);
    return io_threaded.?.io();
}

fn createString(env: napi_env, bytes: []const u8) ?napi_value {
    var v: napi_value = null;
    if (!ok(c.napi_create_string_utf8(env, bytes.ptr, bytes.len, &v))) return null;
    return v;
}

fn setProp(env: napi_env, obj: napi_value, name: [:0]const u8, val: napi_value) bool {
    return ok(c.napi_set_named_property(env, obj, name.ptr, val));
}

const CompileResult = core.compiler.CompileResult;

fn hasErrorDiagnostics(diags: []const diagnostics.Diagnostic) bool {
    for (diags) |d| {
        if (d.severity == .err) return true;
    }
    return false;
}

fn firstErrorMessage(alloc: std.mem.Allocator, result: CompileResult) ?[]u8 {
    return diagnostics.formatErrorSummaryAlloc(alloc, result.diagnostics) catch
        (alloc.dupe(u8, "transform failed") catch null);
}

fn buildDiagnosticsArray(env: napi_env, diags: []const diagnostics.Diagnostic) ?napi_value {
    var diags_arr: napi_value = null;
    if (!ok(c.napi_create_array_with_length(env, diags.len, &diags_arr))) return null;
    for (diags, 0..) |d, i| {
        var dobj: napi_value = null;
        if (!ok(c.napi_create_object(env, &dobj))) return null;
        _ = setProp(env, dobj, "message", createString(env, d.message) orelse return null);
        _ = setProp(env, dobj, "filename", createString(env, d.filename) orelse return null);
        _ = setProp(env, dobj, "severity", createString(env, @tagName(d.severity)) orelse return null);
        var line_val: napi_value = null;
        if (!ok(c.napi_create_uint32(env, d.line, &line_val))) return null;
        if (!setProp(env, dobj, "line", line_val)) return null;
        var col_val: napi_value = null;
        if (!ok(c.napi_create_uint32(env, d.col, &col_val))) return null;
        if (!setProp(env, dobj, "column", col_val)) return null;
        if (d.source_line) |sl| {
            if (!setProp(env, dobj, "sourceLine", createString(env, sl) orelse return null)) return null;
        }
        var len_val: napi_value = null;
        if (!ok(c.napi_create_uint32(env, d.len, &len_val))) return null;
        if (!setProp(env, dobj, "length", len_val)) return null;
        if (!ok(c.napi_set_element(env, diags_arr, @intCast(i), dobj))) return null;
    }
    return diags_arr;
}

fn throwErrorWithDiagnostics(env: napi_env, msg: []const u8, diags: []const diagnostics.Diagnostic) napi_value {
    const msg_val = createString(env, msg) orelse return throwError(env, "transform failed");
    var err_val: napi_value = null;
    if (!ok(c.napi_create_error(env, null, msg_val, &err_val))) {
        return throwError(env, "transform failed");
    }
    if (buildDiagnosticsArray(env, diags)) |diags_arr| {
        _ = setProp(env, err_val, "diagnostics", diags_arr);
    }
    _ = c.napi_throw(env, err_val);
    return null;
}

fn rejectFallback(env: napi_env, deferred: c.napi_deferred) void {
    var null_val: napi_value = null;
    _ = c.napi_get_null(env, &null_val);
    _ = c.napi_reject_deferred(env, deferred, null_val);
}

fn rejectWithDiagnostics(env: napi_env, deferred: c.napi_deferred, msg: []const u8, diags: []const diagnostics.Diagnostic) void {
    const msg_val = createString(env, msg) orelse {
        rejectFallback(env, deferred);
        return;
    };
    var err_val: napi_value = null;
    if (!ok(c.napi_create_error(env, null, msg_val, &err_val))) {
        rejectFallback(env, deferred);
        return;
    }
    if (buildDiagnosticsArray(env, diags)) |diags_arr| {
        _ = setProp(env, err_val, "diagnostics", diags_arr);
    }
    _ = c.napi_reject_deferred(env, deferred, err_val);
}

fn buildResultObject(env: napi_env, filename: []const u8, result: CompileResult) ?napi_value {
    var obj: napi_value = null;
    if (!ok(c.napi_create_object(env, &obj))) return null;

    const fn_val = createString(env, filename) orelse return null;
    if (!setProp(env, obj, "filename", fn_val)) return null;

    const code_val = createString(env, result.code) orelse return null;
    if (!setProp(env, obj, "code", code_val)) return null;

    if (result.map) |m| {
        const map_val = createString(env, m) orelse return null;
        if (!setProp(env, obj, "map", map_val)) return null;
    } else {
        var null_val: napi_value = null;
        if (!ok(c.napi_get_null(env, &null_val))) return null;
        if (!setProp(env, obj, "map", null_val)) return null;
    }

    if (result.declarations) |decl| {
        const decl_val = createString(env, decl) orelse return null;
        if (!setProp(env, obj, "declaration", decl_val)) return null;
    } else {
        var null_val: napi_value = null;
        if (!ok(c.napi_get_null(env, &null_val))) return null;
        if (!setProp(env, obj, "declaration", null_val)) return null;
    }

    const diags_arr = buildDiagnosticsArray(env, result.diagnostics) orelse return null;
    if (!setProp(env, obj, "diagnostics", diags_arr)) return null;
    return obj;
}

const ParsedArgs = struct {
    filename: OwnedString,
    source: OwnedString,
    cfg: config.Config,
    owned_cfg_strings: [][]u8 = &.{},
    owned_paths: []config.PathAlias = &.{},
    owned_defines: []config.DefineEntry = &.{},

    fn deinit(self: ParsedArgs, alloc: std.mem.Allocator) void {
        self.filename.deinit(alloc);
        self.source.deinit(alloc);
        for (self.owned_cfg_strings) |s| alloc.free(s);
        alloc.free(self.owned_cfg_strings);
        alloc.free(self.owned_paths);
        alloc.free(self.owned_defines);
    }
};

fn dupeRecorded(alloc: std.mem.Allocator, bytes: []const u8, owned: *std.ArrayListUnmanaged([]u8)) ?[]u8 {
    const d = alloc.dupe(u8, bytes) catch return null;
    owned.append(alloc, d) catch {
        alloc.free(d);
        return null;
    };
    return d;
}

const ArgsError = error{
    FilenameNotString,
    FilenameTooLarge,
    SourceNotString,
    SourceTooLarge,
    OutOfMemory,
    NapiFailed,
};

fn argsErrorMessage(err: ArgsError) []const u8 {
    return switch (err) {
        error.FilenameNotString => "transform: filename must be a string",
        error.FilenameTooLarge => "transform: filename exceeds 64 MiB limit",
        error.SourceNotString => "transform: sourceText must be a string",
        error.SourceTooLarge => "transform: sourceText exceeds 64 MiB limit",
        error.OutOfMemory => "transform: out of memory",
        error.NapiFailed => "transform: failed to read arguments",
    };
}

fn parseArgs(env: napi_env, info: c.napi_callback_info, alloc: std.mem.Allocator) ArgsError!ParsedArgs {
    var argc: usize = 3;
    var argv: [3]napi_value = .{ null, null, null };
    var this: napi_value = null;
    if (!ok(c.napi_get_cb_info(env, info, &argc, &argv, &this, null))) return error.NapiFailed;

    const filename_owned: OwnedString = blk: {
        if (argc > 0) {
            break :blk getArgString(env, argv[0], alloc) catch |err| switch (err) {
                error.NotString => return error.FilenameNotString,
                error.TooLarge => return error.FilenameTooLarge,
                error.OutOfMemory => return error.OutOfMemory,
                error.NapiFailed => return error.NapiFailed,
            };
        }
        const duped = alloc.dupe(u8, "input.ts") catch return error.OutOfMemory;
        break :blk OwnedString{ .bytes = duped, .alloc_len = duped.len };
    };
    errdefer filename_owned.deinit(alloc);

    const source_owned: OwnedString = blk: {
        if (argc > 1) {
            break :blk getArgString(env, argv[1], alloc) catch |err| switch (err) {
                error.NotString => return error.SourceNotString,
                error.TooLarge => return error.SourceTooLarge,
                error.OutOfMemory => return error.OutOfMemory,
                error.NapiFailed => return error.NapiFailed,
            };
        }
        break :blk OwnedString{ .bytes = "", .alloc_len = 0 };
    };
    errdefer source_owned.deinit(alloc);

    var owned_strings = std.ArrayListUnmanaged([]u8).empty;
    errdefer {
        for (owned_strings.items) |s| alloc.free(s);
        owned_strings.deinit(alloc);
    }
    var owned_paths = std.ArrayListUnmanaged(config.PathAlias).empty;
    errdefer owned_paths.deinit(alloc);
    var owned_defines = std.ArrayListUnmanaged(config.DefineEntry).empty;
    errdefer owned_defines.deinit(alloc);
    var cfg = config.Config{};
    if (argc > 2 and argv[2] != null) cfg = parseOptions(env, argv[2], alloc, &owned_strings, &owned_paths, &owned_defines);

    const paths_slice = try owned_paths.toOwnedSlice(alloc);
    errdefer alloc.free(paths_slice);
    cfg.paths = paths_slice;
    const defines_slice = try owned_defines.toOwnedSlice(alloc);
    errdefer alloc.free(defines_slice);
    cfg.defines = defines_slice;

    return .{
        .filename = filename_owned,
        .source = source_owned,
        .cfg = cfg,
        .owned_cfg_strings = try owned_strings.toOwnedSlice(alloc),
        .owned_paths = paths_slice,
        .owned_defines = defines_slice,
    };
}

threadlocal var tl_arena: std.heap.ArenaAllocator = .init(std.heap.c_allocator);

fn transformCallback(env: napi_env, info: c.napi_callback_info) callconv(.c) napi_value {
    const alloc = std.heap.c_allocator;

    const args = parseArgs(env, info, alloc) catch |err| return throwError(env, argsErrorMessage(err));
    defer args.deinit(alloc);

    const result = core.compiler.compileWithArena(args.source.bytes, args.filename.bytes, args.cfg, getIo(), alloc, &tl_arena) catch |err| {
        const msg = std.fmt.allocPrint(alloc, "transform failed: {s}", .{@errorName(err)}) catch {
            return throwError(env, "transform failed");
        };
        defer alloc.free(msg);
        return throwErrorAlloc(env, alloc, msg);
    };

    if (firstErrorMessage(alloc, result)) |msg| {
        defer if (msg.len > 0) alloc.free(msg);
        defer result.deinit(alloc);
        return throwErrorWithDiagnostics(env, msg, result.diagnostics);
    }
    defer result.deinit(alloc);

    return buildResultObject(env, args.filename.bytes, result) orelse
        throwError(env, "transform: failed to create result");
}

const AsyncBox = struct {
    filename: OwnedString,
    source: OwnedString,
    cfg: config.Config,
    owned_cfg_strings: [][]u8 = &.{},
    owned_paths: []config.PathAlias = &.{},
    owned_defines: []config.DefineEntry = &.{},
    read_file: bool = false,
    deferred: c.napi_deferred,
    work: c.napi_async_work = null,
    result: ?CompileResult = null,
    err_msg: ?[]u8 = null,

    fn deinitOwned(self: *AsyncBox, alloc: std.mem.Allocator) void {
        self.filename.deinit(alloc);
        self.source.deinit(alloc);
        for (self.owned_cfg_strings) |s| alloc.free(s);
        alloc.free(self.owned_cfg_strings);
        alloc.free(self.owned_paths);
        alloc.free(self.owned_defines);
    }
};

fn readSourceFile(alloc: std.mem.Allocator, path: []const u8) ![]u8 {
    return std.Io.Dir.cwd().readFileAlloc(getIo(), path, alloc, std.Io.Limit.limited(MAX_STRING_BYTES));
}

fn parseFileArgs(env: napi_env, info: c.napi_callback_info, alloc: std.mem.Allocator) ArgsError!ParsedArgs {
    var argc: usize = 2;
    var argv: [2]napi_value = .{ null, null };
    var this: napi_value = null;
    if (!ok(c.napi_get_cb_info(env, info, &argc, &argv, &this, null))) return error.NapiFailed;

    if (argc == 0) return error.FilenameNotString;
    const filename_owned = getArgString(env, argv[0], alloc) catch |err| switch (err) {
        error.NotString => return error.FilenameNotString,
        error.TooLarge => return error.FilenameTooLarge,
        error.OutOfMemory => return error.OutOfMemory,
        error.NapiFailed => return error.NapiFailed,
    };
    errdefer filename_owned.deinit(alloc);

    var owned_strings = std.ArrayListUnmanaged([]u8).empty;
    errdefer {
        for (owned_strings.items) |s| alloc.free(s);
        owned_strings.deinit(alloc);
    }
    var owned_paths = std.ArrayListUnmanaged(config.PathAlias).empty;
    errdefer owned_paths.deinit(alloc);
    var owned_defines = std.ArrayListUnmanaged(config.DefineEntry).empty;
    errdefer owned_defines.deinit(alloc);
    var cfg = config.Config{};
    if (argc > 1 and argv[1] != null) cfg = parseOptions(env, argv[1], alloc, &owned_strings, &owned_paths, &owned_defines);

    const paths_slice = try owned_paths.toOwnedSlice(alloc);
    errdefer alloc.free(paths_slice);
    cfg.paths = paths_slice;
    const defines_slice = try owned_defines.toOwnedSlice(alloc);
    errdefer alloc.free(defines_slice);
    cfg.defines = defines_slice;

    return .{
        .filename = filename_owned,
        .source = .{ .bytes = "", .alloc_len = 0 },
        .cfg = cfg,
        .owned_cfg_strings = try owned_strings.toOwnedSlice(alloc),
        .owned_paths = paths_slice,
        .owned_defines = defines_slice,
    };
}

fn transformFileCallback(env: napi_env, info: c.napi_callback_info) callconv(.c) napi_value {
    const alloc = std.heap.c_allocator;

    const args = parseFileArgs(env, info, alloc) catch |err| return throwError(env, argsErrorMessage(err));
    defer args.deinit(alloc);

    const source = readSourceFile(alloc, args.filename.bytes) catch |err| {
        const msg = std.fmt.allocPrint(alloc, "transformFile: failed to read '{s}': {s}", .{ args.filename.bytes, @errorName(err) }) catch {
            return throwError(env, "transformFile: failed to read file");
        };
        defer alloc.free(msg);
        return throwErrorAlloc(env, alloc, msg);
    };
    defer alloc.free(source);

    const result = core.compiler.compileWithArena(source, args.filename.bytes, args.cfg, getIo(), alloc, &tl_arena) catch |err| {
        const msg = std.fmt.allocPrint(alloc, "transform failed: {s}", .{@errorName(err)}) catch {
            return throwError(env, "transform failed");
        };
        defer alloc.free(msg);
        return throwErrorAlloc(env, alloc, msg);
    };

    if (firstErrorMessage(alloc, result)) |msg| {
        defer if (msg.len > 0) alloc.free(msg);
        defer result.deinit(alloc);
        return throwErrorWithDiagnostics(env, msg, result.diagnostics);
    }
    defer result.deinit(alloc);

    return buildResultObject(env, args.filename.bytes, result) orelse
        throwError(env, "transform: failed to create result");
}

fn rejectWith(env: napi_env, deferred: c.napi_deferred, msg: []const u8) void {
    const msg_val = createString(env, msg) orelse {
        rejectFallback(env, deferred);
        return;
    };
    var err_val: napi_value = null;
    if (!ok(c.napi_create_error(env, null, msg_val, &err_val))) {
        rejectFallback(env, deferred);
        return;
    }
    _ = c.napi_reject_deferred(env, deferred, err_val);
}

fn asyncExecute(env: napi_env, data: ?*anyopaque) callconv(.c) void {
    _ = env;
    const box: *AsyncBox = @ptrCast(@alignCast(data.?));
    const alloc = std.heap.c_allocator;

    if (box.read_file) {
        const source = readSourceFile(alloc, box.filename.bytes) catch |err| {
            box.err_msg = std.fmt.allocPrint(alloc, "transformFile: failed to read '{s}': {s}", .{ box.filename.bytes, @errorName(err) }) catch
                (alloc.dupe(u8, "transformFile: failed to read file") catch null);
            return;
        };
        box.source = .{ .bytes = source, .alloc_len = source.len };
    }

    box.result = core.compiler.compileWithArena(box.source.bytes, box.filename.bytes, box.cfg, getIo(), alloc, &tl_arena) catch |err| blk: {
        box.err_msg = std.fmt.allocPrint(alloc, "transform failed: {s}", .{@errorName(err)}) catch
            (alloc.dupe(u8, "transform failed") catch null);
        break :blk null;
    };
}

fn asyncComplete(env: napi_env, status: c.napi_status, data: ?*anyopaque) callconv(.c) void {
    const box: *AsyncBox = @ptrCast(@alignCast(data.?));
    const alloc = std.heap.c_allocator;
    defer {
        box.deinitOwned(alloc);
        if (box.err_msg) |m| alloc.free(m);
        if (box.result) |r| r.deinit(alloc);
        if (box.work) |w| _ = c.napi_delete_async_work(env, w);
        alloc.destroy(box);
    }

    if (status != c.napi_ok) {
        rejectWith(env, box.deferred, "transform failed: cancelled");
        return;
    }
    if (box.err_msg) |msg| {
        rejectWith(env, box.deferred, msg);
        return;
    }
    const result = box.result orelse {
        rejectWith(env, box.deferred, "transform failed");
        return;
    };
    if (hasErrorDiagnostics(result.diagnostics)) {
        if (firstErrorMessage(alloc, result)) |msg| {
            defer if (msg.len > 0) alloc.free(msg);
            rejectWithDiagnostics(env, box.deferred, msg, result.diagnostics);
        } else {
            rejectWithDiagnostics(env, box.deferred, "transform failed", result.diagnostics);
        }
        return;
    }
    const obj = buildResultObject(env, box.filename.bytes, result) orelse {
        rejectWith(env, box.deferred, "transform: failed to create result");
        return;
    };
    _ = c.napi_resolve_deferred(env, box.deferred, obj);
}

fn queueAsync(env: napi_env, args: ParsedArgs, read_file: bool, resource: []const u8) napi_value {
    const alloc = std.heap.c_allocator;

    var deferred: c.napi_deferred = null;
    var promise: napi_value = null;
    if (!ok(c.napi_create_promise(env, &deferred, &promise))) {
        args.deinit(alloc);
        return throwError(env, "transform: failed to create promise");
    }

    const box = alloc.create(AsyncBox) catch {
        args.deinit(alloc);
        rejectWith(env, deferred, "transform: out of memory");
        return promise;
    };
    box.* = .{
        .filename = args.filename,
        .source = args.source,
        .cfg = args.cfg,
        .owned_cfg_strings = args.owned_cfg_strings,
        .owned_paths = args.owned_paths,
        .owned_defines = args.owned_defines,
        .read_file = read_file,
        .deferred = deferred,
    };

    const resource_name = createString(env, resource) orelse null;
    if (!ok(c.napi_create_async_work(env, null, resource_name, asyncExecute, asyncComplete, box, &box.work))) {
        box.deinitOwned(alloc);
        alloc.destroy(box);
        rejectWith(env, deferred, "transform: failed to create work");
        return promise;
    }
    if (!ok(c.napi_queue_async_work(env, box.work))) {
        _ = c.napi_delete_async_work(env, box.work);
        box.deinitOwned(alloc);
        alloc.destroy(box);
        rejectWith(env, deferred, "transform: failed to queue work");
        return promise;
    }
    return promise;
}

fn transformAsyncCallback(env: napi_env, info: c.napi_callback_info) callconv(.c) napi_value {
    const alloc = std.heap.c_allocator;
    const args = parseArgs(env, info, alloc) catch |err| return throwError(env, argsErrorMessage(err));
    return queueAsync(env, args, false, "transform");
}

fn transformFileAsyncCallback(env: napi_env, info: c.napi_callback_info) callconv(.c) napi_value {
    const alloc = std.heap.c_allocator;
    const args = parseFileArgs(env, info, alloc) catch |err| return throwError(env, argsErrorMessage(err));
    return queueAsync(env, args, true, "transformFile");
}

export fn napi_register_module_v1(env: napi_env, exports: napi_value) callconv(.c) napi_value {
    var fn_val: napi_value = null;
    if (!ok(c.napi_create_function(env, "transform", c.NAPI_AUTO_LENGTH, transformAsyncCallback, null, &fn_val))) {
        return null;
    }
    if (!ok(c.napi_set_named_property(env, exports, "transform", fn_val))) {
        return null;
    }
    var sync_val: napi_value = null;
    if (!ok(c.napi_create_function(env, "transformSync", c.NAPI_AUTO_LENGTH, transformCallback, null, &sync_val))) {
        return null;
    }
    if (!ok(c.napi_set_named_property(env, exports, "transformSync", sync_val))) {
        return null;
    }
    var file_val: napi_value = null;
    if (!ok(c.napi_create_function(env, "transformFile", c.NAPI_AUTO_LENGTH, transformFileAsyncCallback, null, &file_val))) {
        return null;
    }
    if (!ok(c.napi_set_named_property(env, exports, "transformFile", file_val))) {
        return null;
    }
    var file_sync_val: napi_value = null;
    if (!ok(c.napi_create_function(env, "transformFileSync", c.NAPI_AUTO_LENGTH, transformFileCallback, null, &file_sync_val))) {
        return null;
    }
    if (!ok(c.napi_set_named_property(env, exports, "transformFileSync", file_sync_val))) {
        return null;
    }
    return exports;
}
