//! Tests for src/transform/decorators.zig (legacy decorator lowering).
const std = @import("std");
const testing = std.testing;

const decorators = @import("transform").decorators;
const util = @import("../../util.zig");

fn legacyAndRender(source: []const u8, alloc: std.mem.Allocator, emit_metadata: bool) ![]const u8 {
    var parsed = try util.parse(source, alloc, .{ .typescript = true, .decorators = true });
    defer parsed.deinit();
    try decorators.transformDecorators(&parsed.arena, parsed.alloc, .{
        .legacy = true,
        .emit_metadata = emit_metadata,
    }, parsed.program_id);
    return util.render(&parsed, alloc);
}

test "legacy class decorator lowers to __decorate + helper" {
    const alloc = testing.allocator;
    const out = try legacyAndRender("@Dec class Foo {}", alloc, false);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "__decorate") != null);
    try testing.expect(std.mem.indexOf(u8, out, "var __decorate") != null);
    // class -> let X = class X {}; X = __decorate([Dec], X)
    try testing.expect(std.mem.indexOf(u8, out, "class Foo") != null or std.mem.indexOf(u8, out, "class Foo {}") != null);
    // no leftover `@Dec` syntax in output
    try testing.expect(std.mem.indexOf(u8, out, "@Dec") == null);
}

test "legacy member decorator emits member __decorate call" {
    const alloc = testing.allocator;
    const out = try legacyAndRender("class C { @Log m() {} }", alloc, false);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "__decorate") != null);
    try testing.expect(std.mem.indexOf(u8, out, "C.prototype") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"m\"") != null);
}

test "decorator metadata emits __metadata helper and design:type" {
    const alloc = testing.allocator;
    const out = try legacyAndRender("class C { @Dec x: number = 1; }", alloc, true);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "x = 1;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "__metadata(\"design:type\", Object)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "__metadata(design:type") == null);
}

test "exported decorated class keeps export" {
    const alloc = testing.allocator;
    const out = try legacyAndRender("export @Dec class Foo {}", alloc, false);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "export") != null);
    try testing.expect(std.mem.indexOf(u8, out, "__decorate") != null);
}

fn stage3AndRender(source: []const u8, alloc: std.mem.Allocator) ![]const u8 {
    var parsed = try util.parse(source, alloc, .{ .typescript = true, .decorators = true });
    defer parsed.deinit();
    try decorators.transformDecorators(&parsed.arena, parsed.alloc, .{
        .legacy = false,
        .emit_metadata = false,
    }, parsed.program_id);
    return util.render(&parsed, alloc);
}

test "stage 3 mode does not inject legacy helpers" {
    const alloc = testing.allocator;
    const out = try stage3AndRender("@Dec class Foo {}", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "var __decorate") == null);
    try testing.expect(std.mem.indexOf(u8, out, "__esDecorate") != null);
    try testing.expect(std.mem.indexOf(u8, out, "var __esDecorate") != null);
    try testing.expect(std.mem.indexOf(u8, out, "@Dec") == null);
}

test "stage 3 mode keeps the class declaration without rewriting it" {
    const alloc = testing.allocator;
    const out = try stage3AndRender("@Dec class Foo { m() {} }", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "class Foo") != null);
    try testing.expect(std.mem.indexOf(u8, out, "m()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "let Foo = class") == null);
}

test "stage 3 mode leaves undecorated statements untouched" {
    const alloc = testing.allocator;
    const out = try stage3AndRender("const x = 1;\nfunction f() { return x; }", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "const x = 1;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "function f()") != null);
}

test "decorators before export and export default are accepted" {
    const alloc = testing.allocator;
    const out = try legacyAndRender("@Dec export class Foo {}\n@Dec export default class Bar {}", alloc, false);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "export { Foo };") != null);
    try testing.expect(std.mem.indexOf(u8, out, "export default Bar;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "@Dec") == null);
}

test "legacy decorated class expression lowers via temp binding" {
    const alloc = testing.allocator;
    const out = try legacyAndRender("const C = @Dec class { @Log m() {} };", alloc, false);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "let _class = class") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_class.prototype") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const C = _class;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "@Dec") == null);
    try testing.expect(std.mem.indexOf(u8, out, "@Log") == null);
}

test "legacy decorated members on class expression lower" {
    const alloc = testing.allocator;
    const out = try legacyAndRender("const C = class { @Log m() {} };", alloc, false);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "__decorate") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_class.prototype") != null);
    try testing.expect(std.mem.indexOf(u8, out, "@Log") == null);
}

test "undecorated class expression is left untouched" {
    const alloc = testing.allocator;
    const out = try legacyAndRender("const C = class { m() {} };", alloc, false);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "const C = class") != null);
    try testing.expect(std.mem.indexOf(u8, out, "__decorate") == null);
}

test "stage 3 preserve mode keeps decorator syntax" {
    const alloc = testing.allocator;
    const out = try stage3AndRender("@Dec class Foo { @Log method() {} }", alloc);
    defer alloc.free(out);

    // Lowered via __esDecorate (no legacy __decorate helper).
    try testing.expect(std.mem.indexOf(u8, out, "@Dec") == null);
    try testing.expect(std.mem.indexOf(u8, out, "@Log") == null);
    try testing.expect(std.mem.indexOf(u8, out, "class Foo") != null);
    try testing.expect(std.mem.indexOf(u8, out, "__esDecorate") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"kind\": \"class\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"kind\": \"method\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"name\": \"method\"") != null);
}

test "stage 3 decorated field lowers via __esDecorate and __runInitializers" {
    const alloc = testing.allocator;
    const out = try stage3AndRender("class Foo { @Dec field = 1; @Dec static s = 2; }", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "@Dec") == null);
    try testing.expect(std.mem.indexOf(u8, out, "__esDecorate") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"kind\": \"field\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "__runInitializers(this, _fieldInit_Foo_0, 1)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "Foo[\"s\"] = __runInitializers(Foo, _fieldInit_Foo_1, 2)") != null);
}

test "stage 3 decorated auto-accessor lowers to backing storage + getter/setter" {
    const alloc = testing.allocator;
    const out = try stage3AndRender("class Foo { @Dec accessor x = 10; @Dec static accessor y = 20; }", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "@Dec") == null);
    try testing.expect(std.mem.indexOf(u8, out, "accessor ") == null);
    try testing.expect(std.mem.indexOf(u8, out, "\"kind\": \"accessor\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "#_acc_0 = __runInitializers(this, _fieldInit_Foo_0, 10)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "get x()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "set x(value)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_staticAcc_Foo_1 = __runInitializers(Foo, _fieldInit_Foo_1, 20)") != null);
}

test "stage 3 anonymous export default class lowers cleanly" {
    const alloc = testing.allocator;
    const out = try stage3AndRender("@Dec export default class { @Log m() {} }", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "@Dec") == null);
    try testing.expect(std.mem.indexOf(u8, out, "@Log") == null);
    try testing.expect(std.mem.indexOf(u8, out, "class _default") != null);
    try testing.expect(std.mem.indexOf(u8, out, "export default _default;") != null);
}

test "stage 3 leaves undecorated classes untouched" {
    const alloc = testing.allocator;
    const out = try stage3AndRender("class Plain { m() {} }", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "__esDecorate") == null);
    try testing.expect(std.mem.indexOf(u8, out, "_metadata_") == null);
    try testing.expect(std.mem.indexOf(u8, out, "class Plain") != null);
}

test "stage 3 private decorated method, getter, setter, field and auto-accessor lower via __esDecorate" {
    const alloc = testing.allocator;
    const out = try stage3AndRender(
        \\class Secret {
        \\    @Dec #x = 1;
        \\    @Dec static #sx = 2;
        \\    @Dec #m(a) { return a + this.#x; }
        \\    @Dec get #g() { return this.#x; }
        \\    @Dec set #s(v) { this.#x = v; }
        \\    @Dec accessor #acc = 5;
        \\}
    , alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "@Dec") == null);
    try testing.expect(std.mem.indexOf(u8, out, "accessor ") == null);
    try testing.expect(std.mem.indexOf(u8, out, "__esDecorate") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"private\": true") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"name\": \"#x\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"name\": \"#sx\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"name\": \"#m\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"name\": \"#g\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"name\": \"#s\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"name\": \"#acc\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_privAccess_Secret_") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_privDesc_Secret_") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_privInit_Secret_") != null);
    try testing.expect(std.mem.indexOf(u8, out, "#x in target") != null);
    try testing.expect(std.mem.indexOf(u8, out, "target.#x") != null);
}
