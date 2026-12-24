//! Output-option tests: minification, source maps and comment removal for
//! the transform+render pipeline (src/transform + src/codegen).
const std = @import("std");
const testing = std.testing;

const ast = @import("ast");
const codegen = @import("codegen").codegen;
const strip_types = @import("transform").strip_types;
const pipeline = @import("transform").pipeline;
const util = @import("../../util.zig");

fn renderWith(source: []const u8, alloc: std.mem.Allocator, opts: codegen.CodegenOptions) !struct { code: []const u8, map: ?[]const u8 } {
    var parsed = try util.parseTs(source, alloc);
    defer parsed.deinit();
    _ = try strip_types.stripTypes(&parsed.arena, parsed.alloc);

    var tmp = std.heap.ArenaAllocator.init(alloc);
    defer tmp.deinit();

    var cg = try codegen.Codegen.init(&parsed.arena, tmp.allocator(), opts);
    defer cg.deinit();
    try cg.gen(parsed.program_id);
    const rendered = try cg.finish();
    const map = try cg.finishSourceMap();

    return .{
        .code = try alloc.dupe(u8, rendered),
        .map = if (map) |m| try alloc.dupe(u8, m) else null,
    };
}

const sample = "const enum E { A = 1 }\nconst x: number = E.A;\nfunction f(a: string): void { console.log(a); }\n";

test "enabling source maps does not change the emitted JS" {
    const alloc = testing.allocator;

    const without = try renderWith(sample, alloc, .{ .pretty = true });
    defer alloc.free(without.code);
    try testing.expect(without.map == null);

    const with = try renderWith(sample, alloc, .{ .pretty = true, .source_map = true, .source_name = "sample.ts" });
    defer alloc.free(with.code);
    defer if (with.map) |m| alloc.free(m);

    try testing.expectEqualStrings(without.code, with.code);
    try testing.expect(with.map != null);
}

test "source map JSON has version, sources and mappings" {
    const alloc = testing.allocator;
    const with = try renderWith(sample, alloc, .{
        .pretty = true,
        .source_map = true,
        .source_name = "sample.ts",
        .source_content = sample,
    });
    defer alloc.free(with.code);
    defer if (with.map) |m| alloc.free(m);

    const map = with.map.?;
    try testing.expect(std.mem.indexOf(u8, map, "\"version\":3") != null);
    try testing.expect(std.mem.indexOf(u8, map, "\"sources\":[\"sample.ts\"]") != null);
    try testing.expect(std.mem.indexOf(u8, map, "\"sourcesContent\":[") != null);
    try testing.expect(std.mem.indexOf(u8, map, "\"names\":[]") == null);
    try testing.expect(std.mem.indexOf(u8, map, "\"names\":[") != null);
    try testing.expect(std.mem.indexOf(u8, map, "\"mappings\":\"") != null);
}

test "minified output drops newlines and indentation" {
    const alloc = testing.allocator;
    const pretty = try renderWith("function f() { if (x) { return 1; } return 2; }", alloc, .{ .pretty = true });
    defer alloc.free(pretty.code);

    const mini = try renderWith("function f() { if (x) { return 1; } return 2; }", alloc, .{ .pretty = false });
    defer alloc.free(mini.code);

    try testing.expect(std.mem.indexOfScalar(u8, mini.code, '\n') == null);
    try testing.expect(mini.code.len < pretty.code.len);
    // minify is whitespace-only: no identifier mangling happens
    try testing.expect(std.mem.indexOf(u8, mini.code, "function f()") != null);
}

test "remove_comments drops comment raw_js nodes but keeps real code" {
    const alloc = testing.allocator;
    var backing = std.heap.ArenaAllocator.init(alloc);
    defer backing.deinit();
    const a = backing.allocator();

    var arena = ast.Arena.init(a);
    const zero = ast.Span{ .start = 0, .end = 0, .line = 1, .col = 1 };
    const comment = try arena.push(.{ .raw_js = .{ .code = "// leading comment", .span = zero } });
    const num = try arena.push(.{ .num_lit = .{ .raw = "1", .span = zero } });
    const stmt = try arena.push(.{ .expr_stmt = .{ .expr = num, .span = zero } });
    const body = try a.dupe(ast.NodeId, &.{ comment, stmt });
    const program_id = try arena.push(.{ .program = .{ .body = body, .source_type = .module, .span = zero } });

    var threaded = std.Io.Threaded.init(a, .{});
    defer threaded.deinit();
    try pipeline.run(&arena, a, threaded.io(), .{ .remove_comments = true }, program_id);

    const prog = arena.get(program_id).program;
    try testing.expectEqual(@as(usize, 1), prog.body.len);
    try testing.expect(prog.body[0] == stmt);
}
