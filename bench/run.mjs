import { createRequire } from 'node:module'
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs'
import { join, resolve } from 'node:path'

const require = createRequire(import.meta.url)
const root = resolve(import.meta.dirname, '..')

const args = process.argv.slice(2)
function getArg(name, fallback) {
  const eq = args.find((a) => a.startsWith(`--${name}=`))
  if (eq) return eq.slice(name.length + 3)
  const idx = args.indexOf(`--${name}`)
  if (idx !== -1 && args[idx + 1]) return args[idx + 1]
  return fallback
}

const iterations = Number(getArg('iterations', '10'))
const warmup = Number(getArg('warmup', '2'))
const maxFiles = Number(getArg('max-files', '500'))
const corpusDir = resolve(root, getArg('corpus', '.cache/fixtures/typescript/tests/cases/conformance'))

function collectTsFiles(dir, limit, out = []) {
  if (!existsSync(dir) || out.length >= limit) return out
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (out.length >= limit) break
    const full = join(dir, entry.name)
    if (entry.isDirectory()) {
      collectTsFiles(full, limit, out)
    } else if (/\.(ts|tsx)$/.test(entry.name) && !entry.name.endsWith('.d.ts')) {
      const sz = statSync(full).size
      if (sz > 0 && sz < 2 * 1024 * 1024) out.push(full)
    }
  }
  return out
}

function loadCompilers() {
  const list = []

  const addonPath = join(root, 'zig-out/transform.node')
  if (existsSync(addonPath)) {
    const { transformSync, transformBatch } = require(addonPath)
    list.push({
      name: 'transformSync (zig)',
      async run(files) {
        let outBytes = 0
        for (const f of files) {
          try {
            const res = transformSync(f.path, f.code)
            if (res && res.code) outBytes += res.code.length
          } catch {
            // Skip invalid TS fixture files for fair throughput comparison.
          }
        }
        return outBytes
      },
    })
    if (typeof transformBatch === 'function') {
      list.push({
        name: 'transformBatch (zig)',
        async run(files) {
          const items = files.map((f) => ({ filename: f.path, source: f.code }))
          const results = await transformBatch(items)
          let outBytes = 0
          for (const r of results) {
            if (r && r.code) outBytes += r.code.length
          }
          return outBytes
        },
      })
    }
  } else {
    console.warn(`[warn] ${addonPath} not found — run: zig build -Doptimize=ReleaseFast`)
  }

  try {
    const oxc = require('oxc-transform')
    list.push({
      name: 'oxc-transform',
      async run(files) {
        let outBytes = 0
        for (const f of files) {
          const res = oxc.transform(f.path, f.code, { sourcemap: false })
          if (res && res.code) outBytes += res.code.length
        }
        return outBytes
      },
    })
  } catch {
    console.info('[skip] oxc-transform not installed (optional: npm i --no-save oxc-transform)')
  }

  try {
    const swc = require('@swc/core')
    list.push({
      name: '@swc/core',
      async run(files) {
        let outBytes = 0
        for (const f of files) {
          try {
            const res = swc.transformSync(f.code, {
              filename: f.path,
              jsc: {
                parser: {
                  syntax: 'typescript',
                  tsx: f.path.endsWith('.tsx'),
                  decorators: true,
                },
                target: 'es2022',
              },
              sourceMaps: false,
            })
            if (res && res.code) outBytes += res.code.length
          } catch {
            // Skip invalid TS fixture files for fair throughput comparison.
          }
        }
        return outBytes
      },
    })
  } catch {
    console.info('[skip] @swc/core not installed (optional: npm i --no-save @swc/core)')
  }

  return list
}

const filePaths = collectTsFiles(corpusDir, maxFiles)
if (filePaths.length === 0) {
  console.error(`No .ts/.tsx files found in ${corpusDir}`)
  process.exit(1)
}

const files = filePaths.map((p) => ({ path: p, code: readFileSync(p, 'utf8') }))
const totalBytes = files.reduce((acc, f) => acc + Buffer.byteLength(f.code), 0)
const totalMB = totalBytes / (1024 * 1024)

console.log(
  `Corpus: ${files.length} files (${totalMB.toFixed(2)} MB) from ${corpusDir}\n` +
    `Warmup: ${warmup} | Iterations: ${iterations}\n` +
    `Note: target policy is ES2020+ (no ES2015-2019 downleveling).\n`,
)

const compilers = loadCompilers()
if (compilers.length === 0) {
  console.error('No compilers available to benchmark.')
  process.exit(1)
}

const results = []
for (const c of compilers) {
  for (let w = 0; w < warmup; w++) {
    await c.run(files)
  }

  const times = []
  let lastOutBytes = 0
  let peakRss = process.memoryUsage.rss()
  for (let i = 0; i < iterations; i++) {
    const t0 = performance.now()
    lastOutBytes = await c.run(files)
    const dt = performance.now() - t0
    times.push(dt)
    const rss = process.memoryUsage.rss()
    if (rss > peakRss) peakRss = rss
  }

  times.sort((a, b) => a - b)
  const medianMs = times[Math.floor(times.length / 2)]
  const minMs = times[0]
  const throughputMBs = totalMB / (medianMs / 1000)

  results.push({
    compiler: c.name,
    median_ms: Number(medianMs.toFixed(2)),
    min_ms: Number(minMs.toFixed(2)),
    throughput_MB_s: Number(throughputMBs.toFixed(2)),
    peak_rss_MB: Number((peakRss / (1024 * 1024)).toFixed(1)),
    out_bytes: lastOutBytes,
  })
}

console.table(results)
