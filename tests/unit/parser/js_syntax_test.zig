//! Tests for JavaScript syntax edge cases, resource limits, and encoding in the parser.
const std = @import("std");
const testing = std.testing;
const util = @import("../../util.zig");
const strip_types = @import("transform").strip_types;

fn renderTs(source: []const u8, alloc: std.mem.Allocator) ![]const u8 {
    var parsed = try util.parse(source, alloc, .{ .typescript = true, .jsx = true, .decorators = true });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    return util.render(&parsed, alloc);
}

test "contextual keywords are valid property names" {
    const alloc = testing.allocator;
    const out = try renderTs("const v = a.b.get(1)\nconst w = a.type\nconst u = x.catch\nconst z = y.set(2)\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "a.b.get(1)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "a.type") != null);
    try testing.expect(std.mem.indexOf(u8, out, "x.catch") != null);
    try testing.expect(std.mem.indexOf(u8, out, "y.set(2)") != null);
}

test "private member access stays intact" {
    const alloc = testing.allocator;
    const out = try renderTs("class C { #x = 1; m() { return this.#x } }\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "this.#x") != null);
}

test "unary operand of ** is parenthesized" {
    const alloc = testing.allocator;
    const out = try renderTs("const v = (-x) ** 2\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "(-x) ** 2") != null);
}

test "malformed input produces an error diagnostic" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("function f( {", alloc);
    defer parsed.deinit();
    try testing.expect(parsed.diags.hasErrors());
}

test "deeply nested parens error instead of overflowing the stack" {
    const alloc = testing.allocator;
    var source = std.ArrayListUnmanaged(u8).empty;
    defer source.deinit(alloc);
    try source.appendSlice(alloc, "const v = ");
    for (0..5000) |_| try source.append(alloc, '(');
    try source.appendSlice(alloc, "1");
    for (0..5000) |_| try source.append(alloc, ')');
    var parsed = try util.parseTs(source.items, alloc);
    defer parsed.deinit();
    try testing.expect(parsed.diags.hasErrors());
}

test "long flat operator chain errors instead of crashing" {
    const alloc = testing.allocator;
    var source = std.ArrayListUnmanaged(u8).empty;
    defer source.deinit(alloc);
    try source.appendSlice(alloc, "const v = ");
    var i: usize = 0;
    while (i < 5000) : (i += 1) try source.appendSlice(alloc, "a+");
    try source.appendSlice(alloc, "b\n");
    var parsed = try util.parseTs(source.items, alloc);
    defer parsed.deinit();
    try testing.expect(parsed.diags.hasErrors());
}

test "moderate nesting still parses cleanly" {
    const alloc = testing.allocator;
    var source = std.ArrayListUnmanaged(u8).empty;
    defer source.deinit(alloc);
    try source.appendSlice(alloc, "const v = ");
    for (0..100) |_| try source.append(alloc, '(');
    try source.appendSlice(alloc, "1");
    for (0..100) |_| try source.append(alloc, ')');
    try source.appendSlice(alloc, "\n");
    const out = try renderTs(source.items, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const v = 1;") != null);
}

test "using declarations dispose in a finally block" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("using x = get()\nuse(x)\n", alloc);
    defer parsed.deinit();
    try strip_types.lowerUsingDecls(&parsed.arena, parsed.alloc);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const x = get();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "try {") != null);
    try testing.expect(std.mem.indexOf(u8, out, "finally") != null);
    try testing.expect(std.mem.indexOf(u8, out, "x[Symbol.dispose]?.()") != null);
}

test "using declaration in for-of parses" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("for (using x of xs) { console.log(x) }\n", alloc);
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    try strip_types.lowerUsingDecls(&parsed.arena, parsed.alloc);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "for (const x of xs)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "Symbol.dispose") != null);
}

test "contextual keywords work as binding and function names" {
    const alloc = testing.allocator;
    const out = try renderTs("let get = 1\nfunction set() { return get }\nconst y = set()\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "let get = 1;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "function set()") != null);
}

test "rest pattern with array pattern in arrow params does not crash" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("(...[x = (a) = 1]) => {};\n", alloc);
    defer parsed.deinit();
}

test "for loop with empty init and prefix update parses" {
    const alloc = testing.allocator;
    const out = try renderTs("let i = 0\nfor (; i < 10; ++i) { break }\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "++i") != null);
}

test "await is a valid binding name outside async scopes" {
    const alloc = testing.allocator;
    const out = try renderTs("function await() {}\nvar await = () => {};\nfunction f(await) { return await }\nconst c = (await) => await;\nlet d = 1;\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "function await()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "var await") != null);
    try testing.expect(std.mem.indexOf(u8, out, "function f(await)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "return await;") != null);
}

test "await identifier call and member access parse as references" {
    const alloc = testing.allocator;
    const out = try renderTs("function g(await) { await(); return await.x }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "await();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "await.x") != null);
}

test "await operator still parses inside async functions" {
    const alloc = testing.allocator;
    const out = try renderTs("async function f() { await g(); await (h()); const z = await i }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "await g();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "await h();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "await i") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "await as label and break label parse" {
    const alloc = testing.allocator;
    const out = try renderTs("function f() { await: for (;;) { break await } }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "await:") != null);
    try testing.expect(std.mem.indexOf(u8, out, "break await;") != null);
}

test "yield is a valid binding name outside generators" {
    const alloc = testing.allocator;
    const out = try renderTs("function yield() {}\nfunction f(yield) { yield(); return yield.x }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "function yield()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "yield();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "yield.x") != null);
}

test "yield operator still parses inside generators" {
    const alloc = testing.allocator;
    const out = try renderTs("function* g() { yield 1; yield (2); yield* h(); const z = yield; }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "yield 1;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "yield 2;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "yield* h();") != null);
}

test "anonymous generator methods parse in objects and classes" {
    const alloc = testing.allocator;
    const out = try renderTs("const o = { *() { yield 1 } };\nclass C { *() { yield 2 } }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "*()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "yield 1") != null);
    try testing.expect(std.mem.indexOf(u8, out, "yield 2") != null);
}

test "template literal as property name parses" {
    const alloc = testing.allocator;
    const out = try renderTs("const x = { `a`: 321 };\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "\"a\": 321") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "let and reserved words are valid binding identifiers in patterns" {
    const alloc = testing.allocator;
    const out = try renderTs("var let = {};\n(let[0] = 100);\nvar { while: while } = { while: 1 };\nfor (let let2 of []) {}\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "var let") != null);
    try testing.expect(std.mem.indexOf(u8, out, "let[0] = 100") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "empty parameter slots are skipped" {
    const alloc = testing.allocator;
    const out = try renderTs("class X { get x(,) { return 0 } }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "get x()") != null);
}

test "optional-chained tagged templates parse" {
    const alloc = testing.allocator;
    const out = try renderTs("a?.`b`;\na?.`b${1}c`;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "a?.`b`") != null);
    try testing.expect(std.mem.indexOf(u8, out, "`b${1}c`") != null);
}

test "template with substitutions as property name parses" {
    const alloc = testing.allocator;
    const out = try renderTs("var x = { `abc${123}def`: 321 };\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, ": 321") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "object kv assignment in rest destructuring parses" {
    const alloc = testing.allocator;
    const out = try renderTs("var a, b;\n[...{ 0: a = \"\", b }] = [\"\", 1];\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "import member access beyond meta parses leniently" {
    const alloc = testing.allocator;
    const out = try renderTs("export let y = import.metal;\nexport const u = import.meta.url;\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "import.meta") != null);
    try testing.expect(std.mem.indexOf(u8, out, "import.meta.url") != null);
}

test "export star as string name parses" {
    const alloc = testing.allocator;
    const out = try renderTs("export * as \"<Z>\" from \"./m\";\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "\"<Z>\"") != null);
}

test "arrow body does not consume comma-separated siblings" {
    const alloc = testing.allocator;
    const out = try renderTs("const o = { a: p => p, b: obj.getValue, c: () => obj.value };\nfoo({ produce: () => 0, consume: n => n.toFixed() });\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "b: obj.getValue") != null);
    try testing.expect(std.mem.indexOf(u8, out, "consume: n => n.toFixed()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "UTF-16LE input with BOM is transcoded before parsing" {
    const alloc = testing.allocator;
    const core = @import("core");
    const text = "const x: number = 1\n";
    var buf = std.ArrayListUnmanaged(u8).empty;
    defer buf.deinit(alloc);
    try buf.appendSlice(alloc, &.{ 0xFF, 0xFE });
    for (text) |c| {
        try buf.appendSlice(alloc, &.{ c, 0 });
    }
    var result = try core.compiler.compile(buf.items, "x.ts", .{}, std.testing.io, alloc);
    defer result.deinit(alloc);
    for (result.diagnostics) |d| {
        try testing.expect(d.severity != .err);
    }
    try testing.expect(std.mem.indexOf(u8, result.code, "number") == null);
    try testing.expect(
        std.mem.indexOf(u8, result.code, "const x = 1") != null or
            std.mem.indexOf(u8, result.code, "const x= 1") != null,
    );
}

test "export default object literal parses as expression" {
    const alloc = testing.allocator;
    const out = try renderTs("export default {\n a: \"a\",\n b: \"b\",\n};\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "export default") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "arrow parameter shorthand default in object pattern parses" {
    const alloc = testing.allocator;
    const out = try renderTs("const fn2 = ({ opts = {} }) => {};\nfn2({ opts: { foo: 1 } });\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "fn2") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "parenthesized anonymous function expression statement keeps parens" {
    const alloc = testing.allocator;
    const out = try renderTs("(function() { return x });\nfor (let x of []) { (function() { return x}); }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "(function()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "unicode escapes in identifiers parse" {
    const alloc = testing.allocator;
    const out = try renderTs("class C\\u0032 {}\nconst \\u0061bc = 1;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "C\\u0032") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "async identifier statements and computed method signatures parse" {
    const alloc = testing.allocator;
    const out = try renderTs("export default async<number>();\nasync(1);\nclass C {\n    [\"foo\"](): void\n    [\"bar\"](): void;\n    [\"foo\"]() {}\n}\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "export default async()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "non-string import attribute values are tolerated" {
    const alloc = testing.allocator;
    const out = try renderTs("import a from \"./a\" with { field: 0, other: \"x\" };\nconsole.log(a);\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "varied import attribute values are tolerated" {
    const alloc = testing.allocator;
    const out = try renderTs("import a from \"./a\" with { f1: 0, f2: `a`, f3: /a/g, f4: [\"a\"], f5: { a: 0 } };\nconsole.log(a);\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "for-in with expression init and computed destructuring keys parse" {
    const alloc = testing.allocator;
    const out = try renderTs("for (key in {}) { console.log(key); }\nlet { [\"a\" + \"b\"]: v = 1, ...rest } = {};\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "for (key in {})") != null);
    try testing.expect(std.mem.indexOf(u8, out, "[\"a\" + \"b\"]: v = 1") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "template literal property names become string or computed keys" {
    const alloc = testing.allocator;
    const out = try renderTs("var x = { `a`: 321, `abc${123}def`: 1 };\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "\"a\": 321") != null);
    try testing.expect(std.mem.indexOf(u8, out, "[`abc${123}def`]") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "malformed unicode escape does not hang" {
    const alloc = testing.allocator;
    var p = try util.parseTs("var arg\\u003", alloc);
    defer p.deinit();
}

test "private identifiers starting with $ or unicode parse cleanly" {
    const alloc = testing.allocator;
    const out = try renderTs("class C { #$ = 1; #π() { return this.#$ + this.#\u{0061}; } }\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "#$ = 1;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "#π()") != null);
}

test "numeric separators, form-feed whitespace, and dynamic import trailing comma parse" {
    const alloc = testing.allocator;
    const out = try renderTs("const a = 0x1_F;\x0cconst b = 0b1_0;\x0bconst c = .1_01e1_0;\nimport('./x.js', {},);\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "0x1_F") != null);
    try testing.expect(std.mem.indexOf(u8, out, "0b1_0") != null);
    try testing.expect(std.mem.indexOf(u8, out, ".1_01e1_0") != null);
    try testing.expect(std.mem.indexOf(u8, out, "import('./x.js', {})") != null);
}

test "edge cases: yield spread, for-of in, async of arrow, let, using newline, @await/@yield" {
    const alloc = testing.allocator;
    const out = try renderTs(
        \\async function *gen() { yield [...yield]; yield [...yield yield]; }
        \\for ({ prop = 'x' in {} } of [{}]) {}
        \\for (async of => {}; false;) {}
        \\var let = 1; let = 2; for (let; false;) break; for (let in {}) break;
        \\{ using
        \\let = "ok"; }
        \\{ await using
        \\let = "ok"; }
        \\@await @yield class C {}
    , alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "yield [...yield];") != null);
    try testing.expect(std.mem.indexOf(u8, out, "async (of) =>") != null);
    try testing.expect(std.mem.indexOf(u8, out, "for (let in {})") != null);
}

test "await preserves parentheses around assignment expressions" {
    const alloc = testing.allocator;
    const out = try renderTs(
        \\async function f(flag: boolean, state: unknown) {
        \\  let p1: Promise<object> | undefined
        \\  let p2: Promise<object> | undefined
        \\  const res = flag
        \\    ? await (p1 ??= (async () => {
        \\        return {}
        \\      })())
        \\    : await (p2 ??= load(state))
        \\  await (a = b)
        \\  await (a ||= b)
        \\  await (a &&= b)
        \\  await (a += b)
        \\  return res
        \\}
    , alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "await (p1 ??= ") != null);
    try testing.expect(std.mem.indexOf(u8, out, "await (p2 ??= load(state))") != null);
    try testing.expect(std.mem.indexOf(u8, out, "await (a = b)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "await (a ||= b)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "await (a &&= b)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "await (a += b)") != null);
}

fn jsHasErrors(source: []const u8) !bool {
    var parsed = try util.parse(source, testing.allocator, .{ .typescript = false, .jsx = false });
    defer parsed.deinit();
    return parsed.diags.hasErrors();
}

test "duplicate __proto__ is rejected in object literals only" {
    try testing.expect(try jsHasErrors("x = { __proto__: a, __proto__: b }\n"));
    try testing.expect(try jsHasErrors("x = { '__proto__': a, __proto__: b }\n"));
    try testing.expect(!try jsHasErrors("x = { __proto__: a, ['__proto__']: b }\n"));
    try testing.expect(!try jsHasErrors("({ __proto__: a, __proto__: b } = x)\n"));
}
