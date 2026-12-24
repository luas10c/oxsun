const std = @import("std");
const testing = std.testing;
const transform = @import("transform");
const codegen = @import("codegen");
const util = @import("../../util.zig");

test "isolated declarations validator reports missing return, param, and var types" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs(
        \\export function add(a, b: number) { return a + b; }
        \\export const count = 1;
        \\export const computed = foo();
        \\export class Box { value = foo(); get() { return this.value; } }
    , alloc);
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());

    const errs = try codegen.declarations.validateIsolatedDeclarations(&parsed.arena, parsed.alloc, parsed.program_id);
    // add: missing return type (TS9007) + param `a` missing type (TS9011)
    // computed: missing var type (TS9010) — `count = 1` is literal so OK
    // Box.value: missing property type (TS9012), Box.get: missing return type (TS9007)
    try testing.expectEqual(@as(usize, 5), errs.len);
    try testing.expectEqualStrings("TS9007", errs[0].code);
    try testing.expectEqualStrings("TS9011", errs[1].code);
    try testing.expectEqualStrings("TS9010", errs[2].code);
    try testing.expectEqualStrings("TS9012", errs[3].code);
    try testing.expectEqualStrings("TS9007", errs[4].code);
}

test "react fast refresh registers components and hook signatures" {
    const alloc = testing.allocator;
    var parsed = try util.parse(
        \\export function Counter() {
        \\  const [n, setN] = useState(0);
        \\  return <div>{n}</div>;
        \\}
    , alloc, .{ .typescript = true, .jsx = true });
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());

    try transform.react_refresh.transformFastRefresh(&parsed.arena, parsed.alloc, "Counter.tsx", parsed.program_id);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "var _s = $RefreshSig$();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_s();") != null);
    try testing.expect(std.mem.indexOf(u8, out, "_s(Counter, \"useState\");") != null);
    try testing.expect(std.mem.indexOf(u8, out, "$RefreshReg$(Counter, \"Counter.tsx Counter\");") != null);
}

test "minify performs constant folding, dead code elimination, and local mangling" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs(
        \\function calc(firstValue) {
        \\  const secondValue = 2 + 3;
        \\  const greeting = "hi" + "!";
        \\  if (false) { return 999; }
        \\  return firstValue + secondValue;
        \\  const unreachable = 1;
        \\}
    , alloc);
    defer parsed.deinit();
    try testing.expect(!parsed.diags.hasErrors());

    try transform.minify.minifyProgram(&parsed.arena, parsed.alloc, parsed.program_id);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "2 + 3") == null);
    try testing.expect(std.mem.indexOf(u8, out, "5") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"hi!\"") != null);
    try testing.expect(std.mem.indexOf(u8, out, "999") == null);
    try testing.expect(std.mem.indexOf(u8, out, "unreachable") == null);
    try testing.expect(std.mem.indexOf(u8, out, "firstValue") == null);
    try testing.expect(std.mem.indexOf(u8, out, "secondValue") == null);
    try testing.expect(std.mem.indexOf(u8, out, "return a + b;") != null);
}
