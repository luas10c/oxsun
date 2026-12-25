# @dyndot/transform

Ultra-fast TypeScript, TSX, JavaScript & JSX compiler and parser written in **Zig** with native Node.js (N-API) bindings.

- **ESM-only, ES2020+ output** — built for modern toolchains with zero legacy CommonJS overhead.
- **Single-pass fast path** — span-copying type-stripping and direct JSX/TSX lowering (`_jsx` / `_jsxs` / `_Fragment`) for maximum throughput.
- **Native multi-threaded async API** — scales cleanly across CPU cores with `Promise.all(...)`.
- **Up to 3.5× faster than `oxc-transform`**, **up to 6.0× faster than `oxc-parser`**, and **up to 46× faster than `@swc/core`**.

---

## Packages

| Package | Description |
| --- | --- |
| `@dyndot/transform` | Native TS/TSX/JS/JSX transformer (`transform`, `transformSync`) |
| `@dyndot/parser` | Native TS/TSX/JS/JSX parser (`parse`, `parseSync`) |
| `@dyndot/cli` | CLI tool (`dyndot <input>`) |

Prebuilt native binaries are distributed per platform (`linux-x64-gnu`, `linux-x64-musl`, `linux-arm64-gnu`, `linux-arm64-musl`, `linux-arm-gnueabihf`, `linux-ppc64-gnu`, `linux-s390x-gnu`, `darwin-x64`, `darwin-arm64`, `win32-x64-msvc`, `win32-arm64-msvc`, `win32-ia32-msvc`).

---

## Quick Start

### Transform

```js
import { transform, transformSync } from '@dyndot/transform'

// Sync
const result = transformSync('index.tsx', source, {
  sourcemap: false,
  jsc: {
    target: 'es2022',
    parser: {
      syntax: 'typescript',
      tsx: true,
    },
    transform: {
      react: { runtime: 'automatic' },
    },
  },
})

console.log(result.code)

// Async (runs on native worker threads)
const asyncResult = await transform('index.tsx', source, {
  jsc: {
    target: 'es2022',
    parser: { syntax: 'typescript', tsx: true },
    transform: { react: { runtime: 'automatic' } },
  },
})
```

### Parser

```js
import { parse, parseSync } from '@dyndot/parser'

const res = parseSync('index.ts', source, {
  typescript: true,
  jsx: false,
  sourceType: 'module',
  ast: false,
})

console.log(res.ok, res.errors)

const asyncRes = await parse('index.ts', source, {
  typescript: true,
  sourceType: 'module',
})
```

---

## Benchmarks

Reproducible benchmarks running against fixed fixture files in `benchmarks/{small,medium,large,xlarge}/index.{ts,tsx,js,jsx}`.

- **Date:** 2026-12-25
- **CPU:** 11th Gen Intel(R) Core(TM) i7-1165G7 @ 2.80GHz (8 cores)
- **Node.js:** v26.15.1
- **Targets:** ES2022, automatic JSX runtime, no sourcemaps, ESM
- **Competitors:** `oxc-transform@0.164.0`, `oxc-parser@0.164.0`, `@swc/core@1.16.32`

### Summary (`@dyndot` Speedup)

| Suite | Mode | Wins vs `oxc` | Avg vs `oxc` | Range vs `oxc` | Avg vs `swc` | Range vs `swc` |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Transform — Single File | `sync` | **16/16** | **2.38×** | 1.60×–3.52× | **10.82×** | 6.74×–18.91× |
| Transform — Batch | `async` | **15/16** | **1.97×** | 0.79×–3.48× | **8.82×** | 2.64×–26.15× |
| Parser — Single File (`ast: false`) | `sync` | **16/16** | **2.39×** | 1.60×–4.55× | **15.41×** | 10.00×–28.57× |
| Parser — Batch (`ast: false`) | `async` | **16/16** | **3.72×** | 1.38×–5.99× | **30.15×** | 17.08×–46.56× |

### Fixture Sizes

| Profile | `.ts` | `.tsx` | `.js` | `.jsx` |
| --- | ---: | ---: | ---: | ---: |
| `small` | 1.0 KB | 0.8 KB | 0.8 KB | 0.6 KB |
| `medium` | 15.4 KB | 15.8 KB | 14.2 KB | 15.3 KB |
| `large` | 155.5 KB | 158.1 KB | 142.2 KB | 156.0 KB |
| `xlarge` | 1022.0 KB | 1.01 MB | 933.5 KB | 1.01 MB |

### Transform — Single File

| Profile | Files | Total Size | `@dyndot` (sync) | `@dyndot` (async) | `oxc` (sync) | `oxc` (async) | `swc` (sync) | `swc` (async) | vs `oxc` (sync) | vs `swc` (sync) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `ts/small` | 1 | 1.0 KB | **0.01 ms (89 MB/s)** | 0.02 ms (51 MB/s) | 0.02 ms (40 MB/s) | 0.03 ms (29 MB/s) | 0.12 ms (9 MB/s) | 0.14 ms (7 MB/s) | **2.20×** | **10.38×** |
| `ts/medium` | 1 | 15.4 KB | **0.10 ms (145 MB/s)** | 0.12 ms (127 MB/s) | 0.19 ms (78 MB/s) | 0.20 ms (74 MB/s) | 0.70 ms (21 MB/s) | 0.89 ms (17 MB/s) | **1.86×** | **6.76×** |
| `ts/large` | 1 | 155.5 KB | **1.00 ms (151 MB/s)** | 1.10 ms (138 MB/s) | 1.61 ms (94 MB/s) | 2.11 ms (72 MB/s) | 6.76 ms (22 MB/s) | 7.59 ms (20 MB/s) | **1.60×** | **6.74×** |
| `ts/xlarge` | 1 | 1022.0 KB | **6.90 ms (145 MB/s)** | 7.42 ms (134 MB/s) | 14.27 ms (70 MB/s) | 15.68 ms (64 MB/s) | 75.01 ms (13 MB/s) | 72.50 ms (14 MB/s) | **2.07×** | **10.88×** |
| `tsx/small` | 1 | 0.8 KB | **0.01 ms (75 MB/s)** | 0.02 ms (40 MB/s) | 0.02 ms (34 MB/s) | 0.04 ms (22 MB/s) | 0.11 ms (7 MB/s) | 0.15 ms (5 MB/s) | **2.21×** | **10.74×** |
| `tsx/medium` | 1 | 15.8 KB | **0.11 ms (142 MB/s)** | 0.12 ms (128 MB/s) | 0.20 ms (77 MB/s) | 0.22 ms (69 MB/s) | 0.91 ms (17 MB/s) | 1.12 ms (14 MB/s) | **1.84×** | **8.41×** |
| `tsx/large` | 1 | 158.1 KB | **1.07 ms (144 MB/s)** | 1.13 ms (137 MB/s) | 3.73 ms (41 MB/s) | 2.40 ms (64 MB/s) | 10.67 ms (14 MB/s) | 10.53 ms (15 MB/s) | **3.50×** | **9.99×** |
| `tsx/xlarge` | 1 | 1.01 MB | **7.20 ms (140 MB/s)** | 7.65 ms (131 MB/s) | 19.86 ms (51 MB/s) | 32.73 ms (31 MB/s) | 108.91 ms (9 MB/s) | 112.78 ms (9 MB/s) | **2.76×** | **15.12×** |
| `js/small` | 1 | 0.8 KB | **0.01 ms (99 MB/s)** | 0.02 ms (40 MB/s) | 0.02 ms (38 MB/s) | 0.04 ms (18 MB/s) | 0.09 ms (8 MB/s) | 0.12 ms (7 MB/s) | **2.60×** | **11.79×** |
| `js/medium` | 1 | 14.2 KB | **0.08 ms (170 MB/s)** | 0.09 ms (151 MB/s) | 0.29 ms (48 MB/s) | 0.21 ms (66 MB/s) | 0.69 ms (20 MB/s) | 0.88 ms (16 MB/s) | **3.52×** | **8.48×** |
| `js/large` | 1 | 142.2 KB | 0.90 ms (154 MB/s) | **0.90 ms (155 MB/s)** | 1.89 ms (73 MB/s) | 2.11 ms (66 MB/s) | 8.26 ms (17 MB/s) | 8.13 ms (17 MB/s) | **2.10×** | **9.17×** |
| `js/xlarge` | 1 | 933.5 KB | **5.43 ms (168 MB/s)** | 5.63 ms (162 MB/s) | 16.59 ms (55 MB/s) | 16.49 ms (55 MB/s) | 85.61 ms (11 MB/s) | 87.97 ms (10 MB/s) | **3.06×** | **15.77×** |
| `jsx/small` | 1 | 0.6 KB | **0.01 ms (63 MB/s)** | 0.02 ms (24 MB/s) | 0.02 ms (29 MB/s) | 0.04 ms (13 MB/s) | 0.09 ms (6 MB/s) | 0.14 ms (4 MB/s) | **2.15×** | **9.96×** |
| `jsx/medium` | 1 | 15.3 KB | **0.11 ms (136 MB/s)** | 0.23 ms (65 MB/s) | 0.21 ms (70 MB/s) | 0.47 ms (32 MB/s) | 1.02 ms (15 MB/s) | 1.27 ms (12 MB/s) | **1.95×** | **9.30×** |
| `jsx/large` | 1 | 156.0 KB | **1.14 ms (134 MB/s)** | 1.54 ms (99 MB/s) | 2.16 ms (70 MB/s) | 3.28 ms (46 MB/s) | 12.19 ms (13 MB/s) | 11.68 ms (13 MB/s) | **1.90×** | **10.69×** |
| `jsx/xlarge` | 1 | 1.01 MB | **7.46 ms (135 MB/s)** | 7.79 ms (129 MB/s) | 20.92 ms (48 MB/s) | 20.08 ms (50 MB/s) | 141.06 ms (7 MB/s) | 136.85 ms (7 MB/s) | **2.80×** | **18.91×** |

### Transform — Batch

| Profile | Files | Total Size | `@dyndot` (sync) | `@dyndot` (async) | `oxc` (sync) | `oxc` (async) | `swc` (sync) | `swc` (async) | vs `oxc` (async) | vs `swc` (async) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `ts/small` | 200 | 204.7 KB | 2.24 ms (89 MB/s) | **1.29 ms (155 MB/s)** | 5.23 ms (38 MB/s) | 1.72 ms (116 MB/s) | 21.80 ms (9 MB/s) | 7.92 ms (25 MB/s) | **1.33×** | **6.13×** |
| `ts/medium` | 50 | 770.7 KB | 8.39 ms (90 MB/s) | **2.30 ms (327 MB/s)** | 10.16 ms (74 MB/s) | 3.15 ms (239 MB/s) | 34.86 ms (22 MB/s) | 13.64 ms (55 MB/s) | **1.37×** | **5.92×** |
| `ts/large` | 10 | 1.52 MB | 10.35 ms (147 MB/s) | **4.92 ms (309 MB/s)** | 16.09 ms (94 MB/s) | 7.67 ms (198 MB/s) | 74.53 ms (20 MB/s) | 31.17 ms (49 MB/s) | **1.56×** | **6.34×** |
| `ts/xlarge` | 4 | 3.99 MB | 28.23 ms (141 MB/s) | **13.72 ms (291 MB/s)** | 59.47 ms (67 MB/s) | 31.92 ms (125 MB/s) | 266.32 ms (15 MB/s) | 99.34 ms (40 MB/s) | **2.33×** | **7.24×** |
| `tsx/small` | 200 | 157.0 KB | 2.25 ms (68 MB/s) | **2.05 ms (75 MB/s)** | 4.69 ms (33 MB/s) | 2.22 ms (69 MB/s) | 20.11 ms (8 MB/s) | 5.40 ms (28 MB/s) | **1.08×** | **2.64×** |
| `tsx/medium` | 50 | 787.5 KB | 5.23 ms (147 MB/s) | **1.55 ms (496 MB/s)** | 9.90 ms (78 MB/s) | 2.77 ms (278 MB/s) | 43.21 ms (18 MB/s) | 14.62 ms (53 MB/s) | **1.78×** | **9.43×** |
| `tsx/large` | 10 | 1.54 MB | 10.82 ms (143 MB/s) | **4.31 ms (358 MB/s)** | 18.89 ms (82 MB/s) | 7.14 ms (216 MB/s) | 86.25 ms (18 MB/s) | 35.60 ms (43 MB/s) | **1.66×** | **8.25×** |
| `tsx/xlarge` | 4 | 4.02 MB | 27.99 ms (144 MB/s) | **14.86 ms (271 MB/s)** | 67.82 ms (59 MB/s) | 26.98 ms (149 MB/s) | 395.37 ms (10 MB/s) | 140.79 ms (29 MB/s) | **1.82×** | **9.47×** |
| `js/small` | 200 | 157.2 KB | **1.46 ms (105 MB/s)** | 1.47 ms (105 MB/s) | 3.78 ms (41 MB/s) | 1.56 ms (98 MB/s) | 14.69 ms (10 MB/s) | 4.74 ms (32 MB/s) | **1.07×** | **3.23×** |
| `js/medium` | 50 | 709.1 KB | 4.37 ms (158 MB/s) | **1.57 ms (441 MB/s)** | 8.95 ms (77 MB/s) | 3.22 ms (215 MB/s) | 32.97 ms (21 MB/s) | 9.95 ms (70 MB/s) | **2.05×** | **6.34×** |
| `js/large` | 10 | 1.39 MB | 8.75 ms (159 MB/s) | **2.70 ms (514 MB/s)** | 15.61 ms (89 MB/s) | 7.06 ms (197 MB/s) | 66.89 ms (21 MB/s) | 26.22 ms (53 MB/s) | **2.61×** | **9.70×** |
| `js/xlarge` | 4 | 3.65 MB | 20.06 ms (182 MB/s) | **6.33 ms (576 MB/s)** | 56.38 ms (65 MB/s) | 22.04 ms (165 MB/s) | 318.00 ms (11 MB/s) | 111.92 ms (33 MB/s) | **3.48×** | **17.69×** |
| `jsx/small` | 200 | 121.9 KB | 1.96 ms (61 MB/s) | 1.92 ms (62 MB/s) | 4.08 ms (29 MB/s) | **1.51 ms (79 MB/s)** | 15.63 ms (8 MB/s) | 5.54 ms (21 MB/s) | 0.79× | **2.89×** |
| `jsx/medium` | 50 | 763.6 KB | 5.74 ms (130 MB/s) | **2.20 ms (339 MB/s)** | 10.94 ms (68 MB/s) | 3.99 ms (187 MB/s) | 44.48 ms (17 MB/s) | 16.90 ms (44 MB/s) | **1.82×** | **7.69×** |
| `jsx/large` | 10 | 1.52 MB | 10.66 ms (143 MB/s) | **3.24 ms (471 MB/s)** | 20.52 ms (74 MB/s) | 10.75 ms (142 MB/s) | 103.51 ms (15 MB/s) | 39.01 ms (39 MB/s) | **3.32×** | **12.05×** |
| `jsx/xlarge` | 4 | 4.02 MB | 27.34 ms (147 MB/s) | **8.80 ms (457 MB/s)** | 75.74 ms (53 MB/s) | 30.28 ms (133 MB/s) | 528.79 ms (8 MB/s) | 230.20 ms (17 MB/s) | **3.44×** | **26.15×** |

### Parser — Single File (`ast: false`)

| Profile | Files | Total Size | `@dyndot` (sync) | `@dyndot` (async) | `oxc` (sync) | `oxc` (async) | `swc` (sync) | `swc` (async) | vs `oxc` (sync) | vs `swc` (sync) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `ts/small` | 1 | 1.0 KB | **0.02 ms (60 MB/s)** | 0.03 ms (33 MB/s) | 0.03 ms (29 MB/s) | 0.07 ms (14 MB/s) | 0.47 ms (2 MB/s) | 0.39 ms (3 MB/s) | **2.06×** | **28.57×** |
| `ts/medium` | 1 | 15.4 KB | **0.21 ms (73 MB/s)** | 0.40 ms (38 MB/s) | 0.42 ms (36 MB/s) | 0.79 ms (19 MB/s) | 3.25 ms (5 MB/s) | 3.94 ms (4 MB/s) | **2.06×** | **15.83×** |
| `ts/large` | 1 | 155.5 KB | **1.99 ms (76 MB/s)** | 3.29 ms (46 MB/s) | 7.81 ms (19 MB/s) | 7.23 ms (21 MB/s) | 32.65 ms (5 MB/s) | 29.92 ms (5 MB/s) | **3.93×** | **16.42×** |
| `ts/xlarge` | 1 | 1022.0 KB | **14.01 ms (71 MB/s)** | 14.71 ms (68 MB/s) | 42.15 ms (24 MB/s) | 44.72 ms (22 MB/s) | 232.38 ms (4 MB/s) | 237.03 ms (4 MB/s) | **3.01×** | **16.58×** |
| `tsx/small` | 1 | 0.8 KB | **0.02 ms (47 MB/s)** | 0.03 ms (24 MB/s) | 0.03 ms (24 MB/s) | 0.05 ms (16 MB/s) | 0.21 ms (4 MB/s) | 0.33 ms (2 MB/s) | **1.98×** | **12.82×** |
| `tsx/medium` | 1 | 15.8 KB | **0.23 ms (66 MB/s)** | 0.28 ms (55 MB/s) | 1.06 ms (15 MB/s) | 0.96 ms (16 MB/s) | 3.89 ms (4 MB/s) | 4.13 ms (4 MB/s) | **4.55×** | **16.71×** |
| `tsx/large` | 1 | 158.1 KB | **2.09 ms (74 MB/s)** | 2.25 ms (69 MB/s) | 6.27 ms (25 MB/s) | 9.71 ms (16 MB/s) | 37.94 ms (4 MB/s) | 35.38 ms (4 MB/s) | **3.00×** | **18.15×** |
| `tsx/xlarge` | 1 | 1.01 MB | **14.04 ms (72 MB/s)** | 15.92 ms (63 MB/s) | 40.55 ms (25 MB/s) | 43.57 ms (23 MB/s) | 256.75 ms (4 MB/s) | 261.02 ms (4 MB/s) | **2.89×** | **18.29×** |
| `js/small` | 1 | 0.8 KB | **0.02 ms (44 MB/s)** | 0.03 ms (25 MB/s) | 0.03 ms (28 MB/s) | 0.05 ms (16 MB/s) | 0.17 ms (4 MB/s) | 0.21 ms (4 MB/s) | **1.60×** | **10.00×** |
| `js/medium` | 1 | 14.2 KB | **0.23 ms (61 MB/s)** | 0.33 ms (42 MB/s) | 0.43 ms (33 MB/s) | 0.54 ms (26 MB/s) | 2.90 ms (5 MB/s) | 3.18 ms (4 MB/s) | **1.88×** | **12.83×** |
| `js/large` | 1 | 142.2 KB | **2.24 ms (62 MB/s)** | 2.45 ms (57 MB/s) | 4.31 ms (32 MB/s) | 4.78 ms (29 MB/s) | 27.75 ms (5 MB/s) | 27.49 ms (5 MB/s) | **1.93×** | **12.41×** |
| `js/xlarge` | 1 | 933.5 KB | **14.76 ms (62 MB/s)** | 15.48 ms (59 MB/s) | 31.77 ms (29 MB/s) | 33.03 ms (28 MB/s) | 188.91 ms (5 MB/s) | 191.29 ms (5 MB/s) | **2.15×** | **12.80×** |
| `jsx/small` | 1 | 0.6 KB | **0.01 ms (44 MB/s)** | 0.02 ms (24 MB/s) | 0.02 ms (26 MB/s) | 0.03 ms (17 MB/s) | 0.15 ms (4 MB/s) | 0.17 ms (3 MB/s) | **1.66×** | **10.65×** |
| `jsx/medium` | 1 | 15.3 KB | **0.22 ms (67 MB/s)** | 0.37 ms (40 MB/s) | 0.36 ms (42 MB/s) | 0.62 ms (24 MB/s) | 3.32 ms (4 MB/s) | 4.25 ms (4 MB/s) | **1.62×** | **15.01×** |
| `jsx/large` | 1 | 156.0 KB | **2.15 ms (71 MB/s)** | 2.55 ms (60 MB/s) | 4.35 ms (35 MB/s) | 5.31 ms (29 MB/s) | 33.20 ms (5 MB/s) | 33.88 ms (4 MB/s) | **2.02×** | **15.43×** |
| `jsx/xlarge` | 1 | 1.01 MB | **18.00 ms (56 MB/s)** | 18.12 ms (55 MB/s) | 34.27 ms (29 MB/s) | 36.92 ms (27 MB/s) | 254.37 ms (4 MB/s) | 262.00 ms (4 MB/s) | **1.90×** | **14.13×** |

### Parser — Batch (`ast: false`)

| Profile | Files | Total Size | `@dyndot` (sync) | `@dyndot` (async) | `oxc` (sync) | `oxc` (async) | `swc` (sync) | `swc` (async) | vs `oxc` (async) | vs `swc` (async) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `ts/small` | 200 | 204.7 KB | 3.76 ms (53 MB/s) | **1.52 ms (132 MB/s)** | 7.53 ms (27 MB/s) | 4.94 ms (40 MB/s) | 44.40 ms (5 MB/s) | 30.52 ms (7 MB/s) | **3.25×** | **20.09×** |
| `ts/medium` | 50 | 770.7 KB | 10.91 ms (69 MB/s) | **5.01 ms (150 MB/s)** | 27.79 ms (27 MB/s) | 17.66 ms (43 MB/s) | 145.54 ms (5 MB/s) | 100.63 ms (7 MB/s) | **3.53×** | **20.09×** |
| `ts/large` | 10 | 1.52 MB | 19.56 ms (78 MB/s) | **6.65 ms (228 MB/s)** | 48.96 ms (31 MB/s) | 34.56 ms (44 MB/s) | 276.48 ms (5 MB/s) | 209.51 ms (7 MB/s) | **5.20×** | **31.51×** |
| `ts/xlarge` | 4 | 3.99 MB | 51.34 ms (78 MB/s) | **17.62 ms (227 MB/s)** | 141.96 ms (28 MB/s) | 93.09 ms (43 MB/s) | 794.31 ms (5 MB/s) | 721.46 ms (6 MB/s) | **5.28×** | **40.94×** |
| `tsx/small` | 200 | 157.0 KB | 2.79 ms (55 MB/s) | **1.37 ms (112 MB/s)** | 5.59 ms (27 MB/s) | 3.56 ms (43 MB/s) | 34.42 ms (4 MB/s) | 23.37 ms (7 MB/s) | **2.60×** | **17.08×** |
| `tsx/medium` | 50 | 787.5 KB | 9.85 ms (78 MB/s) | **3.25 ms (237 MB/s)** | 26.19 ms (29 MB/s) | 14.32 ms (54 MB/s) | 156.63 ms (5 MB/s) | 112.61 ms (7 MB/s) | **4.41×** | **34.67×** |
| `tsx/large` | 10 | 1.54 MB | 18.68 ms (83 MB/s) | **5.98 ms (258 MB/s)** | 50.24 ms (31 MB/s) | 35.83 ms (43 MB/s) | 317.08 ms (5 MB/s) | 249.30 ms (6 MB/s) | **5.99×** | **41.68×** |
| `tsx/xlarge` | 4 | 4.02 MB | 48.48 ms (83 MB/s) | **17.24 ms (233 MB/s)** | 140.24 ms (29 MB/s) | 96.21 ms (42 MB/s) | 974.48 ms (4 MB/s) | 802.61 ms (5 MB/s) | **5.58×** | **46.56×** |
| `js/small` | 200 | 157.2 KB | 3.03 ms (51 MB/s) | **1.22 ms (126 MB/s)** | 4.73 ms (32 MB/s) | 3.35 ms (46 MB/s) | 29.93 ms (5 MB/s) | 29.76 ms (5 MB/s) | **2.76×** | **24.47×** |
| `js/medium` | 50 | 709.1 KB | 10.08 ms (69 MB/s) | **4.07 ms (170 MB/s)** | 18.89 ms (37 MB/s) | 12.49 ms (55 MB/s) | 126.46 ms (5 MB/s) | 97.56 ms (7 MB/s) | **3.07×** | **23.97×** |
| `js/large` | 10 | 1.39 MB | 20.49 ms (68 MB/s) | **8.65 ms (160 MB/s)** | 44.03 ms (32 MB/s) | 33.17 ms (42 MB/s) | 269.13 ms (5 MB/s) | 397.16 ms (3 MB/s) | **3.84×** | **45.91×** |
| `js/xlarge` | 4 | 3.65 MB | 125.24 ms (29 MB/s) | **58.66 ms (62 MB/s)** | 278.08 ms (13 MB/s) | 80.92 ms (45 MB/s) | 722.94 ms (5 MB/s) | 1168.22 ms (3 MB/s) | **1.38×** | **19.91×** |
| `jsx/small` | 200 | 121.9 KB | 2.26 ms (53 MB/s) | **0.81 ms (147 MB/s)** | 3.97 ms (30 MB/s) | 2.44 ms (49 MB/s) | 26.35 ms (5 MB/s) | 19.52 ms (6 MB/s) | **3.01×** | **24.11×** |
| `jsx/medium` | 50 | 763.6 KB | 10.15 ms (73 MB/s) | **3.38 ms (221 MB/s)** | 20.27 ms (37 MB/s) | 10.41 ms (72 MB/s) | 146.15 ms (5 MB/s) | 102.04 ms (7 MB/s) | **3.08×** | **30.18×** |
| `jsx/large` | 10 | 1.52 MB | 20.00 ms (76 MB/s) | **9.35 ms (163 MB/s)** | 42.92 ms (36 MB/s) | 26.68 ms (57 MB/s) | 312.09 ms (5 MB/s) | 240.98 ms (6 MB/s) | **2.85×** | **25.78×** |
| `jsx/xlarge` | 4 | 4.02 MB | 63.98 ms (63 MB/s) | **21.74 ms (185 MB/s)** | 125.34 ms (32 MB/s) | 80.24 ms (50 MB/s) | 987.37 ms (4 MB/s) | 771.53 ms (5 MB/s) | **3.69×** | **35.49×** |

### Real Corpus (500 TS/TSX files, 0.22 MB)

| Tool | Files | Median | Throughput | vs `oxc` | vs `swc` | Failed Files (total / 7 iters) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `transform:dyndot.sync` | 500 | 5.73 ms | 38.7 MB/s | **1.94×** | **5.69×** | 560 |
| `transform:dyndot.async` | 500 | 2.78 ms | 79.7 MB/s | **1.57×** | **3.37×** | 560 |
| `transform:oxc.sync` | 500 | 11.11 ms | 20.0 MB/s | - | - | 896 |
| `transform:oxc.async` | 500 | 4.37 ms | 50.7 MB/s | - | - | 896 |
| `transform:swc.sync` | 500 | 32.59 ms | 6.8 MB/s | - | - | 896 |
| `transform:swc.async` | 500 | 9.38 ms | 23.6 MB/s | - | - | 896 |
| `parse:dyndot.sync` | 500 | 5.07 ms | 43.7 MB/s | **1.90×** | **7.12×** | 539 |
| `parse:dyndot.async` | 500 | 3.65 ms | 60.7 MB/s | **2.10×** | **6.84×** | 539 |
| `parse:oxc.sync` | 500 | 9.66 ms | 23.0 MB/s | - | - | 777 |
| `parse:oxc.async` | 500 | 7.69 ms | 28.8 MB/s | - | - | 777 |
| `parse:swc.sync` | 500 | 36.11 ms | 6.1 MB/s | - | - | 896 |
| `parse:swc.async` | 500 | 24.98 ms | 8.9 MB/s | - | - | 896 |

---

## Running Benchmarks

```bash
cd benchmarks
npm install
npm run bench
```

This runs all suites against the fixed fixtures in `benchmarks/{small,medium,large,xlarge}/index.{ts,tsx,js,jsx}` and writes the updated Markdown tables to `benchmarks/results.md`.

---

## License

MIT
