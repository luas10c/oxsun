//! Regression tests for the active parser and the corresponding codegen.
const std = @import("std");
const testing = std.testing;

const ast = @import("ast");
const codegen = @import("codegen").codegen;
const strip_types = @import("transform").strip_types;
const util = @import("../../util.zig");

fn render(source: []const u8, alloc: std.mem.Allocator) ![]const u8 {
    var parsed = try util.parseTs(source, alloc);
    defer parsed.deinit();
    return util.render(&parsed, alloc);
}

fn stripAndRender(source: []const u8, alloc: std.mem.Allocator) ![]const u8 {
    var parsed = try util.parseTs(source, alloc);
    defer parsed.deinit();
    _ = try strip_types.stripTypes(&parsed.arena, parsed.alloc);
    return util.render(&parsed, alloc);
}

fn expectContains(out: []const u8, needle: []const u8) !void {
    try testing.expect(std.mem.indexOf(u8, out, needle) != null);
}

test "sequence expressions keep parentheses in declarations and arguments" {
    const alloc = testing.allocator;
    const out = try render("const x = (a, b); let y = (1, 2, 3); f((a, b));", alloc);
    defer alloc.free(out);

    try expectContains(out, "const x = (a, b);");
    try expectContains(out, "let y = (1, 2, 3);");
    try expectContains(out, "f((a, b));");
}

test "multiple variable declarators are not folded into a sequence initializer" {
    const alloc = testing.allocator;
    const out = try render("export const a = 1, b = 2; let x = foo, y = bar;", alloc);
    defer alloc.free(out);

    try expectContains(out, "export const a = 1, b = 2;");
    try expectContains(out, "let x = foo, y = bar;");
}

test "spread works in calls, arrays, objects and new expressions" {
    const alloc = testing.allocator;
    const out = try render("f(...xs); const a = [1, ...b, 2]; const o = { ...p, q: 1 }; new C(...args);", alloc);
    defer alloc.free(out);

    try expectContains(out, "f(...xs);");
    try expectContains(out, "[1, ...b, 2]");
    try expectContains(out, "...p");
    try expectContains(out, "q: 1");
    try expectContains(out, "new C(...args);");
}

test "rest parameters retain their ellipsis" {
    const alloc = testing.allocator;
    const out = try render("function f(a, ...rest) { return rest.length } const g = (...xs) => xs;", alloc);
    defer alloc.free(out);

    try expectContains(out, "function f(a, ...rest)");
    try expectContains(out, "(...xs) => xs");
}

test "arrows support multiple, default, rest and destructured parameters" {
    const alloc = testing.allocator;
    const out = try render(
        "const f = (a, b) => a + b;\n" ++
            "const g = (a = 1, b) => a;\n" ++
            "const h = ({ a, b: { c } }, [x = 1, ...rest]) => c;\n" ++
            "const empty = () => 1;",
        alloc,
    );
    defer alloc.free(out);

    try expectContains(out, "(a, b) => a + b");
    try expectContains(out, "(a = 1, b) => a");
    try expectContains(out, "({ a, b: { c } }, [x = 1, ...rest]) => c");
    try expectContains(out, "() => 1");
}

test "async arrows share full parameter support and do not capture async calls" {
    const alloc = testing.allocator;
    const out = try render(
        "const f = async (a = 1, ...rest) => a;\n" ++
            "const g = async ({ value }) => value;\n" ++
            "const result = async(value);",
        alloc,
    );
    defer alloc.free(out);

    try expectContains(out, "async (a = 1, ...rest) => a");
    try expectContains(out, "async ({ value }) => value");
    try expectContains(out, "async(value)");
}

test "object and array binding patterns support nesting, holes, rest and defaults" {
    const alloc = testing.allocator;
    const out = try render(
        "const { a, b: { c }, p = 1, ...others } = obj;\n" ++
            "const [x, , y = 2, ...rest] = arr;\n" ++
            "function f({ value }, [first]) {}\n" ++
            "for (const { item } of items) {}\n" ++
            "try {} catch ({ message }) {}",
        alloc,
    );
    defer alloc.free(out);

    try expectContains(out, "const { a, b: { c }, p = 1, ...others } = obj;");
    try expectContains(out, "const [x, , y = 2, ...rest] = arr;");
    try expectContains(out, "function f({ value }, [first])");
    try expectContains(out, "for (const { item } of items)");
    try expectContains(out, "catch ({ message })");
}

test "for-of, for-in and for-await emit their right-hand side" {
    const alloc = testing.allocator;
    const out = try render("for (const x of xs) {} for (const k in obj) {} for await (const y of ys) {}", alloc);
    defer alloc.free(out);

    try expectContains(out, "for (const x of xs)");
    try expectContains(out, "for (const k in obj)");
    try expectContains(out, "for await (const y of ys)");
}

test "class syntax preserves inheritance, fields and member kinds" {
    const alloc = testing.allocator;
    const out = try render(
        "class A extends B {\n" ++
            "  x = 1; static s = 2; #secret = 3;\n" ++
            "  get g() { return 1 } set g(v) {}\n" ++
            "  async m() {} *gen() {} async *both() {}\n" ++
            "  static { init(); }\n" ++
            "  constructor(public a: number, private b: string = \"x\") {}\n" ++
            "}",
        alloc,
    );
    defer alloc.free(out);

    try expectContains(out, "class A extends B");
    try expectContains(out, "x = 1;");
    try expectContains(out, "static s = 2;");
    try expectContains(out, "#secret = 3;");
    try expectContains(out, "get g()");
    try expectContains(out, "set g(v)");
    try expectContains(out, "async m()");
    try expectContains(out, "*gen()");
    try expectContains(out, "async *both()");
    try expectContains(out, "static {");
    try expectContains(out, "constructor(a, b = \"x\")");
    try expectContains(out, "this.a = a;");
    try expectContains(out, "this.b = b;");
    try testing.expect(std.mem.indexOf(u8, out, "public") == null);
    try testing.expect(std.mem.indexOf(u8, out, "private") == null);
}

test "abstract classes and class expressions produce JavaScript" {
    const alloc = testing.allocator;
    const out = try stripAndRender("abstract class A { abstract m(): void; } const C = class Named extends B { x = 1; };", alloc);
    defer alloc.free(out);

    try expectContains(out, "class A");
    try expectContains(out, "class Named extends B");
    try expectContains(out, "x = 1;");
    try testing.expect(std.mem.indexOf(u8, out, "abstract") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": void") == null);
}

test "object methods, accessors, async generators and computed keys are preserved" {
    const alloc = testing.allocator;
    const out = try render(
        "const o = { a(x = 1) { return x }, get b() { return 2 }, set b(v) {}, [k]: 3, async c() {}, *d() {}, async *e() {} };",
        alloc,
    );
    defer alloc.free(out);

    try expectContains(out, "a(x = 1)");
    try expectContains(out, "get b()");
    try expectContains(out, "set b(v)");
    try expectContains(out, "[k]: 3");
    try expectContains(out, "async c()");
    try expectContains(out, "*d()");
    try expectContains(out, "async *e()");
}

test "function expressions support async, generators, defaults and rest" {
    const alloc = testing.allocator;
    const out = try render("const f = async function* g(a = 1, ...rest) { yield a; };", alloc);
    defer alloc.free(out);

    try expectContains(out, "async function* g(a = 1, ...rest)");
    try expectContains(out, "yield a;");
}

test "optional chaining supports properties, computed access and calls" {
    const alloc = testing.allocator;
    const out = try render("const v = a?.b?.[c]?.(d);", alloc);
    defer alloc.free(out);

    try expectContains(out, "const v = a?.b?.[c]?.(d);");
}

test "new.target is represented and emitted correctly" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("function f() { return new.target; }", alloc);
    defer parsed.deinit();

    const body = parsed.arena.get(parsed.program_id).program.body;
    const fn_body = parsed.arena.get(parsed.arena.get(body[0]).fn_decl.body).block.body;
    const ret = parsed.arena.get(fn_body[0]).return_stmt;
    try testing.expect(parsed.arena.get(ret.argument.?).* == .new_target);

    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try expectContains(out, "return new.target;");
}

test "dynamic import and import.meta get dedicated AST nodes" {
    const alloc = testing.allocator;
    const out = try render("const p = import(\"./mod.ts\");\nimport(\"./other.ts\");\nconsole.log(import.meta.url);", alloc);
    defer alloc.free(out);

    try expectContains(out, "const p = import(\"./mod.ts\");");
    try expectContains(out, "import(\"./other.ts\");");
    try expectContains(out, "console.log(import.meta.url);");
}

test "import attributes are parsed with their original syntax" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("import data from \"./data.json\" with { type: \"json\" };", alloc);
    defer parsed.deinit();

    const body = parsed.arena.get(parsed.program_id).program.body;
    const imp = parsed.arena.get(body[0]).import_decl;
    try testing.expect(imp.attribute_syntax == .with);
    try testing.expectEqual(@as(usize, 1), imp.attributes.len);
    try testing.expectEqualStrings("type", imp.attributes[0].key);
    try testing.expectEqualStrings("json", imp.attributes[0].value);

    var tmp = std.heap.ArenaAllocator.init(alloc);
    defer tmp.deinit();
    var cg = try codegen.Codegen.init(&parsed.arena, tmp.allocator(), .{
        .pretty = true,
        .keep_import_attributes = true,
        .import_attribute_syntax = .with,
    });
    defer cg.deinit();
    try cg.gen(parsed.program_id);
    const rendered = try cg.finish();
    try expectContains(rendered, " with { type: \"json\" }");
}

test "using and await using declarations are represented" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("using res = open();\nawait using other = openAsync();", alloc);
    defer parsed.deinit();

    const body = parsed.arena.get(parsed.program_id).program.body;
    try testing.expectEqual(@as(usize, 2), body.len);
    try testing.expect(parsed.arena.get(body[0]).var_decl.kind == .using);
    try testing.expect(!parsed.arena.get(body[0]).var_decl.is_await);
    try testing.expect(parsed.arena.get(body[1]).var_decl.kind == .using);
    try testing.expect(parsed.arena.get(body[1]).var_decl.is_await);

    try strip_types.lowerUsingDecls(&parsed.arena, parsed.alloc);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try expectContains(out, "const res = open();");
    try expectContains(out, "const other = openAsync();");
}

test "string-named enum members terminate and emit a valid enum object" {
    const alloc = testing.allocator;
    const out = try stripAndRender("enum E { \"a-b\" = 1, plain = 2 }", alloc);
    defer alloc.free(out);

    try expectContains(out, "E[E[\"a-b\"] = 1] = \"a-b\";");
    try expectContains(out, "E[E[\"plain\"] = 2] = \"plain\";");
}

test "single namespaces use var instead of a TDZ-prone const initializer" {
    const alloc = testing.allocator;
    const out = try stripAndRender("namespace N { export const x = 1; }", alloc);
    defer alloc.free(out);

    try expectContains(out, "var N;\n(function(N) {");
    try testing.expect(std.mem.indexOf(u8, out, "const N = (function") == null);
}

test "nested conditional and numeric member expressions keep required parentheses" {
    const alloc = testing.allocator;
    const out = try render("const r = (a ? b : c) ? d : e; (1).toString();", alloc);
    defer alloc.free(out);

    try expectContains(out, "const r = (a ? b : c) ? d : e;");
    try expectContains(out, "(1).toString();");
}

test "angle-bracket assertions are not parsed as JSX in .ts files" {
    const alloc = testing.allocator;
    var parsed = try util.parse("const z = <Foo>bar; const w = bar as const;", alloc, .{
        .typescript = true,
        .jsx = false,
    });
    defer parsed.deinit();
    _ = try strip_types.stripTypes(&parsed.arena, parsed.alloc);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);

    try expectContains(out, "const z = bar;");
    try expectContains(out, "const w = bar;");
    try testing.expect(std.mem.indexOf(u8, out, "React.createElement") == null);
}

test "hashbang does not break the first statement" {
    const alloc = testing.allocator;
    const out = try render("#!/usr/bin/env node\nconst x = 1;", alloc);
    defer alloc.free(out);

    try expectContains(out, "const x = 1;");
    try testing.expect(std.mem.indexOf(u8, out, "#;") == null);
}

test "class field initializers do not confuse decorator analysis" {
    const alloc = testing.allocator;
    var parsed = try util.parse("class C { @Dec field = 1; method() {} }", alloc, .{ .decorators = true });
    defer parsed.deinit();

    try @import("transform").decorators.transformDecorators(&parsed.arena, parsed.alloc, .{
        .legacy = true,
        .emit_metadata = true,
    }, parsed.program_id);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);

    try expectContains(out, "field = 1;");
    try expectContains(out, "__metadata(\"design:type\", Object)");
    try testing.expect(std.mem.indexOf(u8, out, "__metadata(design:type") == null);
}

test "return ASI stops before newline for const, let, try, if, for, await and calls" {
    const alloc = testing.allocator;
    const cases = [_]struct {
        src: []const u8,
        expected: []const u8,
        forbidden: []const u8,
    }{
        .{
            .src = "function f(a) { if (a) return\nconst x = 1; return x; }",
            .expected = "const x = 1;",
            .forbidden = "return const",
        },
        .{
            .src = "function f(a) { if (a) return\nlet x = 1; return x; }",
            .expected = "let x = 1;",
            .forbidden = "return let",
        },
        .{
            .src = "function f(a) { if (a) return\ntry { work(); } catch (e) { log(e); } }",
            .expected = "try {",
            .forbidden = "return try",
        },
        .{
            .src = "function f(a, b) { if (a) return\nif (b) return 1; return 2; }",
            .expected = "if (b) return 1;",
            .forbidden = "return if",
        },
        .{
            .src = "function f(a, xs) { if (a) return\nfor (const x of xs) { work(x); } }",
            .expected = "for (const x of xs)",
            .forbidden = "return for",
        },
        .{
            .src = "async function f(a) { if (a) return\nawait work(); }",
            .expected = "await work();",
            .forbidden = "return await",
        },
        .{
            .src = "function f(a) { if (a) return\nwork(); }",
            .expected = "work();",
            .forbidden = "return work()",
        },
        .{
            .src = "function f(a) { if (a) return // comment\nwork(); }",
            .expected = "work();",
            .forbidden = "return work()",
        },
        .{
            .src = "function f(a) { if (a) return\r\nwork(); }",
            .expected = "work();",
            .forbidden = "return work()",
        },
    };

    for (cases) |c| {
        const out = try render(c.src, alloc);
        defer alloc.free(out);
        try expectContains(out, "return;");
        try expectContains(out, c.expected);
        try testing.expect(std.mem.indexOf(u8, out, c.forbidden) == null);
    }
}

test "startConsumers reproduction preserves return ASI before const and try" {
    const alloc = testing.allocator;
    const src =
        \\export async function startConsumers(): Promise<void> {
        \\  if (subscriptions.length === 0) return
        \\
        \\  const channel = await amqpConnection.createChannel()
        \\
        \\  for (const subscription of subscriptions) {
        \\    await channel.consume(subscription.queue, async (message) => {
        \\      if (!message) return
        \\
        \\      try {
        \\        await handle(message)
        \\      } catch (error) {
        \\        console.error(error)
        \\      }
        \\    })
        \\  }
        \\}
    ;
    const out = try stripAndRender(src, alloc);
    defer alloc.free(out);

    try expectContains(out, "if (subscriptions.length === 0) return;");
    try expectContains(out, "const channel = await amqpConnection.createChannel();");
    try expectContains(out, "if (!message) return;");
    try expectContains(out, "try {");
    try expectContains(out, "catch (error)");
    try testing.expect(std.mem.indexOf(u8, out, "return const") == null);
    try testing.expect(std.mem.indexOf(u8, out, "return try") == null);
}

test "break and continue ASI do not consume identifier on next line" {
    const alloc = testing.allocator;
    const out = try render(
        "outer: for (const x of xs) {\n" ++
            "  if (x === 0) break\n" ++
            "  foo();\n" ++
            "  if (x === 1) continue\n" ++
            "  bar();\n" ++
            "  if (x === 2) break outer;\n" ++
            "}",
        alloc,
    );
    defer alloc.free(out);

    try expectContains(out, "break;");
    try expectContains(out, "foo();");
    try expectContains(out, "continue;");
    try expectContains(out, "bar();");
    try expectContains(out, "break outer;");
    try testing.expect(std.mem.indexOf(u8, out, "break foo") == null);
    try testing.expect(std.mem.indexOf(u8, out, "continue bar") == null);
}

test "throw rejects illegal newline before expression" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("function f() { throw\nnew Error('x'); }", alloc);
    defer parsed.deinit();

    try testing.expect(parsed.diags.hasErrors());
}

test "class methods named set and get with overloads and accessors" {
    const alloc = testing.allocator;
    const src =
        \\class Box {
        \\  private _val = 0
        \\  set(k: 'mode', v: boolean): this
        \\  set(k: string, v: unknown): this {
        \\    return this
        \\  }
        \\  get(k: 'mode'): boolean
        \\  get(k: string): unknown {
        \\    return k
        \\  }
        \\  get val(): number {
        \\    return this._val
        \\  }
        \\  set val(v: number) {
        \\    this._val = v
        \\  }
        \\}
    ;
    const out = try stripAndRender(src, alloc);
    defer alloc.free(out);

    try expectContains(out, "set(k, v) {");
    try expectContains(out, "get(k) {");
    try expectContains(out, "get val() {");
    try expectContains(out, "set val(v) {");
    try testing.expect(std.mem.indexOf(u8, out, ": this") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": unknown") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": number") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": boolean") == null);
}
