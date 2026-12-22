//! Shared helpers for unit tests.
//!
//! `Parsed` owns a heap-allocated backing `std.heap.ArenaAllocator`. The
//! `ast.Arena` stores an `Allocator` pointing at that backing arena, so the
//! backing must NOT move (hence `*ArenaAllocator`). `deinit` reclaims
//! everything in one shot.
const std = @import("std");
const parser = @import("parser");
const ast = @import("ast");
const diagnostics = @import("diagnostics");
const codegen = @import("codegen").codegen;

pub const Parsed = struct {
    backing: *std.heap.ArenaAllocator,
    arena: ast.Arena,
    diags: diagnostics.DiagnosticList,
    program_id: ast.NodeId,
    alloc: std.mem.Allocator,
    gpa: std.mem.Allocator,

    pub fn deinit(self: *Parsed) void {
        self.backing.deinit();
        self.gpa.destroy(self.backing);
    }
};

/// Parse `source` into a fresh AST arena. Call `deinit` on the result.
pub fn parse(source: []const u8, gpa: std.mem.Allocator, opts: parser.ParseOptions) !Parsed {
    const backing = try gpa.create(std.heap.ArenaAllocator);
    errdefer gpa.destroy(backing);
    backing.* = std.heap.ArenaAllocator.init(gpa);

    const alloc = backing.allocator();

    var arena = ast.Arena.init(alloc);
    var diags = diagnostics.DiagnosticList{};

    const filename = if (opts.jsx) "test.tsx" else "test.ts";
    var p = parser.Parser.init(source, filename, &arena, alloc, &diags, opts);
    const program_id = try p.parseProgram();

    return .{
        .backing = backing,
        .arena = arena,
        .diags = diags,
        .program_id = program_id,
        .alloc = alloc,
        .gpa = gpa,
    };
}

/// Convenience: parse TypeScript with defaults.
pub fn parseTs(source: []const u8, gpa: std.mem.Allocator) !Parsed {
    return parse(source, gpa, .{ .typescript = true, .jsx = true });
}

/// Render a whole arena back to JS using the real codegen. The returned slice
/// is allocated with `alloc`; caller frees.
pub fn render(parsed: *Parsed, alloc: std.mem.Allocator) ![]const u8 {
    var tmp = std.heap.ArenaAllocator.init(alloc);
    defer tmp.deinit();
    const tmp_alloc = tmp.allocator();

    var cg = try codegen.Codegen.init(&parsed.arena, tmp_alloc, .{ .pretty = true });
    defer cg.deinit();
    try cg.gen(parsed.program_id);
    const rendered = try cg.finish();

    return alloc.dupe(u8, rendered);
}
