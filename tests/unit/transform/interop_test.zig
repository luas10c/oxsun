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
    try testing.expectEqual(modules.ModuleTarget.esm, modules.ModuleTarget.esm);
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

fn writePkg(tmp: *std.testing.TmpDir, io: std.Io, alloc: std.mem.Allocator, pkg: []const u8, files: []const struct { path: []const u8, data: []const u8 }) !void {
    for (files) |f| {
        const full = try std.fmt.allocPrint(alloc, "{s}/{s}", .{ pkg, f.path });
        defer alloc.free(full);
        const slash = std.mem.lastIndexOfScalar(u8, full, '/').?;
        try tmp.dir.createDirPath(io, full[0..slash]);
        try tmp.dir.writeFile(io, .{ .sub_path = full, .data = f.data });
    }
}

/// Parse + run the interop pass with src_file inside the tmp tree so
/// package resolution walks the tmp node_modules.
fn interopWithTmpPkg(tmp: *std.testing.TmpDir, alloc: std.mem.Allocator, source: []const u8) ![]const u8 {
    var parsed = try util.parseTs(source, alloc);
    defer parsed.deinit();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();

    const src_file = try std.fmt.allocPrint(alloc, ".zig-cache/tmp/{s}/src/main.ts", .{tmp.sub_path});
    defer alloc.free(src_file);
    try module_interop.transformEsmInterop(&parsed.arena, parsed.alloc, threaded.io(), src_file, .node, parsed.program_id);
    return util.render(&parsed, alloc);
}

test "opaque CJS named import rewrites to require destructure" {
    const alloc = testing.allocator;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const io = std.testing.io;
    try writePkg(&tmp, io, alloc, "node_modules/cjs-pkg", &.{
        .{ .path = "package.json", .data = "{\"main\":\"index.js\"}" },
        .{ .path = "index.js", .data = "module.exports = { foo: 1 };\n" },
    });

    const out = try interopWithTmpPkg(&tmp, alloc, "import { foo } from \"cjs-pkg\";\nconsole.log(foo);");
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "createRequire(import.meta.url)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "require(\"cjs-pkg\")") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const { foo }") != null);
}

test "__esModule default import unwraps exports.default" {
    const alloc = testing.allocator;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const io = std.testing.io;
    try writePkg(&tmp, io, alloc, "node_modules/tsc-pkg", &.{
        .{ .path = "package.json", .data = "{\"main\":\"index.js\"}" },
        .{ .path = "index.js", .data = "Object.defineProperty(exports, \"__esModule\", { value: true });\nexports.foo = 2;\nexports.default = 3;\n" },
    });

    const out = try interopWithTmpPkg(&tmp, alloc, "import dflt, { foo } from \"tsc-pkg\";\nconsole.log(dflt, foo);");
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "__esModule") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const dflt =") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const foo =") != null);
}

test "namespace import of CJS rewrites through __importStar" {
    const alloc = testing.allocator;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const io = std.testing.io;
    try writePkg(&tmp, io, alloc, "node_modules/cjs-pkg", &.{
        .{ .path = "package.json", .data = "{\"main\":\"index.js\"}" },
        .{ .path = "index.js", .data = "module.exports = { foo: 1 };\n" },
    });

    const out = try interopWithTmpPkg(&tmp, alloc, "import * as ns from \"cjs-pkg\";\nconsole.log(ns.foo);");
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "__importStar(require(") != null);
    try testing.expect(std.mem.indexOf(u8, out, "var __importStar") != null);
}

test "ESM package imports are left untouched by interop" {
    const alloc = testing.allocator;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const io = std.testing.io;
    try writePkg(&tmp, io, alloc, "node_modules/esm-pkg", &.{
        .{ .path = "package.json", .data = "{\"type\":\"module\",\"exports\":{\".\":\"./entry.js\"}}" },
        .{ .path = "entry.js", .data = "export const bar = 4; export default 5;\n" },
    });

    const out = try interopWithTmpPkg(&tmp, alloc, "import dflt, { bar } from \"esm-pkg\";\nconsole.log(dflt, bar);");
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "require(") == null);
    try testing.expect(std.mem.indexOf(u8, out, "createRequire") == null);
    try testing.expect(std.mem.indexOf(u8, out, "import dflt, { bar } from \"esm-pkg\";") != null);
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

test "export * from opaque CJS rewrites to explicit require destructure + named exports" {
    const alloc = testing.allocator;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const io = std.testing.io;
    try writePkg(&tmp, io, alloc, "node_modules/opaque-pkg", &.{
        .{ .path = "package.json", .data = "{\"main\":\"index.js\"}" },
        .{ .path = "index.js", .data = "const helper = 1;\nmodule.exports = { foo: 1, bar() {}, helper, default: 99 };\n" },
    });

    const out = try interopWithTmpPkg(&tmp, alloc, "export * from \"opaque-pkg\";");
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "createRequire(import.meta.url)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "require(\"opaque-pkg\")") != null);
    try testing.expect(std.mem.indexOf(u8, out, "export * from") == null);
    try testing.expect(std.mem.indexOf(u8, out, "_opaque_pkg_foo as foo") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_opaque_pkg_bar as bar") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_opaque_pkg_helper as helper") != null);
    // `export *` must never re-export `default`.
    try testing.expect(std.mem.indexOf(u8, out, "as default") == null);
}

test "export * from opaque CJS follows local bindings, Object.freeze, and relative require" {
    const alloc = testing.allocator;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const io = std.testing.io;
    try writePkg(&tmp, io, alloc, "node_modules/chain-pkg", &.{
        .{ .path = "package.json", .data = "{\"main\":\"index.js\"}" },
        .{ .path = "index.js", .data = "module.exports = require(\"./lib\");\n" },
        .{ .path = "lib.js", .data = "const api = { alpha: 1, beta: 2 };\nmodule.exports = Object.freeze(api);\n" },
    });

    const out = try interopWithTmpPkg(&tmp, alloc, "export * from \"chain-pkg\";");
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "require(\"chain-pkg\")") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_chain_pkg_alpha as alpha") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_chain_pkg_beta as beta") != null);
}

test "export * from unresolvable dynamic CJS stays untouched without spurious helper" {
    const alloc = testing.allocator;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const io = std.testing.io;
    try writePkg(&tmp, io, alloc, "node_modules/dyn-pkg", &.{
        .{ .path = "package.json", .data = "{\"main\":\"index.js\"}" },
        .{ .path = "index.js", .data = "module.exports = makeDynamic();\n" },
    });

    const out = try interopWithTmpPkg(&tmp, alloc, "export * from \"dyn-pkg\";");
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "export * from \"dyn-pkg\";") != null);
    try testing.expect(std.mem.indexOf(u8, out, "createRequire") == null);
}
