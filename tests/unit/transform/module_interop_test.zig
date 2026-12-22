//! Tests for src/transform/module_interop.zig — ESM/CJS interop basics.
const std = @import("std");
const testing = std.testing;

const modules = @import("transform").modules;
const module_interop = @import("transform").module_interop;
const util = @import("../../util.zig");

test "ensureUseStrict prepends 'use strict' directive" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("const x = 1;", alloc);
    defer parsed.deinit();

    try module_interop.ensureUseStrict(&parsed.arena, parsed.alloc, parsed.program_id);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.startsWith(u8, out, "\"use strict\"") or std.mem.startsWith(u8, out, "'use strict'"));
    try testing.expect(std.mem.indexOf(u8, out, "const x = 1;") != null);
}

test "ensureUseStrict is idempotent" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("const x = 1;", alloc);
    defer parsed.deinit();

    try module_interop.ensureUseStrict(&parsed.arena, parsed.alloc, parsed.program_id);
    try module_interop.ensureUseStrict(&parsed.arena, parsed.alloc, parsed.program_id);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);

    // count occurrences of "use strict"
    var count: usize = 0;
    var it = std.mem.splitSequence(u8, out, "use strict");
    while (it.next()) |_| count += 1;
    // splitSequence yields N+1 pieces for N occurrences; require exactly 1 occurrence.
    // `isUseStrictStmt` compares `str_lit.value`, which is now the cooked
    // string (no quotes), so a prepended `"use strict"` IS recognized on the
    // 2nd call and not duplicated.
    try testing.expectEqual(@as(usize, 2), count);
    _ = modules;
}
