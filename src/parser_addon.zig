const std = @import("std");
const ast = @import("ast");
const parser_mod = @import("parser");
const diagnostics = @import("diagnostics");
const c = @import("node_api.zig");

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

fn createString(env: napi_env, s: []const u8) ?napi_value {
    var val: napi_value = null;
    if (!ok(c.napi_create_string_utf8(env, s.ptr, s.len, &val))) return null;
    return val;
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

fn getProp(env: napi_env, obj: napi_value, name: []const u8) ?napi_value {
    var ty: c.napi_valuetype = undefined;
    if (!ok(c.napi_typeof(env, obj, &ty)) or ty != c.napi_object) return null;
    var val: napi_value = null;
    if (!ok(c.napi_get_named_property(env, obj, name.ptr, &val))) return null;
    var vty: c.napi_valuetype = undefined;
    if (!ok(c.napi_typeof(env, val, &vty)) or vty == c.napi_undefined or vty == c.napi_null) return null;
    return val;
}

fn getBoolProp(env: napi_env, obj: napi_value, name: []const u8) ?bool {
    const val = getProp(env, obj, name) orelse return null;
    var b: bool = false;
    if (!ok(c.napi_get_value_bool(env, val, &b))) return null;
    return b;
}

fn getStringProp(env: napi_env, obj: napi_value, name: []const u8, alloc: std.mem.Allocator) ?OwnedString {
    const val = getProp(env, obj, name) orelse return null;
    return getArgString(env, val, alloc) catch null;
}

fn parseOptsFromArg(env: napi_env, filename: []const u8, val: ?napi_value, alloc: std.mem.Allocator) struct { opts: parser_mod.ParseOptions, include_ast: bool } {
    const is_ts_ext = std.mem.endsWith(u8, filename, ".ts") or
        std.mem.endsWith(u8, filename, ".tsx") or
        std.mem.endsWith(u8, filename, ".mts") or
        std.mem.endsWith(u8, filename, ".cts");
    const is_jsx_ext = std.mem.endsWith(u8, filename, ".tsx") or
        std.mem.endsWith(u8, filename, ".jsx");

    var opts = parser_mod.ParseOptions{
        .typescript = is_ts_ext,
        .jsx = is_jsx_ext,
        .decorators = true,
        .source_type = .module,
    };
    var include_ast = false;

    const obj = val orelse return .{ .opts = opts, .include_ast = include_ast };
    if (getBoolProp(env, obj, "typescript")) |b| opts.typescript = b;
    if (getBoolProp(env, obj, "jsx")) |b| opts.jsx = b;
    if (getBoolProp(env, obj, "decorators")) |b| opts.decorators = b;
    if (getBoolProp(env, obj, "ast")) |b| include_ast = b;
    if (getStringProp(env, obj, "sourceType", alloc)) |st| {
        defer st.deinit(alloc);
        if (std.mem.eql(u8, st.bytes, "script")) {
            opts.source_type = .script;
        } else if (std.mem.eql(u8, st.bytes, "module")) {
            opts.source_type = .module;
        }
    }
    return .{ .opts = opts, .include_ast = include_ast };
}

const OwnedDiag = struct {
    severity: diagnostics.Severity,
    message: []const u8,
    line: u32,
    col: u32,
    len: u32,
};

const ParseResult = struct {
    ok: bool = false,
    node_count: usize = 0,
    has_decorators: bool = false,
    has_module_specifiers: bool = false,
    source_type: ast.SourceType = .module,
    errors: usize = 0,
    warnings: usize = 0,
    diags: []OwnedDiag = &.{},
    ast_json: ?[]const u8 = null,

    fn deinit(self: *ParseResult, alloc: std.mem.Allocator) void {
        for (self.diags) |d| alloc.free(d.message);
        if (self.diags.len > 0) alloc.free(self.diags);
        if (self.ast_json) |aj| alloc.free(aj);
        self.diags = &.{};
        self.ast_json = null;
    }
};

fn runParse(source: []const u8, filename: []const u8, opts: parser_mod.ParseOptions, include_ast: bool, alloc: std.mem.Allocator) !ParseResult {
    var backing = std.heap.ArenaAllocator.init(alloc);
    defer backing.deinit();
    const a = backing.allocator();

    var node_arena = ast.Arena.init(a);
    var diags = diagnostics.DiagnosticList{};
    var p = parser_mod.Parser.init(source, filename, &node_arena, a, &diags, opts);
    const prog_id = p.parseProgram() catch |err| blk: {
        if (err == error.OutOfMemory) return err;
        break :blk null;
    };

    var ast_json: ?[]const u8 = null;
    errdefer if (ast_json) |aj| alloc.free(aj);
    if (include_ast) {
        if (prog_id) |pid| {
            var buf = std.ArrayListUnmanaged(u8).empty;
            defer buf.deinit(alloc);
            try writeEstreeNode(&node_arena, pid, alloc, &buf);
            ast_json = try buf.toOwnedSlice(alloc);
        }
    }

    var owned_diags = try alloc.alloc(OwnedDiag, diags.items.items.len);
    var initialized: usize = 0;
    errdefer {
        for (owned_diags[0..initialized]) |d| alloc.free(d.message);
        alloc.free(owned_diags);
    }

    var err_count: usize = 0;
    var warn_count: usize = 0;
    for (diags.items.items, 0..) |d, i| {
        switch (d.severity) {
            .err => err_count += 1,
            .warn => warn_count += 1,
            .hint => {},
        }
        owned_diags[i] = .{
            .severity = d.severity,
            .message = try alloc.dupe(u8, d.message),
            .line = d.line,
            .col = d.col,
            .len = d.len,
        };
        initialized += 1;
    }

    return .{
        .ok = err_count == 0 and !p.step_budget_exceeded,
        .node_count = node_arena.nodes.items.len,
        .has_decorators = p.saw_decorators,
        .has_module_specifiers = p.saw_module_specifier,
        .source_type = opts.source_type,
        .errors = err_count,
        .warnings = warn_count,
        .diags = owned_diags,
        .ast_json = ast_json,
    };
}

fn appendJsonStr(out: *std.ArrayListUnmanaged(u8), alloc: std.mem.Allocator, s: []const u8) !void {
    try out.append(alloc, '"');
    for (s) |ch| switch (ch) {
        '"' => try out.appendSlice(alloc, "\\\""),
        '\\' => try out.appendSlice(alloc, "\\\\"),
        '\n' => try out.appendSlice(alloc, "\\n"),
        '\r' => try out.appendSlice(alloc, "\\r"),
        '\t' => try out.appendSlice(alloc, "\\t"),
        0x08 => try out.appendSlice(alloc, "\\b"),
        0x0C => try out.appendSlice(alloc, "\\f"),
        0x00...0x07, 0x0B, 0x0E...0x1F => {
            const hex = "0123456789abcdef";
            try out.appendSlice(alloc, &.{ '\\', 'u', '0', '0', hex[ch >> 4], hex[ch & 0xf] });
        },
        else => try out.append(alloc, ch),
    };
    try out.append(alloc, '"');
}

fn appendFmt(out: *std.ArrayListUnmanaged(u8), alloc: std.mem.Allocator, comptime fmt: []const u8, args: anytype) !void {
    const s = try std.fmt.allocPrint(alloc, fmt, args);
    defer alloc.free(s);
    try out.appendSlice(alloc, s);
}

fn writeEstreeNode(arena: *const ast.Arena, id: ast.NodeId, alloc: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8)) anyerror!void {
    const node = arena.get(id);
    const sp = node.span();
    switch (node.*) {
        .program => |p| {
            try appendFmt(out, alloc, "{{\"type\":\"Program\",\"start\":{d},\"end\":{d},\"sourceType\":\"{s}\",\"body\":[", .{ sp.start, sp.end, @tagName(p.source_type) });
            for (p.body, 0..) |sid, i| {
                if (i > 0) try out.append(alloc, ',');
                try writeEstreeNode(arena, sid, alloc, out);
            }
            try out.appendSlice(alloc, "]}");
        },
        .block => |b| {
            try appendFmt(out, alloc, "{{\"type\":\"BlockStatement\",\"start\":{d},\"end\":{d},\"body\":[", .{ sp.start, sp.end });
            for (b.body, 0..) |sid, i| {
                if (i > 0) try out.append(alloc, ',');
                try writeEstreeNode(arena, sid, alloc, out);
            }
            try out.appendSlice(alloc, "]}");
        },
        .var_decl => |vd| {
            try appendFmt(out, alloc, "{{\"type\":\"VariableDeclaration\",\"start\":{d},\"end\":{d},\"kind\":\"{s}\",\"declarations\":[", .{ sp.start, sp.end, @tagName(vd.kind) });
            for (vd.declarators, 0..) |d, i| {
                if (i > 0) try out.append(alloc, ',');
                try appendFmt(out, alloc, "{{\"type\":\"VariableDeclarator\",\"start\":{d},\"end\":{d},\"id\":", .{ d.span.start, d.span.end });
                try writeEstreeNode(arena, d.id, alloc, out);
                try out.appendSlice(alloc, ",\"init\":");
                if (d.init) |init_id| {
                    try writeEstreeNode(arena, init_id, alloc, out);
                } else {
                    try out.appendSlice(alloc, "null");
                }
                try out.append(alloc, '}');
            }
            try out.appendSlice(alloc, "]}");
        },
        .ident => |x| {
            try appendFmt(out, alloc, "{{\"type\":\"Identifier\",\"start\":{d},\"end\":{d},\"name\":", .{ sp.start, sp.end });
            try appendJsonStr(out, alloc, x.name);
            try out.append(alloc, '}');
        },
        .num_lit => |n| {
            try appendFmt(out, alloc, "{{\"type\":\"Literal\",\"start\":{d},\"end\":{d},\"raw\":", .{ sp.start, sp.end });
            try appendJsonStr(out, alloc, n.raw);
            try out.append(alloc, '}');
        },
        .str_lit => |s| {
            try appendFmt(out, alloc, "{{\"type\":\"Literal\",\"start\":{d},\"end\":{d},\"value\":", .{ sp.start, sp.end });
            try appendJsonStr(out, alloc, s.value);
            try out.append(alloc, '}');
        },
        .bool_lit => |b| {
            try appendFmt(out, alloc, "{{\"type\":\"Literal\",\"start\":{d},\"end\":{d},\"value\":{}}}", .{ sp.start, sp.end, b.value });
        },
        .null_lit => {
            try appendFmt(out, alloc, "{{\"type\":\"Literal\",\"start\":{d},\"end\":{d},\"value\":null}}", .{ sp.start, sp.end });
        },
        .expr_stmt => |e| {
            try appendFmt(out, alloc, "{{\"type\":\"ExpressionStatement\",\"start\":{d},\"end\":{d},\"expression\":", .{ sp.start, sp.end });
            try writeEstreeNode(arena, e.expr, alloc, out);
            try out.append(alloc, '}');
        },
        .return_stmt => |r| {
            try appendFmt(out, alloc, "{{\"type\":\"ReturnStatement\",\"start\":{d},\"end\":{d},\"argument\":", .{ sp.start, sp.end });
            if (r.argument) |a| try writeEstreeNode(arena, a, alloc, out) else try out.appendSlice(alloc, "null");
            try out.append(alloc, '}');
        },
        .binary_expr => |b| {
            try appendFmt(out, alloc, "{{\"type\":\"BinaryExpression\",\"start\":{d},\"end\":{d},\"operator\":\"{s}\",\"left\":", .{ sp.start, sp.end, @tagName(b.op) });
            try writeEstreeNode(arena, b.left, alloc, out);
            try out.appendSlice(alloc, ",\"right\":");
            try writeEstreeNode(arena, b.right, alloc, out);
            try out.append(alloc, '}');
        },
        .call_expr => |call| {
            try appendFmt(out, alloc, "{{\"type\":\"CallExpression\",\"start\":{d},\"end\":{d},\"optional\":{},\"callee\":", .{ sp.start, sp.end, call.optional });
            try writeEstreeNode(arena, call.callee, alloc, out);
            try out.appendSlice(alloc, ",\"arguments\":[");
            for (call.args, 0..) |arg, i| {
                if (i > 0) try out.append(alloc, ',');
                try writeEstreeNode(arena, arg.expr, alloc, out);
            }
            try out.appendSlice(alloc, "]}");
        },
        .fn_decl => |f| {
            try appendFmt(out, alloc, "{{\"type\":\"FunctionDeclaration\",\"start\":{d},\"end\":{d},\"async\":{},\"generator\":{},\"id\":", .{ sp.start, sp.end, f.is_async, f.is_generator });
            if (f.id) |fid| try writeEstreeNode(arena, fid, alloc, out) else try out.appendSlice(alloc, "null");
            try out.appendSlice(alloc, ",\"params\":[");
            for (f.params, 0..) |pid, i| {
                if (i > 0) try out.append(alloc, ',');
                try writeEstreeNode(arena, pid, alloc, out);
            }
            try out.appendSlice(alloc, "],\"body\":");
            try writeEstreeNode(arena, f.body, alloc, out);
            try out.append(alloc, '}');
        },
        .export_decl => |exp| {
            try appendFmt(out, alloc, "{{\"type\":\"ExportDeclaration\",\"start\":{d},\"end\":{d},\"declaration\":", .{ sp.start, sp.end });
            switch (exp.kind) {
                .decl => |d| try writeEstreeNode(arena, d, alloc, out),
                .default_decl => |d| try writeEstreeNode(arena, d, alloc, out),
                .default_expr => |d| try writeEstreeNode(arena, d, alloc, out),
                else => try out.appendSlice(alloc, "null"),
            }
            try out.append(alloc, '}');
        },
        else => {
            try appendFmt(out, alloc, "{{\"type\":\"{s}\",\"start\":{d},\"end\":{d}}}", .{ @tagName(node.*), sp.start, sp.end });
        },
    }
}

fn buildResultObject(env: napi_env, res: *const ParseResult) ?napi_value {
    var obj: napi_value = null;
    if (!ok(c.napi_create_object(env, &obj))) return null;

    var ok_val: napi_value = null;
    if (!ok(c.napi_get_boolean(env, res.ok, &ok_val))) return null;
    _ = c.napi_set_named_property(env, obj, "ok", ok_val);

    var dec_val: napi_value = null;
    if (!ok(c.napi_get_boolean(env, res.has_decorators, &dec_val))) return null;
    _ = c.napi_set_named_property(env, obj, "hasDecorators", dec_val);

    var mod_val: napi_value = null;
    if (!ok(c.napi_get_boolean(env, res.has_module_specifiers, &mod_val))) return null;
    _ = c.napi_set_named_property(env, obj, "hasModuleSpecifiers", mod_val);

    var nc_val: napi_value = null;
    if (!ok(c.napi_create_uint32(env, @intCast(res.node_count), &nc_val))) return null;
    _ = c.napi_set_named_property(env, obj, "nodeCount", nc_val);

    var err_val: napi_value = null;
    if (!ok(c.napi_create_uint32(env, @intCast(res.errors), &err_val))) return null;
    _ = c.napi_set_named_property(env, obj, "errors", err_val);

    var warn_val: napi_value = null;
    if (!ok(c.napi_create_uint32(env, @intCast(res.warnings), &warn_val))) return null;
    _ = c.napi_set_named_property(env, obj, "warnings", warn_val);

    if (createString(env, @tagName(res.source_type))) |st_val| {
        _ = c.napi_set_named_property(env, obj, "sourceType", st_val);
    }
    if (res.ast_json) |aj| {
        if (createString(env, aj)) |aj_val| {
            _ = c.napi_set_named_property(env, obj, "astJson", aj_val);
        }
    }

    var diag_arr: napi_value = null;
    if (ok(c.napi_create_array_with_length(env, res.diags.len, &diag_arr))) {
        for (res.diags, 0..) |d, i| {
            var dobj: napi_value = null;
            if (!ok(c.napi_create_object(env, &dobj))) continue;
            if (createString(env, switch (d.severity) {
                .err => "error",
                .warn => "warning",
                .hint => "hint",
            })) |sv| _ = c.napi_set_named_property(env, dobj, "severity", sv);
            if (createString(env, d.message)) |mv| _ = c.napi_set_named_property(env, dobj, "message", mv);
            var lv: napi_value = null;
            if (ok(c.napi_create_uint32(env, d.line, &lv))) _ = c.napi_set_named_property(env, dobj, "line", lv);
            var cv: napi_value = null;
            if (ok(c.napi_create_uint32(env, d.col, &cv))) _ = c.napi_set_named_property(env, dobj, "col", cv);
            var lenv: napi_value = null;
            if (ok(c.napi_create_uint32(env, d.len, &lenv))) _ = c.napi_set_named_property(env, dobj, "len", lenv);
            _ = c.napi_set_element(env, diag_arr, @intCast(i), dobj);
        }
        _ = c.napi_set_named_property(env, obj, "diagnostics", diag_arr);
    }

    return obj;
}

const ParsedCallArgs = struct {
    filename: OwnedString,
    source: OwnedString,
    opts: parser_mod.ParseOptions,
    include_ast: bool,

    fn deinit(self: ParsedCallArgs, alloc: std.mem.Allocator) void {
        self.filename.deinit(alloc);
        self.source.deinit(alloc);
    }
};

const ExtractArgsError = error{
    ReadArgsFailed,
    MissingArgs,
    FilenameNotString,
    SourceNotString,
};

fn extractArgsErrorMsg(err: ExtractArgsError) []const u8 {
    return switch (err) {
        error.ReadArgsFailed => "parse: failed to read arguments",
        error.MissingArgs => "parse(filename, source, options?) requires at least 2 arguments",
        error.FilenameNotString => "parse: filename must be a string",
        error.SourceNotString => "parse: source must be a string",
    };
}

fn extractArgs(env: napi_env, info: c.napi_callback_info, alloc: std.mem.Allocator) ExtractArgsError!ParsedCallArgs {
    var argc: usize = 3;
    var argv: [3]napi_value = .{ null, null, null };
    var this_arg: napi_value = null;
    if (!ok(c.napi_get_cb_info(env, info, &argc, &argv, &this_arg, null))) {
        return error.ReadArgsFailed;
    }
    if (argc < 2) {
        return error.MissingArgs;
    }
    const filename = getArgString(env, argv[0], alloc) catch return error.FilenameNotString;
    errdefer filename.deinit(alloc);
    const source = getArgString(env, argv[1], alloc) catch return error.SourceNotString;
    const parsed_opts = parseOptsFromArg(env, filename.bytes, if (argc >= 3) argv[2] else null, alloc);
    return .{ .filename = filename, .source = source, .opts = parsed_opts.opts, .include_ast = parsed_opts.include_ast };
}

fn parseSyncCallback(env: napi_env, info: c.napi_callback_info) callconv(.c) napi_value {
    const alloc = std.heap.c_allocator;
    const args = extractArgs(env, info, alloc) catch |err| return throwError(env, extractArgsErrorMsg(err));
    defer args.deinit(alloc);

    var res = runParse(args.source.bytes, args.filename.bytes, args.opts, args.include_ast, alloc) catch {
        return throwError(env, "parseSync: out of memory");
    };
    defer res.deinit(alloc);

    return buildResultObject(env, &res) orelse throwError(env, "parseSync: failed to construct result");
}

const AsyncParseWork = struct {
    filename: []const u8,
    source: []const u8,
    opts: parser_mod.ParseOptions,
    include_ast: bool,
    result: ?ParseResult = null,
    err_msg: ?[]const u8 = null,
    deferred: c.napi_deferred = null,
    work: c.napi_async_work = null,
};

fn asyncExecute(_: napi_env, data: ?*anyopaque) callconv(.c) void {
    const box: *AsyncParseWork = @ptrCast(@alignCast(data.?));
    box.result = runParse(box.source, box.filename, box.opts, box.include_ast, std.heap.c_allocator) catch {
        box.err_msg = "parse: out of memory";
        return;
    };
}

fn rejectWith(env: napi_env, deferred: c.napi_deferred, msg: []const u8) void {
    const s = createString(env, msg) orelse {
        var null_val: napi_value = null;
        _ = c.napi_get_null(env, &null_val);
        _ = c.napi_reject_deferred(env, deferred, null_val);
        return;
    };
    var err_val: napi_value = null;
    if (ok(c.napi_create_error(env, null, s, &err_val))) {
        _ = c.napi_reject_deferred(env, deferred, err_val);
    } else {
        var null_val: napi_value = null;
        _ = c.napi_get_null(env, &null_val);
        _ = c.napi_reject_deferred(env, deferred, null_val);
    }
}

fn asyncComplete(env: napi_env, status: napi_status, data: ?*anyopaque) callconv(.c) void {
    const alloc = std.heap.c_allocator;
    const box: *AsyncParseWork = @ptrCast(@alignCast(data.?));
    defer {
        if (box.work != null) _ = c.napi_delete_async_work(env, box.work);
        if (box.result) |*r| r.deinit(alloc);
        alloc.free(box.filename);
        alloc.free(box.source);
        alloc.destroy(box);
    }

    if (!ok(status)) {
        rejectWith(env, box.deferred, "parse: async work failed");
        return;
    }
    if (box.err_msg) |msg| {
        rejectWith(env, box.deferred, msg);
        return;
    }
    const obj = buildResultObject(env, &box.result.?) orelse {
        rejectWith(env, box.deferred, "parse: failed to construct result");
        return;
    };
    _ = c.napi_resolve_deferred(env, box.deferred, obj);
}

fn parseAsyncCallback(env: napi_env, info: c.napi_callback_info) callconv(.c) napi_value {
    const alloc = std.heap.c_allocator;
    var deferred: c.napi_deferred = null;
    var promise: napi_value = null;
    if (!ok(c.napi_create_promise(env, &deferred, &promise))) {
        return throwError(env, "parse: failed to create promise");
    }

    const args = extractArgs(env, info, alloc) catch |err| {
        rejectWith(env, deferred, extractArgsErrorMsg(err));
        return promise;
    };
    defer args.deinit(alloc);

    const box = alloc.create(AsyncParseWork) catch {
        rejectWith(env, deferred, "parse: out of memory");
        return promise;
    };
    box.* = .{
        .filename = alloc.dupe(u8, args.filename.bytes) catch {
            alloc.destroy(box);
            rejectWith(env, deferred, "parse: out of memory");
            return promise;
        },
        .source = undefined,
        .opts = args.opts,
        .include_ast = args.include_ast,
        .deferred = deferred,
    };
    box.source = alloc.dupe(u8, args.source.bytes) catch {
        alloc.free(box.filename);
        alloc.destroy(box);
        rejectWith(env, deferred, "parse: out of memory");
        return promise;
    };

    const resource_name = createString(env, "parse") orelse null;
    if (!ok(c.napi_create_async_work(env, null, resource_name, asyncExecute, asyncComplete, box, &box.work))) {
        alloc.free(box.filename);
        alloc.free(box.source);
        alloc.destroy(box);
        rejectWith(env, deferred, "parse: failed to create work");
        return promise;
    }
    if (!ok(c.napi_queue_async_work(env, box.work))) {
        _ = c.napi_delete_async_work(env, box.work);
        alloc.free(box.filename);
        alloc.free(box.source);
        alloc.destroy(box);
        rejectWith(env, deferred, "parse: failed to queue work");
        return promise;
    }
    return promise;
}

export fn napi_register_module_v1(env: napi_env, exports: napi_value) callconv(.c) napi_value {
    var fn_val: napi_value = null;
    if (!ok(c.napi_create_function(env, "parse", c.NAPI_AUTO_LENGTH, parseAsyncCallback, null, &fn_val))) {
        return null;
    }
    if (!ok(c.napi_set_named_property(env, exports, "parse", fn_val))) {
        return null;
    }
    var sync_val: napi_value = null;
    if (!ok(c.napi_create_function(env, "parseSync", c.NAPI_AUTO_LENGTH, parseSyncCallback, null, &sync_val))) {
        return null;
    }
    if (!ok(c.napi_set_named_property(env, exports, "parseSync", sync_val))) {
        return null;
    }
    return exports;
}
