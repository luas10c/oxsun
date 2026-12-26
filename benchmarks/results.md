## Benchmarks

Reproducible benchmarks running against fixed fixture files in `benchmarks/{small,medium,large,xlarge}/index.{ts,tsx,js,jsx}`.

- **Date:** 2026-12-26
- **CPU:** 11th Gen Intel(R) Core(TM) i7-1165G7 @ 2.80GHz (8 cores)
- **Node.js:** v26.15.1
- **Targets:** ES2022, automatic JSX runtime, no sourcemaps, ESM
- **Competitors:** `oxc-transform@0.164.0`, `oxc-parser@0.164.0`, `@swc/core@1.16.32`

### Fixture Sizes

| Profile | `.ts` | `.tsx` | `.js` | `.jsx` |
| --- | ---: | ---: | ---: | ---: |
| `small` | 1.0 KB | 0.8 KB | 0.8 KB | 0.6 KB |
| `medium` | 15.4 KB | 15.8 KB | 14.2 KB | 15.3 KB |
| `large` | 155.5 KB | 158.1 KB | 142.2 KB | 156.0 KB |
| `xlarge` | 1022.0 KB | 1.01 MB | 933.5 KB | 1.01 MB |

### Summary (`@oxsun` Speedup)

| Suite | Mode | Wins vs `oxc` | Avg vs `oxc` | Range vs `oxc` | Avg vs `swc` | Range vs `swc` |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Transform — Single File | `sync` | **16/16** | **2.28×** | 1.73×–3.14× | **10.86×** | 6.50×–20.50× |
| Transform — Batch | `async` | **15/16** | **2.10×** | 0.63×–4.07× | **8.38×** | 2.70×–18.35× |
| Parser — Single File (`ast: false`) | `sync` | **16/16** | **2.14×** | 1.40×–3.11× | **14.56×** | 10.22×–20.20× |
| Parser — Batch (`ast: false`) | `async` | **16/16** | **4.18×** | 2.18×–6.33× | **30.03×** | 15.01×–39.89× |

### Transform — Single File

| Profile | Files | Total Size | `@oxsun` (sync) | `@oxsun` (async) | `oxc` (sync) | `oxc` (async) | `swc` (sync) | `swc` (async) | vs `oxc` (sync) | vs `swc` (sync) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `ts/small` | 1 | 1.0 KB | **0.01 ms (106 MB/s)** | 0.02 ms (60 MB/s) | 0.02 ms (48 MB/s) | 0.03 ms (34 MB/s) | 0.10 ms (10 MB/s) | 0.10 ms (10 MB/s) | **2.20×** | **10.39×** |
| `ts/medium` | 1 | 15.4 KB | **0.09 ms (174 MB/s)** | 0.10 ms (156 MB/s) | 0.15 ms (100 MB/s) | 0.19 ms (80 MB/s) | 0.56 ms (27 MB/s) | 0.69 ms (22 MB/s) | **1.74×** | **6.50×** |
| `ts/large` | 1 | 155.5 KB | **0.82 ms (185 MB/s)** | 0.96 ms (158 MB/s) | 1.42 ms (107 MB/s) | 1.82 ms (84 MB/s) | 5.68 ms (27 MB/s) | 6.20 ms (24 MB/s) | **1.73×** | **6.94×** |
| `ts/xlarge` | 1 | 1022.0 KB | **5.20 ms (192 MB/s)** | 5.65 ms (177 MB/s) | 14.40 ms (69 MB/s) | 21.41 ms (47 MB/s) | 59.12 ms (17 MB/s) | 61.01 ms (16 MB/s) | **2.77×** | **11.37×** |
| `tsx/small` | 1 | 0.8 KB | **0.01 ms (85 MB/s)** | 0.02 ms (37 MB/s) | 0.02 ms (41 MB/s) | 0.04 ms (22 MB/s) | 0.10 ms (8 MB/s) | 0.13 ms (6 MB/s) | **2.06×** | **10.82×** |
| `tsx/medium` | 1 | 15.8 KB | **0.09 ms (176 MB/s)** | 0.10 ms (156 MB/s) | 0.17 ms (93 MB/s) | 0.24 ms (64 MB/s) | 0.72 ms (22 MB/s) | 0.93 ms (17 MB/s) | **1.90×** | **8.20×** |
| `tsx/large` | 1 | 158.1 KB | **0.84 ms (185 MB/s)** | 0.99 ms (155 MB/s) | 1.67 ms (93 MB/s) | 2.29 ms (67 MB/s) | 8.24 ms (19 MB/s) | 9.12 ms (17 MB/s) | **1.99×** | **9.85×** |
| `tsx/xlarge` | 1 | 1.01 MB | **5.57 ms (181 MB/s)** | 6.42 ms (157 MB/s) | 16.93 ms (59 MB/s) | 18.50 ms (54 MB/s) | 94.15 ms (11 MB/s) | 93.91 ms (11 MB/s) | **3.04×** | **16.91×** |
| `js/small` | 1 | 0.8 KB | **0.01 ms (99 MB/s)** | 0.02 ms (47 MB/s) | 0.02 ms (40 MB/s) | 0.03 ms (24 MB/s) | 0.07 ms (11 MB/s) | 0.11 ms (7 MB/s) | **2.48×** | **8.93×** |
| `js/medium` | 1 | 14.2 KB | **0.07 ms (198 MB/s)** | 0.09 ms (160 MB/s) | 0.16 ms (88 MB/s) | 0.19 ms (73 MB/s) | 0.56 ms (25 MB/s) | 0.79 ms (18 MB/s) | **2.26×** | **8.07×** |
| `js/large` | 1 | 142.2 KB | **0.70 ms (197 MB/s)** | 0.78 ms (179 MB/s) | 1.47 ms (95 MB/s) | 1.78 ms (78 MB/s) | 6.78 ms (20 MB/s) | 6.75 ms (21 MB/s) | **2.08×** | **9.62×** |
| `js/xlarge` | 1 | 933.5 KB | **4.58 ms (199 MB/s)** | 5.13 ms (178 MB/s) | 13.92 ms (65 MB/s) | 14.24 ms (64 MB/s) | 75.00 ms (12 MB/s) | 74.82 ms (12 MB/s) | **3.04×** | **16.39×** |
| `jsx/small` | 1 | 0.6 KB | **0.01 ms (76 MB/s)** | 0.01 ms (40 MB/s) | 0.02 ms (37 MB/s) | 0.03 ms (22 MB/s) | 0.08 ms (8 MB/s) | 0.10 ms (6 MB/s) | **2.03×** | **9.58×** |
| `jsx/medium` | 1 | 15.3 KB | **0.09 ms (168 MB/s)** | 0.10 ms (156 MB/s) | 0.17 ms (86 MB/s) | 0.23 ms (66 MB/s) | 0.77 ms (19 MB/s) | 1.03 ms (15 MB/s) | **1.95×** | **8.69×** |
| `jsx/large` | 1 | 156.0 KB | **0.86 ms (178 MB/s)** | 0.96 ms (158 MB/s) | 1.71 ms (89 MB/s) | 2.37 ms (64 MB/s) | 9.41 ms (16 MB/s) | 9.50 ms (16 MB/s) | **2.01×** | **11.01×** |
| `jsx/xlarge` | 1 | 1.01 MB | **5.85 ms (172 MB/s)** | 6.05 ms (166 MB/s) | 18.35 ms (55 MB/s) | 22.74 ms (44 MB/s) | 119.96 ms (8 MB/s) | 119.29 ms (8 MB/s) | **3.14×** | **20.50×** |

### Transform — Batch

| Profile | Files | Total Size | `@oxsun` (sync) | `@oxsun` (async) | `oxc` (sync) | `oxc` (async) | `swc` (sync) | `swc` (async) | vs `oxc` (async) | vs `swc` (async) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `ts/small` | 200 | 204.7 KB | 1.65 ms (121 MB/s) | **1.09 ms (184 MB/s)** | 3.93 ms (51 MB/s) | 1.13 ms (176 MB/s) | 19.01 ms (11 MB/s) | 5.71 ms (35 MB/s) | **1.04×** | **5.25×** |
| `ts/medium` | 50 | 770.7 KB | 4.87 ms (154 MB/s) | **1.37 ms (551 MB/s)** | 7.45 ms (101 MB/s) | 2.62 ms (287 MB/s) | 32.06 ms (23 MB/s) | 9.16 ms (82 MB/s) | **1.92×** | **6.71×** |
| `ts/large` | 10 | 1.52 MB | 8.53 ms (178 MB/s) | **2.78 ms (547 MB/s)** | 14.33 ms (106 MB/s) | 8.38 ms (181 MB/s) | 61.32 ms (25 MB/s) | 24.74 ms (61 MB/s) | **3.02×** | **8.91×** |
| `ts/xlarge` | 4 | 3.99 MB | 22.23 ms (180 MB/s) | **11.96 ms (334 MB/s)** | 52.39 ms (76 MB/s) | 30.45 ms (131 MB/s) | 247.33 ms (16 MB/s) | 94.22 ms (42 MB/s) | **2.55×** | **7.88×** |
| `tsx/small` | 200 | 157.0 KB | 1.91 ms (80 MB/s) | 1.79 ms (86 MB/s) | 4.10 ms (37 MB/s) | **1.13 ms (135 MB/s)** | 18.39 ms (8 MB/s) | 5.95 ms (26 MB/s) | 0.63× | **3.32×** |
| `tsx/medium` | 50 | 787.5 KB | 5.15 ms (149 MB/s) | **1.64 ms (470 MB/s)** | 9.58 ms (80 MB/s) | 2.71 ms (284 MB/s) | 38.76 ms (20 MB/s) | 11.66 ms (66 MB/s) | **1.65×** | **7.12×** |
| `tsx/large` | 10 | 1.54 MB | 9.87 ms (156 MB/s) | **3.61 ms (427 MB/s)** | 18.21 ms (85 MB/s) | 6.59 ms (234 MB/s) | 83.75 ms (18 MB/s) | 33.20 ms (46 MB/s) | **1.82×** | **9.19×** |
| `tsx/xlarge` | 4 | 4.02 MB | 25.62 ms (157 MB/s) | **8.06 ms (500 MB/s)** | 65.08 ms (62 MB/s) | 31.87 ms (126 MB/s) | 373.28 ms (11 MB/s) | 135.15 ms (30 MB/s) | **3.96×** | **16.78×** |
| `js/small` | 200 | 157.2 KB | 1.68 ms (91 MB/s) | **1.54 ms (100 MB/s)** | 4.03 ms (38 MB/s) | 1.68 ms (91 MB/s) | 14.64 ms (10 MB/s) | 4.21 ms (36 MB/s) | **1.09×** | **2.73×** |
| `js/medium` | 50 | 709.1 KB | 4.50 ms (154 MB/s) | **1.27 ms (544 MB/s)** | 9.12 ms (76 MB/s) | 2.66 ms (260 MB/s) | 31.52 ms (22 MB/s) | 9.21 ms (75 MB/s) | **2.09×** | **7.23×** |
| `js/large` | 10 | 1.39 MB | 8.15 ms (170 MB/s) | **2.42 ms (574 MB/s)** | 16.21 ms (86 MB/s) | 5.46 ms (254 MB/s) | 65.39 ms (21 MB/s) | 25.00 ms (56 MB/s) | **2.26×** | **10.34×** |
| `js/xlarge` | 4 | 3.65 MB | 19.07 ms (191 MB/s) | **10.75 ms (339 MB/s)** | 53.45 ms (68 MB/s) | 23.96 ms (152 MB/s) | 306.70 ms (12 MB/s) | 110.77 ms (33 MB/s) | **2.23×** | **10.30×** |
| `jsx/small` | 200 | 121.9 KB | **1.75 ms (68 MB/s)** | 1.80 ms (66 MB/s) | 3.93 ms (30 MB/s) | 2.21 ms (54 MB/s) | 15.10 ms (8 MB/s) | 4.85 ms (25 MB/s) | **1.23×** | **2.70×** |
| `jsx/medium` | 50 | 763.6 KB | 5.12 ms (146 MB/s) | **1.53 ms (486 MB/s)** | 10.22 ms (73 MB/s) | 3.40 ms (219 MB/s) | 40.77 ms (18 MB/s) | 12.30 ms (61 MB/s) | **2.22×** | **8.02×** |
| `jsx/large` | 10 | 1.52 MB | 9.92 ms (154 MB/s) | **4.19 ms (364 MB/s)** | 19.83 ms (77 MB/s) | 7.94 ms (192 MB/s) | 97.74 ms (16 MB/s) | 38.71 ms (39 MB/s) | **1.90×** | **9.24×** |
| `jsx/xlarge` | 4 | 4.02 MB | 26.30 ms (153 MB/s) | **8.91 ms (451 MB/s)** | 73.93 ms (54 MB/s) | 36.24 ms (111 MB/s) | 482.03 ms (8 MB/s) | 163.51 ms (25 MB/s) | **4.07×** | **18.35×** |

### Parser — Single File (`ast: false`)

| Profile | Files | Total Size | `@oxsun` (sync) | `@oxsun` (async) | `oxc` (sync) | `oxc` (async) | `swc` (sync) | `swc` (async) | vs `oxc` (sync) | vs `swc` (sync) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `ts/small` | 1 | 1.0 KB | **0.02 ms (63 MB/s)** | 0.03 ms (29 MB/s) | 0.04 ms (28 MB/s) | 0.08 ms (13 MB/s) | 0.20 ms (5 MB/s) | 0.27 ms (4 MB/s) | **2.24×** | **12.38×** |
| `ts/medium` | 1 | 15.4 KB | **0.18 ms (83 MB/s)** | 0.28 ms (53 MB/s) | 0.37 ms (40 MB/s) | 0.78 ms (19 MB/s) | 3.04 ms (5 MB/s) | 3.04 ms (5 MB/s) | **2.05×** | **16.69×** |
| `ts/large` | 1 | 155.5 KB | 1.93 ms (79 MB/s) | **1.93 ms (79 MB/s)** | 5.21 ms (29 MB/s) | 5.46 ms (28 MB/s) | 29.79 ms (5 MB/s) | 27.28 ms (6 MB/s) | **2.70×** | **15.44×** |
| `ts/xlarge` | 1 | 1022.0 KB | **12.03 ms (83 MB/s)** | 12.20 ms (82 MB/s) | 37.39 ms (27 MB/s) | 59.35 ms (17 MB/s) | 200.44 ms (5 MB/s) | 191.87 ms (5 MB/s) | **3.11×** | **16.66×** |
| `tsx/small` | 1 | 0.8 KB | **0.01 ms (54 MB/s)** | 0.02 ms (31 MB/s) | 0.03 ms (28 MB/s) | 0.04 ms (20 MB/s) | 0.16 ms (5 MB/s) | 0.18 ms (4 MB/s) | **1.96×** | **11.18×** |
| `tsx/medium` | 1 | 15.8 KB | **0.18 ms (88 MB/s)** | 0.21 ms (74 MB/s) | 0.37 ms (41 MB/s) | 0.57 ms (27 MB/s) | 3.16 ms (5 MB/s) | 3.26 ms (5 MB/s) | **2.12×** | **18.01×** |
| `tsx/large` | 1 | 158.1 KB | **1.86 ms (83 MB/s)** | 2.29 ms (67 MB/s) | 4.97 ms (31 MB/s) | 5.63 ms (27 MB/s) | 28.89 ms (5 MB/s) | 27.82 ms (6 MB/s) | **2.68×** | **15.56×** |
| `tsx/xlarge` | 1 | 1.01 MB | **12.28 ms (82 MB/s)** | 12.88 ms (78 MB/s) | 37.22 ms (27 MB/s) | 37.06 ms (27 MB/s) | 248.01 ms (4 MB/s) | 248.04 ms (4 MB/s) | **3.03×** | **20.20×** |
| `js/small` | 1 | 0.8 KB | **0.01 ms (53 MB/s)** | 0.02 ms (33 MB/s) | 0.02 ms (31 MB/s) | 0.04 ms (20 MB/s) | 0.15 ms (5 MB/s) | 0.19 ms (4 MB/s) | **1.70×** | **10.22×** |
| `js/medium` | 1 | 14.2 KB | **0.18 ms (75 MB/s)** | 0.24 ms (58 MB/s) | 0.26 ms (54 MB/s) | 0.40 ms (34 MB/s) | 2.31 ms (6 MB/s) | 2.51 ms (6 MB/s) | **1.40×** | **12.53×** |
| `js/large` | 1 | 142.2 KB | **1.84 ms (75 MB/s)** | 2.08 ms (67 MB/s) | 3.37 ms (41 MB/s) | 3.86 ms (36 MB/s) | 23.98 ms (6 MB/s) | 22.31 ms (6 MB/s) | **1.83×** | **13.02×** |
| `js/xlarge` | 1 | 933.5 KB | 12.64 ms (72 MB/s) | **11.98 ms (76 MB/s)** | 26.56 ms (34 MB/s) | 25.84 ms (35 MB/s) | 163.47 ms (6 MB/s) | 158.53 ms (6 MB/s) | **2.10×** | **12.93×** |
| `jsx/small` | 1 | 0.6 KB | **0.01 ms (50 MB/s)** | 0.02 ms (30 MB/s) | 0.02 ms (30 MB/s) | 0.03 ms (20 MB/s) | 0.12 ms (5 MB/s) | 0.15 ms (4 MB/s) | **1.70×** | **10.40×** |
| `jsx/medium` | 1 | 15.3 KB | **0.18 ms (85 MB/s)** | 0.20 ms (74 MB/s) | 0.30 ms (50 MB/s) | 0.38 ms (39 MB/s) | 2.94 ms (5 MB/s) | 3.02 ms (5 MB/s) | **1.69×** | **16.73×** |
| `jsx/large` | 1 | 156.0 KB | **1.92 ms (79 MB/s)** | 2.36 ms (65 MB/s) | 3.57 ms (43 MB/s) | 4.46 ms (34 MB/s) | 31.17 ms (5 MB/s) | 29.01 ms (5 MB/s) | **1.86×** | **16.23×** |
| `jsx/xlarge` | 1 | 1.01 MB | 15.88 ms (63 MB/s) | **15.05 ms (67 MB/s)** | 32.01 ms (31 MB/s) | 30.64 ms (33 MB/s) | 235.70 ms (4 MB/s) | 236.12 ms (4 MB/s) | **2.02×** | **14.84×** |

### Parser — Batch (`ast: false`)

| Profile | Files | Total Size | `@oxsun` (sync) | `@oxsun` (async) | `oxc` (sync) | `oxc` (async) | `swc` (sync) | `swc` (async) | vs `oxc` (async) | vs `swc` (async) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `ts/small` | 200 | 204.7 KB | 3.56 ms (56 MB/s) | **1.46 ms (137 MB/s)** | 6.95 ms (29 MB/s) | 4.47 ms (45 MB/s) | 42.08 ms (5 MB/s) | 27.58 ms (7 MB/s) | **3.05×** | **18.85×** |
| `ts/medium` | 50 | 770.7 KB | 9.82 ms (77 MB/s) | **2.75 ms (274 MB/s)** | 25.61 ms (29 MB/s) | 17.39 ms (43 MB/s) | 140.46 ms (5 MB/s) | 98.04 ms (8 MB/s) | **6.33×** | **35.67×** |
| `ts/large` | 10 | 1.52 MB | 19.06 ms (80 MB/s) | **6.96 ms (218 MB/s)** | 47.75 ms (32 MB/s) | 38.12 ms (40 MB/s) | 283.88 ms (5 MB/s) | 221.67 ms (7 MB/s) | **5.48×** | **31.85×** |
| `ts/xlarge` | 4 | 3.99 MB | 52.58 ms (76 MB/s) | **24.95 ms (160 MB/s)** | 146.65 ms (27 MB/s) | 108.32 ms (37 MB/s) | 797.63 ms (5 MB/s) | 713.67 ms (6 MB/s) | **4.34×** | **28.61×** |
| `tsx/small` | 200 | 157.0 KB | 2.64 ms (58 MB/s) | **1.25 ms (123 MB/s)** | 5.52 ms (28 MB/s) | 3.02 ms (51 MB/s) | 33.87 ms (5 MB/s) | 25.01 ms (6 MB/s) | **2.42×** | **20.01×** |
| `tsx/medium` | 50 | 787.5 KB | 9.62 ms (80 MB/s) | **2.90 ms (265 MB/s)** | 25.64 ms (30 MB/s) | 15.17 ms (51 MB/s) | 151.25 ms (5 MB/s) | 114.72 ms (7 MB/s) | **5.23×** | **39.56×** |
| `tsx/large` | 10 | 1.54 MB | 18.47 ms (84 MB/s) | **6.70 ms (230 MB/s)** | 49.82 ms (31 MB/s) | 36.20 ms (43 MB/s) | 304.00 ms (5 MB/s) | 239.64 ms (6 MB/s) | **5.40×** | **35.75×** |
| `tsx/xlarge` | 4 | 4.02 MB | 49.54 ms (81 MB/s) | **19.41 ms (207 MB/s)** | 145.05 ms (28 MB/s) | 99.20 ms (41 MB/s) | 914.67 ms (4 MB/s) | 774.20 ms (5 MB/s) | **5.11×** | **39.89×** |
| `js/small` | 200 | 157.2 KB | 3.12 ms (49 MB/s) | **1.26 ms (122 MB/s)** | 5.20 ms (30 MB/s) | 3.46 ms (44 MB/s) | 31.85 ms (5 MB/s) | 22.75 ms (7 MB/s) | **2.75×** | **18.11×** |
| `js/medium` | 50 | 709.1 KB | 10.31 ms (67 MB/s) | **2.86 ms (242 MB/s)** | 19.51 ms (35 MB/s) | 13.32 ms (52 MB/s) | 125.69 ms (6 MB/s) | 96.39 ms (7 MB/s) | **4.65×** | **33.65×** |
| `js/large` | 10 | 1.39 MB | 20.33 ms (68 MB/s) | **6.99 ms (199 MB/s)** | 38.60 ms (36 MB/s) | 29.24 ms (47 MB/s) | 257.82 ms (5 MB/s) | 192.03 ms (7 MB/s) | **4.18×** | **27.47×** |
| `js/xlarge` | 4 | 3.65 MB | 54.06 ms (67 MB/s) | **18.00 ms (203 MB/s)** | 111.59 ms (33 MB/s) | 81.35 ms (45 MB/s) | 694.00 ms (5 MB/s) | 617.61 ms (6 MB/s) | **4.52×** | **34.30×** |
| `jsx/small` | 200 | 121.9 KB | 2.44 ms (49 MB/s) | **1.35 ms (88 MB/s)** | 4.18 ms (28 MB/s) | 2.95 ms (40 MB/s) | 26.66 ms (4 MB/s) | 20.29 ms (6 MB/s) | **2.18×** | **15.01×** |
| `jsx/medium` | 50 | 763.6 KB | 10.18 ms (73 MB/s) | **3.04 ms (246 MB/s)** | 20.79 ms (36 MB/s) | 12.32 ms (61 MB/s) | 150.01 ms (5 MB/s) | 106.73 ms (7 MB/s) | **4.06×** | **35.16×** |
| `jsx/large` | 10 | 1.52 MB | 20.61 ms (74 MB/s) | **7.97 ms (191 MB/s)** | 42.63 ms (36 MB/s) | 28.10 ms (54 MB/s) | 310.13 ms (5 MB/s) | 247.33 ms (6 MB/s) | **3.53×** | **31.03×** |
| `jsx/xlarge` | 4 | 4.02 MB | 64.76 ms (62 MB/s) | **22.44 ms (179 MB/s)** | 123.81 ms (32 MB/s) | 81.78 ms (49 MB/s) | 956.88 ms (4 MB/s) | 799.23 ms (5 MB/s) | **3.64×** | **35.61×** |

### Real Corpus (500 TS/TSX files, 0.22 MB)

| Tool | Files | Median | Throughput | vs `oxc` | vs `swc` | Failed Files (total / 7 iters) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `transform:dyndot.sync` | 500 | 5.25 ms | 42.3 MB/s | **2.04×** | **6.44×** | 560 |
| `transform:dyndot.async` | 500 | 2.86 ms | 77.5 MB/s | **1.30×** | **3.78×** | 560 |
| `transform:oxc.sync` | 500 | 10.72 ms | 20.7 MB/s | - | - | 896 |
| `transform:oxc.async` | 500 | 3.71 ms | 59.8 MB/s | - | - | 896 |
| `transform:swc.sync` | 500 | 33.78 ms | 6.6 MB/s | - | - | 896 |
| `transform:swc.async` | 500 | 10.82 ms | 20.5 MB/s | - | - | 896 |
| `parse:dyndot.sync` | 500 | 4.44 ms | 50.0 MB/s | **2.16×** | **7.56×** | 539 |
| `parse:dyndot.async` | 500 | 2.48 ms | 89.5 MB/s | **2.87×** | **9.33×** | 539 |
| `parse:oxc.sync` | 500 | 9.59 ms | 23.1 MB/s | - | - | 777 |
| `parse:oxc.async` | 500 | 7.11 ms | 31.2 MB/s | - | - | 777 |
| `parse:swc.sync` | 500 | 33.52 ms | 6.6 MB/s | - | - | 896 |
| `parse:swc.async` | 500 | 23.11 ms | 9.6 MB/s | - | - | 896 |
