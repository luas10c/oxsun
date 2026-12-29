const std = @import("std");
const testing = std.testing;
const core = @import("core");

fn compileWithCheck(src: []const u8, filename: []const u8, check: bool, alloc: std.mem.Allocator) !core.compiler.CompileResult {
    return core.compiler.compile(src, filename, .{ .check = check }, std.testing.io, alloc);
}

fn expectDiagContains(result: core.compiler.CompileResult, needle: []const u8) !void {
    for (result.diagnostics) |d| {
        if (d.severity == .err and std.mem.indexOf(u8, d.message, needle) != null) return;
    }
    std.debug.print("Expected diagnostic containing '{s}', got {d} diagnostic(s):\n", .{ needle, result.diagnostics.len });
    for (result.diagnostics) |d| {
        std.debug.print("  - [{s}] {s}\n", .{ @tagName(d.severity), d.message });
    }
    return error.TestExpectedDiagnostic;
}

fn expectNoErrors(result: core.compiler.CompileResult) !void {
    for (result.diagnostics) |d| {
        if (d.severity == .err) {
            std.debug.print("Unexpected error: {s}:{d}:{d}: {s}\n", .{ d.filename, d.line, d.col, d.message });
            return error.TestUnexpectedDiagnostic;
        }
    }
}

test "check: false ignores undeclared identifiers" {
    var res = try compileWithCheck("adasasd.toFixed()\n", "a.ts", false, testing.allocator);
    defer res.deinit(testing.allocator);
    try expectNoErrors(res);
}

test "phase 1: reports Cannot find name for undeclared identifier" {
    var res = try compileWithCheck("adasasd.toFixed()\n", "a.ts", true, testing.allocator);
    defer res.deinit(testing.allocator);
    try expectDiagContains(res, "Cannot find name 'adasasd'");
}

test "phase 1: allows built-in globals and typeof undeclared" {
    const src =
        \\console.log(Math.PI, Promise.resolve(1), typeof nonexistent)
        \\
    ;
    var res = try compileWithCheck(src, "a.ts", true, testing.allocator);
    defer res.deinit(testing.allocator);
    try expectNoErrors(res);
}

test "phase 1: detects const reassignment and update" {
    var res1 = try compileWithCheck("const x = 1\nx = 2\n", "a.ts", true, testing.allocator);
    defer res1.deinit(testing.allocator);
    try expectDiagContains(res1, "Cannot assign to 'x' because it is a constant");

    var res2 = try compileWithCheck("const y = 1\ny++\n", "a.ts", true, testing.allocator);
    defer res2.deinit(testing.allocator);
    try expectDiagContains(res2, "Cannot assign to 'y' because it is a constant");
}

test "phase 1: detects block-scoped redeclaration" {
    var res = try compileWithCheck("let a = 1\nlet a = 2\n", "a.ts", true, testing.allocator);
    defer res.deinit(testing.allocator);
    try expectDiagContains(res, "Cannot redeclare block-scoped variable 'a'");
}

test "phase 1: supports hoisted function calls" {
    const src =
        \\greet("world")
        \\function greet(name: string): string {
        \\  return "hi " + name
        \\}
        \\
    ;
    var res = try compileWithCheck(src, "a.ts", true, testing.allocator);
    defer res.deinit(testing.allocator);
    try expectNoErrors(res);
}

test "phase 2: variable and assignment type mismatches" {
    var res1 = try compileWithCheck("const s: string = 123\n", "a.ts", true, testing.allocator);
    defer res1.deinit(testing.allocator);
    try expectDiagContains(res1, "Type 'number' is not assignable to type 'string'");

    var res2 = try compileWithCheck("let n: number = 1\nn = 'oops'\n", "a.ts", true, testing.allocator);
    defer res2.deinit(testing.allocator);
    try expectDiagContains(res2, "Type 'string' is not assignable to type 'number'");
}

test "phase 2: function return and call argument checks" {
    var res1 = try compileWithCheck("function f(): number { return 'bad' }\n", "a.ts", true, testing.allocator);
    defer res1.deinit(testing.allocator);
    try expectDiagContains(res1, "Type 'string' is not assignable to type 'number'");

    const src2 =
        \\function add(a: number, b: number): number { return a + b }
        \\add('x', 1)
        \\
    ;
    var res2 = try compileWithCheck(src2, "a.ts", true, testing.allocator);
    defer res2.deinit(testing.allocator);
    try expectDiagContains(res2, "Argument of type 'string' is not assignable to parameter of type 'number'");

    const src3 =
        \\function add(a: number, b: number): number { return a + b }
        \\add(1)
        \\
    ;
    var res3 = try compileWithCheck(src3, "a.ts", true, testing.allocator);
    defer res3.deinit(testing.allocator);
    try expectDiagContains(res3, "Expected at least 2 arguments, but got 1");
}

test "phase 2: object literal and interface property checks" {
    const src =
        \\interface User { name: string; age: number }
        \\const u: User = { name: 'Ana', age: 30 }
        \\const bad = u.missing
        \\
    ;
    var res = try compileWithCheck(src, "a.ts", true, testing.allocator);
    defer res.deinit(testing.allocator);
    try expectDiagContains(res, "Property 'missing' does not exist on type 'User'");

    var res2 = try compileWithCheck("const o = { a: 1 }\nconst b = o.nope\n", "a.ts", true, testing.allocator);
    defer res2.deinit(testing.allocator);
    try expectDiagContains(res2, "Property 'nope' does not exist");
}

test "phase 2: union types, satisfies, and as assertion" {
    const ok_src =
        \\let v: string | number = 1
        \\v = 'ok'
        \\const ok = v as string
        \\
    ;
    var res_ok = try compileWithCheck(ok_src, "a.ts", true, testing.allocator);
    defer res_ok.deinit(testing.allocator);
    try expectNoErrors(res_ok);

    var res_bad = try compileWithCheck("const x = 123 satisfies string\n", "a.ts", true, testing.allocator);
    defer res_bad.deinit(testing.allocator);
    try expectDiagContains(res_bad, "does not satisfy the expected type 'string'");
}

test "phase 3: cross-file relative import checks" {
    var tmp = testing.tmpDir(.{});
    defer tmp.cleanup();

    try tmp.dir.writeFile(testing.io, .{
        .sub_path = "math.ts",
        .data = "export function add(a: number, b: number): number { return a + b }\n",
    });

    var path_buf: [std.fs.max_path_bytes]u8 = undefined;
    const dir_len = try tmp.dir.realPath(testing.io, &path_buf);
    const dir_path = path_buf[0..dir_len];
    const main_path = try std.fs.path.join(testing.allocator, &.{ dir_path, "main.ts" });
    defer testing.allocator.free(main_path);

    const bad_member = "import { nope } from './math'\nconsole.log(nope)\n";
    var res1 = try compileWithCheck(bad_member, main_path, true, testing.allocator);
    defer res1.deinit(testing.allocator);
    try expectDiagContains(res1, "has no exported member 'nope'");

    const bad_arg = "import { add } from './math'\nadd('wrong', 2)\n";
    var res2 = try compileWithCheck(bad_arg, main_path, true, testing.allocator);
    defer res2.deinit(testing.allocator);
    try expectDiagContains(res2, "Argument of type 'string' is not assignable to parameter of type 'number'");

    const ok_src = "import { add } from './math'\nconst total: number = add(1, 2)\nconsole.log(total)\n";
    var res3 = try compileWithCheck(ok_src, main_path, true, testing.allocator);
    defer res3.deinit(testing.allocator);
    try expectNoErrors(res3);
}

test "resolves value and type re-exports through barrel index and chains" {
    var tmp = testing.tmpDir(.{});
    defer tmp.cleanup();

    try tmp.dir.createDirPath(testing.io, "barrel/nested");
    try tmp.dir.writeFile(testing.io, .{
        .sub_path = "barrel/nested/route.ts",
        .data =
        \\export const ROUTES_METADATA = Symbol('routes')
        \\export interface RouteMetadata { path: string; method: string }
        \\export type RouteMethod = 'GET' | 'POST'
        \\export function route(path: string): string { return path }
        \\
        ,
    });
    try tmp.dir.writeFile(testing.io, .{
        .sub_path = "barrel/nested/index.ts",
        .data =
        \\export { route, ROUTES_METADATA } from './route'
        \\export type { RouteMetadata, RouteMethod } from './route'
        \\
        ,
    });
    try tmp.dir.writeFile(testing.io, .{
        .sub_path = "barrel/index.ts",
        .data =
        \\export { route, ROUTES_METADATA, type RouteMetadata } from './nested'
        \\export type { RouteMethod } from './nested'
        \\
        ,
    });
    try tmp.dir.writeFile(testing.io, .{
        .sub_path = "star.ts",
        .data =
        \\export * from './barrel'
        \\
        ,
    });

    var path_buf: [std.fs.max_path_bytes]u8 = undefined;
    const dir_len = try tmp.dir.realPath(testing.io, &path_buf);
    const dir_path = path_buf[0..dir_len];
    const main_path = try std.fs.path.join(testing.allocator, &.{ dir_path, "consumer.ts" });
    defer testing.allocator.free(main_path);

    const src =
        \\import { route, ROUTES_METADATA, type RouteMetadata } from './barrel'
        \\import type { RouteMethod } from './barrel'
        \\import { route as starRoute, type RouteMethod as StarMethod } from './star'
        \\const m: RouteMetadata = { path: '/ok', method: 'GET' }
        \\const verb: RouteMethod = 'POST'
        \\const verb2: StarMethod = 'GET'
        \\const p: string = route(m.path)
        \\const p2: string = starRoute(m.path)
        \\console.log(ROUTES_METADATA, verb, verb2, p, p2)
        \\
    ;
    var res = try compileWithCheck(src, main_path, true, testing.allocator);
    defer res.deinit(testing.allocator);
    try expectNoErrors(res);
}

test "resolves relative import type and elided interface imports" {
    var tmp = testing.tmpDir(.{});
    defer tmp.cleanup();

    try tmp.dir.writeFile(testing.io, .{
        .sub_path = "types.ts",
        .data =
        \\export interface Foo { a: string }
        \\export type Bar = 'x' | 'y'
        \\export type Obj = { id: number; label: string }
        \\export const VALUE = 42
        \\
        ,
    });

    var path_buf: [std.fs.max_path_bytes]u8 = undefined;
    const dir_len = try tmp.dir.realPath(testing.io, &path_buf);
    const dir_path = path_buf[0..dir_len];
    const main_path = try std.fs.path.join(testing.allocator, &.{ dir_path, "consumer.ts" });
    defer testing.allocator.free(main_path);

    const src =
        \\import type { Foo } from './types'
        \\import type { Bar, Obj } from './types'
        \\import { VALUE, type Foo as Foo2 } from './types'
        \\import { Obj as ObjValueImport } from './types'
        \\const f: Foo = { a: 'hi' }
        \\const f2: Foo2 = { a: 'bye' }
        \\const b: Bar = 'x'
        \\const o: Obj = { id: VALUE, label: f.a }
        \\const o2: ObjValueImport = { id: 1, label: f2.a }
        \\console.log(f, f2, b, o, o2)
        \\
    ;
    var res = try compileWithCheck(src, main_path, true, testing.allocator);
    defer res.deinit(testing.allocator);
    try expectNoErrors(res);
}

test "narrows union types with typeof including Constructor<T>" {
    const src =
        \\type Constructor<T = any> = new (...args: any[]) => T
        \\function tokenName(identifier: string | symbol | Constructor<any>): string | symbol {
        \\  if (typeof identifier === 'symbol') {
        \\    return identifier
        \\  }
        \\  if (typeof identifier === 'string') {
        \\    return identifier
        \\  }
        \\  return 'ctor'
        \\}
        \\function onlySymbol(identifier: string | symbol | Constructor<any>): symbol {
        \\  if (typeof identifier !== 'symbol') {
        \\    return Symbol('fallback')
        \\  }
        \\  return identifier
        \\}
        \\console.log(tokenName('a'), onlySymbol(Symbol('b')))
        \\
    ;
    var res = try compileWithCheck(src, "narrow.ts", true, testing.allocator);
    defer res.deinit(testing.allocator);
    try expectNoErrors(res);
}

test "accepts regex literals in expression contexts" {
    const src =
        \\const r1 = /abc/
        \\const r2 = /[a-z]/g
        \\const r3 = /foo\/bar/i
        \\function testRe(s: string): boolean {
        \\  return r1.test(s) && r2.test(s) && /xyz/.test(s) && r3.test(s)
        \\}
        \\console.log(testRe('abc'))
        \\
    ;
    var res = try compileWithCheck(src, "regex.ts", true, testing.allocator);
    defer res.deinit(testing.allocator);
    try expectNoErrors(res);
}

test "infers bigint for n-suffixed literals and arithmetic/bitwise ops" {
    const src =
        \\const one = 1n
        \\const mod = 1000000007n
        \\function modMul(base: bigint, factor: bigint, modulus: bigint): bigint {
        \\  const rem: bigint = base % modulus
        \\  const prod: bigint = rem * factor
        \\  const sum: bigint = prod + one
        \\  const masked: bigint = sum & 0xffn
        \\  const shifted: bigint = masked >> 1n
        \\  const neg: bigint = -shifted
        \\  return ~neg
        \\}
        \\let counter = 0n
        \\counter++
        \\const out: bigint = modMul(counter, 3n, mod)
        \\console.log(out)
        \\
    ;
    var res = try compileWithCheck(src, "bigint.ts", true, testing.allocator);
    defer res.deinit(testing.allocator);
    try expectNoErrors(res);
}

test "handles circular re-exports and sequential checks without crashing" {
    var tmp = testing.tmpDir(.{});
    defer tmp.cleanup();

    try tmp.dir.writeFile(testing.io, .{
        .sub_path = "a.ts",
        .data =
        \\export { valB } from './b'
        \\export const valA = 1
        \\
        ,
    });
    try tmp.dir.writeFile(testing.io, .{
        .sub_path = "b.ts",
        .data =
        \\export { valA } from './a'
        \\export const valB = 2
        \\
        ,
    });

    var path_buf: [std.fs.max_path_bytes]u8 = undefined;
    const dir_len = try tmp.dir.realPath(testing.io, &path_buf);
    const dir_path = path_buf[0..dir_len];
    const main_a = try std.fs.path.join(testing.allocator, &.{ dir_path, "main_a.ts" });
    defer testing.allocator.free(main_a);
    const main_b = try std.fs.path.join(testing.allocator, &.{ dir_path, "main_b.ts" });
    defer testing.allocator.free(main_b);

    for (0..10) |_| {
        var res_a = try compileWithCheck("import { valA, valB } from './a'\nconsole.log(valA, valB)\n", main_a, true, testing.allocator);
        defer res_a.deinit(testing.allocator);
        try expectNoErrors(res_a);

        var res_b = try compileWithCheck("import { valA, valB } from './b'\nconsole.log(valA, valB)\n", main_b, true, testing.allocator);
        defer res_b.deinit(testing.allocator);
        try expectNoErrors(res_b);
    }
}

test "reports line and column for every error across LF, CRLF and CR" {
    const src = "const a: string = 1\n\r\n  const b: string = 2\r\n\rconst c: string = 3\n";
    var res = try compileWithCheck(src, "test.ts", true, testing.allocator);
    defer res.deinit(testing.allocator);

    try testing.expectEqual(@as(usize, 3), res.diagnostics.len);
    const lineColAt = @import("lexer").token.lineColAt;
    for (res.diagnostics, [_][]const u8{ "1", "2", "3" }) |d, value| {
        const init = std.mem.indexOf(u8, src, value).?;
        const line = lineColAt(src, @intCast(init)).line;
        try testing.expectEqual(line, d.line);
        try testing.expect(d.col >= 1 and d.col <= lineColAt(src, @intCast(init)).col);
    }
}

test "array types that allocate while they are resolved do not crash" {
    const src =
        \\const a: string[] = ["b"];
        \\const c: Array<{ d: number }[]> = [];
        \\let e: string[][][] = [];
        \\e = [[["f"]]];
        \\c.push([{ d: 1 }]);
        \\export { a };
        \\
    ;
    var res = try compileWithCheck(src, "a.ts", true, testing.allocator);
    defer res.deinit(testing.allocator);
    try expectNoErrors(res);
}
