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
