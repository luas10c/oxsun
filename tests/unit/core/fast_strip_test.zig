//! Tests for src/core/fast_strip.zig
const std = @import("std");
const testing = std.testing;

const fast_strip = @import("core").fast_strip;

test "poller: let with generic ReturnType union without semicolon followed by return function" {
    const alloc = testing.allocator;
    const src =
        \\export function createPoller<TParams extends unknown[]>(
        \\  task: (...params: TParams) => void,
        \\  intervalMs: number
        \\): (...params: TParams) => void {
        \\  let handle: ReturnType<typeof setInterval> | undefined
        \\
        \\  return function (...params: TParams) {
        \\    if (handle) clearInterval(handle)
        \\    handle = setInterval(() => task(...params), intervalMs)
        \\  }
        \\}
    ;
    const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);

    try testing.expectEqualStrings(
        \\export function createPoller(
        \\  task,
        \\  intervalMs
        \\) {
        \\  let handle
        \\
        \\  return function (...params) {
        \\    if (handle) clearInterval(handle)
        \\    handle = setInterval(() => task(...params), intervalMs)
        \\  }
        \\}
    , out);
}

test "ASI: let/const/var union with undefined followed by return" {
    const alloc = testing.allocator;
    const cases = [_]struct { input: []const u8, expected: []const u8 }{
        .{
            .input =
            \\export function f() {
            \\  let x: string | undefined
            \\  return x
            \\}
            ,
            .expected =
            \\export function f() {
            \\  let x
            \\  return x
            \\}
            ,
        },
        .{
            .input =
            \\export function f() {
            \\  const x: string | undefined = undefined
            \\  return x
            \\}
            ,
            .expected =
            \\export function f() {
            \\  const x = undefined
            \\  return x
            \\}
            ,
        },
        .{
            .input =
            \\export function f() {
            \\  var x: number | undefined
            \\  return x
            \\}
            ,
            .expected =
            \\export function f() {
            \\  var x
            \\  return x
            \\}
            ,
        },
    };

    for (cases) |c| {
        const out = (try fast_strip.tryFastTsStrip(c.input, alloc)) orelse return error.ExpectedFastPath;
        defer alloc.free(out);
        try testing.expectEqualStrings(c.expected, out);
    }
}

test "ASI: let type annotation resets in_var_decl before returned object literal" {
    const alloc = testing.allocator;
    const src =
        \\export function f() {
        \\  let x: number
        \\  return { a: 1, b: x }
        \\}
    ;
    const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);

    try testing.expectEqualStrings(
        \\export function f() {
        \\  let x
        \\  return { a: 1, b: x }
        \\}
    , out);
}

test "ASI: multiline union type followed by return" {
    const alloc = testing.allocator;
    const src =
        \\export function f() {
        \\  let x:
        \\    | string
        \\    | number
        \\    | undefined
        \\
        \\  return function () { return x }
        \\}
    ;
    const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);

    try testing.expectEqualStrings(
        \\export function f() {
        \\  let x
        \\
        \\  return function () { return x }
        \\}
    , out);
}

test "less-than is not paired with a greater-than outside its own brackets" {
    const alloc = testing.allocator;
    const src =
        \\function f(a: number, b: number, c: number) {
        \\  if (a < b) return a
        \\  if (b > (c)) return b
        \\  return id<{ x: number; y: [number] }>(c)
        \\}
    ;
    const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);

    try testing.expectEqualStrings(
        \\function f(a, b, c) {
        \\  if (a < b) return a
        \\  if (b > (c)) return b
        \\  return id(c)
        \\}
    , out);
}

test "ternary with parenthesized consequent keeps colon branch" {
    const alloc = testing.allocator;
    const src = "export const x = cond ? (a + b) : c;";
    const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);
    try testing.expectEqualStrings(src, out);
}

test "type alias without semicolon does not swallow next statement" {
    const alloc = testing.allocator;
    const src =
        \\type Foo = string | undefined
        \\export const x: Foo = "hi"
    ;
    const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);
    try testing.expectEqualStrings("\nexport const x = \"hi\"", out);
}

test "chained comparisons are not stripped as type arguments" {
    const alloc = testing.allocator;
    const src = "if (a < b && c > (d)) f(a < b || c > (d), g<string>(a));";
    const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);
    try testing.expectEqualStrings("if (a < b && c > (d)) f(a < b || c > (d), g(a));", out);
}

test "comparisons with a ternary or arithmetic are not stripped as type arguments" {
    const alloc = testing.allocator;
    const same = [_][]const u8{
        "x = a < b ? c : d > (e);",
        "x = a < f(b) ? c : d > (e);",
        "x = a < b + c > (e);",
        "x = a < b - 1 > (e);",
        "x = a < b?.c > (e);",
    };
    for (same) |src| {
        const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
        defer alloc.free(out);
        try testing.expectEqualStrings(src, out);
    }
    const generic = [_][]const u8{
        "x = f<A extends B ? C : D>(a);",
        "x = f<-1 | -2>(a);",
        "x = f<{ -readonly [K in T]+?: K }>(a);",
        "x = f<(p?: A) => B, [C?]>(a);",
    };
    for (generic) |src| {
        const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
        defer alloc.free(out);
        try testing.expectEqualStrings("x = f(a);", out);
    }
}

test "labeled statement at top level is preserved" {
    const alloc = testing.allocator;
    const src = "loop: while (true) { break loop; }";
    const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);
    try testing.expectEqualStrings(src, out);
}

test "arrow function with return type" {
    try expectTs("export const f = (x: number): string => x.toString();", "export const f = (x) => x.toString();");
}

test "multiline arrow function with typed params and defaults strips annotations" {
    const alloc = testing.allocator;
    const src =
        \\export function makeFn(cfg = {}) {
        \\  const ctx = init(cfg)
        \\
        \\  const run = (
        \\    a: Kind,
        \\    b: string,
        \\    c: Record<string, unknown> = {}
        \\  ) => {
        \\    return { a, b, c, ctx }
        \\  }
        \\}
    ;
    const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);

    try testing.expectEqualStrings(
        \\export function makeFn(cfg = {}) {
        \\  const ctx = init(cfg)
        \\
        \\  const run = (
        \\    a,
        \\    b,
        \\    c = {}
        \\  ) => {
        \\    return { a, b, c, ctx }
        \\  }
        \\}
    , out);
}

test "single-line arrow function strips typed and optional params while keeping default object keys" {
    const alloc = testing.allocator;
    const src = "const fn = (a: string, b?: number, opts: Options = { x: 1 }) => ({ a, b, opts })";
    const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);

    try testing.expectEqualStrings(
        "const fn = (a, b, opts = { x: 1 }) => ({ a, b, opts })",
        out,
    );
}

test "class methods named set and get with return types strip annotations in fast path" {
    const alloc = testing.allocator;
    const src =
        \\class MapLike {
        \\  set(k: string, v: unknown): this {
        \\    return this
        \\  }
        \\  get(k: string): unknown {
        \\    return k
        \\  }
        \\  get size(): number {
        \\    return 0
        \\  }
        \\  set size(v: number) {}
        \\}
    ;
    const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, ": string") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": unknown") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": this") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": number") == null);
    try testing.expect(std.mem.indexOf(u8, out, "set(k, v)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "get(k)") != null);
    try testing.expect(std.mem.indexOf(u8, out, "get size()") != null);
    try testing.expect(std.mem.indexOf(u8, out, "set size(v)") != null);
}

test "nested callbacks strip typed params at every level" {
    const alloc = testing.allocator;
    const src =
        \\d("a", (x: number) => {
        \\  d((1 + 2), (y: string, z?: number) => {
        \\    d(((w: number) => w)(3), g(h(x)))
        \\  });
        \\  d((v: number) => v);
        \\});
        \\d((u: number) => u);
    ;
    const out = (try fast_strip.tryFastTsStrip(src, alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);

    try testing.expectEqualStrings(
        \\d("a", (x) => {
        \\  d((1 + 2), (y, z) => {
        \\    d(((w) => w)(3), g(h(x)))
        \\  });
        \\  d((v) => v);
        \\});
        \\d((u) => u);
    , out);
}

test "typed arrow params after JSX text that does not lex as JS are stripped" {
    const alloc = testing.allocator;
    const src = "f(<p>don't</p>, (x: number) => g((y: number) => y));";
    const out = (try fast_strip.tryFastTsxStrip(src, true, "react", alloc)) orelse return error.ExpectedFastPath;
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "(x) => g((y) => y));") != null);
}

fn expectTs(source: []const u8, expected: []const u8) !void {
    const out = (try fast_strip.tryFastTsStrip(source, testing.allocator)) orelse return error.ExpectedFastPath;
    defer testing.allocator.free(out);
    try testing.expectEqualStrings(expected, out);
}

fn expectTsx(source: []const u8, expected: []const u8) !void {
    const out = (try fast_strip.tryFastTsxStrip(source, true, "react", testing.allocator)) orelse return error.ExpectedFastPath;
    defer testing.allocator.free(out);
    try testing.expectEqualStrings(expected, out);
}

test "classes" {
    try expectTs(
        \\class D<T> extends E<T> {
        \\  static i?: number = 1;
        \\  g: string = "h";
        \\  constructor(k: A, l?: C) { super(k!); }
        \\  async m<U>(n: U, ...o: U[]): Promise<U> { return n as U; }
        \\  get p(): number { return b<T>(1); }
        \\}
    ,
        \\class D extends E {
        \\  static i = 1;
        \\  g = "h";
        \\  constructor(k, l) { super(k); }
        \\  async m(n, ...o) { return n; }
        \\  get p() { return b(1); }
        \\}
    );
}

test "declarations without a value" {
    try expectTs(
        \\function a(b: C): D;
        \\function a(b: any) {}
        \\interface E<T> extends F {}
        \\type G = { h: 1 } | null;
        \\class I implements J, K<L> { declare m: N; }
    ,
        \\
        \\function a(b) {}
        \\
        \\
        \\class I {  }
    );
}

test "arrow functions with types" {
    try expectTs(
        \\const a = <T,>(b: T, { c }: D = {}): b is E => b;
        \\const f = async (g?: H): Promise<void> => {};
        \\const i = j ? (k: L) => k : (m): n => o;
    ,
        \\const a = (b, { c } = {}) => b;
        \\const f = async (g) => {};
        \\const i = j ? (k) => k : (m) => o;
    );
}

test "comparisons that look like type arguments" {
    try expectTs(
        \\a = b < c && d > (e);
        \\f = g < h;
        \\i = j<k>(l);
        \\m = n < o ? p : q > (r);
    ,
        \\a = b < c && d > (e);
        \\f = g < h;
        \\i = j(l);
        \\m = n < o ? p : q > (r);
    );
}

test "satisfies, as const and non-null assertions" {
    try expectTs(
        \\const a = { b: 1 } as const satisfies C;
        \\d!.e![0]!();
        \\f = g! + h;
    ,
        \\const a = { b: 1 };
        \\d.e[0]();
        \\f = g + h;
    );
}

test "JSX with types" {
    try expectTsx(
        \\export const A = ({ b }: C) => <D e={b as F} g="h" {...i}>j {b!}</D>;
    ,
        \\import { jsxs as _jsxs } from "react/jsx-runtime";
        \\export const A = ({ b }) => _jsxs(D, { e: b, g: "h", ...i, children: ["j ", b] });
    );
}

test "regular expressions, templates and comments" {
    try expectTs(
        \\a = b / c / d; // <T>(x: y)
        \\e = /<[a: b]/g.test(`${f as G} : ${h}`);
    ,
        \\a = b / c / d; // <T>(x: y)
        \\e = /<[a: b]/g.test(`${f} : ${h}`);
    );
}

test "source that needs the full parser is left to it" {
    const sources = [_][]const u8{
        "enum A {}",
        "namespace A { export const b = 1 }",
        "class A { constructor(private b: C) {} }",
        "@a class B {}",
        "import a from \"a\" with { type: \"json\" };",
        "import { a } from \"a\";\nlet b: a;",
        // Without the type the next line would continue this one.
        "let f: G\n[h] = i;",
        "class A {\n  get: B\n  c() {}\n}",
        "class A {\n  static?: B\n  c = 1\n}",
        "a = ;",
        "let a = b c;",
    };
    for (sources) |source| {
        const out = try fast_strip.tryFastTsStrip(source, testing.allocator) orelse continue;
        std.debug.print("Stripped:\n{s}\n", .{out});
        testing.allocator.free(out);
        return error.ExpectedFallback;
    }
}

test "catch clause type annotations are stripped in fast path" {
    const alloc = testing.allocator;
    const cases = [_]struct { input: []const u8, expected: []const u8 }{
        .{
            .input = "try { doSomething() } catch (error: unknown) { handleError(error) }",
            .expected = "try { doSomething() } catch (error) { handleError(error) }",
        },
        .{
            .input = "try { doSomething() } catch (error: any) { handleError(error) }",
            .expected = "try { doSomething() } catch (error) { handleError(error) }",
        },
        .{
            .input = "try { doSomething() } catch (err) { handleError(err) }",
            .expected = "try { doSomething() } catch (err) { handleError(err) }",
        },
        .{
            .input = "try { doSomething() } catch { const o = { a: 1 }; handleError(o) }",
            .expected = "try { doSomething() } catch { const o = { a: 1 }; handleError(o) }",
        },
        .{
            .input = "try { a() } catch (error: unknown) { b(error) } finally { c() }",
            .expected = "try { a() } catch (error) { b(error) } finally { c() }",
        },
    };
    for (cases) |c| {
        const out = (try fast_strip.tryFastTsStrip(c.input, alloc)) orelse return error.ExpectedFastPath;
        defer alloc.free(out);
        try testing.expectEqualStrings(c.expected, out);
    }
}

test "look-alikes stay on the fast path" {
    const cases = [_][]const u8{
        "if (!a && !(b)) c = !!d;",
        "if (a != b || a !== c) return !a;",
        "const a = c ? f(x) : y;",
        "const a = c ? (x) : [y];",
        "let a = 1, b = { c: 2, d: 3 }, e;",
        "f(readonly, { a: b ? c : d });",
        "class A { m() { return this.f(public_, !this.x) } }",
    };
    for (cases) |src| {
        const out = (try fast_strip.tryFastTsStrip(src, testing.allocator)) orelse {
            std.debug.print("unexpected fallback: {s}\n", .{src});
            return error.ExpectedFastPath;
        };
        defer testing.allocator.free(out);
        try testing.expectEqualStrings(src, out);
    }
}
