//! Tests for src/transform/module_interop.zig and src/transform/modules.zig.
const std = @import("std");
const testing = std.testing;

const module_interop = @import("transform").module_interop;
const modules = @import("transform").modules;
const util = @import("../../util.zig");

test "modules re-exports ensureUseStrict and interop types" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("const x = 1;", alloc);
    defer parsed.deinit();

    try modules.ensureUseStrict(&parsed.arena, parsed.alloc, parsed.program_id);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "\"use strict\"") != null);
    try testing.expect(modules.ImportInterop.node != modules.ImportInterop.none);
    try testing.expect(modules.ModuleTarget.esm != modules.ModuleTarget.cjs);
}

test "transformEsmInterop returns early without a source filename" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("import { a } from \"pkg\";\nconst x = a;", alloc);
    defer parsed.deinit();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();

    try module_interop.transformEsmInterop(&parsed.arena, parsed.alloc, threaded.io(), "", .node, parsed.program_id);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);

    // No createRequire helper is injected when src_file is empty.
    try testing.expect(std.mem.indexOf(u8, out, "createRequire") == null);
    try testing.expect(std.mem.indexOf(u8, out, "import { a } from \"pkg\";") != null);
}

test "relative imports are never rewritten by the interop pass" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("import def, { a } from \"./local.js\";\nconst x = def(a);", alloc);
    defer parsed.deinit();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();

    try module_interop.transformEsmInterop(&parsed.arena, parsed.alloc, threaded.io(), "src/main.ts", .node, parsed.program_id);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "\"./local.js\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "require(") == null);
}

test "type-only imports are ignored by the interop pass" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("import type { T } from \"pkg\";\nconst x: T = 1;", alloc);
    defer parsed.deinit();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();

    try module_interop.transformEsmInterop(&parsed.arena, parsed.alloc, threaded.io(), "src/main.ts", .node, parsed.program_id);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "createRequire") == null);
}

test "CjsScanner detects __esModule marker and named exports" {
    const alloc = testing.allocator;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const io = std.testing.io;

    try tmp.dir.writeFile(io, .{
        .sub_path = "flagged.js",
        .data = "Object.defineProperty(exports, \"__esModule\", { value: true });\nexports.foo = 1;\n",
    });
    try tmp.dir.writeFile(io, .{
        .sub_path = "plain.js",
        .data = "module.exports = { foo: 1 };\n",
    });

    var scanner = module_interop.CjsScanner.init(alloc);
    defer scanner.deinit();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();
    const tio = threaded.io();

    const flagged_path = try std.fmt.allocPrint(alloc, ".zig-cache/tmp/{s}/flagged.js", .{tmp.sub_path});
    defer alloc.free(flagged_path);
    const plain_path = try std.fmt.allocPrint(alloc, ".zig-cache/tmp/{s}/plain.js", .{tmp.sub_path});
    defer alloc.free(plain_path);

    const flagged = try scanner.scan(flagged_path, tio);
    try testing.expect(flagged.has_esmodule_flag);
    try testing.expect(flagged.has_named_exports);

    const plain = try scanner.scan(plain_path, tio);
    try testing.expect(!plain.has_esmodule_flag);
    try testing.expect(!plain.has_named_exports);

    // Second scan hits the cache and returns the same verdict.
    const again = try scanner.scan(flagged_path, tio);
    try testing.expect(again.has_esmodule_flag == flagged.has_esmodule_flag);
    try testing.expect(again.has_named_exports == flagged.has_named_exports);
}

test "CjsScanner reports a missing file without failing" {
    const alloc = testing.allocator;
    var scanner = module_interop.CjsScanner.init(alloc);
    defer scanner.deinit();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();

    const result = try scanner.scan(".zig-cache/tmp/definitely-not-here.js", threaded.io());
    try testing.expect(!result.has_esmodule_flag);
    try testing.expect(!result.has_named_exports);
    try testing.expect(!result.has_require_calls);
}
