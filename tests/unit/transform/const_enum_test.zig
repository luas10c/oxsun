//! Tests for const-enum collection/inlining in src/transform/strip_types.zig.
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

test "auto-numbering continues after an explicit numeric initializer" {
    const alloc = testing.allocator;
    const out = try stripAndRender("const enum E { A = 5, B, C } const b = E.B; const c = E.C;", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "const b = 6") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const c = 7") != null);
}

test "string members are inlined as quoted literals" {
    const alloc = testing.allocator;
    const out = try stripAndRender("const enum E { S = \"hello\" } const x = E.S;", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "const x = \"hello\"") != null);
    // reference comment keeps the original access readable
    try testing.expect(std.mem.indexOf(u8, out, "/* E.S */") != null);
}

test "string concatenation is folded at compile time" {
    const alloc = testing.allocator;
    const out = try stripAndRender("const enum E { S = \"a\" + \"b\" } const x = E.S;", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "const x = \"ab\"") != null);
}

test "computed member access with a string literal is inlined" {
    const alloc = testing.allocator;
    const out = try stripAndRender("const enum E { A = 3 } const x = E[\"A\"];", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "const x = 3") != null);
}

test "non-const enums are never inlined and keep their runtime object" {
    const alloc = testing.allocator;
    const out = try stripAndRender("enum E { A = 1 } const x = E.A;", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "E.A") != null);
    try testing.expect(std.mem.indexOf(u8, out, "var E = (function(_E)") != null);
}

test "optional member access is not inlined" {
    const alloc = testing.allocator;
    const out = try stripAndRender("const enum E { A = 1 } const x = E?.A;", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "E?.A") != null);
}

test "exported const enum members are still inlined" {
    const alloc = testing.allocator;
    const out = try stripAndRender("export const enum E { A = 1 } const x = E.A;", alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "const x = 1") != null);
}

test "bitwise, shift and exponent operators fold to JS numbers" {
    const alloc = testing.allocator;
    const out = try stripAndRender(
        "const enum E { A = 2 ** 3, B = 8 >> 1, C = 5 & 3, D = -4 } " ++
            "const a = E.A; const b = E.B; const c = E.C; const d = E.D;",
        alloc,
    );
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "const a = 8") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const b = 4") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const c = 1") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const d = -4") != null);
}

test "lowerUsingDecls also rewrites auto_accessor members to plain fields" {
    const alloc = testing.allocator;
    var backing = std.heap.ArenaAllocator.init(alloc);
    defer backing.deinit();
    const a = backing.allocator();

    const ast = @import("ast");
    var arena = ast.Arena.init(a);
    const zero = ast.Span{ .start = 0, .end = 0, .line = 1, .col = 1 };
    const key = try arena.push(.{ .ident = .{ .name = "x", .span = zero } });
    const members = try a.alloc(ast.ClassMember, 1);
    members[0] = .{
        .kind = .auto_accessor,
        .key = key,
        .value = null,
        .is_declare = false,
        .is_static = false,
        .is_computed = false,
        .accessibility = null,
        .is_abstract = false,
        .is_readonly = false,
        .decorators = &.{},
        .span = zero,
    };
    const name = try arena.push(.{ .ident = .{ .name = "C", .span = zero } });
    const class_p = try a.create(ast.ClassDecl);
    class_p.* = .{
        .id = name,
        .type_params = &.{},
        .super_class = null,
        .body = members,
        .decorators = &.{},
        .span = zero,
    };
    const class_id = try arena.push(.{ .class_decl = class_p });

    try strip_types.lowerUsingDecls(&arena, a);
    try testing.expect(arena.get(class_id).class_decl.body[0].kind == .field);
}
