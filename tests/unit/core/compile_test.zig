const std = @import("std");
const testing = std.testing;
const core = @import("core");

fn compile(filename: []const u8, source: []const u8) !core.compiler.CompileResult {
    var cfg = core.config.Config{ .source_maps = true, .parser = .{ .decorators = true } };
    cfg.transform.legacy_decorator = true;
    cfg.transform.react.jsx_runtime = .automatic;
    if (std.mem.endsWith(u8, filename, "x")) cfg.parser.jsx = true;
    if (std.mem.endsWith(u8, filename, ".js")) cfg.parser.syntax = .ecmascript;
    return core.compiler.compile(source, filename, cfg, testing.io, testing.allocator);
}

fn expectCompiled(filename: []const u8, source: []const u8, expected: []const u8) !void {
    var result = try compile(filename, source);
    defer result.deinit(testing.allocator);
    for (result.diagnostics) |d| std.debug.print("{d}:{d}: {s}\n", .{ d.line, d.col, d.message });
    const start = "\"use strict\";\n";
    try testing.expectStringStartsWith(result.code, start);
    try testing.expectEqualStrings(expected, std.mem.trimEnd(u8, result.code[start.len..], "\n"));
}

fn expectError(filename: []const u8, source: []const u8, message: []const u8) !void {
    var result = try compile(filename, source);
    defer result.deinit(testing.allocator);
    if (result.diagnostics.len == 0) {
        std.debug.print("Compiled to:\n{s}\n", .{result.code});
        return error.ExpectedDiagnostic;
    }
    try testing.expectEqualStrings(message, result.diagnostics[0].message);
}

test "types: generic call after a comparison" {
    try expectCompiled("a.ts",
        \\h2 >>> 0 < u2 >>> 0;
        \\f<T>(x);
        \\a < b || c > (d);
    ,
        \\h2 >>> 0 < u2 >>> 0;
        \\f(x);
        \\a < b || c > d;
    );
}

test "types: new with a non-null assertion in the callee" {
    try expectCompiled("a.ts",
        \\new a!.B();
        \\new a.b!<T>(1);
    ,
        \\new a.B();
        \\new a.b(1);
    );
}

test "types: assignment operators right after type arguments" {
    try expectCompiled("a.ts",
        \\let x = f<T>;
        \\a = b < c >= d;
    ,
        \\let x = f;
        \\a = b < c >= d;
    );
}

test "types: optional chain in parentheses" {
    try expectCompiled("a.ts",
        \\(a?.b).c;
        \\(a?.b)();
        \\(a?.b)!.c;
    ,
        \\(a?.b).c;
        \\(a?.b)();
        \\(a?.b).c;
    );
}

test "types: multi-line element access with an update" {
    try expectCompiled("a.ts",
        \\x
        \\  [0]++;
        \\y[
        \\  i
        \\]--;
    ,
        \\x[0]++;
        \\y[i]--;
    );
}

test "types: conditional and mapped types" {
    try expectCompiled("a.ts",
        \\type A<T> = T extends (infer U extends string)[] ? { -readonly [K in keyof U]-?: U[K] } : never;
        \\let a: A<string[]>;
    ,
        \\let a;
    );
}

test "types: function types in unions and generics" {
    try expectCompiled("a.ts",
        \\let f: (new () => A) | ((a: B) => a is C) | abstract new <T>(x: T) => T;
        \\let g: typeof import("x").y<string>;
    ,
        \\let f;
        \\let g;
    );
}

test "types: assertion signatures and accessors in type literals" {
    try expectCompiled("a.ts",
        \\let o: { get a(): string; set a(v: string); [k: string]: unknown; new (): A; <T>(x: T): T };
    ,
        \\let o;
    );
}

test "types: template literal types" {
    try expectCompiled("a.ts",
        \\let t: `a${B}c${"d" | "e"}`;
        \\t = "abc";
    ,
        \\let t;
        \\t = "abc";
    );
}

test "types: arrow functions with return types in conditionals" {
    try expectCompiled("a.ts",
        \\x = a ? (b) : (c);
        \\y = a ? (b): number => c : d;
        \\z = a ? (b) => (c) : d => e;
    ,
        \\x = a ? b : c;
        \\y = a ? (b => c) : d;
        \\z = a ? (b => c) : (d => e);
    );
}

test "types: satisfies, as const and nested assertions" {
    try expectCompiled("a.ts",
        \\const a = { b: 1 } as const satisfies B;
        \\const c = <D>(<unknown>e);
    ,
        \\const a = {
        \\  b: 1
        \\};
        \\const c = e;
    );
}

test "expressions: yield without an argument inside an expression" {
    try expectCompiled("a.js",
        \\function* g() {
        \\  a = (yield) ? 1 : 2;
        \\  b = (yield) || `${yield}`;
        \\  c = (yield).d + (yield)();
        \\}
    ,
        \\function* g() {
        \\  a = (yield) ? 1 : 2;
        \\  b = (yield) || `${yield}`;
        \\  c = (yield).d + (yield)();
        \\}
    );
}

test "expressions: nullish and logical operators in parentheses" {
    try expectCompiled("a.ts",
        \\x = (a ?? b) && (c || (d ?? e));
    ,
        \\x = (a ?? b) && (c || (d ?? e));
    );
}

test "expressions: operands that are grouped to the right" {
    try expectCompiled("a.ts",
        \\a = b ^ (c ^ d);
        \\e = f - (g - h);
        \\i = (j ** k) ** l;
        \\m = n + (o + p);
    ,
        \\a = b ^ (c ^ d);
        \\e = f - (g - h);
        \\i = (j ** k) ** l;
        \\m = n + (o + p);
    );
}

test "expressions: an update expression as a superclass" {
    try expectCompiled("a.ts",
        \\class A extends (b.c++) {}
    ,
        \\class A extends (b.c++) {}
    );
}

test "expressions: a variable with the name of the caught error" {
    try expectCompiled("a.ts",
        \\try {} catch (e) {
        \\  var { a: e } = b;
        \\  for (var e of c) {}
        \\}
    ,
        \\try {} catch (e) {
        \\  var { a: e } = b;
        \\  for (var e of c) {}
        \\}
    );
}

test "statements: with is kept" {
    try expectCompiled("a.ts",
        \\with (a) b;
    ,
        \\with (a) b;
    );
}

test "statements: yield without an argument" {
    try expectCompiled("a.ts",
        \\function* g() {
        \\  yield
        \\  a();
        \\  const b = [yield, yield];
        \\  return (yield) ? yield : 1;
        \\}
    ,
        \\function* g() {
        \\  yield;
        \\  a();
        \\  const b = [yield, yield];
        \\  return (yield) ? (yield) : 1;
        \\}
    );
}

test "statements: an arrow function body ends the statement" {
    try expectCompiled("a.ts",
        \\const f = () => {}
        \\(1, a)();
        \\const g = () => {}
        \\+1;
    ,
        \\const f = () => {};
        \\(1, a)();
        \\const g = () => {};
        \\+1;
    );
}

test "statements: for-in with an arrow function in the initializer" {
    try expectCompiled("a.ts",
        \\for (const x of [() => { return "a" in b; }]) {}
        \\for (var i = 0, y = ("a" in b); i < 1; i++) {}
    ,
        \\for (const x of [() => {
        \\  return "a" in b;
        \\}]) {}
        \\for (var i = 0, y = ("a" in b); i < 1; i++) {}
    );
}

test "statements: export as namespace declares nothing at runtime" {
    try expectCompiled("a.ts",
        \\export const a = 1;
        \\export as namespace N;
    ,
        \\export const a = 1;
    );
}

test "statements: export default interface declares nothing at runtime" {
    try expectCompiled("a.ts",
        \\export default interface A { b: string }
        \\export const c = 1;
    ,
        \\export const c = 1;
    );
}

test "statements: members on the line after a modifier name" {
    try expectCompiled("a.ts",
        \\class A {
        \\  readonly
        \\  b = 1;
        \\  declare
        \\  c = 2;
        \\  static
        \\  d = 3;
        \\}
    ,
        \\class A {
        \\  readonly;
        \\  b = 1;
        \\  declare;
        \\  c = 2;
        \\  static d = 3;
        \\}
    );
}

test "statements: decorated abstract classes" {
    try expectCompiled("a.ts",
        \\@d abstract class A {}
        \\@d export abstract class B {}
        \\@d export default abstract class C {}
    ,
        \\var __decorate = function(decorators, target, key, desc) { var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d; for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r; return c > 3 && r && Object.defineProperty(target, key, r), r; };
        \\let A = class A {};
        \\A = __decorate([d], A);
        \\let B = class B {};
        \\B = __decorate([d], B);
        \\export { B };
        \\let C = class C {};
        \\C = __decorate([d], C);
        \\export default C;
    );
}

test "statements: global augmentation inside an ambient module" {
    try expectCompiled("a.ts",
        \\declare module "x" {
        \\  global { interface A {} }
        \\}
        \\export const a = 1;
    ,
        \\export const a = 1;
    );
}

test "statements: sparse arrays" {
    try expectCompiled("a.ts",
        \\a = [, , 1, ,];
        \\[, b] = c;
        \\let [, d, ,] = e;
    ,
        \\a = [, , 1, ,];
        \\[, b] = c;
        \\let [, d, ,] = e;
    );
}

test "statements: regular expressions with set notation and repeated names" {
    try expectCompiled("a.ts",
        \\a = /[\w--[aeiou]]/v;
        \\b = /[\q{abc|d}]/v;
        \\c = /(?<y>a)|(?<y>b)/;
    ,
        \\a = /[\w--[aeiou]]/v;
        \\b = /[\q{abc|d}]/v;
        \\c = /(?<y>a)|(?<y>b)/;
    );
}

test "statements: export assignment reports ESM error with hint" {
    try expectError("a.ts", "export = a;\n(b)();", "use `export default` instead of `export =` in ESM output");
    try expectError("a.ts", "import fs = require(\"node:fs\");", "use `import` syntax instead of `import = require()` in ESM output");
}

test "statements: only a declared type is removed from an export list" {
    try expectCompiled("a.ts",
        \\type T = 1;
        \\const a = 1;
        \\export { T, a };
    ,
        \\const a = 1;
        \\export { a };
    );
}

test "classes: parameter properties come after super, wherever it is" {
    try expectCompiled("a.ts",
        \\class A extends B {
        \\  constructor(private a: string, readonly c = 1) {
        \\    const d = a;
        \\    super(d);
        \\    this.e();
        \\  }
        \\}
    ,
        \\class A extends B {
        \\  constructor(a, c = 1) {
        \\    const d = a;
        \\    super(d);
        \\    this.a = a;
        \\    this.c = c;
        \\    this.e();
        \\  }
        \\}
    );
}

test "classes: directives stay before parameter properties" {
    try expectCompiled("a.ts",
        \\class A {
        \\  constructor(private a: string) {
        \\    "ngInject";
        \\    a;
        \\  }
        \\}
    ,
        \\class A {
        \\  constructor(a) {
        \\    "ngInject";
        \\    this.a = a;
        \\    a;
        \\  }
        \\}
    );
}

test "classes: parentheses that change the meaning" {
    try expectCompiled("a.ts",
        \\(a, b).c;
        \\(-1) ** 2;
        \\(await_ ?? b) || c;
        \\new (a())();
        \\new (a().b)();
        \\(function () {})();
        \\({}).a;
        \\(() => {})();
    ,
        \\(a, b).c;
        \\(-1) ** 2;
        \\(await_ ?? b) || c;
        \\new (a())();
        \\new (a().b)();
        \\(function() {})();
        \\({}).a;
        \\(() => {})();
    );
}

test "namespaces: exported members are read from the namespace" {
    try expectCompiled("a.ts",
        \\namespace N {
        \\  export const a = 1;
        \\  export function f() { return a; }
        \\  export class C {}
        \\  const b = a + 1;
        \\  export let c = b, d;
        \\  d = c;
        \\}
    ,
        \\var N;
        \\(function(N) {
        \\  N.a = 1;
        \\  function f() {
        \\    return N.a;
        \\  }
        \\  N.f = f;
        \\  class C {}
        \\  N.C = C;
        \\  const b = N.a + 1;
        \\  N.c = b;
        \\  N.d = N.c;
        \\})(N || (N = {}));
    );
}

test "namespaces: dotted and merged namespaces" {
    try expectCompiled("a.ts",
        \\namespace A.B {
        \\  export const x = 1;
        \\}
        \\namespace A.B {
        \\  export const y = x;
        \\}
    ,
        \\var A;
        \\(function(A) {
        \\  var B;
        \\  (function(B) {
        \\    B.x = 1;
        \\  })(B = A.B || (A.B = {}));
        \\})(A || (A = {}));
        \\(function(A) {
        \\  var B;
        \\  (function(B) {
        \\    B.y = B.x;
        \\  })(B = A.B || (A.B = {}));
        \\})(A || (A = {}));
    );
}

test "namespaces: namespaces with only types disappear" {
    try expectCompiled("a.ts",
        \\namespace T {
        \\  export interface A {}
        \\  export type B = A;
        \\}
        \\namespace U {
        \\  export declare const x: number;
        \\}
        \\export const a = 1;
    ,
        \\var U;
        \\(function(U) {})(U || (U = {}));
        \\export const a = 1;
    );
}

test "namespaces: a class or function merged with a namespace" {
    try expectCompiled("a.ts",
        \\class A {}
        \\namespace A {
        \\  export const b = 1;
        \\}
        \\function f() {}
        \\namespace f {
        \\  export let c = 2;
        \\}
    ,
        \\class A {}
        \\(function(A) {
        \\  A.b = 1;
        \\})(A || (A = {}));
        \\function f() {}
        \\(function(f) {
        \\  f.c = 2;
        \\})(f || (f = {}));
    );
}

test "namespaces: destructured exports" {
    try expectCompiled("a.ts",
        \\namespace N {
        \\  export const { a, b: [c] } = d;
        \\  a + c;
        \\}
    ,
        \\var N;
        \\(function(N) {
        \\  ({ a: N.a, b: [N.c] } = d);
        \\  N.a + N.c;
        \\})(N || (N = {}));
    );
}

test "namespaces: aliases of a namespace member" {
    try expectCompiled("a.ts",
        \\namespace N {
        \\  export class C {}
        \\  export interface I {}
        \\}
        \\import C = N.C;
        \\import I = N.I;
        \\new C();
        \\let i: I;
    ,
        \\var N;
        \\(function(N) {
        \\  class C {}
        \\  N.C = C;
        \\})(N || (N = {}));
        \\var C = N.C;
        \\new C();
        \\let i;
    );
}

test "namespaces: a parameter hides an exported name" {
    try expectCompiled("a.ts",
        \\namespace N {
        \\  export let a = 1;
        \\  export function f(a) { return a; }
        \\  export const o = { a, b: { a: 1 } };
        \\}
    ,
        \\var N;
        \\(function(N) {
        \\  N.a = 1;
        \\  function f(a) {
        \\    return a;
        \\  }
        \\  N.f = f;
        \\  N.o = {
        \\    a: N.a,
        \\    b: {
        \\      a: 1
        \\    }
        \\  };
        \\})(N || (N = {}));
    );
}

test "enums: initializers refer to earlier members" {
    try expectCompiled("a.ts",
        \\enum E { A = 1, B = A << 1, C = A | B, D = "x".length, F }
    ,
        \\var E;
        \\(function(E) {
        \\  E[E["A"] = 1] = "A";
        \\  E[E["B"] = 2] = "B";
        \\  E[E["C"] = 3] = "C";
        \\  E[E["D"] = "x".length] = "D";
        \\  E[E["F"] = void 0] = "F";
        \\})(E || (E = {}));
    );
}

test "enums: string members have no reverse mapping" {
    try expectCompiled("a.ts",
        \\enum E { A = "a", B = `b`, C = A, D = `${A}c` }
    ,
        \\var E;
        \\(function(E) {
        \\  E["A"] = "a";
        \\  E["B"] = "b";
        \\  E["C"] = "a";
        \\  E["D"] = "ac";
        \\})(E || (E = {}));
    );
}

test "enums: negative, quoted and computed member names" {
    try expectCompiled("a.ts",
        \\enum E { A = -1, "b-c", ["d"], F = ~A }
    ,
        \\var E;
        \\(function(E) {
        \\  E[E["A"] = -1] = "A";
        \\  E[E["b-c"] = 0] = "b-c";
        \\  E[E["d"] = 1] = "d";
        \\  E[E["F"] = 0] = "F";
        \\})(E || (E = {}));
    );
}

test "enums: merged enums" {
    try expectCompiled("a.ts",
        \\enum E { A }
        \\enum E { B = 1 }
        \\E.A;
    ,
        \\var E;
        \\(function(E) {
        \\  E[E["A"] = 0] = "A";
        \\})(E || (E = {}));
        \\(function(E) {
        \\  E[E["B"] = 1] = "B";
        \\})(E || (E = {}));
        \\E.A;
    );
}

test "enums: exported from a namespace" {
    try expectCompiled("a.ts",
        \\namespace N {
        \\  export enum E { A }
        \\  E.A;
        \\}
    ,
        \\var N;
        \\(function(N) {
        \\  let E;
        \\  (function(E) {
        \\    E[E["A"] = 0] = "A";
        \\  })(E = N.E || (N.E = {}));
        \\  E.A;
        \\})(N || (N = {}));
    );
}

test "enums: const enums are inlined and kept" {
    try expectCompiled("a.ts",
        \\const enum E { A = 1, B = "b" }
        \\f(E.A, E["B"], E.A.toFixed());
    ,
        \\f(1 /* E.A */, "b" /* E.B */, (1 /* E.A */).toFixed());
    );
}

test "imports: imports that are only used as types" {
    try expectCompiled("a.ts",
        \\import { A, b } from "x";
        \\import type { C } from "y";
        \\import D, { type E, f } from "z";
        \\let a: A = b;
        \\let e: typeof f;
        \\export { D };
    ,
        \\import { b } from "x";
        \\import D from "z";
        \\let a = b;
        \\let e;
        \\export { D };
    );
}

test "imports: a local variable with the name of an import" {
    try expectCompiled("a.ts",
        \\import { a, b } from "x";
        \\function f(a) { return a; }
        \\{ let b = 1; b; }
    ,
        \\function f(a) {
        \\  return a;
        \\}
        \\{
        \\  let b = 1;
        \\  b;
        \\}
    );
}

test "imports: an import used in a nested scope next to a shadowing one" {
    try expectCompiled("a.ts",
        \\import { a } from "x";
        \\function f() { { let a = 1; a; } return a; }
    ,
        \\import { a } from "x";
        \\function f() {
        \\  {
        \\    let a = 1;
        \\    a;
        \\  }
        \\  return a;
        \\}
    );
}

test "imports: shorthand properties and JSX count as uses" {
    try expectCompiled("a.tsx",
        \\import { a, B } from "x";
        \\import { c } from "y";
        \\f({ a });
        \\x = <B />;
    ,
        \\import { jsx as _jsx } from "react/jsx-runtime";
        \\import { a, B } from "x";
        \\f({
        \\  a
        \\});
        \\x = _jsx(B, {});
    );
}

test "jsx: tag names" {
    try expectCompiled("a.tsx",
        \\a = <this.b.c />;
        \\b = <A.b.c>x</A.b.c>;
        \\c = <a-b c-d="1" />;
        \\d = <svg:rect xlink:href="#" />;
    ,
        \\import { jsx as _jsx } from "react/jsx-runtime";
        \\a = _jsx(this.b.c, {});
        \\b = _jsx(A.b.c, {
        \\  children: "x"
        \\});
        \\c = _jsx("a-b", {
        \\  "c-d": "1"
        \\});
        \\d = _jsx("svg:rect", {
        \\  "xlink:href": "#"
        \\});
    );
}

test "jsx: a key after a spread needs createElement" {
    try expectCompiled("a.tsx",
        \\a = <A {...b} key="c" />;
        \\d = <A key="c" {...b} />;
    ,
        \\import { jsx as _jsx } from "react/jsx-runtime";
        \\import { createElement as _createElement } from "react";
        \\a = _createElement(A, {
        \\  ...b,
        \\  key: "c"
        \\});
        \\d = _jsx(A, {
        \\  ...b
        \\}, "c");
    );
}

test "jsx: text" {
    try expectCompiled("a.tsx",
        \\a = <p>
        \\  one   two
        \\  three {" "}
        \\  &amp; &nbsp;&#65;&#x42; "q" \n
        \\</p>;
    ,
        \\import { jsxs as _jsxs } from "react/jsx-runtime";
        \\a = _jsxs("p", {
        \\  children: ["one   two three ", " ", "&  AB \"q\" \\n"]
        \\});
    );
}

test "jsx: attribute strings" {
    try expectCompiled("a.tsx",
        \\a = <a b="x &quot;y&quot;" c='z "w"' d="a
        \\  b" />;
    ,
        \\import { jsx as _jsx } from "react/jsx-runtime";
        \\a = _jsx("a", {
        \\  b: "x \"y\"",
        \\  c: "z \"w\"",
        \\  d: "a\n  b"
        \\});
    );
}

test "jsx: pragmas" {
    try expectCompiled("a.tsx",
        \\/** @jsxRuntime classic
        \\ * @jsx h
        \\ * @jsxFrag Fragment */
        \\a = <><b c={1} /></>;
    ,
        \\a = h(Fragment, null, h("b", {
        \\  c: 1
        \\}));
    );
}

test "jsx: the import source pragma" {
    try expectCompiled("a.tsx",
        \\/** @jsxImportSource preact */
        \\a = <b />;
    ,
        \\import { jsx as _jsx } from "preact/jsx-runtime";
        \\a = _jsx("b", {});
    );
}

test "jsx: children" {
    try expectCompiled("a.tsx",
        \\a = <><b />{c}{/* d */}{...e}</>;
    ,
        \\import { jsx as _jsx, jsxs as _jsxs, Fragment as _Fragment } from "react/jsx-runtime";
        \\a = _jsxs(_Fragment, {
        \\  children: [_jsx("b", {}), c, ...e]
        \\});
    );
}

test "jsx: generic arrow functions next to JSX" {
    try expectCompiled("a.tsx",
        \\const f = <T,>(x: T) => <p>{x}</p>;
        \\const g = <T extends U>(x: T) => x;
    ,
        \\import { jsx as _jsx } from "react/jsx-runtime";
        \\const f = x => _jsx("p", {
        \\  children: x
        \\});
        \\const g = x => x;
    );
}

test "jsx: an element compared and in a conditional" {
    try expectCompiled("a.tsx",
        \\a = b < c ? <d>&lt;</d> : e > f;
    ,
        \\import { jsx as _jsx } from "react/jsx-runtime";
        \\a = b < c ? _jsx("d", {
        \\  children: "<"
        \\}) : e > f;
    );
}

test "a type ends the line when it can" {
    try expectCompiled("a.ts",
        \\a = b as C
        \\(d)
        \\e = f as G<H>
        \\[i] = j
        \\class K {
        \\  l = m as N
        \\  [o] = 1
        \\  get: P
        \\  q() {}
        \\}
    ,
        \\a = b;
        \\d;
        \\e = f;
        \\[i] = j;
        \\class K {
        \\  l = m;
        \\  [o] = 1;
        \\  get;
        \\  q() {}
        \\}
    );
}

test "a slash after a type divides" {
    try expectCompiled("a.ts", "a = b as C<D> / e / f;", "a = b / e / f;");
    try expectCompiled("a.ts", "let a: B<C>\n/d/.test(e);", "let a;\n/d/.test(e);");
}

test "type arguments of the callee of new" {
    try expectCompiled("a.ts", "new a<B>`c`;\nnew d<E>(f);\nnew g<H>;", "new a`c`();\nnew d(f);\nnew g();");
}

test "syntax errors in TypeScript are reported" {
    try expectError("a.ts", "[a b];", "parse error");
    try expectError("a.ts", "a = ;", "Unexpected token");
    try expectError("a.ts", "let a = b c", "Expected ';'");
    try expectError("a.ts", "a = b + ;", "Unexpected token");
    try expectError("a.ts", "class A {}}", "Unexpected token");
    try expectError("a.ts", "a = /b/gg;", "Unexpected token");
}

test "decorators need the option" {
    var result = try core.compiler.compile("@a class B {}", "a.ts", .{}, testing.io, testing.allocator);
    defer result.deinit(testing.allocator);
    try testing.expectEqualStrings("Decorators are not enabled; set `jsc.parser.decorators`", result.diagnostics[0].message);
}

test "a parameter property is assigned without source maps too" {
    var result = try core.compiler.compile("class A { constructor(private x: number) {} }\n", "a.ts", .{}, std.testing.io, std.testing.allocator);
    defer result.deinit(std.testing.allocator);
    try std.testing.expect(std.mem.indexOf(u8, result.code, "this.x = x") != null);
}

test "side-effect import preserves import attributes when enabled" {
    const cfg = core.config.Config{
        .target = .es2024,
        .keep_import_attributes = true,
        .parser = .{ .syntax = .ecmascript },
    };
    var result = try core.compiler.compile("import \"./x.json\" with { type: \"json\" };", "a.js", cfg, testing.io, testing.allocator);
    defer result.deinit(testing.allocator);
    try testing.expectEqualStrings("\"use strict\";\nimport \"./x.json\" with { type: \"json\" };\n", result.code);
    try testing.expectEqual(0, result.diagnostics.len);
}

test "import attributes warn when keepImportAttributes is false" {
    const cfg = core.config.Config{
        .target = .es2024,
        .keep_import_attributes = false,
        .parser = .{ .syntax = .ecmascript },
    };
    var result = try core.compiler.compile("import data from \"./x.json\" with { type: \"json\" };", "a.js", cfg, testing.io, testing.allocator);
    defer result.deinit(testing.allocator);
    try testing.expectEqual(1, result.diagnostics.len);
    try testing.expectEqual(.warn, result.diagnostics[0].severity);
    try testing.expect(std.mem.indexOf(u8, result.diagnostics[0].message, "keepImportAttributes") != null);
}

test "top-level using keeps export declarations outside try" {
    const src =
        \\using resource = make();
        \\export { resource };
        \\use(resource);
    ;
    var result = try compile("a.js", src);
    defer result.deinit(testing.allocator);
    try testing.expectEqual(0, result.diagnostics.len);
    const try_pos = std.mem.indexOf(u8, result.code, "try {") orelse return error.MissingTry;
    const export_pos = std.mem.indexOf(u8, result.code, "export { resource };") orelse return error.MissingExport;
    try testing.expect(export_pos > try_pos);
    try testing.expect(std.mem.indexOf(u8, result.code, "finally {") orelse 0 < export_pos);
}

test "using contextual identifier edge cases" {
    var r1 = try compile("a.js", "for (using; reader = getReader(););");
    defer r1.deinit(testing.allocator);
    try testing.expectEqual(0, r1.diagnostics.len);

    var r2 = try compile("a.js", "function f() {\n  await\n  using using = h();\n}");
    defer r2.deinit(testing.allocator);
    try testing.expectEqual(0, r2.diagnostics.len);
}

test "regex starting with equals after async arrow block on next line" {
    var result = try compile("a.js", "x = async () => {}\n/=/g.test(y);");
    defer result.deinit(testing.allocator);
    try testing.expectEqual(0, result.diagnostics.len);
    try testing.expect(std.mem.indexOf(u8, result.code, "/=/g.test(y);") != null);
}

test "const and using require initializers in TypeScript outside ambient declarations" {
    try expectError("a.ts", "const y!: number;", "Missing initializer in const/using declaration");
    try expectError("a.ts", "using z!: number;", "Missing initializer in const/using declaration");
    var ok_var = try compile("a.ts", "var w!: number;\nlet x!: number;\ndeclare const d: number;");
    defer ok_var.deinit(testing.allocator);
    try testing.expectEqual(0, ok_var.diagnostics.len);
}

test "deeply nested conditional arrow return type does not hit step budget" {
    const pattern = "a ? (b) : c => ";
    var buf: [pattern.len * 25 + 2]u8 = undefined;
    var len: usize = 0;
    for (0..25) |_| {
        @memcpy(buf[len..][0..pattern.len], pattern);
        len += pattern.len;
    }
    @memcpy(buf[len..][0..2], "d;");
    len += 2;
    var result = try compile("a.ts", buf[0..len]);
    defer result.deinit(testing.allocator);
    try testing.expectEqual(0, result.diagnostics.len);
}

test "duplicate __proto__ is allowed in destructuring and arrow params" {
    for ([_][]const u8{
        "({ __proto__: x, __proto__: y }) => {};",
        "[{ __proto__: a, __proto__: b }] = c;",
        "({ x: { __proto__: a, __proto__: b } } = c);",
    }) |src| {
        var result = try compile("a.js", src);
        defer result.deinit(testing.allocator);
        try testing.expectEqual(0, result.diagnostics.len);
    }
    try expectError("a.js", "const o = { __proto__: a, __proto__: b };", "Duplicate __proto__ fields are not allowed in object literals");
}

test "security: jsxImportSource pragma rejects code injection" {
    var result = try compile("a.tsx", "/** @jsxImportSource react\";evil();// */\nexport const A = () => <div />;");
    defer result.deinit(testing.allocator);
    try testing.expect(std.mem.indexOf(u8, result.code, "evil()") == null);
    try testing.expect(std.mem.indexOf(u8, result.code, "\"react/jsx-runtime\"") != null);
}

test "security: destructuring in import specifier reports parse error instead of panic" {
    try expectError("a.ts", "import { a as { b } } from \"m\";", "Unexpected destructuring pattern in import specifier");
    try expectError("a.ts", "import type { a as { b } } from \"m\";", "Unexpected destructuring pattern in import specifier");
}

test "DoS: exponential const enum chain finishes quickly" {
    const src =
        \\const a0 = 1;
        \\const a1 = a0 + a0; const a2 = a1 + a1; const a3 = a2 + a2; const a4 = a3 + a3; const a5 = a4 + a4;
        \\const a6 = a5 + a5; const a7 = a6 + a6; const a8 = a7 + a7; const a9 = a8 + a8; const a10 = a9 + a9;
        \\const a11 = a10 + a10; const a12 = a11 + a11; const a13 = a12 + a12; const a14 = a13 + a13; const a15 = a14 + a14;
        \\const a16 = a15 + a15; const a17 = a16 + a16; const a18 = a17 + a17; const a19 = a18 + a18; const a20 = a19 + a19;
        \\const a21 = a20 + a20; const a22 = a21 + a21; const a23 = a22 + a22; const a24 = a23 + a23; const a25 = a24 + a24;
        \\export enum E { X = a25 }
    ;
    var result = try compile("a.ts", src);
    defer result.deinit(testing.allocator);
    try testing.expectEqual(0, result.diagnostics.len);
}

test "fast_strip ASI: dropped declaration on new line before call falls back safely" {
    const src = "const a = 1\ntype T = number; (x)();\n";
    var result = try core.compiler.compile(src, "a.ts", .{}, testing.io, testing.allocator);
    defer result.deinit(testing.allocator);
    try testing.expectEqual(0, result.diagnostics.len);
    try testing.expect(std.mem.indexOf(u8, result.code, "const a = 1;") != null);
}

test "minify preserves property key in destructuring assignment defaults" {
    const src = "export function f(obj: any) { let myLongVar; ({ myLongVar = 1 } = obj); return myLongVar; }";
    var result = try core.compiler.compile(src, "a.ts", .{ .minify = true }, testing.io, testing.allocator);
    defer result.deinit(testing.allocator);
    try testing.expectEqual(0, result.diagnostics.len);
    try testing.expect(std.mem.indexOf(u8, result.code, "myLongVar:") != null);
}

test "source map emits non-empty mappings even when inline_sources is false" {
    const cfg = core.config.Config{
        .source_maps = true,
        .inline_sources = false,
    };
    var result = try core.compiler.compile("export const x: number = 1;\n", "a.ts", cfg, testing.io, testing.allocator);
    defer result.deinit(testing.allocator);
    const map = result.map orelse return error.MissingSourceMap;
    try testing.expect(std.mem.indexOf(u8, map, "\"mappings\":\"\"") == null);
}

test "lexer separates Unicode line separator and allows contextual keyword division" {
    var r1 = try compile("a.js", "function f() { return\u{2028}1; }");
    defer r1.deinit(testing.allocator);
    try testing.expectEqual(0, r1.diagnostics.len);
    try testing.expect(std.mem.indexOf(u8, r1.code, "return;") != null);

    var r2 = try compile("a.js", "export const x = async / 2 + type / 3 + module / 4;");
    defer r2.deinit(testing.allocator);
    try testing.expectEqual(0, r2.diagnostics.len);

    try expectError("a.ts", "enum {}", "Expected enum name");
}
