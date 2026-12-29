//! Tests for TypeScript syntax parsing, type erasure, and declaration emit.
const std = @import("std");
const testing = std.testing;
const util = @import("../../util.zig");
const declarations = @import("codegen").declarations;

fn renderTs(source: []const u8, alloc: std.mem.Allocator) ![]const u8 {
    var parsed = try util.parseTs(source, alloc);
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    _ = try @import("transform").strip_types.stripTypes(&parsed.arena, parsed.alloc);
    return util.render(&parsed, alloc);
}

test "private readonly parameter property followed by more code" {
    const alloc = testing.allocator;
    const out = try renderTs("export class C { constructor(private readonly db: any) {} m() { return 1 } }\nconst b = 2\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "this.db = db;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const b = 2;") != null);
}

test "comparison after call is not eaten as type arguments" {
    const alloc = testing.allocator;
    const out = try renderTs("const v = foo(x) < 3\nconst w = 2\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "foo(x) < 3") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const w = 2;") != null);
}

test "chained comparisons are not parsed as type arguments" {
    const alloc = testing.allocator;
    const out = try renderTs(
        \\x = a < b && c > (d);
        \\y = a < b || c > (d);
        \\z = f<{ -readonly [K in T]+?: -1 }>(a);
    , alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "a < b && c > ") != null);
    try testing.expect(std.mem.indexOf(u8, out, "a < b || c > ") != null);
    try testing.expect(std.mem.indexOf(u8, out, "z = f(a)") != null);
}

test "comparisons with a ternary or arithmetic are not parsed as type arguments" {
    const alloc = testing.allocator;
    const out = try renderTs(
        \\x1 = a < b ? c : d > (e);
        \\x2 = a < b + c > (e);
        \\x3 = a < b - 1 > (e);
        \\x4 = f<A extends B ? C : D>(a);
        \\x5 = f<-1 | -2>(a);
        \\x6 = f<(p?: A) => B, [C?]>(a);
    , alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "x1 = a < b ? c : d > ") != null);
    try testing.expect(std.mem.indexOf(u8, out, "x2 = a < b + c > ") != null);
    try testing.expect(std.mem.indexOf(u8, out, "x3 = a < b - 1 > ") != null);
    try testing.expect(std.mem.indexOf(u8, out, "x4 = f(a)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "x5 = f(a)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "x6 = f(a)") != null);
}

test "nested generics ending in >> keep the initializer" {
    const alloc = testing.allocator;
    const out = try renderTs("const v: Array<Array<number>> = []\nconst w = 2\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const v = [];") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const w = 2;") != null);
}

test "parameter properties are assigned after super()" {
    const alloc = testing.allocator;
    const out = try renderTs("class D extends B { constructor(private db: any) { super(); this.y = 1 } }\n", alloc);
    defer alloc.free(out);
    const super_idx = std.mem.indexOf(u8, out, "super()") orelse return error.TestUnexpectedResult;
    const assign_idx = std.mem.indexOf(u8, out, "this.db = db;") orelse return error.TestUnexpectedResult;
    try testing.expect(super_idx < assign_idx);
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

test "arrow function with return type annotation parses" {
    const alloc = testing.allocator;
    const out = try renderTs("const f = (): number => 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "() => 1") != null);
}

test "function type alias does not leak into JS" {
    const alloc = testing.allocator;
    const out = try renderTs("type F = (v: string) => void;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "=>") == null);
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
    const out = try renderTs("class C extends BaseComp<P, void> {}\nconst D = class extends Base<T> {};\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "extends BaseComp") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "import assignment with require reports ESM error" {
    var parsed = try util.parseTs("import A = require(\"./a\");\nA.prototype;\n", testing.allocator);
    defer parsed.deinit();
    try testing.expect(parsed.diags.hasErrors());
    try testing.expectEqualStrings("use `import` syntax instead of `import = require()` in ESM output", parsed.diags.items.items[0].message);
}

test "export assignment reports ESM error" {
    var parsed = try util.parseTs("class A {}\nexport = A;\n", testing.allocator);
    defer parsed.deinit();
    try testing.expect(parsed.diags.hasErrors());
    try testing.expectEqualStrings("use `export default` instead of `export =` in ESM output", parsed.diags.items.items[0].message);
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

test "catch clause type annotation parses" {
    const alloc = testing.allocator;
    const out = try renderTs("try { } catch (x: any) { }\ntry { } catch (e: unknown) { console.log(e) }\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "catch (e)") != null);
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

test "this parameters are erased from functions, methods and arrows" {
    const alloc = testing.allocator;
    const out = try renderTs("function f(this: Foo, x: number) { return x; }\nclass C { m(this: Foo, x: number) { return x; } }\nconst g = (this: Foo, x: number) => x;\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "function f(x)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "m(x)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "x => x") != null);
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

test "quoted enum member names with quotes are escaped" {
    const alloc = testing.allocator;
    const enum_out = try renderTs("enum E { 'fo\"o' }\n", alloc);
    defer alloc.free(enum_out);
    try testing.expect(std.mem.indexOf(u8, enum_out, "\"fo\\\"o\"") != null);
}

test "trailing comma after class heritage parses" {
    const alloc = testing.allocator;
    const out = try renderTs("class D extends C, {}\nclass E extends C, implements I {}\nconst y = 1\n", alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "class D extends C") != null);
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

test "invalid implements clause errors without hanging" {
    const alloc = testing.allocator;
    var p = try util.parseTs("class Q implements x => void {}", alloc);
    defer p.deinit();
    try testing.expect(p.diags.hasErrors());
}

test "typed private class fields parse and strip type annotations without semicolons" {
    const alloc = testing.allocator;
    const out = try renderTs(
        \\class A {
        \\  #a: string = ''
        \\  #b: Foo | null = null
        \\  #c?: number
        \\  #d: Map<string, number> = new Map()
        \\}
    , alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "#a = '';") != null);
    try testing.expect(std.mem.indexOf(u8, out, "#b = null;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "#c;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "#d = new Map();") != null);
    try testing.expect(std.mem.indexOf(u8, out, ": string") == null);
    try testing.expect(std.mem.indexOf(u8, out, "Foo | null") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": number") == null);
    try testing.expect(std.mem.indexOf(u8, out, "Map<string, number>") == null);
}

test "type annotations and assertions without semicolons preserve next statement keywords" {
    const alloc = testing.allocator;
    const out = try renderTs(
        \\async function f(a: unknown, b: () => Promise<void>, c?: () => void) {
        \\  let t: any
        \\  await Promise.resolve(t)
        \\  let u: NodeJS.Timeout | undefined
        \\  await Promise.resolve(u)
        \\  const x = a as MyType
        \\  await b()
        \\  let e: Error
        \\  e = a as Error
        \\  await b()
        \\  const y = a satisfies MyType
        \\  await b()
        \\  const z = c!
        \\  await z()
        \\}
        \\function* g() {
        \\  let t: any
        \\  yield 1
        \\}
        \\function h(o: any) {
        \\  let t: any
        \\  typeof t
        \\  let u: any
        \\  void u
        \\  let v: any
        \\  delete o.a
        \\  let w: any
        \\  new Map()
        \\  if (o) {
        \\    let r: any
        \\    return r
        \\  }
        \\  let err: any
        \\  throw err
        \\}
    , alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "await Promise.resolve(t);") != null);
    try testing.expect(std.mem.indexOf(u8, out, "await Promise.resolve(u);") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const x = a;\n  await b();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "e = a;\n  await b();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const y = a;\n  await b();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const z = c;\n  await z();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "yield 1;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "typeof t;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "void u;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "delete o.a;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "new Map();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "return r;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "throw err;") != null);
}

test "less-than is not paired with a greater-than outside its own brackets or statement" {
    const alloc = testing.allocator;
    const out = try renderTs(
        \\for (let i = 0; i < n; i++) f(i)
        \\if (a < b) g()
        \\if (c > (d)) h()
        \\k<{ a: 1; b: (x: [1]) => 2 }>(1)
    , alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "i < n; i++") != null);
    try testing.expect(std.mem.indexOf(u8, out, "if (a < b)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "if (c > d)") != null or std.mem.indexOf(u8, out, "if (c > (d))") != null);
    try testing.expect(std.mem.indexOf(u8, out, "k(1)") != null);
}

test "as type assertion without semicolon stops before this, super, and literal statements" {
    const alloc = testing.allocator;
    const out = try renderTs(
        \\class C {
        \\  _current: { resolve: unknown } | null = null
        \\  run() {
        \\    const resolve = this._current!.resolve as (v: unknown) => void
        \\    this._current = null
        \\    const a = this._current as string
        \\    true && resolve(a)
        \\    const b = this._current as number
        \\    false || resolve(b)
        \\    const c = this._current as boolean
        \\    null
        \\    return c
        \\  }
        \\}
    , alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "const resolve = this._current.resolve;\n    this._current = null;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const resolve = this._current.resolve = null") == null);
    try testing.expect(std.mem.indexOf(u8, out, "const a = this._current;\n    true && resolve(a);") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const b = this._current;\n    false || resolve(b);") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const c = this._current;\n    null;") != null);
}
