# Changelog

All notable changes to this project will be documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [0.1.0] — 2026-09-26

First release under the `@vsonic` scope (renamed from `@vsonic/transform ≤ 0.0.4`,
which is deprecated on npm — same API, new name).

### Added

- Async N-API: `transform()` now compiles on a libuv worker thread via
  `napi_async_work`; the Node.js event loop never blocks, even for huge files.
- `inlineSourceMap` option (and tsconfig `inlineSourceMap`): embeds the map as a
  `data:application/json;base64` URL comment, `map` becomes `null` (tsc semantics).
- `compact` option (whitespace-only compaction); `minify` kept as deprecated alias.
- `sourcemap` aliases `sourceMap`/`sourceMaps` (swc-compatible).
- `jsc.transform.react.runtime: 'classic' | 'automatic'`, `pragma`, `pragmaFrag`,
  `importSource` (swc-compatible; previously only settable via tsconfig).
- Corpus fuzz harness: `zig build fuzz` / `zig build fuzz-corpus -- <dir>` runs the
  full pipeline over thousands of fixtures under DebugAllocator leak detection.
- Benchmark harness `bench/` vs @swc/core, oxc-transform, esbuild, typescript with
  methodology, results and regression check (`bench/compare.mjs`).
- `scripts/smoke.mjs`: 32 end-to-end checks (binding + loader, both APIs, errors,
  event-loop responsiveness); also the basis of the post-publish CI smoke job.
- READMEs, CHANGELOG, CONTRIBUTING, SECURITY.md.

### Changed

- **BREAKING**: package scope `@vsonic/*` → `@vsonic/*`; CLI package `vsonic` →
  `bigorna`, binary `vsonic` → `bigorna`, config file `vsonic.config.js` →
  `bigorna.config.js` (old `VsonicConfig` type kept as deprecated alias).
- **BREAKING**: removed `transformSync` — `transform()` is async-only.
- All packages versioned together at `0.1.0` (lib, CLI, 12 platform packages).
- `Config.minify` (Zig) renamed to `Config.compact` to reflect reality.
- Publish workflow fixed (correct scope, smoke job, manual dispatch).

### Fixed

- `inline_source_map` was parsed but never implemented — now emits the data URL.
- CLI `--version` no longer hardcoded; read from package.json.
- Publish workflow referenced a wrong scope and would have published broken names.
