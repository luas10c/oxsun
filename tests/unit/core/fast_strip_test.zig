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

test "arrow function with return type bails out to AST pipeline" {
    const alloc = testing.allocator;
    const src = "export const f = (x: number): string => x.toString();";
    const out = try fast_strip.tryFastTsStrip(src, alloc);
    if (out) |buf| {
        alloc.free(buf);
        return error.ExpectedFallback;
    }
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

test "constructs the single pass cannot rewrite fall back to the parser" {
    const cases = [_][]const u8{
        "class A { constructor(private x: number) {} }",
        "class A { constructor(a: string, readonly b = 1) {} }",
        "t<{ a: 1 }>`x`;",
        "const g = f<string>;",
        "f<number>?.(3);",
        "const [a, b]: [number, string] = c;",
        "let x = 1, y: number = 2;",
        "const y = c ? (v): number => v : null;",
        "const y = c ? (v: number) => v : null;",
        "o!.a!.b![0]!();",
        "class A { m?<T>(x: T) { return x } }",
    };
    for (cases) |src| {
        for ([_]?[]u8{
            try fast_strip.tryFastTsStrip(src, testing.allocator),
            try fast_strip.tryFastTsxStrip(src, true, "react", testing.allocator),
        }) |out| {
            if (out) |o| {
                defer testing.allocator.free(o);
                std.debug.print("expected a fallback for: {s}\ngot: {s}\n", .{ src, o });
                return error.UnexpectedFastPath;
            }
        }
    }
}

test "look-alikes of those constructs stay on the fast path" {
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
