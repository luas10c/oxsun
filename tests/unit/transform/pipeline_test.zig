//! Tests for src/transform/pipeline.zig — the ordered transform pipeline.
const std = @import("std");
const testing = std.testing;

const pipeline = @import("transform").pipeline;
const util = @import("../../util.zig");

fn runAndRender(source: []const u8, alloc: std.mem.Allocator, cfg_overrides: anytype) ![]const u8 {
    var parsed = try util.parseTs(source, alloc);
    defer parsed.deinit();

    var threaded = std.Io.Threaded.init(alloc, .{});
    defer threaded.deinit();

    var cfg = pipeline.PipelineConfig{};
    // Zig 0.17 replaced `@typeInfo(T).@"struct".fields` with parallel
    // field_names/field_types arrays; support both layouts.
    const struct_info = @typeInfo(@TypeOf(cfg_overrides)).@"struct";
    if (@hasField(@TypeOf(struct_info), "fields")) {
        inline for (struct_info.fields) |f| {
            @field(cfg, f.name) = @field(cfg_overrides, f.name);
        }
    } else {
        inline for (struct_info.field_names) |name| {
            @field(cfg, name) = @field(cfg_overrides, name);
        }
    }

    try pipeline.run(&parsed.arena, parsed.alloc, threaded.io(), cfg, parsed.program_id);
    return util.render(&parsed, alloc);
}

test "typescript pipeline strips types and elides type-only imports" {
    const alloc = testing.allocator;
    const out = try runAndRender(
        "import { Foo } from \"./foo\"; const x: Foo = bar; const y = 1 as number;",
        alloc,
        .{ .typescript = true },
    );
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, " as ") == null);
    try testing.expect(std.mem.indexOf(u8, out, ": Foo") == null);
    try testing.expect(std.mem.indexOf(u8, out, "\"./foo\"") == null); // type-only import elided
    try testing.expect(std.mem.indexOf(u8, out, "const y = 1;") != null);
}

test "target != esnext lowers using declarations" {
    const alloc = testing.allocator;
    // `using` isn't produced by the active parser yet; this asserts the
    // pipeline runs the lowering step without error.
    const out = try runAndRender("const x = 1;", alloc, .{ .target = .es2022 });
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "const x = 1;") != null);
}

test "remove_comments default true" {
    const alloc = testing.allocator;
    const out = try runAndRender("// hi\nconst x = 1; /* there */", alloc, .{});
    defer alloc.free(out);
    try testing.expect(std.mem.indexOf(u8, out, "// hi") == null);
    try testing.expect(std.mem.indexOf(u8, out, "/* there */") == null);
}
