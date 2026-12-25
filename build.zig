const std = @import("std");

const build_zon = @import("build.zig.zon");

/// Shared shape for addImports() so import lists declared in different
/// places (e.g. common_imports below) all coerce to the same type.
const ModuleImport = struct { name: []const u8, module: *std.Build.Module };

fn loadModule(
    b: *std.Build,
    path: []const u8,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
) *std.Build.Module {
    return b.createModule(.{
        .root_source_file = b.path(path),
        .target = target,
        .optimize = optimize,
        .strip = optimize != .Debug,
    });
}

fn addImports(mod: *std.Build.Module, imports: []const ModuleImport) void {
    for (imports) |imp| mod.addImport(imp.name, imp.module);
}

/// win-{x64,arm64,x86} subfolder name used by fetch_node_libs.sh's cache layout.
fn windowsLibsArchDir(arch: std.Target.Cpu.Arch) []const u8 {
    return switch (arch) {
        .x86_64 => "win-x64",
        .aarch64 => "win-arm64",
        .x86 => "win-x86",
        else => @panic("no NAPI node.lib available for this Windows arch"),
    };
}

/// xwin splat's per-arch subfolder name (LLVM triple arch, not Node's).
fn msvcSplatArchDir(arch: std.Target.Cpu.Arch) []const u8 {
    return switch (arch) {
        .x86_64 => "x86_64",
        .aarch64 => "aarch64",
        .x86 => "x86",
        else => "x86_64",
    };
}

/// Returns `p` if node_api.h exists under it.
/// Otherwise, prints why the path was skipped and returns null.
fn probeIncludePath(
    b: *std.Build,
    p: []const u8,
    desc: []const u8,
) ?[]const u8 {
    // Resolve relative paths against the build root. `std.Build.build_root`
    // exists on Zig 0.16; on 0.17+ it was removed, so fall back to CWD.
    const root_prefix: []const u8 = if (@hasField(std.Build, "build_root"))
        b.build_root.path orelse "."
    else
        ".";
    const probe = if (std.fs.path.isAbsolute(p))
        b.pathJoin(&.{ p, "node_api.h" })
    else
        b.pathJoin(&.{
            root_prefix,
            p,
            "node_api.h",
        });

    const probe_file = std.Io.Dir.cwd().openFile(
        b.graph.io,
        probe,
        .{},
    ) catch |err| {
        std.debug.print(
            "Skipping {s} ({s}): {s}\n",
            .{ p, desc, @errorName(err) },
        );
        return null;
    };
    defer probe_file.close(b.graph.io);

    return p;
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.option(
        std.builtin.OptimizeMode,
        "optimize",
        "Prioritize performance, safety, or binary size",
    ) orelse b.standardOptimizeOption(.{
        .preferred_optimize_mode = .ReleaseFast,
    });

    const version = build_zon.version;

    const options = b.addOptions();
    options.addOption([]const u8, "version", version);

    const node_include_opt = b.option([]const u8, "node_include", "Node include path");

    const token_mod = loadModule(b, "src/token.zig", target, optimize);
    const diagnostics_mod = loadModule(b, "src/diagnostics.zig", target, optimize);
    const lexer_mod = loadModule(b, "src/lexer.zig", target, optimize);
    const ast_mod = loadModule(b, "src/ast.zig", target, optimize);
    const arena_mod = loadModule(b, "src/core/arena.zig", target, optimize);
    const json5_mod = loadModule(b, "src/transform/json5.zig", target, optimize);

    addImports(lexer_mod, &.{
        .{ .name = "token", .module = token_mod },
    });
    addImports(ast_mod, &.{
        .{ .name = "lexer", .module = lexer_mod },
        .{ .name = "token", .module = token_mod },
        .{ .name = "arena", .module = arena_mod },
    });
    addImports(arena_mod, &.{
        .{ .name = "ast", .module = ast_mod },
    });

    const parser_mod = loadModule(b, "src/parser/mod.zig", target, optimize);
    const resolver_mod = loadModule(b, "src/resolver/mod.zig", target, optimize);
    const transform_mod = loadModule(b, "src/transform/mod.zig", target, optimize);
    const codegen_mod = loadModule(b, "src/codegen/mod.zig", target, optimize);
    const core_mod = loadModule(b, "src/core/mod.zig", target, optimize);

    addImports(parser_mod, &.{
        .{ .name = "ast", .module = ast_mod },
        .{ .name = "lexer", .module = lexer_mod },
        .{ .name = "diagnostics", .module = diagnostics_mod },
        .{ .name = "token", .module = token_mod },
    });
    addImports(resolver_mod, &.{
        .{ .name = "parser", .module = parser_mod },
    });
    addImports(transform_mod, &.{
        .{ .name = "ast", .module = ast_mod },
        .{ .name = "lexer", .module = lexer_mod },
        .{ .name = "diagnostics", .module = diagnostics_mod },
        .{ .name = "token", .module = token_mod },
        .{ .name = "parser", .module = parser_mod },
        .{ .name = "resolver", .module = resolver_mod },
        .{ .name = "json5", .module = json5_mod },
    });
    addImports(codegen_mod, &.{
        .{ .name = "ast", .module = ast_mod },
        .{ .name = "lexer", .module = lexer_mod },
        .{ .name = "token", .module = token_mod },
        .{ .name = "diagnostics", .module = diagnostics_mod },
    });
    addImports(core_mod, &.{
        .{ .name = "ast", .module = ast_mod },
        .{ .name = "arena", .module = arena_mod },
        .{ .name = "lexer", .module = lexer_mod },
        .{ .name = "diagnostics", .module = diagnostics_mod },
        .{ .name = "token", .module = token_mod },
        .{ .name = "parser", .module = parser_mod },
        .{ .name = "transform", .module = transform_mod },
        .{ .name = "codegen", .module = codegen_mod },
        .{ .name = "resolver", .module = resolver_mod },
    });

    // Single WriteFiles step for all generated files this build needs
    // (helpers copy, MSVC libc file) — avoids one extra step per file.
    const wf = b.addWriteFiles();

    const addon_module = loadModule(b, "src/addon.zig", target, optimize);
    addon_module.link_libc = true;

    const node_include_default = ".cache/node/headers/include/node";
    const node_include = node_include_opt orelse node_include_default;
    if (node_include_opt) |explicit| {
        std.debug.print("Using explicit node include: {s}\n", .{explicit});
    } else {
        std.debug.print("Using default node include: {s}\n", .{node_include_default});
    }
    addon_module.addIncludePath(.{ .cwd_relative = node_include });
    for ([_][]const u8{".cache/node/headers/include/node"}) |p| {
        if (node_include_opt) |explicit| {
            if (std.mem.eql(u8, p, explicit)) continue;
        }
        if (probeIncludePath(b, p, "cache")) |found| {
            addon_module.addIncludePath(.{ .cwd_relative = found });
        }
    }
    addImports(addon_module, &.{
        .{ .name = "core", .module = core_mod },
    });
    const addon = b.addLibrary(.{
        .name = "addon",
        .root_module = addon_module,
        .linkage = .dynamic,
    });
    // NOTE: thin-LTO was measured here (extra link time, +40KB) with no
    // gain over the base build: Zig already inlines across modules within a
    // single artifact, so link-time optimization adds nothing. Not enabled.
    // NOTE: per-module hybrid modes were also tried with no measurable gain
    // (hot calls cross module boundaries constantly). Keep one mode.
    // Windows cannot resolve node.exe imports at load time: link the
    // node.lib import library (see fetch_node_libs.sh, -Dnode_lib=...).
    if (target.result.os.tag == .windows) {
        // node_lib can be either:
        // - The root libs cache dir (.cache/node/libs), in which case we append
        //   the arch subfolder (win-x64, win-arm64, or win-x86)
        // - An explicit arch-specific path (e.g. .cache/node/libs/win-x86), in
        //   which case we use it directly without appending.
        const node_libs_root = b.option([]const u8, "node_lib", "Root dir (or arch-specific dir) containing win-{x64,arm64,x86}/node.lib (see fetch_node_libs.sh)") orelse ".cache/node/libs";
        const win_arch_dir = windowsLibsArchDir(target.result.cpu.arch);
        // Check if node_lib already contains an arch subfolder
        const node_lib_is_explicit_arch = std.mem.endsWith(u8, node_libs_root, win_arch_dir);
        const win_lib_path = if (node_lib_is_explicit_arch) node_libs_root else b.pathJoin(&.{ node_libs_root, win_arch_dir });
        addon_module.addLibraryPath(.{ .cwd_relative = win_lib_path });
        addon_module.linkSystemLibrary("node", .{});
        std.debug.print("Windows: using node.lib from {s}\n", .{win_lib_path});
    }
    // windows-msvc needs the MSVC CRT + Windows SDK (xwin splat):
    // headers and import libs are not bundled with Zig for this ABI.
    if (target.result.os.tag == .windows and target.result.abi == .msvc) {
        const msvc_lib = b.option([]const u8, "msvc_lib", "xwin splat root with crt/ and sdk/ trees") orelse ".cache/msvc-splat";
        const llvm_arch = msvcSplatArchDir(target.result.cpu.arch);
        // Overlay with MSVC-only integer suffixes (ui64/i64) rewritten to
        // standard ones: Zig's C translator rejects them (see build_platforms.sh).
        addon_module.addIncludePath(.{ .cwd_relative = ".cache/msvc-fixed/include" });
        for ([_][]const u8{ "crt/include", "sdk/include/shared", "sdk/include/um", "sdk/include/ucrt" }) |inc| {
            addon_module.addIncludePath(.{ .cwd_relative = b.pathJoin(&.{ msvc_lib, inc }) });
        }
        for ([_][]const u8{ "crt/lib", "sdk/lib/um", "sdk/lib/ucrt" }) |lib| {
            addon_module.addLibraryPath(.{ .cwd_relative = b.pathJoin(&.{ msvc_lib, lib, llvm_arch }) });
        }

        // Zig's own MSVC auto-detection (registry-based) only works when
        // running natively on Windows; cross-compiling from Linux/macOS it
        // silently fails and warns "unable to open library directory ''"
        // twice. Supplying an explicit libc file disables that autodetect
        // and points the linker straight at the xwin splat.
        // NOTE: libc_file lives on the Step.Compile (`addon`), not the Module.
        const libc_file_contents = b.fmt(
            \\include_dir={s}/crt/include
            \\sys_include_dir={s}/sdk/include/ucrt
            \\crt_dir={s}/crt/lib/{s}
            \\msvc_lib_dir={s}/crt/lib/{s}
            \\kernel32_lib_dir={s}/sdk/lib/um/{s}
            \\gcc_dir=
            \\
        , .{ msvc_lib, msvc_lib, msvc_lib, llvm_arch, msvc_lib, llvm_arch, msvc_lib, llvm_arch });
        const libc_file = wf.add("msvc-libc.txt", libc_file_contents);
        addon.setLibCFile(libc_file);
    }
    // macOS NAPI addons resolve node_api symbols at load time.
    if (target.result.os.tag == .macos) {
        addon.linker_allow_shlib_undefined = true;
    }
    const install = b.addInstallFile(addon.getEmittedBin(), "transform.node");
    b.getInstallStep().dependOn(&install.step);

    // Standalone parser N-API addon (`zig-out/parser.node`) without transform/codegen/resolver.
    const parser_addon_module = loadModule(b, "src/parser_addon.zig", target, optimize);
    parser_addon_module.link_libc = true;
    parser_addon_module.addIncludePath(.{ .cwd_relative = node_include });
    for ([_][]const u8{".cache/node/headers/include/node"}) |p| {
        if (node_include_opt) |explicit| {
            if (std.mem.eql(u8, p, explicit)) continue;
        }
        if (probeIncludePath(b, p, "cache")) |found| {
            parser_addon_module.addIncludePath(.{ .cwd_relative = found });
        }
    }
    addImports(parser_addon_module, &.{
        .{ .name = "ast", .module = ast_mod },
        .{ .name = "parser", .module = parser_mod },
        .{ .name = "diagnostics", .module = diagnostics_mod },
    });
    const parser_addon = b.addLibrary(.{
        .name = "parser_addon",
        .root_module = parser_addon_module,
        .linkage = .dynamic,
    });
    if (target.result.os.tag == .windows) {
        const node_libs_root = b.option([]const u8, "parser_node_lib", "Root dir containing win-{x64,arm64,x86}/node.lib") orelse ".cache/node/libs";
        const win_arch_dir = windowsLibsArchDir(target.result.cpu.arch);
        const win_lib_path = if (std.mem.endsWith(u8, node_libs_root, win_arch_dir)) node_libs_root else b.pathJoin(&.{ node_libs_root, win_arch_dir });
        parser_addon_module.addLibraryPath(.{ .cwd_relative = win_lib_path });
        parser_addon_module.linkSystemLibrary("node", .{});
    }
    if (target.result.os.tag == .macos) {
        parser_addon.linker_allow_shlib_undefined = true;
    }
    const install_parser = b.addInstallFile(parser_addon.getEmittedBin(), "parser.node");
    b.getInstallStep().dependOn(&install_parser.step);

    // Shared module graph used by tests and conformance.
    const common_imports: []const ModuleImport = &.{
        .{ .name = "token", .module = token_mod },
        .{ .name = "diagnostics", .module = diagnostics_mod },
        .{ .name = "lexer", .module = lexer_mod },
        .{ .name = "ast", .module = ast_mod },
        .{ .name = "parser", .module = parser_mod },
        .{ .name = "resolver", .module = resolver_mod },
        .{ .name = "transform", .module = transform_mod },
        .{ .name = "codegen", .module = codegen_mod },
        .{ .name = "core", .module = core_mod },
        .{ .name = "json5", .module = json5_mod },
    };
    const test_module = loadModule(b, "tests/mod.zig", target, optimize);
    test_module.link_libc = true;
    addImports(test_module, common_imports);

    const tests = b.addTest(.{ .root_module = test_module });
    const run_tests = b.addRunArtifact(tests);
    const test_step = b.step("test", "Run unit and integration tests");
    test_step.dependOn(&run_tests.step);

    const conformance_module = loadModule(b, "tests/conformance/runner.zig", target, optimize);
    conformance_module.link_libc = true;
    addImports(conformance_module, common_imports);

    const conformance_exe = b.addExecutable(.{
        .name = "conformance",
        .root_module = conformance_module,
    });
    const run_conformance = b.addRunArtifact(conformance_exe);
    if (b.args) |args| run_conformance.addArgs(args);
    const conformance_step = b.step("conformance", "Run conformance tests from .cache");
    conformance_step.dependOn(&run_conformance.step);
}
