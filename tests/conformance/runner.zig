//! Conformance runner — runs lex/parse/transpile smoke conformance over
//! fixtures fetched into `.cache/fixtures` by `./fetch_conformance.sh`.
//!
//!   zig build conformance -Doptimize=ReleaseFast -- --suite all --parse
//!   zig build conformance -Doptimize=ReleaseFast -- --suite ts --transpile --jobs 4 --report-json out.json
const std = @import("std");
const Lexer = @import("lexer").Lexer;
const Parser = @import("parser").Parser;
const ast = @import("parser").ast;
const diagnostics = @import("diagnostics");
const pipeline = @import("transform").pipeline;
const codegen = @import("codegen").codegen;

const Suite = enum { all, ts, test262, babel };
const SuiteKind = enum { ts, test262, babel };
const ExpectedOutcome = enum { unknown, valid, invalid_parse };

const source_extensions = [_][]const u8{ ".ts", ".tsx", ".js", ".jsx", ".mjs", ".cjs", ".mts", ".cts" };
const MAX_SAMPLE_FAILURES: usize = 50;
const ARENA_RETAIN_LIMIT: usize = 4 * 1024 * 1024;
const MAX_FILE_BYTES: usize = 16 * 1024 * 1024;

const Stats = struct {
    files: usize = 0,
    lex_passed: usize = 0,
    lex_failed: usize = 0,
    parse_passed: usize = 0,
    parse_failed: usize = 0,
    true_pos: usize = 0,
    true_neg: usize = 0,
    false_pos: usize = 0,
    false_neg: usize = 0,
    unknown_pass: usize = 0,
    unknown_fail: usize = 0,
    transpile_passed: usize = 0,
    transpile_failed: usize = 0,
    oom_capped: usize = 0,
    budget_hit: usize = 0,
    invalid_tokens: usize = 0,
    bytes: usize = 0,
    crashes: usize = 0,

    fn add(self: *Stats, other: Stats) void {
        self.files += other.files;
        self.lex_passed += other.lex_passed;
        self.lex_failed += other.lex_failed;
        self.parse_passed += other.parse_passed;
        self.parse_failed += other.parse_failed;
        self.true_pos += other.true_pos;
        self.true_neg += other.true_neg;
        self.false_pos += other.false_pos;
        self.false_neg += other.false_neg;
        self.unknown_pass += other.unknown_pass;
        self.unknown_fail += other.unknown_fail;
        self.transpile_passed += other.transpile_passed;
        self.transpile_failed += other.transpile_failed;
        self.oom_capped += other.oom_capped;
        self.budget_hit += other.budget_hit;
        self.invalid_tokens += other.invalid_tokens;
        self.bytes += other.bytes;
        self.crashes += other.crashes;
    }
};

const Args = struct {
    suite: Suite = .all,
    verbose: bool = false,
    parse: bool = false,
    transpile: bool = false,
    max_mem_mb: usize = 32,
    jobs: usize = 1,
    fixtures_dir: []const u8 = ".cache/fixtures",
    report_json: ?[]const u8 = null,
};

fn parseArgs(raw_args: std.process.Args) !Args {
    var args = Args{};
    var it = std.process.Args.Iterator.init(raw_args);
    _ = it.next();
    while (it.next()) |arg| {
        if (std.mem.eql(u8, arg, "--verbose") or std.mem.eql(u8, arg, "-v")) {
            args.verbose = true;
        } else if (std.mem.eql(u8, arg, "--parse")) {
            args.parse = true;
        } else if (std.mem.eql(u8, arg, "--transpile")) {
            args.transpile = true;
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
        } else if (std.mem.eql(u8, arg, "--max-mem-mb")) {
            const val = it.next() orelse return error.MissingMaxMemValue;
            args.max_mem_mb = std.fmt.parseInt(usize, val, 10) catch return error.InvalidMaxMem;
        } else if (std.mem.startsWith(u8, arg, "--max-mem-mb=")) {
            args.max_mem_mb = std.fmt.parseInt(usize, arg["--max-mem-mb=".len..], 10) catch return error.InvalidMaxMem;
        } else if (std.mem.eql(u8, arg, "--jobs") or std.mem.eql(u8, arg, "-j")) {
            const val = it.next() orelse return error.MissingJobsValue;
            args.jobs = std.fmt.parseInt(usize, val, 10) catch return error.InvalidJobs;
        } else if (std.mem.startsWith(u8, arg, "--jobs=")) {
            args.jobs = std.fmt.parseInt(usize, arg["--jobs=".len..], 10) catch return error.InvalidJobs;
        } else if (std.mem.eql(u8, arg, "--report-json")) {
            args.report_json = it.next() orelse return error.MissingReportPath;
        } else if (std.mem.startsWith(u8, arg, "--report-json=")) {
            args.report_json = arg["--report-json=".len..];
        } else if (std.mem.eql(u8, arg, "--help") or std.mem.eql(u8, arg, "-h")) {
            printUsage();
            std.process.exit(0);
        } else {
            std.debug.print("unknown argument: {s}\n", .{arg});
            printUsage();
            return error.UnknownArgument;
        }
    }
    if (args.max_mem_mb < 4) args.max_mem_mb = 4;
    if (args.jobs < 1) args.jobs = 1;
    if (args.jobs > 4) args.jobs = 4;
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
        \\                   [--fixtures DIR] [--verbose] [--parse] [--transpile]
        \\                   [--jobs 1..4] [--max-mem-mb N] [--report-json PATH]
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
        guard += 1;
        if (guard > src.len * 4 + 16) {
            out.ok = false;
            break;
        }
        if (lx.pos == before and t.kind != .eof) {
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
        if (self.used +| len > self.limit) {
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
            if (self.used +| delta > self.limit) {
                self.hit_limit = true;
                return false;
            }
            if (!self.child.rawResize(memory, alignment, new_len, ret_addr)) return false;
            self.used += delta;
            return true;
        }
        if (!self.child.rawResize(memory, alignment, new_len, ret_addr)) return false;
        self.used -|= memory.len - new_len;
        return true;
    }

    fn remapFn(ctx: *anyopaque, memory: []u8, alignment: std.mem.Alignment, new_len: usize, ret_addr: usize) ?[*]u8 {
        const self: *CappedAllocator = @ptrCast(@alignCast(ctx));
        if (new_len > memory.len) {
            const delta = new_len - memory.len;
            if (self.used +| delta > self.limit) {
                self.hit_limit = true;
                return null;
            }
            const ptr = self.child.rawRemap(memory, alignment, new_len, ret_addr) orelse return null;
            self.used += delta;
            return ptr;
        }
        const ptr = self.child.rawRemap(memory, alignment, new_len, ret_addr) orelse return null;
        self.used -|= memory.len - new_len;
        return ptr;
    }

    fn freeFn(ctx: *anyopaque, memory: []u8, alignment: std.mem.Alignment, ret_addr: usize) void {
        const self: *CappedAllocator = @ptrCast(@alignCast(ctx));
        self.child.rawFree(memory, alignment, ret_addr);
        self.used -|= memory.len;
    }
};

const Test262Meta = struct {
    expected: ExpectedOutcome = .valid,
    is_module: bool = false,
    only_strict: bool = false,
};

fn parseTest262Meta(src: []const u8) Test262Meta {
    var meta = Test262Meta{};
    const fm_start = std.mem.indexOf(u8, src, "/*---") orelse return meta;
    const fm_end = std.mem.indexOfPos(u8, src, fm_start + 5, "---*/") orelse return meta;
    const fm = src[fm_start + 5 .. fm_end];

    if (std.mem.indexOf(u8, fm, "negative:")) |neg_idx| {
        const neg_tail = fm[neg_idx..];
        if (std.mem.indexOf(u8, neg_tail, "phase: parse") != null or
            std.mem.indexOf(u8, neg_tail, "phase:parse") != null)
        {
            meta.expected = .invalid_parse;
        }
    }

    if (std.mem.indexOf(u8, fm, "flags:")) |fl_idx| {
        const line_end = std.mem.indexOfScalarPos(u8, fm, fl_idx, '\n') orelse fm.len;
        const fl_line = fm[fl_idx..line_end];
        if (std.mem.indexOf(u8, fl_line, "module") != null) meta.is_module = true;
        if (std.mem.indexOf(u8, fl_line, "onlyStrict") != null) meta.only_strict = true;
    }

    return meta;
}

const BabelMeta = struct {
    expected: ExpectedOutcome = .valid,
    source_type: ast.SourceType = .script,
};

fn checkBabelMeta(io: std.Io, alloc: std.mem.Allocator, full_path: []const u8) BabelMeta {
    var meta = BabelMeta{};
    const dir = std.fs.path.dirname(full_path) orelse return meta;

    // Non-JS/TS Babel-only suites (Flow, experimental proposals, template placeholders,
    // V8 intrinsics) are still parsed for crash/OOM safety, but excluded from JS/TS accuracy.
    if (std.mem.indexOf(u8, full_path, "/test/fixtures/flow/") != null or
        std.mem.indexOf(u8, full_path, "/test/fixtures/experimental/") != null or
        std.mem.indexOf(u8, full_path, "/test/fixtures/placeholders/") != null or
        std.mem.indexOf(u8, full_path, "/test/fixtures/v8intrinsic/") != null or
        std.mem.indexOf(u8, full_path, "/test/fixtures/estree/flow/") != null)
    {
        meta.expected = .unknown;
    }

    // Walk up from fixture dir to test/fixtures inheriting options.json.
    // Babel defaults sourceType to "script" unless overridden by options.json.
    var cur: []const u8 = dir;
    var depth: usize = 0;
    var source_type_set = false;
    while (depth < 8) : (depth += 1) {
        if (std.fs.path.join(alloc, &.{ cur, "options.json" })) |opt_path| {
            defer alloc.free(opt_path);
            if (std.Io.Dir.cwd().readFileAlloc(io, opt_path, alloc, std.Io.Limit.limited(64 * 1024))) |data| {
                defer alloc.free(data);
                if (meta.expected != .unknown and depth == 0 and std.mem.indexOf(u8, data, "\"throws\"") != null) {
                    meta.expected = .invalid_parse;
                }
                if (!source_type_set) {
                    if (std.mem.indexOf(u8, data, "\"sourceType\"") != null) {
                        if (std.mem.indexOf(u8, data, "\"module\"") != null) {
                            meta.source_type = .module;
                            source_type_set = true;
                        } else if (std.mem.indexOf(u8, data, "\"script\"") != null or
                            std.mem.indexOf(u8, data, "\"commonjs\"") != null)
                        {
                            meta.source_type = .script;
                            source_type_set = true;
                        }
                    }
                }
            } else |_| {}
        } else |_| {}
        if (std.mem.endsWith(u8, cur, "/fixtures") or std.mem.endsWith(u8, cur, "\\fixtures")) break;
        const parent = std.fs.path.dirname(cur) orelse break;
        if (parent.len == cur.len) break;
        cur = parent;
    }

    if (meta.expected == .valid) {
        if (std.fs.path.join(alloc, &.{ dir, "output.json" })) |out_path| {
            defer alloc.free(out_path);
            if (std.Io.Dir.cwd().readFileAlloc(io, out_path, alloc, std.Io.Limit.limited(256 * 1024))) |data| {
                defer alloc.free(data);
                if (std.mem.indexOf(u8, data, "\"errors\": [") != null or
                    std.mem.indexOf(u8, data, "\"errors\":[") != null)
                {
                    // Empty errors array means valid; non-empty means expected parse error.
                    if (std.mem.indexOf(u8, data, "\"errors\": []") == null and
                        std.mem.indexOf(u8, data, "\"errors\":[]") == null)
                    {
                        meta.expected = .invalid_parse;
                    }
                }
            } else |_| {}
        } else |_| {}
    }
    return meta;
}

fn checkTsMeta(io: std.Io, alloc: std.mem.Allocator, full_path: []const u8) ExpectedOutcome {
    const marker = "/tests/cases/";
    const m_idx = std.mem.indexOf(u8, full_path, marker) orelse return .unknown;
    const prefix = full_path[0..m_idx];
    const base = std.fs.path.basename(full_path);
    const stem = if (std.mem.endsWith(u8, base, ".d.ts"))
        base[0 .. base.len - 5]
    else if (std.mem.lastIndexOfScalar(u8, base, '.')) |dot|
        base[0..dot]
    else
        base;
    const err_name = std.mem.concat(alloc, u8, &.{ stem, ".errors.txt" }) catch return .unknown;
    defer alloc.free(err_name);
    const err_path = std.fs.path.join(alloc, &.{ prefix, "tests/baselines/reference", err_name }) catch return .unknown;
    defer alloc.free(err_path);
    const data = std.Io.Dir.cwd().readFileAlloc(io, err_path, alloc, std.Io.Limit.limited(256 * 1024)) catch return .valid;
    defer alloc.free(data);
    if (std.mem.indexOf(u8, data, "error TS1") != null) return .invalid_parse;
    return .valid;
}

const ParseOutcome = struct {
    ok: bool = false,
    oom: bool = false,
    budget_hit: bool = false,
    transpile_ok: bool = false,
};

fn isTsFile(filename: []const u8) bool {
    return std.mem.endsWith(u8, filename, ".ts") or
        std.mem.endsWith(u8, filename, ".tsx") or
        std.mem.endsWith(u8, filename, ".mts") or
        std.mem.endsWith(u8, filename, ".cts");
}

fn isJsxFile(filename: []const u8) bool {
    return std.mem.endsWith(u8, filename, ".tsx") or
        std.mem.endsWith(u8, filename, ".jsx");
}

fn runParseAndTranspile(
    arena: *std.heap.ArenaAllocator,
    capped: *CappedAllocator,
    io: std.Io,
    src: []const u8,
    filename: []const u8,
    source_type: ast.SourceType,
    do_transpile: bool,
) ParseOutcome {
    defer {
        _ = arena.reset(.{ .retain_with_limit = ARENA_RETAIN_LIMIT });
    }
    capped.hit_limit = false;

    const a = arena.allocator();
    var diags = diagnostics.DiagnosticList{};
    var node_arena = ast.Arena.init(a);
    const is_ts = isTsFile(filename);
    const is_jsx = isJsxFile(filename);

    var p = Parser.init(src, filename, &node_arena, a, &diags, .{
        .typescript = is_ts,
        .jsx = is_jsx,
        .decorators = true,
        .source_type = source_type,
    });
    const prog = p.parseProgram() catch {
        return .{
            .ok = false,
            .oom = capped.hit_limit,
            .budget_hit = p.step_budget_exceeded,
        };
    };
    if (p.step_budget_exceeded) {
        return .{ .ok = false, .oom = capped.hit_limit, .budget_hit = true };
    }
    if (diags.hasErrors()) {
        return .{ .ok = false, .oom = capped.hit_limit, .budget_hit = false };
    }

    var outcome = ParseOutcome{ .ok = true };
    if (do_transpile) {
        pipeline.run(&node_arena, a, io, .{
            .typescript = is_ts,
            .jsx = is_jsx,
            .src_file = "",
            .module_strict = false,
            .esmodule_interop = false,
            .decorators = true,
            .legacy_decorator = false,
            .decorator_metadata = false,
            .remove_comments = true,
            .target = .es2024,
            .has_decorators = p.saw_decorators,
            .has_module_specifiers = p.saw_module_specifier,
        }, prog) catch {
            outcome.oom = capped.hit_limit;
            return outcome;
        };

        var cg = codegen.Codegen.init(&node_arena, a, .{
            .pretty = true,
            .cjs_output = false,
            .remove_comments = true,
            .initial_buffer_capacity = src.len,
        }) catch {
            outcome.oom = capped.hit_limit;
            return outcome;
        };
        cg.gen(prog) catch {
            outcome.oom = capped.hit_limit;
            return outcome;
        };
        const js_out = cg.finish() catch {
            outcome.oom = capped.hit_limit;
            return outcome;
        };

        // Verify emitted JS re-parses cleanly with TypeScript disabled.
        var js_diags = diagnostics.DiagnosticList{};
        var js_arena = ast.Arena.init(a);
        var js_parser = Parser.init(js_out, filename, &js_arena, a, &js_diags, .{
            .typescript = false,
            .jsx = false,
            .decorators = true,
            .source_type = source_type,
        });
        _ = js_parser.parseProgram() catch {
            outcome.oom = capped.hit_limit;
            outcome.budget_hit = js_parser.step_budget_exceeded;
            return outcome;
        };
        if (!js_diags.hasErrors() and !js_parser.step_budget_exceeded) {
            outcome.transpile_ok = true;
        }
    }
    return outcome;
}

const WorkerCtx = struct {
    io: std.Io,
    backing: std.mem.Allocator,
    suite_kind: SuiteKind,
    files: []const []const u8,
    next_idx: *std.atomic.Value(usize),
    args: Args,
    stats: Stats = .{},
    false_neg_samples: std.ArrayListUnmanaged([]u8) = .empty,
    false_pos_samples: std.ArrayListUnmanaged([]u8) = .empty,
    oom_samples: std.ArrayListUnmanaged([]u8) = .empty,
    budget_samples: std.ArrayListUnmanaged([]u8) = .empty,
    transpile_fail_samples: std.ArrayListUnmanaged([]u8) = .empty,

    fn deinitSamples(self: *WorkerCtx) void {
        for (self.false_neg_samples.items) |s| self.backing.free(s);
        self.false_neg_samples.deinit(self.backing);
        for (self.false_pos_samples.items) |s| self.backing.free(s);
        self.false_pos_samples.deinit(self.backing);
        for (self.oom_samples.items) |s| self.backing.free(s);
        self.oom_samples.deinit(self.backing);
        for (self.budget_samples.items) |s| self.backing.free(s);
        self.budget_samples.deinit(self.backing);
        for (self.transpile_fail_samples.items) |s| self.backing.free(s);
        self.transpile_fail_samples.deinit(self.backing);
    }

    fn recordSample(self: *WorkerCtx, list: *std.ArrayListUnmanaged([]u8), path: []const u8) void {
        if (list.items.len >= MAX_SAMPLE_FAILURES) return;
        const dup = self.backing.dupe(u8, path) catch return;
        list.append(self.backing, dup) catch {
            self.backing.free(dup);
        };
    }

    fn run(self: *WorkerCtx) void {
        var capped = CappedAllocator{
            .child = self.backing,
            .limit = self.args.max_mem_mb * 1024 * 1024,
        };
        var arena = std.heap.ArenaAllocator.init(capped.allocator());
        defer arena.deinit();

        while (true) {
            const idx = self.next_idx.fetchAdd(1, .monotonic);
            if (idx >= self.files.len) break;
            const full = self.files[idx];

            const src = std.Io.Dir.cwd().readFileAlloc(
                self.io,
                full,
                self.backing,
                std.Io.Limit.limited(MAX_FILE_BYTES),
            ) catch |err| {
                self.stats.files += 1;
                self.stats.lex_failed += 1;
                self.stats.crashes += 1;
                if (self.args.verbose) std.debug.print("  FAIL read {s}: {s}\n", .{ full, @errorName(err) });
                continue;
            };
            defer self.backing.free(src);

            self.stats.files += 1;
            self.stats.bytes += src.len;

            const outcome = tokenize(src);
            self.stats.invalid_tokens += outcome.invalid;
            if (outcome.ok) {
                self.stats.lex_passed += 1;
            } else {
                self.stats.lex_failed += 1;
                if (self.args.verbose) std.debug.print("  LEX-FAIL {s}\n", .{full});
            }

            if (self.args.parse) {
                var expected: ExpectedOutcome = .unknown;
                var source_type: ast.SourceType = .module;
                var strict_src: ?[]u8 = null;
                defer if (strict_src) |s| self.backing.free(s);
                var parse_src: []const u8 = src;
                switch (self.suite_kind) {
                    .test262 => {
                        const meta = parseTest262Meta(src);
                        expected = meta.expected;
                        source_type = if (meta.is_module or (std.mem.endsWith(u8, full, "_FIXTURE.js") and std.mem.indexOf(u8, src, "/*---") == null)) .module else .script;
                        if (meta.only_strict and !meta.is_module) {
                            strict_src = std.mem.concat(self.backing, u8, &.{ "\"use strict\";\n", src }) catch null;
                            if (strict_src) |s| parse_src = s;
                        }
                    },
                    .babel => {
                        const meta = checkBabelMeta(self.io, self.backing, full);
                        expected = meta.expected;
                        source_type = meta.source_type;
                    },
                    .ts => {
                        expected = checkTsMeta(self.io, self.backing, full);
                    },
                }

                const pr = runParseAndTranspile(&arena, &capped, self.io, parse_src, full, source_type, self.args.transpile);
                if (pr.oom) {
                    self.stats.oom_capped += 1;
                    self.recordSample(&self.oom_samples, full);
                    if (self.args.verbose) std.debug.print("  PARSE-OOM-CAP {s}\n", .{full});
                }
                if (pr.budget_hit) {
                    self.stats.budget_hit += 1;
                    self.recordSample(&self.budget_samples, full);
                    if (self.args.verbose) std.debug.print("  PARSE-BUDGET-HIT {s}\n", .{full});
                }

                if (pr.ok) {
                    self.stats.parse_passed += 1;
                    switch (expected) {
                        .valid => self.stats.true_pos += 1,
                        .invalid_parse => {
                            self.stats.false_pos += 1;
                            self.recordSample(&self.false_pos_samples, full);
                        },
                        .unknown => self.stats.unknown_pass += 1,
                    }
                    if (self.args.transpile) {
                        if (pr.transpile_ok) {
                            self.stats.transpile_passed += 1;
                        } else {
                            self.stats.transpile_failed += 1;
                            self.recordSample(&self.transpile_fail_samples, full);
                        }
                    }
                } else {
                    self.stats.parse_failed += 1;
                    switch (expected) {
                        .valid => {
                            self.stats.false_neg += 1;
                            self.recordSample(&self.false_neg_samples, full);
                        },
                        .invalid_parse => self.stats.true_neg += 1,
                        .unknown => self.stats.unknown_fail += 1,
                    }
                    if (self.args.verbose) std.debug.print("  PARSE-FAIL {s}\n", .{full});
                }
            }
        }
    }
};

fn collectFiles(io: std.Io, alloc: std.mem.Allocator, root: []const u8, verbose: bool) ![][]u8 {
    var files = std.ArrayListUnmanaged([]u8).empty;
    errdefer {
        for (files.items) |f| alloc.free(f);
        files.deinit(alloc);
    }

    var dir = std.Io.Dir.cwd().openDir(io, root, .{ .iterate = true }) catch |err| {
        if (verbose) std.debug.print("  (skip {s}: {s})\n", .{ root, @errorName(err) });
        return try files.toOwnedSlice(alloc);
    };
    defer dir.close(io);

    var walker = try dir.walk(alloc);
    defer walker.deinit();

    while (try walker.next(io)) |entry| {
        if (entry.kind != .file) continue;
        if (!hasSourceExtension(entry.path)) continue;
        if (shouldSkip(entry.path)) continue;
        const full = try std.fs.path.join(alloc, &.{ root, entry.path });
        try files.append(alloc, full);
    }

    return try files.toOwnedSlice(alloc);
}

const SuiteReport = struct {
    name: []const u8,
    stats: Stats,
    elapsed_ms: i64,
    false_neg_samples: [][]u8,
    false_pos_samples: [][]u8,
    oom_samples: [][]u8,
    budget_samples: [][]u8,
    transpile_fail_samples: [][]u8,
};

fn writeJsonString(out: *std.ArrayListUnmanaged(u8), alloc: std.mem.Allocator, s: []const u8) !void {
    try out.append(alloc, '"');
    for (s) |c| {
        switch (c) {
            '"' => try out.appendSlice(alloc, "\\\""),
            '\\' => try out.appendSlice(alloc, "\\\\"),
            '\n' => try out.appendSlice(alloc, "\\n"),
            '\r' => try out.appendSlice(alloc, "\\r"),
            '\t' => try out.appendSlice(alloc, "\\t"),
            else => try out.append(alloc, c),
        }
    }
    try out.append(alloc, '"');
}

fn writeJsonStringArray(out: *std.ArrayListUnmanaged(u8), alloc: std.mem.Allocator, items: []const []const u8) !void {
    try out.append(alloc, '[');
    for (items, 0..) |item, i| {
        if (i > 0) try out.append(alloc, ',');
        try writeJsonString(out, alloc, item);
    }
    try out.append(alloc, ']');
}

fn writeReportJson(io: std.Io, alloc: std.mem.Allocator, path: []const u8, reports: []const SuiteReport, total: Stats, total_ms: i64) !void {
    var out = std.ArrayListUnmanaged(u8).empty;
    defer out.deinit(alloc);

    try out.appendSlice(alloc, "{\n  \"total\": {");
    const total_json = try std.fmt.allocPrint(alloc,
        "\"files\":{d},\"lex_passed\":{d},\"lex_failed\":{d},\"parse_passed\":{d},\"parse_failed\":{d}," ++
        "\"true_pos\":{d},\"true_neg\":{d},\"false_pos\":{d},\"false_neg\":{d}," ++
        "\"unknown_pass\":{d},\"unknown_fail\":{d},\"transpile_passed\":{d},\"transpile_failed\":{d}," ++
        "\"oom_capped\":{d},\"budget_hit\":{d},\"invalid_tokens\":{d},\"crashes\":{d},\"bytes\":{d},\"elapsed_ms\":{d}",
        .{
            total.files, total.lex_passed, total.lex_failed, total.parse_passed, total.parse_failed,
            total.true_pos, total.true_neg, total.false_pos, total.false_neg,
            total.unknown_pass, total.unknown_fail, total.transpile_passed, total.transpile_failed,
            total.oom_capped, total.budget_hit, total.invalid_tokens, total.crashes, total.bytes, total_ms,
        },
    );
    defer alloc.free(total_json);
    try out.appendSlice(alloc, total_json);
    try out.appendSlice(alloc, "},\n  \"suites\": [\n");

    for (reports, 0..) |r, i| {
        if (i > 0) try out.appendSlice(alloc, ",\n");
        try out.appendSlice(alloc, "    {\"name\":");
        try writeJsonString(&out, alloc, r.name);
        const s = r.stats;
        const body = try std.fmt.allocPrint(alloc,
            ",\"files\":{d},\"lex_passed\":{d},\"lex_failed\":{d},\"parse_passed\":{d},\"parse_failed\":{d}," ++
            "\"true_pos\":{d},\"true_neg\":{d},\"false_pos\":{d},\"false_neg\":{d}," ++
            "\"unknown_pass\":{d},\"unknown_fail\":{d},\"transpile_passed\":{d},\"transpile_failed\":{d}," ++
            "\"oom_capped\":{d},\"budget_hit\":{d},\"invalid_tokens\":{d},\"crashes\":{d},\"bytes\":{d},\"elapsed_ms\":{d}",
            .{
                s.files, s.lex_passed, s.lex_failed, s.parse_passed, s.parse_failed,
                s.true_pos, s.true_neg, s.false_pos, s.false_neg,
                s.unknown_pass, s.unknown_fail, s.transpile_passed, s.transpile_failed,
                s.oom_capped, s.budget_hit, s.invalid_tokens, s.crashes, s.bytes, r.elapsed_ms,
            },
        );
        defer alloc.free(body);
        try out.appendSlice(alloc, body);
        try out.appendSlice(alloc, ",\"false_neg_samples\":");
        try writeJsonStringArray(&out, alloc, r.false_neg_samples);
        try out.appendSlice(alloc, ",\"false_pos_samples\":");
        try writeJsonStringArray(&out, alloc, r.false_pos_samples);
        try out.appendSlice(alloc, ",\"oom_samples\":");
        try writeJsonStringArray(&out, alloc, r.oom_samples);
        try out.appendSlice(alloc, ",\"budget_samples\":");
        try writeJsonStringArray(&out, alloc, r.budget_samples);
        try out.appendSlice(alloc, ",\"transpile_fail_samples\":");
        try writeJsonStringArray(&out, alloc, r.transpile_fail_samples);
        try out.append(alloc, '}');
    }

    try out.appendSlice(alloc, "\n  ]\n}\n");
    try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = path, .data = out.items });
}

fn runSuite(
    io: std.Io,
    alloc: std.mem.Allocator,
    args: Args,
    kind: SuiteKind,
    rel: []const u8,
    name: []const u8,
) !SuiteReport {
    const t0 = std.Io.Timestamp.now(io, .awake);
    const root = try std.fs.path.join(alloc, &.{ args.fixtures_dir, rel });
    defer alloc.free(root);

    const files = try collectFiles(io, alloc, root, args.verbose);
    defer {
        for (files) |f| alloc.free(f);
        alloc.free(files);
    }

    var next_idx = std.atomic.Value(usize).init(0);
    const n_jobs = @min(args.jobs, @max(files.len, 1));
    var workers = try alloc.alloc(WorkerCtx, n_jobs);
    defer alloc.free(workers);

    for (workers) |*w| {
        w.* = .{
            .io = io,
            .backing = alloc,
            .suite_kind = kind,
            .files = files,
            .next_idx = &next_idx,
            .args = args,
        };
    }

    if (n_jobs == 1) {
        workers[0].run();
    } else {
        const threads = try alloc.alloc(std.Thread, n_jobs - 1);
        defer alloc.free(threads);
        for (threads, 0..) |*t, i| {
            t.* = try std.Thread.spawn(.{}, WorkerCtx.run, .{&workers[i + 1]});
        }
        workers[0].run();
        for (threads) |t| t.join();
    }

    var combined = Stats{};
    var fn_samples = std.ArrayListUnmanaged([]u8).empty;
    var fp_samples = std.ArrayListUnmanaged([]u8).empty;
    var oom_samples = std.ArrayListUnmanaged([]u8).empty;
    var budget_samples = std.ArrayListUnmanaged([]u8).empty;
    var tp_samples = std.ArrayListUnmanaged([]u8).empty;

    for (workers) |*w| {
        combined.add(w.stats);
        for (w.false_neg_samples.items) |s| {
            if (fn_samples.items.len < MAX_SAMPLE_FAILURES) {
                try fn_samples.append(alloc, try alloc.dupe(u8, s));
            }
        }
        for (w.false_pos_samples.items) |s| {
            if (fp_samples.items.len < MAX_SAMPLE_FAILURES) {
                try fp_samples.append(alloc, try alloc.dupe(u8, s));
            }
        }
        for (w.oom_samples.items) |s| {
            if (oom_samples.items.len < MAX_SAMPLE_FAILURES) {
                try oom_samples.append(alloc, try alloc.dupe(u8, s));
            }
        }
        for (w.budget_samples.items) |s| {
            if (budget_samples.items.len < MAX_SAMPLE_FAILURES) {
                try budget_samples.append(alloc, try alloc.dupe(u8, s));
            }
        }
        for (w.transpile_fail_samples.items) |s| {
            if (tp_samples.items.len < MAX_SAMPLE_FAILURES) {
                try tp_samples.append(alloc, try alloc.dupe(u8, s));
            }
        }
        w.deinitSamples();
    }

    const t1 = std.Io.Timestamp.now(io, .awake);
    const elapsed_ms = t0.durationTo(t1).toMilliseconds();

    std.debug.print(
        "suite {s}: files={d} lex_ok={d} lex_fail={d} parse_ok={d} parse_fail={d} " ++
            "[tp={d} tn={d} fp={d} fn={d} unk_ok={d} unk_fail={d}] " ++
            "transpile_ok={d} transpile_fail={d} oom={d} budget={d} time={d}ms\n",
        .{
            name, combined.files, combined.lex_passed, combined.lex_failed,
            combined.parse_passed, combined.parse_failed,
            combined.true_pos, combined.true_neg, combined.false_pos, combined.false_neg,
            combined.unknown_pass, combined.unknown_fail,
            combined.transpile_passed, combined.transpile_failed,
            combined.oom_capped, combined.budget_hit, elapsed_ms,
        },
    );

    return .{
        .name = name,
        .stats = combined,
        .elapsed_ms = elapsed_ms,
        .false_neg_samples = try fn_samples.toOwnedSlice(alloc),
        .false_pos_samples = try fp_samples.toOwnedSlice(alloc),
        .oom_samples = try oom_samples.toOwnedSlice(alloc),
        .budget_samples = try budget_samples.toOwnedSlice(alloc),
        .transpile_fail_samples = try tp_samples.toOwnedSlice(alloc),
    };
}

pub fn main(init: std.process.Init) !void {
    const alloc = init.gpa;
    const io = init.io;

    const args = parseArgs(init.minimal.args) catch |err| {
        std.debug.print("error: {s}\n", .{@errorName(err)});
        std.process.exit(2);
    };

    std.debug.print(
        "conformance runner: suite={s} fixtures={s} jobs={d} max_mem_mb={d} parse={} transpile={}\n",
        .{ @tagName(args.suite), args.fixtures_dir, args.jobs, args.max_mem_mb, args.parse, args.transpile },
    );

    const t0 = std.Io.Timestamp.now(io, .awake);
    var total = Stats{};
    var reports = std.ArrayListUnmanaged(SuiteReport).empty;
    defer {
        for (reports.items) |r| {
            for (r.false_neg_samples) |s| alloc.free(s);
            alloc.free(r.false_neg_samples);
            for (r.false_pos_samples) |s| alloc.free(s);
            alloc.free(r.false_pos_samples);
            for (r.oom_samples) |s| alloc.free(s);
            alloc.free(r.oom_samples);
            for (r.budget_samples) |s| alloc.free(s);
            alloc.free(r.budget_samples);
            for (r.transpile_fail_samples) |s| alloc.free(s);
            alloc.free(r.transpile_fail_samples);
        }
        reports.deinit(alloc);
    }

    if (args.suite == .all or args.suite == .ts) {
        const r = try runSuite(io, alloc, args, .ts, "typescript/tests/cases", "ts");
        total.add(r.stats);
        try reports.append(alloc, r);
    }
    if (args.suite == .all or args.suite == .test262) {
        const r = try runSuite(io, alloc, args, .test262, "test262/test", "test262");
        total.add(r.stats);
        try reports.append(alloc, r);
    }
    if (args.suite == .all or args.suite == .babel) {
        const r = try runSuite(io, alloc, args, .babel, "babel/packages/babel-parser/test/fixtures", "babel");
        total.add(r.stats);
        try reports.append(alloc, r);
    }

    const total_ms = t0.durationTo(std.Io.Timestamp.now(io, .awake)).toMilliseconds();

    std.debug.print(
        "\nTOTAL suite={s}: files={d} lex_ok={d} lex_fail={d} parse_ok={d} parse_fail={d} " ++
            "[tp={d} tn={d} fp={d} fn={d}] transpile_ok={d} transpile_fail={d} " ++
            "oom={d} budget={d} crashes={d} bytes={d} time={d}ms\n",
        .{
            @tagName(args.suite), total.files, total.lex_passed, total.lex_failed,
            total.parse_passed, total.parse_failed,
            total.true_pos, total.true_neg, total.false_pos, total.false_neg,
            total.transpile_passed, total.transpile_failed,
            total.oom_capped, total.budget_hit, total.crashes, total.bytes, total_ms,
        },
    );

    if (args.report_json) |report_path| {
        try writeReportJson(io, alloc, report_path, reports.items, total, total_ms);
        std.debug.print("wrote report: {s}\n", .{report_path});
    }

    if (total.files == 0) {
        std.debug.print("\nNo conformance fixtures found under '{s}'.\nRun: ./fetch_conformance.sh --force\n", .{args.fixtures_dir});
    }

    if (total.lex_failed != 0) std.process.exit(1);
}
