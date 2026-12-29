//! Tests for src/transform/minify.zig and src/transform/rename_locals.zig
const std = @import("std");
const testing = std.testing;
const core = @import("core");

fn expectMinified(source: []const u8, expected: []const u8) !void {
    const cfg = core.config.Config{ .minify = true, .parser = .{ .decorators = true } };
    var result = try core.compiler.compile(source, "a.ts", cfg, testing.io, testing.allocator);
    defer result.deinit(testing.allocator);
    const start = "\"use strict\";";
    try testing.expectStringStartsWith(result.code, start);
    try testing.expectEqualStrings(expected, result.code[start.len..]);
}

test "locals and parameters get short names" {
    try expectMinified(
        \\function add(first, second) {
        \\  const total = first + second;
        \\  return total;
        \\}
    ,
        \\function add(a, b) {const c = a + b;return c;}
    );
}

test "every kind of scope" {
    try expectMinified(
        \\function f(list, { size, other: renamed = size }) {
        \\  for (const item of list) {
        \\    while (item.size < size) size--;
        \\    try { g(item); } catch (error) { h(error, renamed); }
        \\  }
        \\  const inner = (value) => `${value} ${size}`;
        \\  class Local { method(argument) { return [argument, inner]; } }
        \\  return { size, inner, Local };
        \\}
    ,
        \\function f(a, { size: b, other: c = b }) {for (const d of a) {while (d.size < b) b--;try {g(d);} catch (a) {h(a, c);}}const d = a => `${a} ${b}`;class Local {method(a) {return [a, d];}}return {size: b,inner: d,Local};}
    );
}

test "a nested name does not capture an outer one" {
    try expectMinified(
        \\function f(outer) {
        \\  return (inner) => { const deep = inner + outer; return () => deep + outer; };
        \\}
    ,
        \\function f(a) {return b => {const c = b + a;return () => c + a;};}
    );
}

test "names of the module and globals are not taken" {
    try expectMinified(
        \\const a = 1;
        \\function f(first, second) { return a + b + first + second; }
    ,
        \\const a = 1;function f(c, d) {return a + b + c + d;}
    );
}

test "functions, classes and parameter properties keep their names" {
    try expectMinified(
        \\function f() {
        \\  function helper() {}
        \\  class Model { constructor(private value: number) {} }
        \\  return [helper, Model];
        \\}
    ,
        \\function f() {function helper() {}class Model {constructor(value) {this.value = value;}}return [helper, Model];}
    );
}

test "eval and with keep every name they can reach" {
    try expectMinified(
        \\function f(outer) {
        \\  function g(inner) { eval("inner + outer"); }
        \\  function h(other) { return other; }
        \\}
    ,
        \\function f(outer) {function g(inner) {eval("inner + outer");}function h(a) {return a;}}
    );
}

test "var that is hoisted through a catch of the same name" {
    try expectMinified(
        \\function f() {
        \\  try {} catch (error) { var error = 1; }
        \\  return error;
        \\}
    ,
        \\function f() {try {} catch (error) {var error = 1;}return error;}
    );
}

test "a block does not redeclare a var that passes through it" {
    try expectMinified(
        \\function f() {
        \\  { let first = 1; { var second = first; } }
        \\  return second;
        \\}
    ,
        \\function f() {{let b = 1;{var a = b;}}return a;}
    );
}

test "declarations after return are kept" {
    try expectMinified(
        \\function f() {
        \\  return g();
        \\  function g() { return late; }
        \\  var late = 1;
        \\  h();
        \\}
    ,
        \\function f() {return g();function g() {return a;}var a = 1;}
    );
}

test "a dropped branch keeps its var" {
    try expectMinified(
        \\function f() {
        \\  if (false) { var a = 1; }
        \\  a = 2;
        \\}
    ,
        \\function f() {if (false) {var a = 1;}a = 2;}
    );
}

test "what is at the top is not dropped" {
    try expectMinified(
        \\throw 1;
        \\export const a = 1;
    ,
        \\throw 1;export const a = 1;
    );
}

test "numbers are only folded into shorter literals" {
    try expectMinified(
        \\f(2 * 3, 1 / 3, 1 - 2, 1e308 * 10, (-5) ** 2, 0.5 + 0.25);
    ,
        \\f(6, 1 / 3, 1 - 2, 1e308 * 10, (-5) ** 2, 0.75);
    );
}

test "strings are joined with their escapes" {
    try expectMinified(
        \\f("a\"" + "b", '"' + "c", "\0" + "1");
    ,
        \\f("a\"b", '"' + "c", "\0" + "1");
    );
}

test "decorators that are not lowered" {
    try expectMinified(
        \\x = @d class { @e y = 1; };
    ,
        \\x = @d class {@e y = 1;};
    );
}

test "aliases of a namespace member" {
    try expectMinified(
        \\namespace N {
        \\  import Alias = M.A;
        \\  export const b = new Alias();
        \\}
    ,
        \\var N;(function(a) {var b = M.A;a.b = new b();})(N || (N = {}));
    );
}
