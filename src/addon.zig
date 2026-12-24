const std = @import("std");
const core = @import("core");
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
    // napi_get_named_property on a non-object (e.g. undefined for a missing
    // option) raises a pending JS exception; guard by type first.
    var ty: c.napi_valuetype = undefined;
    if (!ok(c.napi_typeof(env, obj, &ty))) return null;
    if (ty != c.napi_object and ty != c.napi_function) return null;
    var v: napi_value = null;
    if (!ok(c.napi_get_named_property(env, obj, name.ptr, &v))) return null;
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

fn parseOptions(env: napi_env, val: napi_value, alloc: std.mem.Allocator, owned: *std.ArrayListUnmanaged([]u8)) config.Config {
    var cfg = config.Config{};
    var ty: c.napi_valuetype = undefined;
    if (!ok(c.napi_typeof(env, val, &ty)) or ty != c.napi_object) return cfg;

    if (getBoolProp(env, val, "sourcemap")) |sm| cfg.source_maps = sm;

    if (getProp(env, val, "jsc")) |jsc| {
        if (getBoolProp(env, jsc, "declaration")) |d| cfg.declaration = d;
        if (getStringProp(env, jsc, "target", alloc)) |t| {
            defer t.deinit(alloc);
            if (std.mem.eql(u8, t.bytes, "es2020")) cfg.target = .es2020 else if (std.mem.eql(u8, t.bytes, "es2022")) cfg.target = .es2022 else if (std.mem.eql(u8, t.bytes, "es2024")) cfg.target = .es2024 else if (std.mem.eql(u8, t.bytes, "esnext")) cfg.target = .esnext;
        }
        if (getProp(env, jsc, "parser")) |parser| {
            if (getBoolProp(env, parser, "jsx")) |jsx| cfg.parser.jsx = jsx;
            if (getBoolProp(env, parser, "decorators")) |dec| cfg.parser.decorators = dec;
            if (getStringProp(env, parser, "syntax", alloc)) |syntax| {
                defer syntax.deinit(alloc);
                if (std.mem.eql(u8, syntax.bytes, "ecmascript")) cfg.parser.syntax = .ecmascript else if (std.mem.eql(u8, syntax.bytes, "typescript")) cfg.parser.syntax = .typescript;
            }
        }
        if (getProp(env, jsc, "transform")) |tr| {
            if (getBoolProp(env, tr, "legacyDecorator")) |legacy| cfg.transform.legacy_decorator = legacy;
            if (getBoolProp(env, tr, "decoratorMetadata")) |meta| cfg.transform.decorator_metadata = meta;
            if (getProp(env, tr, "react")) |react| {
                if (getStringProp(env, react, "runtime", alloc)) |rt| {
                    defer rt.deinit(alloc);
                    if (std.mem.eql(u8, rt.bytes, "automatic")) cfg.transform.react.jsx_runtime = .automatic else if (std.mem.eql(u8, rt.bytes, "classic")) cfg.transform.react.jsx_runtime = .classic;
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
        if (getBoolProp(env, module, "strict")) |strict| cfg.module.strict = strict;
        if (getBoolProp(env, module, "noInterop")) |no_interop| cfg.module.es_module_interop = !no_interop;
    }

    return cfg;
}

// One process-lifetime Io.Threaded, initialized lazily with a spin-claim
// atomic. (Previously constructed and destroyed on every call.)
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

fn firstErrorMessage(alloc: std.mem.Allocator, result: CompileResult) ?[]u8 {
    for (result.diagnostics) |d| {
        if (d.severity != .err) continue;
        var extra: usize = 0;
        for (result.diagnostics) |other| {
            if (other.severity == .err) extra += 1;
        }
        extra -= 1; // exclude the first error itself
        return std.fmt.allocPrint(alloc, "{s}:{d}:{d}: {s} (+{d} more error(s))", .{ d.filename, d.line, d.col, d.message, extra }) catch
            (alloc.dupe(u8, "transform failed") catch @constCast(""));
    }
    return null;
}

/// Build the JS result object. Returns null on any NAPI failure (no JS
/// strings are retained on failure paths beyond V8-managed values).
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

    var diags_arr: napi_value = null;
    if (!ok(c.napi_create_array_with_length(env, result.diagnostics.len, &diags_arr))) return null;
    for (result.diagnostics, 0..) |d, i| {
        var dobj: napi_value = null;
        if (!ok(c.napi_create_object(env, &dobj))) return null;
        _ = setProp(env, dobj, "message", createString(env, d.message) orelse return null);
        _ = setProp(env, dobj, "filename", createString(env, d.filename) orelse return null);
        _ = setProp(env, dobj, "severity", createString(env, @tagName(d.severity)) orelse return null);
        var line_val: napi_value = null;
        _ = c.napi_create_uint32(env, d.line, &line_val);
        _ = setProp(env, dobj, "line", line_val);
        var col_val: napi_value = null;
        _ = c.napi_create_uint32(env, d.col, &col_val);
        _ = setProp(env, dobj, "column", col_val);
        if (!ok(c.napi_set_element(env, diags_arr, @intCast(i), dobj))) return null;
    }
    if (!setProp(env, obj, "diagnostics", diags_arr)) return null;
    return obj;
}

const ParsedArgs = struct {
    filename: OwnedString,
    source: OwnedString,
    cfg: config.Config,
    owned_cfg_strings: [][]u8 = &.{},

    fn deinit(self: ParsedArgs, alloc: std.mem.Allocator) void {
        self.filename.deinit(alloc);
        self.source.deinit(alloc);
        for (self.owned_cfg_strings) |s| alloc.free(s);
        alloc.free(self.owned_cfg_strings);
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
    var cfg = config.Config{};
    if (argc > 2 and argv[2] != null) cfg = parseOptions(env, argv[2], alloc, &owned_strings);

    return .{
        .filename = filename_owned,
        .source = source_owned,
        .cfg = cfg,
        .owned_cfg_strings = try owned_strings.toOwnedSlice(alloc),
    };
}

fn transformCallback(env: napi_env, info: c.napi_callback_info) callconv(.c) napi_value {
    const alloc = std.heap.c_allocator;

    const args = parseArgs(env, info, alloc) catch |err| return throwError(env, argsErrorMessage(err));
    defer args.deinit(alloc);

    const result = core.compiler.compile(args.source.bytes, args.filename.bytes, args.cfg, getIo(), alloc) catch |err| {
        const msg = std.fmt.allocPrint(alloc, "transform failed: {s}", .{@errorName(err)}) catch {
            return throwError(env, "transform failed");
        };
        defer alloc.free(msg);
        return throwErrorAlloc(env, alloc, msg);
    };

    if (firstErrorMessage(alloc, result)) |msg| {
        defer if (msg.len > 0) alloc.free(msg);
        result.deinit(alloc);
        return throwErrorAlloc(env, alloc, msg);
    }
    defer result.deinit(alloc);

    return buildResultObject(env, args.filename.bytes, result) orelse
        throwError(env, "transform: failed to create result");
}

/// Heap box handed to the libuv worker thread. `cfg` must not own heap
/// strings: parseOptions only sets enums/bools (verified by construction),
/// so copying it by value across threads is safe.
const AsyncBox = struct {
    filename: []u8,
    source: []u8,
    cfg: config.Config,
    deferred: c.napi_deferred,
    work: c.napi_async_work = null,
    result: ?CompileResult = null,
    err_msg: ?[]u8 = null,
    jsx_factory: ?[]u8 = null,
    jsx_fragment: ?[]u8 = null,
    jsx_import_source: ?[]u8 = null,
};

fn rejectWith(env: napi_env, deferred: c.napi_deferred, msg: []const u8) void {
    const msg_val = createString(env, msg) orelse return;
    var err_val: napi_value = null;
    if (!ok(c.napi_create_error(env, null, msg_val, &err_val))) return;
    _ = c.napi_reject_deferred(env, deferred, err_val);
}

fn asyncExecute(env: napi_env, data: ?*anyopaque) callconv(.c) void {
    _ = env;
    const box: *AsyncBox = @ptrCast(@alignCast(data.?));
    const alloc = std.heap.c_allocator;
    box.result = core.compiler.compile(box.source, box.filename, box.cfg, getIo(), alloc) catch |err| blk: {
        box.err_msg = std.fmt.allocPrint(alloc, "transform failed: {s}", .{@errorName(err)}) catch
            (alloc.dupe(u8, "transform failed") catch null);
        break :blk null;
    };
}

fn asyncComplete(env: napi_env, status: c.napi_status, data: ?*anyopaque) callconv(.c) void {
    const box: *AsyncBox = @ptrCast(@alignCast(data.?));
    const alloc = std.heap.c_allocator;
    defer {
        alloc.free(box.filename);
        alloc.free(box.source);
        if (box.jsx_factory) |s| alloc.free(s);
        if (box.jsx_fragment) |s| alloc.free(s);
        if (box.jsx_import_source) |s| alloc.free(s);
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
    const result = box.result.?;
    if (firstErrorMessage(alloc, result)) |msg| {
        defer if (msg.len > 0) alloc.free(msg);
        rejectWith(env, box.deferred, msg);
        return;
    }
    const obj = buildResultObject(env, box.filename, result) orelse {
        rejectWith(env, box.deferred, "transform: failed to create result");
        return;
    };
    _ = c.napi_resolve_deferred(env, box.deferred, obj);
}

fn transformAsyncCallback(env: napi_env, info: c.napi_callback_info) callconv(.c) napi_value {
    const alloc = std.heap.c_allocator;

    const args = parseArgs(env, info, alloc) catch |err| return throwError(env, argsErrorMessage(err));
    defer args.deinit(alloc);

    var deferred: c.napi_deferred = null;
    var promise: napi_value = null;
    if (!ok(c.napi_create_promise(env, &deferred, &promise))) {
        return throwError(env, "transform: failed to create promise");
    }

    const box = alloc.create(AsyncBox) catch {
        rejectWith(env, deferred, "transform: out of memory");
        return promise;
    };
    box.* = .{
        .filename = alloc.dupe(u8, args.filename.bytes) catch {
            alloc.destroy(box);
            rejectWith(env, deferred, "transform: out of memory");
            return promise;
        },
        .source = undefined,
        .cfg = args.cfg,
        .deferred = deferred,
    };
    box.source = alloc.dupe(u8, args.source.bytes) catch {
        alloc.free(box.filename);
        alloc.destroy(box);
        rejectWith(env, deferred, "transform: out of memory");
        return promise;
    };
    // cfg string fields borrowed from args (freed on callback return):
    // give the box its own copies for the worker thread.
    box.jsx_factory = alloc.dupe(u8, args.cfg.transform.react.jsx_factory) catch null;
    if (box.jsx_factory) |s| box.cfg.transform.react.jsx_factory = s;
    box.jsx_fragment = alloc.dupe(u8, args.cfg.transform.react.jsx_fragment) catch null;
    if (box.jsx_fragment) |s| box.cfg.transform.react.jsx_fragment = s;
    box.jsx_import_source = alloc.dupe(u8, args.cfg.transform.react.jsx_import_source) catch null;
    if (box.jsx_import_source) |s| box.cfg.transform.react.jsx_import_source = s;

    const resource_name = createString(env, "transform") orelse null;
    if (!ok(c.napi_create_async_work(env, null, resource_name, asyncExecute, asyncComplete, box, &box.work))) {
        alloc.free(box.filename);
        alloc.free(box.source);
        if (box.jsx_factory) |s| alloc.free(s);
        if (box.jsx_fragment) |s| alloc.free(s);
        if (box.jsx_import_source) |s| alloc.free(s);
        alloc.destroy(box);
        rejectWith(env, deferred, "transform: failed to create work");
        return promise;
    }
    if (!ok(c.napi_queue_async_work(env, box.work))) {
        _ = c.napi_delete_async_work(env, box.work);
        alloc.free(box.filename);
        alloc.free(box.source);
        if (box.jsx_factory) |s| alloc.free(s);
        if (box.jsx_fragment) |s| alloc.free(s);
        if (box.jsx_import_source) |s| alloc.free(s);
        alloc.destroy(box);
        rejectWith(env, deferred, "transform: failed to queue work");
        return promise;
    }
    return promise;
}

const BatchItem = struct {
    filename: OwnedString,
    source: OwnedString,
    result: ?CompileResult = null,
    err_msg: ?[]u8 = null,
};

const BatchBox = struct {
    items: []BatchItem,
    cfg: config.Config,
    deferred: c.napi_deferred,
    work: c.napi_async_work = null,
    jsx_factory: ?[]u8 = null,
    jsx_fragment: ?[]u8 = null,
    jsx_import_source: ?[]u8 = null,
};

const BatchWorker = struct {
    items: []BatchItem,
    cfg: config.Config,
    io: std.Io,
    next_idx: *std.atomic.Value(usize),

    fn run(self: *BatchWorker) void {
        const alloc = std.heap.c_allocator;
        var scratch_arena = std.heap.ArenaAllocator.init(alloc);
        defer scratch_arena.deinit();

        while (true) {
            const idx = self.next_idx.fetchAdd(1, .monotonic);
            if (idx >= self.items.len) break;
            const item = &self.items[idx];
            item.result = core.compiler.compileWithArena(item.source.bytes, item.filename.bytes, self.cfg, self.io, alloc, &scratch_arena) catch |err| blk: {
                item.err_msg = std.fmt.allocPrint(alloc, "transform failed: {s}", .{@errorName(err)}) catch
                    (alloc.dupe(u8, "transform failed") catch null);
                break :blk null;
            };
        }
    }
};

fn batchExecute(env: napi_env, data: ?*anyopaque) callconv(.c) void {
    _ = env;
    const box: *BatchBox = @ptrCast(@alignCast(data.?));
    const alloc = std.heap.c_allocator;
    const io = getIo();
    var next_idx = std.atomic.Value(usize).init(0);

    const cpu_count = std.Thread.getCpuCount() catch 1;
    const max_workers = @min(@max(cpu_count, 1), 4);
    const n_workers = @min(max_workers, @max(box.items.len, 1));

    var worker_ctx = BatchWorker{
        .items = box.items,
        .cfg = box.cfg,
        .io = io,
        .next_idx = &next_idx,
    };

    if (n_workers <= 1) {
        worker_ctx.run();
        return;
    }

    const threads = alloc.alloc(std.Thread, n_workers - 1) catch {
        worker_ctx.run();
        return;
    };
    defer alloc.free(threads);

    var spawned: usize = 0;
    for (threads) |*t| {
        t.* = std.Thread.spawn(.{}, BatchWorker.run, .{&worker_ctx}) catch break;
        spawned += 1;
    }
    worker_ctx.run();
    for (threads[0..spawned]) |t| t.join();
}

fn freeBatchBox(alloc: std.mem.Allocator, box: *BatchBox) void {
    for (box.items) |*item| {
        item.filename.deinit(alloc);
        item.source.deinit(alloc);
        if (item.err_msg) |m| alloc.free(m);
        if (item.result) |r| r.deinit(alloc);
    }
    alloc.free(box.items);
    if (box.jsx_factory) |s| alloc.free(s);
    if (box.jsx_fragment) |s| alloc.free(s);
    if (box.jsx_import_source) |s| alloc.free(s);
    alloc.destroy(box);
}

fn batchComplete(env: napi_env, status: c.napi_status, data: ?*anyopaque) callconv(.c) void {
    const box: *BatchBox = @ptrCast(@alignCast(data.?));
    const alloc = std.heap.c_allocator;
    defer {
        if (box.work) |w| _ = c.napi_delete_async_work(env, w);
        freeBatchBox(alloc, box);
    }

    if (status != c.napi_ok) {
        rejectWith(env, box.deferred, "transformBatch failed: cancelled");
        return;
    }

    var arr: napi_value = null;
    if (!ok(c.napi_create_array_with_length(env, box.items.len, &arr))) {
        rejectWith(env, box.deferred, "transformBatch: failed to create result array");
        return;
    }

    for (box.items, 0..) |item, i| {
        var entry: napi_value = null;
        if (item.err_msg) |msg| {
            if (ok(c.napi_create_object(env, &entry))) {
                if (createString(env, item.filename.bytes)) |s| _ = setProp(env, entry, "filename", s);
                if (createString(env, msg)) |s| _ = setProp(env, entry, "error", s);
            }
        } else if (item.result) |res| {
            if (firstErrorMessage(alloc, res)) |msg| {
                defer if (msg.len > 0) alloc.free(msg);
                if (ok(c.napi_create_object(env, &entry))) {
                    if (createString(env, item.filename.bytes)) |s| _ = setProp(env, entry, "filename", s);
                    if (createString(env, msg)) |s| _ = setProp(env, entry, "error", s);
                }
            } else {
                entry = buildResultObject(env, item.filename.bytes, res) orelse null;
            }
        }
        if (entry != null) {
            _ = c.napi_set_element(env, arr, @intCast(i), entry);
        }
    }
    _ = c.napi_resolve_deferred(env, box.deferred, arr);
}

fn transformBatchCallback(env: napi_env, info: c.napi_callback_info) callconv(.c) napi_value {
    const alloc = std.heap.c_allocator;
    var argc: usize = 2;
    var argv: [2]napi_value = .{ null, null };
    var this: napi_value = null;
    if (!ok(c.napi_get_cb_info(env, info, &argc, &argv, &this, null))) {
        return throwError(env, "transformBatch: failed to read arguments");
    }
    if (argc < 1) {
        return throwError(env, "transformBatch: expected array of { filename, source }");
    }
    var is_array = false;
    if (!ok(c.napi_is_array(env, argv[0], &is_array)) or !is_array) {
        return throwError(env, "transformBatch: first argument must be an array");
    }
    var len: u32 = 0;
    if (!ok(c.napi_get_array_length(env, argv[0], &len))) {
        return throwError(env, "transformBatch: failed to get array length");
    }

    var cfg = config.Config{};
    var cfg_owned: std.ArrayListUnmanaged([]u8) = .empty;
    defer {
        for (cfg_owned.items) |s| alloc.free(s);
        cfg_owned.deinit(alloc);
    }
    var cfg_jsx_factory: ?[]u8 = null;
    var cfg_jsx_fragment: ?[]u8 = null;
    var cfg_jsx_import_source: ?[]u8 = null;
    if (argc > 1) {
        var val_type: c.napi_valuetype = .napi_undefined;
        if (ok(c.napi_typeof(env, argv[1], &val_type)) and val_type == c.napi_object) {
            cfg = parseOptions(env, argv[1], alloc, &cfg_owned);
            cfg_jsx_factory = alloc.dupe(u8, cfg.transform.react.jsx_factory) catch null;
            if (cfg_jsx_factory) |s| cfg.transform.react.jsx_factory = s;
            cfg_jsx_fragment = alloc.dupe(u8, cfg.transform.react.jsx_fragment) catch null;
            if (cfg_jsx_fragment) |s| cfg.transform.react.jsx_fragment = s;
            cfg_jsx_import_source = alloc.dupe(u8, cfg.transform.react.jsx_import_source) catch null;
            if (cfg_jsx_import_source) |s| cfg.transform.react.jsx_import_source = s;
        }
    }

    var deferred: c.napi_deferred = null;
    var promise: napi_value = null;
    if (!ok(c.napi_create_promise(env, &deferred, &promise))) {
        if (cfg_jsx_factory) |s| alloc.free(s);
        if (cfg_jsx_fragment) |s| alloc.free(s);
        if (cfg_jsx_import_source) |s| alloc.free(s);
        return throwError(env, "transformBatch: failed to create promise");
    }

    const items = alloc.alloc(BatchItem, len) catch {
        if (cfg_jsx_factory) |s| alloc.free(s);
        if (cfg_jsx_fragment) |s| alloc.free(s);
        if (cfg_jsx_import_source) |s| alloc.free(s);
        rejectWith(env, deferred, "transformBatch: out of memory");
        return promise;
    };

    var init_count: usize = 0;
    for (0..len) |i| {
        var elem: napi_value = null;
        if (!ok(c.napi_get_element(env, argv[0], @intCast(i), &elem))) {
            for (items[0..init_count]) |it| {
                it.filename.deinit(alloc);
                it.source.deinit(alloc);
            }
            alloc.free(items);
            if (cfg_jsx_factory) |s| alloc.free(s);
            if (cfg_jsx_fragment) |s| alloc.free(s);
            if (cfg_jsx_import_source) |s| alloc.free(s);
            rejectWith(env, deferred, "transformBatch: failed to read element");
            return promise;
        }
        var fn_val: napi_value = null;
        var src_val: napi_value = null;
        _ = c.napi_get_named_property(env, elem, "filename", &fn_val);
        _ = c.napi_get_named_property(env, elem, "source", &src_val);
        const fn_owned = getArgString(env, fn_val, alloc) catch {
            for (items[0..init_count]) |it| {
                it.filename.deinit(alloc);
                it.source.deinit(alloc);
            }
            alloc.free(items);
            if (cfg_jsx_factory) |s| alloc.free(s);
            if (cfg_jsx_fragment) |s| alloc.free(s);
            if (cfg_jsx_import_source) |s| alloc.free(s);
            rejectWith(env, deferred, "transformBatch: item.filename must be a string");
            return promise;
        };
        const src_owned = getArgString(env, src_val, alloc) catch {
            fn_owned.deinit(alloc);
            for (items[0..init_count]) |it| {
                it.filename.deinit(alloc);
                it.source.deinit(alloc);
            }
            alloc.free(items);
            if (cfg_jsx_factory) |s| alloc.free(s);
            if (cfg_jsx_fragment) |s| alloc.free(s);
            if (cfg_jsx_import_source) |s| alloc.free(s);
            rejectWith(env, deferred, "transformBatch: item.source must be a string");
            return promise;
        };
        items[i] = .{ .filename = fn_owned, .source = src_owned };
        init_count += 1;
    }

    const box = alloc.create(BatchBox) catch {
        for (items) |it| {
            it.filename.deinit(alloc);
            it.source.deinit(alloc);
        }
        alloc.free(items);
        if (cfg_jsx_factory) |s| alloc.free(s);
        if (cfg_jsx_fragment) |s| alloc.free(s);
        if (cfg_jsx_import_source) |s| alloc.free(s);
        rejectWith(env, deferred, "transformBatch: out of memory");
        return promise;
    };
    box.* = .{
        .items = items,
        .cfg = cfg,
        .deferred = deferred,
        .jsx_factory = cfg_jsx_factory,
        .jsx_fragment = cfg_jsx_fragment,
        .jsx_import_source = cfg_jsx_import_source,
    };

    const resource_name = createString(env, "transformBatch") orelse null;
    if (!ok(c.napi_create_async_work(env, null, resource_name, batchExecute, batchComplete, box, &box.work))) {
        freeBatchBox(alloc, box);
        rejectWith(env, deferred, "transformBatch: failed to create work");
        return promise;
    }
    if (!ok(c.napi_queue_async_work(env, box.work))) {
        _ = c.napi_delete_async_work(env, box.work);
        freeBatchBox(alloc, box);
        rejectWith(env, deferred, "transformBatch: failed to queue work");
        return promise;
    }
    return promise;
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
    var batch_val: napi_value = null;
    if (!ok(c.napi_create_function(env, "transformBatch", c.NAPI_AUTO_LENGTH, transformBatchCallback, null, &batch_val))) {
        return null;
    }
    if (!ok(c.napi_set_named_property(env, exports, "transformBatch", batch_val))) {
        return null;
    }
    return exports;
}
