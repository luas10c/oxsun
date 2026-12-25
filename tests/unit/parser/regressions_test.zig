//! Regression tests for correctness/security bugs found in audit:
//! silent truncation on common TS patterns and stack exhaustion on
//! deeply nested input.
const std = @import("std");
const testing = std.testing;
const util = @import("../../util.zig");
const declarations = @import("codegen").declarations;
const strip_types = @import("transform").strip_types;

fn renderTs(source: []const u8, alloc: std.mem.Allocator) ![]const u8 {
    var parsed = try util.parseTs(source, alloc);
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    return util.render(&parsed, alloc);
}

test "private readonly parameter property followed by more code" {
    const alloc = testing.allocator;
    const out = try renderTs("export class C { constructor(private readonly db: any) {} m() { return 1 } }\nconst b = 2\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "this.db = db;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const b = 2;") != null);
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

test "comparison after call is not eaten as type arguments" {
    const alloc = testing.allocator;
    const out = try renderTs("const v = foo(x) < 3\nconst w = 2\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "foo(x) < 3") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const w = 2;") != null);
}

test "nested generics ending in >> keep the initializer" {
    const alloc = testing.allocator;
    const out = try renderTs("const v: Array<Array<number>> = []\nconst w = 2\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const v = [];") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const w = 2;") != null);
}

test "unary operand of ** is parenthesized" {
    const alloc = testing.allocator;
    const out = try renderTs("const v = (-x) ** 2\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "(-x) ** 2") != null);
}

test "parameter properties are assigned after super()" {
    const alloc = testing.allocator;
    const out = try renderTs("class D extends B { constructor(private db: any) { super(); this.y = 1 } }\n", alloc);
    defer alloc.free(out);
    const super_idx = std.mem.indexOf(u8, out, "super()") orelse return error.TestUnexpectedResult;
    const assign_idx = std.mem.indexOf(u8, out, "this.db = db;") orelse return error.TestUnexpectedResult;
    try testing.expect(super_idx < assign_idx);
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

test "simple return type does not consume the function body" {
    const alloc = testing.allocator;
    const out = try renderTs("function f(): number { return 1 }\nconst y = 2\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "return 1;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 2;") != null);
}

test "semicolon-less type alias does not swallow the next declaration" {
    const alloc = testing.allocator;
    const out = try renderTs("type Id = string | number\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "declaration emit preserves interfaces, aliases and member types" {
    const alloc = testing.allocator;
    const src = "export interface Point { x: number; y: number }\nexport type Id = string | number\nexport class Repo { id: Id; get(id: Id): Id { return id } }\n";
    var parsed = try util.parseTs(src, alloc);
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const dts = try declarations.generate(&parsed.arena, parsed.alloc, src, parsed.program_id);
    try testing.expect(std.mem.indexOf(u8, dts, "interface Point { x: number; y: number }") != null);
    try testing.expect(std.mem.indexOf(u8, dts, "type Id = string | number") != null);
    try testing.expect(std.mem.indexOf(u8, dts, "id: Id;") != null);
    try testing.expect(std.mem.indexOf(u8, dts, "get(id: Id): Id;") != null);

    const js = try util.render(&parsed, alloc);
    defer alloc.free(js);
    try testing.expect(std.mem.indexOf(u8, js, "interface") == null);
    try testing.expect(std.mem.indexOf(u8, js, "type Id") == null);
}

test "ambient and declare declarations parse and stay out of JS" {
    const alloc = testing.allocator;
    const src = "export declare const VERSION: string;\ndeclare function g(a: number): string\nconst y = 2\n";
    var parsed = try util.parseTs(src, alloc);
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const dts = try declarations.generate(&parsed.arena, parsed.alloc, src, parsed.program_id);
    try testing.expect(std.mem.indexOf(u8, dts, "declare const VERSION: string") != null);
    try testing.expect(std.mem.indexOf(u8, dts, "function g(a: number): string;") != null);
    const js = try util.render(&parsed, alloc);
    defer alloc.free(js);
    try testing.expect(std.mem.indexOf(u8, js, "VERSION") == null);
    try testing.expect(std.mem.indexOf(u8, js, "const y = 2;") != null);
}

test "self-closing element followed by fragment keeps both statements" {
    const alloc = testing.allocator;
    const out = try renderTs("const a = <Comp x={1} />\nconst b = <><span>hi</span></>\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "React.createElement(Comp") != null);
    try testing.expect(std.mem.indexOf(u8, out, "React.Fragment") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"span\"") != null);
}

test "jsx automatic runtime emits _jsx calls and runtime import" {
    const alloc = testing.allocator;
    var parsed = try util.parse("const el = <div className=\"a\">{tpl}</div>\n", alloc, .{ .typescript = true, .jsx = true, .jsx_automatic = true });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "from \"react/jsx-runtime\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_jsx(\"div\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "children: tpl") != null);
}

test "jsx custom factory is honored in classic mode" {
    const alloc = testing.allocator;
    var parsed = try util.parse("const el = <div>{tpl}</div>\n", alloc, .{ .typescript = true, .jsx = true, .jsx_factory = "h" });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "h(\"div\"") != null);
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

test "contextual keywords work as binding and function names" {
    const alloc = testing.allocator;
    const out = try renderTs("let get = 1\nfunction set() { return get }\nconst y = set()\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "let get = 1;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "function set()") != null);
}

test "rest pattern with array pattern in arrow params does not crash" {
    // Regression: parseParenExprOrArrow accessed `.ident.span` on an
    // array_pat node (panic in safe builds, UB in release).
    const alloc = testing.allocator;
    var parsed = try util.parseTs("(...[x = (a) = 1]) => {};\n", alloc);
    defer parsed.deinit();
    // Completing without crashing is the assertion; diagnostics may be
    // present for this exotic pattern.
}

test "arrow function with return type annotation parses" {
    const alloc = testing.allocator;
    const out = try renderTs("const f = (): number => 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "() => 1") != null);
}

test "for loop with empty init and prefix update parses" {
    const alloc = testing.allocator;
    const out = try renderTs("let i = 0\nfor (; i < 10; ++i) { break }\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "++i") != null);
}

test "function type alias does not leak into JS" {
    const alloc = testing.allocator;
    const out = try renderTs("type F = (v: string) => void;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "=>") == null);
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

test "import call with type arguments parses" {
    const alloc = testing.allocator;
    const out = try renderTs("const a = import<string>(\"m\");\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "import(\"m\")") != null);
}

test "optional arrow parameter with type annotation parses" {
    const alloc = testing.allocator;
    const out = try renderTs("export const bar = (p?: Foo) => {};\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "p =>") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "definite assignment assertion on class fields parses" {
    const alloc = testing.allocator;
    const out = try renderTs("class A { a!: string; readonly b!: number }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "class A") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "class extends with type arguments parses" {
    const alloc = testing.allocator;
    const out = try renderTs("class C extends React.PureComponent<P, void> {}\nconst D = class extends Base<T> {};\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "extends React.PureComponent") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "import assignment lowers to a require binding" {
    const alloc = testing.allocator;
    const out = try renderTs("import A = require(\"./a\");\nA.prototype;\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "require(\"./a\")") != null);
    try testing.expect(std.mem.indexOf(u8, out, "A.prototype;") != null);
}

test "export assignment lowers to module.exports" {
    const alloc = testing.allocator;
    const out = try renderTs("class A {}\nexport = A;\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "module.exports = A") != null);
}

test "empty JSX fragment parses in ts inputs but comparisons stay intact" {
    const alloc = testing.allocator;
    const out = try renderTs("const e = <>Hello</>;\nconst cmp = a < b > c;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const cmp = a < b > c;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "class field type stops at next member without semicolon" {
    const alloc = testing.allocator;
    const out = try renderTs("class G extends E { p1: 'z'\n constructor() { super(); this.p1 = 'z' } }\nclass H { p1: number\n m() { return 1 } }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "constructor()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "m()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "asserts return type still parses after skipType ident boundary" {
    const alloc = testing.allocator;
    const out = try renderTs("function f(x: any): asserts x is string {}\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "function f(x)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "class index signatures are skipped" {
    const alloc = testing.allocator;
    const out = try renderTs("class B { [i: string]: Object; readonly [i: number]: number; m() {} }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "m()") != null);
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

test "rest parameter optional marker and initializer are consumed" {
    const alloc = testing.allocator;
    const out = try renderTs("function a3(...b?) {}\nfunction a4(...b = [1,2,3]) {}\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "function a3(...b)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "function type with asserts predicate parses" {
    const alloc = testing.allocator;
    const out = try renderTs("function f03(x: string, assert: (value: unknown) => asserts value) { assert(x); }\ntype F = (v: unknown) => asserts v is string;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "function f03(x, assert)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "template literal types are skipped whole" {
    const alloc = testing.allocator;
    const out = try renderTs("function test<T extends 'foo' | 'bar'>(name: `get${Capitalize<T>}`) {}\ntype S = `a${string}b${number}c`;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "function test(name)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "generic call type arguments are dropped" {
    const alloc = testing.allocator;
    const out = try renderTs("noParams<string>();\nfoo<Array<Array<number>>>(x);\nconst cmp = a < b > c;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "noParams();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "foo(x);") != null);
    try testing.expect(std.mem.indexOf(u8, out, "a < b > c") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "definite assignment on variable declarations parses" {
    const alloc = testing.allocator;
    const out = try renderTs("var b!: string;\nlet aa!: number[];\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "var b;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "let aa;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "typed rest parameter in arrow parses" {
    const alloc = testing.allocator;
    const out = try renderTs("const f = (...rest: U) => g(...rest);\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "(...rest) =>") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "generic call with object type arguments containing semicolons parses" {
    const alloc = testing.allocator;
    const out = try renderTs("var a9b = someGenerics9<{ a?: number; b?: string; }>({ a: 0 }, { b: '' }, null);\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "someGenerics9({") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "template literal type in conditional branch parses" {
    const alloc = testing.allocator;
    const out = try renderTs("type Join<T extends unknown[], D extends string> = T extends [string, ...infer U] ? `${T[0]}${D}${Join<U, D>}` : string;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "generic function type parses in params and aliases" {
    const alloc = testing.allocator;
    const out = try renderTs("function g(f: <T>(x: T) => void) { f(1); }\ntype F = <T>(x: T) => T;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "function g(f)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "=> T;") == null);
}

test "call after as-expression with generic type still parses as call" {
    const alloc = testing.allocator;
    const out = try renderTs("const r = (fn as Foo<T>)(1);\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "fn(1)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "generic methods named get and set parse" {
    const alloc = testing.allocator;
    const out = try renderTs("class C1 { get<K extends keyof this>(key: K) { return this[key] } set<K extends keyof this>(key: K, value: this[K]) { this[key] = value } }\nconst o = { get<T>(x: T) { return x } };\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "get(key)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "set(key, value)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "arrow body does not consume comma-separated siblings" {
    const alloc = testing.allocator;
    const out = try renderTs("const o = { getCanonicalFileName: path => path, getCurrentDirectory: ts.sys.getCurrentDirectory, getNewLine: () => ts.sys.newLine };\nfoo({ produce: () => 0, consume: n => n.toFixed() });\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "getCurrentDirectory: ts.sys.getCurrentDirectory") != null);
    try testing.expect(std.mem.indexOf(u8, out, "consume: n => n.toFixed()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "decorated computed-name methods parse" {
    const alloc = testing.allocator;
    var parsed = try util.parse("class C { @dec(1) method1() {} @dec(2) [\"method2\"]() {} @dec(3) [method3]() {} }\nconst y = 1\n", alloc, .{ .typescript = true, .decorators = true });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "[\"method2\"]") != null);
    try testing.expect(std.mem.indexOf(u8, out, "[method3]") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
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

test "as const in conditional branches parses" {
    const alloc = testing.allocator;
    const out = try renderTs("const b = Math.random() ? (arg) => \"first\" as const : (arg) => \"two\" as const;\ntype C<T> = T extends string ? number : boolean;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "\"first\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"two\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "import specifier named type parses" {
    const alloc = testing.allocator;
    const out = try renderTs("import { type, as, something } from \"./e.js\";\nconsole.log(type, as, something);\nimport { type Foo } from \"./t.js\";\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "{ type, as, something }") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "static public generic method named public parses" {
    const alloc = testing.allocator;
    const out = try renderTs("class Outer { static public<T>() {} public m() {} }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "static public()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "m()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "method signature without semicolon does not swallow index signature" {
    const alloc = testing.allocator;
    const out = try renderTs("class C {\n    hasOwnProperty(objectId: number): boolean\n    [objectId: number]: string[]\n    m() {}\n}\ntype K<T> = T extends string ? T[string] : number;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "m()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "non-null assertion chains with calls and members parse" {
    const alloc = testing.allocator;
    const out = try renderTs("o.test!();\no.test!!!();\nconst v = o.test!.x;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "o.test();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "o.test.x") != null);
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

test "nested JSX inside children container is transformed" {
    const alloc = testing.allocator;
    var parsed = try util.parse("const x = <ul>{items.map((c) => (<li key={c}>{c}</li>))}</ul>;\n", alloc, .{ .typescript = true, .jsx = true });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "<li") == null);
    try testing.expect(std.mem.indexOf(u8, out, "createElement(\"li\"") != null);
}

test "catch clause type annotation parses" {
    const alloc = testing.allocator;
    const out = try renderTs("try { } catch (x: any) { }\ntry { } catch (e: unknown) { console.log(e) }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "catch (e)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "arrow parameter shorthand default in object pattern parses" {
    const alloc = testing.allocator;
    const out = try renderTs("const fn2 = ({ headers = {} }) => {};\nfn2({ headers: { foo: 1 } });\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "fn2") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "optional markers and definite assertions in arrow params parse" {
    const alloc = testing.allocator;
    const out = try renderTs("const f = (x?=0) => 1;\nconst g = (x!: number) => x;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "(x = 0) =>") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "generic async arrow parses" {
    const alloc = testing.allocator;
    const out = try renderTs("const f = async <T>(value: T): Promise<T> => value;\nconst o = { test: async <T = undefined>(v: T) => v };\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "async (value) =>") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "decorator with type arguments parses" {
    const alloc = testing.allocator;
    var parsed = try util.parse("{ @g<number> class C {} }\nconst y = 1\n", alloc, .{ .typescript = true, .decorators = true });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
}

test "arrow return type ending in parenthesized function type parses" {
    const alloc = testing.allocator;
    const out = try renderTs("const fn = Math.random() ? arg : (): (() => arg) => {};\nconst g = (): () => void => () => {};\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "accessibility modifiers in object literals are discarded" {
    const alloc = testing.allocator;
    const out = try renderTs("let data = { public foo: \"hey\", private bar: \"nay\" };\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "foo: \"hey\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "bar: \"nay\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "non-null assertions in JSX attribute expressions are stripped" {
    const alloc = testing.allocator;
    var parsed = try util.parse("const x = <meta content={c.a!.b} title={!flag} other={a !== b} />;\n", alloc, .{ .typescript = true, .jsx = true });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "c.a.b") != null);
    try testing.expect(std.mem.indexOf(u8, out, "!flag") != null);
    try testing.expect(std.mem.indexOf(u8, out, "a !== b") != null);
}

test "casts, satisfies and generic calls in JSX expressions are cleaned" {
    const alloc = testing.allocator;
    var parsed = try util.parse("const a = <div className={foo as string} data={y as const} style={s satisfies CSSProperties} />;\nconst b = <div>{val as number}{foo<T>(1)}{a < b ? 1 : 2}</div>;\n", alloc, .{ .typescript = true, .jsx = true });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "as string") == null);
    try testing.expect(std.mem.indexOf(u8, out, "as const") == null);
    try testing.expect(std.mem.indexOf(u8, out, "satisfies") == null);
    try testing.expect(std.mem.indexOf(u8, out, "foo(1)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "a < b ? 1 : 2") != null);
}

test "chained casts and arrow annotations in JSX expressions are cleaned" {
    const alloc = testing.allocator;
    var parsed = try util.parse("const a = <div>{(v as unknown as string)}{items.map((c): string => c.name)}{items.map((c: Item) => c.name)}</div>;\n", alloc, .{ .typescript = true, .jsx = true });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "as unknown") == null);
    try testing.expect(std.mem.indexOf(u8, out, "as string") == null);
    try testing.expect(std.mem.indexOf(u8, out, "React.createElement(\"div\", null, v,") != null);
    try testing.expect(std.mem.indexOf(u8, out, ": string") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": Item") == null);
}

test "this parameters are erased from functions, methods and arrows" {
    const alloc = testing.allocator;
    const out = try renderTs("function f(this: Foo, x: number) { return x; }\nclass C { m(this: Foo, x: number) { return x; } }\nconst g = (this: Foo, x: number) => x;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "function f(x)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "m(x)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "x => x") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "parenthesized anonymous function expression statement keeps parens" {
    const alloc = testing.allocator;
    const out = try renderTs("(function() { return x });\nfor (let x of []) { (function() { return x}); }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "(function()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "dotted namespace lowers to nested IIFEs" {
    const alloc = testing.allocator;
    const out = try renderTs("namespace b.a { export const v = 1; }\nconsole.log(b.a.v);\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "var b") != null);
    try testing.expect(std.mem.indexOf(u8, out, ".a") != null);
    try testing.expect(std.mem.indexOf(u8, out, ".;") == null);
}

test "semicolon-less readonly fields and params named type parse" {
    const alloc = testing.allocator;
    const out = try renderTs("class C {\n readonly _A!: A\n readonly _L!: L\n constructor(readonly value: L, public type: string) {}\n}\nexport { type as as };\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "constructor(value, type)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "parenthesized ternary branches are not eaten as arrow return types" {
    const alloc = testing.allocator;
    const out = try renderTs("const r = (a) ? (b) : (c) ? d : e;\nconst f = (): number => 1;\nconst g = (): (() => number) => () => 1;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "a ? b :") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "index signature with function type returning object parses" {
    const alloc = testing.allocator;
    const out = try renderTs("class C1 { [s: symbol]: () => { x: number }; m() {} }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "m()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "anonymous class expression with implements clause parses" {
    const alloc = testing.allocator;
    const out = try renderTs("const C4 = class implements number {};\nconst C5 = class Inner implements I {};\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const C4 = class") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "enum members may be keyword identifiers" {
    const alloc = testing.allocator;
    const out = try renderTs("enum E { implements, interface, let, module, number, package, private, constructor, any, boolean }\nconst y = E.implements;\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "\"implements\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "E.implements") != null);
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

test "trailing comma after class heritage parses" {
    const alloc = testing.allocator;
    const out = try renderTs("class D extends C, {}\nclass E extends C, implements I {}\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "class D extends C") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "JSX tags starting with keywords parse" {
    const alloc = testing.allocator;
    var parsed = try util.parse("const x = <this._tagName>Hello</this._tagName>;\n", alloc, .{ .typescript = true, .jsx = true });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "this._tagName") != null);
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

test "accessibility modifiers on arrow parameters are consumed" {
    const alloc = testing.allocator;
    const out = try renderTs("var f7 = (private x: string, public y: number) => { };\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "(x, y) =>") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "literal member names after a field type are not swallowed" {
    const alloc = testing.allocator;
    const out = try renderTs("class Foo {\n    \"2.5\": B\n    3.0: number;\n    \"4.0\": string;\n}\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "3.0") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "parameter named static and optional index signature parse" {
    const alloc = testing.allocator;
    const out = try renderTs("class test { constructor(static) { } }\nclass C { [idx?: number]: any }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "constructor(static)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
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

test "new with computed member access parses while legacy new Type[] is rejected" {
    const alloc = testing.allocator;
    const out = try renderTs("var e = new obj[key](1);\nconst y = 1;\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "new obj[key](1)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);

    var bad = try util.parseTs("var a = new number[];", alloc);
    defer bad.deinit();
    try testing.expect(bad.diags.hasErrors());
}

test "malformed unicode escape and invalid implements do not hang" {
    const alloc = testing.allocator;
    var p1 = try util.parseTs("var arg\\u003", alloc);
    defer p1.deinit();

    var p2 = try util.parseTs("class Q implements x => void {}", alloc);
    defer p2.deinit();
    try testing.expect(p2.diags.hasErrors());
}

test "jsx automatic runtime extracts key as third arg and quotes namespaced tags" {
    const alloc = testing.allocator;
    var parsed = try util.parse(
        "const a = <li key={id} className=\"x\">hi</li>;\nconst b = <svg:path d=\"M0\" />;\nconst c = <Foo>{...items}</Foo>;\n",
        alloc,
        .{ .typescript = true, .jsx = true, .jsx_automatic = true },
    );
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "_jsx(\"li\",") != null);
    try testing.expect(std.mem.indexOf(u8, out, "key:") == null);
    try testing.expect(std.mem.indexOf(u8, out, "}, id)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"svg:path\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "...items") != null);
}

test "quoted enum member names with quotes are escaped and generic JSX tags strip type args" {
    const alloc = testing.allocator;
    const enum_out = try renderTs("enum E { 'fo\"o' }\n", alloc);
    defer alloc.free(enum_out);
    try testing.expect(std.mem.indexOf(u8, enum_out, "\"fo\\\"o\"") != null);

    var jsx_parsed = try util.parse("const x = <MyComp<Prop> a={10} b=\"hi\" />;\n", alloc, .{ .typescript = true, .jsx = true });
    defer jsx_parsed.deinit();
    try testing.expect(!jsx_parsed.diags.hasErrors());
    const jsx_out = try util.render(&jsx_parsed, alloc);
    defer alloc.free(jsx_out);
    try testing.expect(std.mem.indexOf(u8, jsx_out, "Prop") == null);
    try testing.expect(std.mem.indexOf(u8, jsx_out, "React.createElement(MyComp,") != null);
}

test "jsx automatic dev runtime emits _jsxDEV with source location metadata" {
    const alloc = testing.allocator;
    var parsed = try util.parse(
        "const el = <div key={k}><span>a</span><span>b</span></div>;\n",
        alloc,
        .{ .typescript = true, .jsx = true, .jsx_automatic = true, .jsx_dev = true },
    );
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "react/jsx-dev-runtime") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_jsxDEV(\"div\",") != null);
    try testing.expect(std.mem.indexOf(u8, out, "fileName:") != null);
    try testing.expect(std.mem.indexOf(u8, out, "lineNumber:") != null);
    try testing.expect(std.mem.indexOf(u8, out, "columnNumber:") != null);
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
    try testing.expect(std.mem.indexOf(u8, out, "import('./x.js')") != null);
}

test "jsx expression containers use real AST parser for complex TS expressions" {
    const alloc = testing.allocator;
    var parsed = try util.parse(
        \\const el = <div title='hi' data-v={fn<Record<string, number>>((x: Foo): Bar => { const y: number = x.n as number; return y!; })} extra={new Map<string, number>()}>{/* comment */}{"brace } in string"}{((a as A) satisfies B)}</div>;
    , alloc, .{ .typescript = true, .jsx = true });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "Record<") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": Foo") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": Bar") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": number") == null);
    try testing.expect(std.mem.indexOf(u8, out, "as number") == null);
    try testing.expect(std.mem.indexOf(u8, out, "Map<") == null);
    try testing.expect(std.mem.indexOf(u8, out, "as A") == null);
    try testing.expect(std.mem.indexOf(u8, out, "satisfies B") == null);
    try testing.expect(std.mem.indexOf(u8, out, "comment") == null);
    try testing.expect(std.mem.indexOf(u8, out, "\"brace } in string\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "new Map()") != null);
}

test "test262 edge cases: yield spread, for-of in, async of arrow, let, using newline, @await/@yield" {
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
