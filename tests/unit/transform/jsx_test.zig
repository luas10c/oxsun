//! Tests for src/transform/jsx.zig.
//!
//! NOTE: the active parser emits JSX as `.raw_js` `React.createElement(...)`
//! (classic runtime, hardcoded) and does NOT emit `.jsx_*` nodes, so
//! `transformJsx` is effectively a no-op on parser output. We test
//! `transformJsx` directly on a hand-built `.jsx_element`, and separately
//! test the parser's current JSX behavior. See PENDING.md.
const std = @import("std");
const testing = std.testing;

const jsx = @import("transform").jsx;
const ast = @import("ast");
const codegen = @import("codegen").codegen;
const util = @import("../../util.zig");

const ZERO = ast.Span{ .start = 0, .end = 0, .line = 1, .col = 1 };

fn buildSimpleElement(arena: *ast.Arena, tag: []const u8) !ast.NodeId {
    const name = try arena.push(.{ .jsx_name = .{ .name = tag, .span = ZERO } });
    const el = try arena.alloc.create(ast.JsxElement);
    el.* = .{
        .opening = .{ .name = name, .attrs = &.{}, .self_closing = true, .span = ZERO },
        .children = &.{},
        .closing = null,
        .span = ZERO,
    };
    return arena.push(.{ .jsx_element = el });
}

fn renderArena(arena: *ast.Arena, program_id: ast.NodeId, alloc: std.mem.Allocator) ![]const u8 {
    var tmp = std.heap.ArenaAllocator.init(alloc);
    defer tmp.deinit();
    var cg = try codegen.Codegen.init(arena, tmp.allocator(), .{ .pretty = true });
    defer cg.deinit();
    try cg.gen(program_id);
    const out = try cg.finish();
    return alloc.dupe(u8, out);
}

test "transformJsx classic emits React.createElement for a host element" {
    var backing = std.heap.ArenaAllocator.init(testing.allocator);
    defer backing.deinit();
    const alloc = backing.allocator();
    var arena = ast.Arena.init(alloc);

    const el = try buildSimpleElement(&arena, "div");
    // wrap in a program
    var body = std.ArrayListUnmanaged(ast.NodeId).empty;
    try body.append(alloc, el);
    const prog = try arena.push(.{ .program = .{ .body = try body.toOwnedSlice(alloc), .source_type = .module, .span = ZERO } });

    try jsx.transformJsx(&arena, alloc, .{ .runtime = .classic }, prog);

    const out = try renderArena(&arena, prog, alloc);

    try testing.expect(std.mem.indexOf(u8, out, "React.createElement") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"div\"") != null);
}

test "transformJsx automatic emits _jsx and injects runtime import" {
    var backing = std.heap.ArenaAllocator.init(testing.allocator);
    defer backing.deinit();
    const alloc = backing.allocator();
    var arena = ast.Arena.init(alloc);

    const el = try buildSimpleElement(&arena, "div");
    var body = std.ArrayListUnmanaged(ast.NodeId).empty;
    try body.append(alloc, el);
    const prog = try arena.push(.{ .program = .{ .body = try body.toOwnedSlice(alloc), .source_type = .module, .span = ZERO } });

    try jsx.transformJsx(&arena, alloc, .{ .runtime = .automatic }, prog);

    const out = try renderArena(&arena, prog, alloc);

    try testing.expect(std.mem.indexOf(u8, out, "_jsx") != null);
    try testing.expect(std.mem.indexOf(u8, out, "react/jsx-runtime") != null);
    try testing.expect(std.mem.indexOf(u8, out, "\"div\"") != null);
}

test "parser currently emits raw_js React.createElement (classic), ignoring jsx config" {
    const alloc = testing.allocator;
    var parsed = try util.parseTs("const e = <div className=\"x\" />;", alloc);
    defer parsed.deinit();
    // set jsx option off/on doesn't matter; parser always tries JSX.
    const out = try util.render(&parsed, alloc);
    defer alloc.free(out);

    try testing.expect(std.mem.indexOf(u8, out, "React.createElement") != null);
    try testing.expect(std.mem.indexOf(u8, out, "className") != null);
}
