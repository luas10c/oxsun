const std = @import("std");
const testing = std.testing;
const transform = @import("transform");
const react_compiler = transform.react_compiler;
const util = @import("../../util.zig");

fn compileReact19(source: []const u8, alloc: std.mem.Allocator) ![]const u8 {
    var parsed = try util.parse(source, alloc, .{ .typescript = true, .jsx = true });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());
    try react_compiler.transformReact19(&parsed.arena, parsed.alloc, parsed.program_id);
    return util.render(&parsed, alloc);
}

test "forwardRef unwraps into ref prop for ident and object pattern props" {
    const alloc = testing.allocator;
    const out1 = try compileReact19(
        \\import { forwardRef } from "react";
        \\const Input = forwardRef((props, ref) => { return props.value; });
    , alloc);
    defer alloc.free(out1);
    try testing.expect(std.mem.indexOf(u8, out1, "forwardRef") == null);
    try testing.expect(std.mem.indexOf(u8, out1, "{ ref, ...props }") != null);

    const out2 = try compileReact19(
        \\import { forwardRef } from "react";
        \\const Button = forwardRef(({ label }, ref) => { return label; });
    , alloc);
    defer alloc.free(out2);
    try testing.expect(std.mem.indexOf(u8, out2, "forwardRef") == null);
    try testing.expect(std.mem.indexOf(u8, out2, "{ label, ref }") != null);
}

test "memo unwraps without comparator and preserves custom comparator" {
    const alloc = testing.allocator;
    const out1 = try compileReact19(
        \\import { memo } from "react";
        \\const Card = memo((props) => { return props.title; });
    , alloc);
    defer alloc.free(out1);
    try testing.expect(std.mem.indexOf(u8, out1, "memo(") == null);
    try testing.expect(std.mem.indexOf(u8, out1, "const Card =") != null);

    const out2 = try compileReact19(
        \\import { memo } from "react";
        \\const Card = memo((props) => { return props.title; }, areEqual);
    , alloc);
    defer alloc.free(out2);
    try testing.expect(std.mem.indexOf(u8, out2, "memo(") != null);
    try testing.expect(std.mem.indexOf(u8, out2, "areEqual") != null);
}

test "useMemo and useCallback lower to react/compiler-runtime cache slots" {
    const alloc = testing.allocator;
    const out = try compileReact19(
        \\import { useMemo, useCallback } from "react";
        \\function Comp(props) {
        \\  const total = useMemo(() => props.a + props.b, [props.a, props.b]);
        \\  const label = useMemo(() => "static", []);
        \\  const onClick = useCallback(() => props.onPress(), [props.onPress]);
        \\  return [total, label, onClick];
        \\}
    , alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "import { c as _c } from \"react/compiler-runtime\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const $ = _c(6);") != null);
    try testing.expect(std.mem.indexOf(u8, out, "Symbol.for(\"react.memo_cache_sentinel\")") != null);
    try testing.expect(std.mem.indexOf(u8, out, "$[0] !== props.a || $[1] !== props.b") != null);
    try testing.expect(std.mem.indexOf(u8, out, "useMemo(") == null);
    try testing.expect(std.mem.indexOf(u8, out, "useCallback(") == null);
}

test "use no memo directive skips memoization lowering" {
    const alloc = testing.allocator;
    const out = try compileReact19(
        \\import { useMemo } from "react";
        \\function Comp(props) {
        \\  "use no memo";
        \\  const v = useMemo(() => props.a, [props.a]);
        \\  return v;
        \\}
    , alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "react/compiler-runtime") == null);
    try testing.expect(std.mem.indexOf(u8, out, "useMemo(") != null);
}

test "useContext lowers to use and Context.Provider unwraps to Context" {
    const alloc = testing.allocator;
    const out = try compileReact19(
        \\import { useContext } from "react";
        \\function Comp() {
        \\  const theme = useContext(ThemeContext);
        \\  return <ThemeContext.Provider value={theme}>hi</ThemeContext.Provider>;
        \\}
    , alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "useContext") == null);
    try testing.expect(std.mem.indexOf(u8, out, "import { use } from \"react\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const theme = use(ThemeContext);") != null);
    try testing.expect(std.mem.indexOf(u8, out, "ThemeContext.Provider") == null);
    try testing.expect(std.mem.indexOf(u8, out, "React.createElement(ThemeContext,") != null);
}

test "auto-memoizes derived expressions and JSX without useMemo/useCallback" {
    const alloc = testing.allocator;
    const out = try compileReact19(
        \\function UserList({ items, title }) {
        \\  const filtered = items.filter((item) => item.active);
        \\  const header = <h1>Static</h1>;
        \\  return <div title={title}>{header}{filtered}</div>;
        \\}
    , alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "import { c as _c } from \"react/compiler-runtime\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const $ = _c(") != null);
    try testing.expect(std.mem.indexOf(u8, out, "$[0] !== items") != null);
    try testing.expect(std.mem.indexOf(u8, out, "Symbol.for(\"react.memo_cache_sentinel\")") != null);
    try testing.expect(std.mem.indexOf(u8, out, "filtered") != null);
    try testing.expect(std.mem.indexOf(u8, out, "title") != null);
}

test "auto-memoization skips impure calls and mutated locals" {
    const alloc = testing.allocator;
    const out = try compileReact19(
        \\function Impure({ items }) {
        \\  const id = Math.random();
        \\  const now = Date.now();
        \\  let list = items;
        \\  list.push(id);
        \\  return <div>{id}{now}{list}</div>;
        \\}
    , alloc);
    defer alloc.free(out);
    // Impure expressions and mutated locals must NOT be wrapped in cache slot comparisons.
    try testing.expect(std.mem.indexOf(u8, out, "const id = Math.random();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const now = Date.now();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "list.push(id);") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_c(") == null);
}

test "use memo directive enables auto-memoization on non-component functions" {
    const alloc = testing.allocator;
    const out = try compileReact19(
        \\function buildView(a, b) {
        \\  "use memo";
        \\  const style = { color: a, size: b };
        \\  return style;
        \\}
    , alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "import { c as _c } from \"react/compiler-runtime\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const $ = _c(3);") != null);
    try testing.expect(std.mem.indexOf(u8, out, "$[0] !== a || $[1] !== b") != null);
}

test "reactive scope merging groups adjacent declarations with identical deps" {
    const alloc = testing.allocator;
    const out = try compileReact19(
        \\function Profile({ user }) {
        \\  const name = user.toUpperCase();
        \\  const badge = <span>{user}</span>;
        \\  return <div>{name}{badge}</div>;
        \\}
    , alloc);
    defer alloc.free(out);
    // Both `name` and `badge` depend only on `user`, so they merge into ONE `$[0] !== user` check.
    const marker = "$[0] !== user";
    const first_idx = std.mem.indexOf(u8, out, marker) orelse return error.TestUnexpectedResult;
    try testing.expect(std.mem.indexOf(u8, out[first_idx + marker.len ..], "!== user") == null);
    try testing.expect(std.mem.indexOf(u8, out, "const name = t0;") != null);
    try testing.expect(std.mem.indexOf(u8, out, "const badge = t1;") != null);
}

test "auto-memoization runs inside if/else branches" {
    const alloc = testing.allocator;
    const out = try compileReact19(
        \\function Status({ loading, label }) {
        \\  if (loading) {
        \\    return <span>Loading</span>;
        \\  } else {
        \\    return <span>{label}</span>;
        \\  }
        \\}
    , alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const $ = _c(") != null);
    try testing.expect(std.mem.indexOf(u8, out, "Symbol.for(\"react.memo_cache_sentinel\")") != null);
    try testing.expect(std.mem.indexOf(u8, out, "!== label") != null);
}

test "auto-memoization works in switch and try/catch and tracks mutations inside loops" {
    const alloc = testing.allocator;
    const out = try compileReact19(
        \\function View({ kind, label }) {
        \\  switch (kind) {
        \\    case "a":
        \\      return <span>{label}</span>;
        \\    default:
        \\      try {
        \\        return <div>Ok</div>;
        \\      } catch (e) {
        \\        return <div>Err</div>;
        \\      }
        \\  }
        \\}
    , alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const $ = _c(") != null);
    try testing.expect(std.mem.indexOf(u8, out, "!== label") != null);
    try testing.expect(std.mem.indexOf(u8, out, "Symbol.for(\"react.memo_cache_sentinel\")") != null);

    const loop_out = try compileReact19(
        \\function LoopView({ items }) {
        \\  const acc = [];
        \\  for (let i = 0; i < items.length; i++) {
        \\    acc.push(items[i]);
        \\    const icon = <span>*</span>;
        \\    acc.push(icon);
        \\  }
        \\  return <div>{acc}</div>;
        \\}
    , alloc);
    defer alloc.free(loop_out);
    // `acc` is mutated inside the loop, so `const acc = [];` must NOT be cached.
    try testing.expect(std.mem.indexOf(u8, loop_out, "const acc = [];") != null);
    // Constant JSX inside the loop IS safely cached once with sentinel.
    try testing.expect(std.mem.indexOf(u8, loop_out, "Symbol.for(\"react.memo_cache_sentinel\")") != null);
}
