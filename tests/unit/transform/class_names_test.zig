//! Tests for src/transform/class_names.zig (keepClassNames).
const std = @import("std");
const testing = std.testing;

const class_names = @import("transform").class_names;
const util = @import("../../util.zig");

test "keepClassNames does not crash and preserves output" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("export default class {}; class Bar {}", alloc);
    defer parsed.deinit();

    try class_names.keepClassNames(&parsed.arena, parsed.alloc, "src/foo.ts", parsed.program_id);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);

    // NOTE: `keepClassNames` is currently a NO-OP (`assignAnonymousClassName`
    // does nothing; see class_names.zig). `.name` of anonymous classes is not
    // yet set. We assert it doesn't crash and keeps the class. See PENDING.md.
    try testing.expect(std.mem.indexOf(u8, out, "class") != null);
}

test "keepClassNames preserves a named class" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("class Foo {}", alloc);
    defer parsed.deinit();
    try class_names.keepClassNames(&parsed.arena, parsed.alloc, "foo.ts", parsed.program_id);
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "class Foo") != null);
}
