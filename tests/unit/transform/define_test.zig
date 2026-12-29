//! Tests for src/transform/define.zig
const std = @import("std");
const testing = std.testing;
const core = @import("core");

fn expectDefined(source: []const u8, expected: []const u8) !void {
    const cfg = core.config.Config{ .defines = &.{
        .{ .key = "__DEV__", .value = "false" },
        .{ .key = "process.env.NODE_ENV", .value = "\"production\"" },
        .{ .key = "V", .value = "1" },
        .{ .key = "N", .value = "-1" },
        .{ .key = "J", .value = "{\"a\":1}" },
        .{ .key = "O", .value = "a.b" },
    } };
    var result = try core.compiler.compile(source, "a.ts", cfg, testing.io, testing.allocator);
    defer result.deinit(testing.allocator);
    const start = "\"use strict\";\n";
    try testing.expectStringStartsWith(result.code, start);
    try testing.expectEqualStrings(expected, std.mem.trimEnd(u8, result.code[start.len..], "\n"));
}

test "shorthand properties" {
    try expectDefined(
        \\f({ __DEV__ });
    ,
        \\f({
        \\  __DEV__: false
        \\});
    );
}

test "names the file declares" {
    try expectDefined(
        \\import V from "v";
        \\function f(__DEV__, process) {
        \\  return [__DEV__, process.env.NODE_ENV, V];
        \\}
    ,
        \\import V from "v";
        \\function f(__DEV__, process) {
        \\  return [__DEV__, process.env.NODE_ENV, V];
        \\}
    );
}

test "property names, labels and members" {
    try expectDefined(
        \\class A { __DEV__ = 1 }
        \\a.__DEV__;
        \\__DEV__: for (;;) break __DEV__;
    ,
        \\class A {
        \\  __DEV__ = 1;
        \\}
        \\a.__DEV__;
        \\__DEV__: for (;;) break __DEV__;
    );
}

test "assignment targets" {
    try expectDefined(
        \\__DEV__ = 1;
        \\[__DEV__] = a;
        \\delete process.env.NODE_ENV;
        \\for (__DEV__ of a);
    ,
        \\__DEV__ = 1;
        \\[__DEV__] = a;
        \\delete process.env.NODE_ENV;
        \\for (__DEV__ of a) ;
    );
}

test "negative numbers and expressions" {
    try expectDefined(
        \\N ** 2;
        \\N.x;
        \\J.a;
        \\O.c;
    ,
        \\(-1) ** 2;
        \\(-1).x;
        \\({"a":1}).a;
        \\a.b.c;
    );
}

test "a dropped branch keeps its var" {
    try expectDefined(
        \\if (__DEV__) { var a = 1; }
        \\if (__DEV__) b();
    ,
        \\if (false) {
        \\  var a = 1;
        \\}
    );
}

test "a method picked by a condition does not get this" {
    try expectDefined(
        \\(process.env.NODE_ENV === "production" ? a.b : c)();
    ,
        \\(true ? a.b : c)();
    );
}
