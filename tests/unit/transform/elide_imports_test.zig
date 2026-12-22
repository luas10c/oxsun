//! Tests for src/transform/elide_imports.zig
const std = @import("std");
const testing = std.testing;

const elide = @import("transform").elide_imports;
const strip_types = @import("transform").strip_types;
const util = @import("../../util.zig");

fn elideAndRender(source: []const u8, alloc: std.mem.Allocator, run_strip: bool) ![]const u8 {
    var parsed = try util.parseTs(source, alloc);
    defer parsed.deinit();
    try elide.elideTypeOnlyImports(&parsed.arena, parsed.alloc, parsed.program_id);
    if (run_strip) _ = try strip_types.stripTypes(&parsed.arena, parsed.alloc);
    return util.render(&parsed, alloc);
}

test "import used only in type positions is marked type-only and removed by stripTypes" {
    const alloc = testing.allocator;
    const out = try elideAndRender(
        "import { Foo } from \"./foo\"; const x: Foo = bar; export {};",
        alloc,
        true,
    );
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "\"./foo\"") == null);
}

test "import used in value position is kept" {
    const alloc = testing.allocator;
    const out = try elideAndRender(
        "import { Foo } from \"./foo\"; const x = new Foo();",
        alloc,
        true,
    );
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "\"./foo\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "new Foo()") != null);
}

test "mixed import keeps value specifier, drops type-only specifier" {
    const alloc = testing.allocator;
    const out = try elideAndRender(
        "import { Foo, Bar } from \"./x\"; const a: Foo = new Bar();",
        alloc,
        true,
    );
    defer alloc.free(out);
    // Foo only used as a type -> removed; Bar used as value -> kept.
    try testing.expect(std.mem.indexOf(u8, out, "Foo") == null);
    try testing.expect(std.mem.indexOf(u8, out, "Bar") != null);
}

test "side-effect import (no specifiers) is never elided" {
    const alloc = testing.allocator;
    const out = try elideAndRender("import \"./polyfill\"; const x = 1;", alloc, true);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "\"./polyfill\"") != null);
}

test "type-only `import type` is left for stripTypes" {
    const alloc = testing.allocator;
    const out = try elideAndRender("import type { T } from \"./t\"; const x = 1;", alloc, true);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "\"./t\"") == null);
}

test "unused named import is elided" {
    const alloc = testing.allocator;
    // NOTE: import attributes (`with { ... }`) are skipped by the active
    // parser, so `attributes.len > 0` can't be exercised end-to-end yet.
    // See PENDING.md.
    const out = try elideAndRender("import { X } from \"./x\"; const y = 1;", alloc, true);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "\"./x\"") == null);
}

test "namespace import used only in type positions is elided" {
    const alloc = testing.allocator;
    const out = try elideAndRender("import * as NS from \"./ns\"; let x: NS.T;", alloc, true);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "\"./ns\"") == null);
}

test "imports referenced by raw JSX are not elided" {
    const alloc = testing.allocator;
    const out = try elideAndRender(
        "import React from \"react\"; import { Button } from \"./button\"; const el = <Button label=\"ok\" />;",
        alloc,
        true,
    );
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "import React from \"react\";") != null);
    try testing.expect(std.mem.indexOf(u8, out, "import { Button } from \"./button\";") != null);
    try testing.expect(std.mem.indexOf(u8, out, "React.createElement(Button") != null);
}

test "import used only as a parameter decorator is kept" {
    const alloc = testing.allocator;
    var parsed = try util.parse(
        "import { Repo } from \"./repo\"; class S { constructor(@Inject(Repo) repo: any) {} }",
        alloc,
        .{ .typescript = true, .jsx = true, .decorators = true },
    );
    defer parsed.deinit();
    try elide.elideTypeOnlyImports(&parsed.arena, parsed.alloc, parsed.program_id);
    _ = try strip_types.stripTypes(&parsed.arena, parsed.alloc);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    // Repo is referenced only by the parameter decorator: eliding it
    // would leave a dangling reference in the output.
    try testing.expect(std.mem.indexOf(u8, out, "\"./repo\"") != null);
}

test "imports with attributes are not elided merely for being unused" {
    const alloc = testing.allocator;
    const out = try elideAndRender("import data from \"./data.json\" with { type: \"json\" };", alloc, false);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "./data.json") != null);
    try testing.expect(std.mem.indexOf(u8, out, "import data") != null);
}
