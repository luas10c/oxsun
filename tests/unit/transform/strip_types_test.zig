//! Tests for src/transform/strip_types.zig
const std = @import("std");
const testing = std.testing;

const strip_types = @import("transform").strip_types;
const util = @import("../../util.zig");

fn stripAndRender(source: []const u8, alloc: std.mem.Allocator) ![]const u8 {
    var parsed = try util.parseTs(source, alloc);
    defer parsed.deinit();
    _ = try strip_types.stripTypes(&parsed.arena, parsed.alloc);
    return util.render(&parsed, alloc);
}

test "type annotations are removed" {
    const alloc = testing.allocator;
    const out = try stripAndRender("const x: number = 1; let s: string = \"a\";", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, ": number") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": string") == null);
    try testing.expect(std.mem.indexOf(u8, out, "const x = 1;") != null);
}

test "as / satisfies / non-null are unwrapped" {
    const alloc = testing.allocator;
    const out = try stripAndRender("const a = x as Foo; const b = y satisfies Bar; const c = z!;", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, " as ") == null);
    try testing.expect(std.mem.indexOf(u8, out, "satisfies") == null);
    try testing.expect(std.mem.indexOf(u8, out, "z!") == null);
    try testing.expect(std.mem.indexOf(u8, out, "const a = x;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const b = y;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const c = z;") != null);
}

test "type-only imports are removed; value imports kept" {
    const alloc = testing.allocator;
    const out = try stripAndRender(
        "import type { T } from \"./t\"; import { v } from \"./v\"; const x = v;",
        alloc,
    );
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "\"./t\"") == null);
    try testing.expect(std.mem.indexOf(u8, out, "\"./v\"") != null);
}

test "interface and type alias produce no output" {
    const alloc = testing.allocator;
    const out = try stripAndRender(
        "interface Foo { a: number } type Bar = string; const x = 1;",
        alloc,
    );
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "interface") == null);
    try testing.expect(std.mem.indexOf(u8, out, "type Bar") == null);
    try testing.expect(std.mem.indexOf(u8, out, "const x = 1;") != null);
}

test "declare members are dropped" {
    const alloc = testing.allocator;
    const out = try stripAndRender("declare const x: number; const y = 1;", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "declare") == null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "non-const enum is lowered to a runtime object" {
    const alloc = testing.allocator;
    const out = try stripAndRender("enum E { A, B = 2 }", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "(function(E) {") != null);
    try testing.expect(std.mem.indexOf(u8, out, "E[E[\"A\"] = 0] = \"A\";") != null);
}

test "const enum member access is inlined" {
    const alloc = testing.allocator;
    const out = try stripAndRender("const enum E { A, B = 2 } const y = E.A; const z = E.B;", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 0") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const z = 2") != null);
    // const enum declaration itself is removed
    try testing.expect(std.mem.indexOf(u8, out, "enum E") == null);
}

test "const enum constant folding of numeric expressions" {
    const alloc = testing.allocator;
    const out = try stripAndRender(
        "const enum E { A = 1 << 4, B = 4 + 4 } const a = E.A; const b = E.B;",
        alloc,
    );
    defer alloc.free(out);
    // `A = 1 << 4` and `B = 4 + 4` are folded to 16 / 8.
    try testing.expect(std.mem.indexOf(u8, out, "const a = 16") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const b = 8") != null);
    // NOTE: referencing a previous member (`B = A + 1`) is NOT resolved yet.
    // See PENDING.md.
}

test "lowerUsingDecls converts using -> const" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("using x = get();", alloc);
    defer parsed.deinit();
    try strip_types.lowerUsingDecls(&parsed.arena, parsed.alloc);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const x = get();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "using x") == null);
    try testing.expect(std.mem.indexOf(u8, out, "if (x != null)") != null);
}

test "lowerUsingDecls handles await using fallback and switch cases" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs(
        \\async function f(k: number) {
        \\  switch (k) {
        \\    case 1:
        \\      await using r = open();
        \\      use(r);
        \\  }
        \\}
    , alloc);
    defer parsed.deinit();
    try strip_types.lowerUsingDecls(&parsed.arena, parsed.alloc);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "await using") == null);
    try testing.expect(std.mem.indexOf(u8, out, "r[Symbol.asyncDispose] ?? r[Symbol.dispose]") != null);
    try testing.expect(std.mem.indexOf(u8, out, "await _d.call(r)") != null);
}
