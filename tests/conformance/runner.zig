//! Conformance runner — runs conformance tests over fixtures fetched into
//! `.cache/fixtures` by `./fetch_conformance.sh`.
//!
//!   zig build conformance -- --suite all --verbose
//!
//! Suites (matching fetch_conformance.sh layout):
//!   all | ts | typescript | test262 | tc39 | babel
//!
//! NOTE: this is smoke conformance: every fixture is lexed to EOF without
//! crashing (invalid tokens reported), and with `--parse` also parsed
//! (diagnostics counted as failures). It does not verify AST shapes.
const std = @import("std");
const Lexer = @import("lexer").Lexer;
const Parser = @import("parser").Parser;
const ast = @import("parser").ast;

const Suite = enum { all, ts, test262, babel };

const source_extensions = [_][]const u8{ ".ts", ".tsx", ".js", ".jsx", ".mjs", ".cjs", ".mts", ".cts" };

const Stats = struct {
    files: usize = 0,
    passed: usize = 0,
    failed: usize = 0,
    parse_passed: usize = 0,
    parse_failed: usize = 0,
    invalid_tokens: usize = 0,
    bytes: usize = 0,
    crashes: usize = 0,

    fn add(self: *Stats, other: Stats) void {
        self.files += other.files;
        self.passed += other.passed;
        self.failed += other.failed;
        self.parse_passed += other.parse_passed;
        self.parse_failed += other.parse_failed;
        self.invalid_tokens += other.invalid_tokens;
        self.bytes += other.bytes;
        self.crashes += other.crashes;
    }
};

const Args = struct {
    suite: Suite = .all,
    verbose: bool = false,
    parse: bool = false,
    fixtures_dir: []const u8 = ".cache/fixtures",
};

fn parseArgs(raw_args: std.process.Args) !Args {
    var args = Args{};
    var it = std.process.Args.Iterator.init(raw_args);
    _ = it.next(); // exe name
    while (it.next()) |arg| {
        if (std.mem.eql(u8, arg, "--verbose") or std.mem.eql(u8, arg, "-v")) {
            args.verbose = true;
        } else if (std.mem.eql(u8, arg, "--parse")) {
            args.parse = true;
        } else if (std.mem.eql(u8, arg, "--suite")) {
            const val = it.next() orelse return error.MissingSuiteValue;
            args.suite = parseSuite(val) orelse return error.UnknownSuite;
        } else if (std.mem.startsWith(u8, arg, "--suite=")) {
            args.suite = parseSuite(arg["--suite=".len..]) orelse return error.UnknownSuite;
        } else if (std.mem.eql(u8, arg, "--fixtures")) {
            args.fixtures_dir = it.next() orelse return error.MissingFixturesValue;
        } else if (std.mem.startsWith(u8, arg, "--fixtures=")) {
            args.fixtures_dir = arg["--fixtures=".len..];
        } else if (std.mem.eql(u8, arg, "--help") or std.mem.eql(u8, arg, "-h")) {
            printUsage();
            std.process.exit(0);
        } else {
            std.debug.print("unknown argument: {s}\n", .{arg});
            printUsage();
            return error.UnknownArgument;
        }
    }
    return args;
}

fn parseSuite(s: []const u8) ?Suite {
    if (std.mem.eql(u8, s, "all")) return .all;
    if (std.mem.eql(u8, s, "ts") or std.mem.eql(u8, s, "typescript")) return .ts;
    if (std.mem.eql(u8, s, "test262") or std.mem.eql(u8, s, "tc39")) return .test262;
    if (std.mem.eql(u8, s, "babel")) return .babel;
    return null;
}

fn printUsage() void {
    std.debug.print(
        \\Conformance runner
        \\
        \\Usage: conformance [--suite all|ts|typescript|test262|tc39|babel]
        \\                   [--fixtures DIR] [--verbose] [--parse]
        \\
        \\Fetch fixtures first: ./fetch_conformance.sh --force
        \\
    , .{});
}

fn hasSourceExtension(path: []const u8) bool {
    for (source_extensions) |ext| {
        if (std.mem.endsWith(u8, path, ext)) return true;
    }
    return false;
}

fn shouldSkip(path: []const u8) bool {
    // Skip VCS metadata, dependency caches, and generated baselines/outputs.
    if (std.mem.indexOf(u8, path, ".git/") != null) return true;
    if (std.mem.indexOf(u8, path, "node_modules/") != null) return true;
    if (std.mem.indexOf(u8, path, "/harness/") != null) return true;
    if (std.mem.indexOf(u8, path, "tests/baselines/") != null) return true;
    return false;
}

const TokenizeOutcome = struct { invalid: usize = 0, ok: bool = true };

fn tokenize(src: []const u8) TokenizeOutcome {
    var out = TokenizeOutcome{};
    var lx = Lexer.init(src);
    var guard: usize = 0;
    while (true) {
        const before = lx.pos;
        const t = lx.next();
        if (t.kind == .invalid) out.invalid += 1;
        if (t.kind == .eof) break;
        // Defensive: never spin forever on a malformed input.
        guard += 1;
        if (guard > src.len * 4 + 16) {
            out.ok = false;
            break;
        }
        if (lx.pos == before and t.kind != .eof) {
            // no progress; bail to avoid infinite loop
            out.ok = false;
            break;
        }
    }
    return out;
}
const CappedAllocator = struct {
    child: std.mem.Allocator,
    used: usize = 0,
    limit: usize,
    hit_limit: bool = false,

    fn allocator(self: *CappedAllocator) std.mem.Allocator {
        return .{
            .ptr = self,
            .vtable = &.{
                .alloc = allocFn,
                .resize = resizeFn,
                .remap = remapFn,
                .free = freeFn,
            },
        };
    }

    fn allocFn(ctx: *anyopaque, len: usize, alignment: std.mem.Alignment, ret_addr: usize) ?[*]u8 {
        const self: *CappedAllocator = @ptrCast(@alignCast(ctx));
        if (self.used + len > self.limit) {
            self.hit_limit = true;
            return null;
        }
        const ptr = self.child.rawAlloc(len, alignment, ret_addr) orelse return null;
        self.used += len;
        return ptr;
    }

    fn resizeFn(ctx: *anyopaque, memory: []u8, alignment: std.mem.Alignment, new_len: usize, ret_addr: usize) bool {
        const self: *CappedAllocator = @ptrCast(@alignCast(ctx));
        if (new_len > memory.len) {
            const delta = new_len - memory.len;
            if (self.used + delta > self.limit) {
                self.hit_limit = true;
                return false;
            }
            if (!self.child.rawResize(memory, alignment, new_len, ret_addr)) return false;
            self.used += delta;
            return true;
        }
        if (!self.child.rawResize(memory, alignment, new_len, ret_addr)) return false;
        self.used -= memory.len - new_len;
        return true;
    }

    fn remapFn(ctx: *anyopaque, memory: []u8, alignment: std.mem.Alignment, new_len: usize, ret_addr: usize) ?[*]u8 {
        const self: *CappedAllocator = @ptrCast(@alignCast(ctx));
        if (new_len > memory.len) {
            const delta = new_len - memory.len;
            if (self.used + delta > self.limit) {
                self.hit_limit = true;
                return null;
            }
            const ptr = self.child.rawRemap(memory, alignment, new_len, ret_addr) orelse return null;
            self.used += delta;
            return ptr;
        }
        const ptr = self.child.rawRemap(memory, alignment, new_len, ret_addr) orelse return null;
        self.used -= memory.len - new_len;
        return ptr;
    }

    fn freeFn(ctx: *anyopaque, memory: []u8, alignment: std.mem.Alignment, ret_addr: usize) void {
        const self: *CappedAllocator = @ptrCast(@alignCast(ctx));
        self.child.rawFree(memory, alignment, ret_addr);
        self.used -|= memory.len;
    }
};

fn parseOk(backing: std.mem.Allocator, src: []const u8, filename: []const u8) bool {
    // Hard 32 MB per-file allocation cap so no single malformed fixture or
    // pathological parse can ever exhaust host RAM.
    var capped = CappedAllocator{ .child = backing, .limit = 32 * 1024 * 1024 };
    var arena = std.heap.ArenaAllocator.init(capped.allocator());
    defer arena.deinit();
    const a = arena.allocator();
    var diags = @import("diagnostics").DiagnosticList{};
    var node_arena = ast.Arena.init(a);
    const is_ts = std.mem.endsWith(u8, filename, ".ts") or std.mem.endsWith(u8, filename, ".tsx") or
        std.mem.endsWith(u8, filename, ".mts") or std.mem.endsWith(u8, filename, ".cts");
    const is_jsx = std.mem.endsWith(u8, filename, ".tsx") or std.mem.endsWith(u8, filename, ".jsx");
    var p = Parser.init(src, filename, &node_arena, a, &diags, .{
        .typescript = is_ts,
        .jsx = is_jsx,
        .decorators = true,
    });
    const prog = p.parseProgram() catch {
        if (capped.hit_limit) {
            std.debug.print("  PARSE-OOM-CAP {s}\n", .{filename});
        }
        return false;
    };
    _ = prog;
    if (diags.hasErrors()) return false;
    return true;
}

fn runOnTree(io: std.Io, alloc: std.mem.Allocator, root: []const u8, verbose: bool, do_parse: bool, stats: *Stats) !void {
    var dir = std.Io.Dir.cwd().openDir(io, root, .{ .iterate = true }) catch |err| {
        if (verbose) std.debug.print("  (skip {s}: {s})\n", .{ root, @errorName(err) });
        return;
    };
    defer dir.close(io);

    var walker = try dir.walk(alloc);
    defer walker.deinit();

    while (try walker.next(io)) |entry| {
        if (entry.kind != .file) continue;
        const path = entry.path;
        if (!hasSourceExtension(path)) continue;
        if (shouldSkip(path)) continue;

        const full = try std.fs.path.join(alloc, &.{ root, path });
        defer alloc.free(full);

        const src = std.Io.Dir.cwd().readFileAlloc(io, full, alloc, std.Io.Limit.limited(64 * 1024 * 1024)) catch |err| {
            stats.files += 1;
            stats.failed += 1;
            stats.crashes += 1;
            if (verbose) std.debug.print("  FAIL read {s}: {s}\n", .{ full, @errorName(err) });
            continue;
        };
        defer alloc.free(src);

        stats.files += 1;
        stats.bytes += src.len;

        // Syntactic smoke conformance: tokenize without crashing.
        if (verbose) std.debug.print("  scan {s}\n", .{full});
        const outcome = tokenize(src);
        stats.invalid_tokens += outcome.invalid;
        if (outcome.ok) {
            stats.passed += 1;
            if (verbose) std.debug.print("  ok   {s} ({d} bytes, {d} invalid)\n", .{ full, src.len, outcome.invalid });
        } else {
            stats.failed += 1;
            if (verbose) std.debug.print("  FAIL {s} (no progress)\n", .{full});
        }
        if (do_parse) {
            if (parseOk(alloc, src, full)) {
                stats.parse_passed += 1;
            } else {
                stats.parse_failed += 1;
                if (verbose) std.debug.print("  PARSE-FAIL {s}\n", .{full});
            }
        }
    }
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;

    const args = parseArgs(init.minimal.args) catch |err| {
        std.debug.print("error: {s}\n", .{@errorName(err)});
        std.process.exit(2);
    };

    // Use `gpa` directly (not an ArenaAllocator) so every fixture's source
    // buffer and joined path are actually freed between files, keeping peak
    // RSS low across tens of thousands of conformance fixtures.
    const alloc = gpa;

    std.debug.print("conformance runner: suite={s} fixtures={s}\n", .{ @tagName(args.suite), args.fixtures_dir });

    var total = Stats{};

    const run_suite = struct {
        fn run(io_: std.Io, alloc_: std.mem.Allocator, fixtures: []const u8, rel: []const u8, name: []const u8, verbose: bool, do_parse: bool, total_: *Stats) !void {
            const root = try std.fs.path.join(alloc_, &.{ fixtures, rel });
            defer alloc_.free(root);
            var s = Stats{};
            try runOnTree(io_, alloc_, root, verbose, do_parse, &s);
            std.debug.print("suite {s}: files={d} lex_passed={d} lex_failed={d} parse_passed={d} parse_failed={d} invalid_tokens={d} bytes={d}\n", .{ name, s.files, s.passed, s.failed, s.parse_passed, s.parse_failed, s.invalid_tokens, s.bytes });
            total_.add(s);
        }
    };

    const want = args.suite;

    if (want == .all or want == .ts) {
        try run_suite.run(io, alloc, args.fixtures_dir, "typescript/tests/cases", "ts", args.verbose, args.parse, &total);
    }
    if (want == .all or want == .test262) {
        try run_suite.run(io, alloc, args.fixtures_dir, "test262/test", "test262", args.verbose, args.parse, &total);
    }
    if (want == .all or want == .babel) {
        try run_suite.run(io, alloc, args.fixtures_dir, "babel/packages/babel-parser/test/fixtures", "babel", args.verbose, args.parse, &total);
    }

    std.debug.print("\nTOTAL suite={s}: files={d} lex_passed={d} lex_failed={d} parse_passed={d} parse_failed={d} invalid_tokens={d} crashes={d} bytes={d}\n", .{ @tagName(args.suite), total.files, total.passed, total.failed, total.parse_passed, total.parse_failed, total.invalid_tokens, total.crashes, total.bytes });

    if (total.files == 0) {
        std.debug.print("\nNo conformance fixtures found under '{s}'.\nRun: ./fetch_conformance.sh --force\n", .{args.fixtures_dir});
    }

    std.debug.print(
        \\
        \\NOTE: this is smoke conformance: every fixture is lexed to EOF
        \\without crashing, and with --parse also parsed (diagnostics count
        \\as failures). It does not verify AST shapes or type errors; the
        \\parser is a focused subset, so parse failures on advanced syntax
        \\are expected and reported, not hidden.
        \\
    , .{});

    if (total.failed != 0) std.process.exit(1);
}
