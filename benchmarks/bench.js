import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs'
import { join } from 'node:path'
import { EXTS, PROFILES, BATCH_COUNTS } from './config.js'

export async function bench(fn, warmup = 3, iterations = 12) {
  for (let i = 0; i < warmup; i++) await fn()
  const times = []
  let errors = 0
  for (let i = 0; i < iterations; i++) {
    const t0 = performance.now()
    const e = await fn()
    times.push(performance.now() - t0)
    errors += e || 0
  }
  times.sort((a, b) => a - b)
  return { median: times[Math.floor(times.length / 2)], errors }
}

export async function runSuite(fixtures, runners, mode) {
  const rows = []
  for (const ext of EXTS) {
    for (const profile of PROFILES) {
      const base = fixtures[ext][profile]
      const count = mode === 'single' ? 1 : BATCH_COUNTS[profile]
      const files = Array.from({ length: count }, (_, idx) => ({
        ...base,
        filename: `${profile}_${idx}.${ext}`,
      }))
      const totalBytes = base.bytes * count
      const totalMB = totalBytes / (1024 * 1024)
      const iters = mode === 'single' && profile === 'small' ? 40 : profile === 'xlarge' ? 6 : 12
      const warmup = profile === 'xlarge' ? 2 : 3

      const stats = {}
      let bestMedian = Infinity
      for (const r of runners) {
        const { median } = await bench(() => r.run(files), warmup, iters)
        const mbs = totalMB / (median / 1000)
        stats[r.name] = { median, mbs }
        if (median < bestMedian) bestMedian = median
      }

      const label = `\`${ext}/${profile}\``
      rows.push({ label, filesCount: count, totalBytes, stats, bestMedian })
    }
  }
  return rows
}

export async function runCorpus(corpusDir, transformRunners, parserRunners) {
  if (!existsSync(corpusDir)) return null

  const paths = []
  function walk(dir) {
    if (paths.length >= 500) return
    for (const e of readdirSync(dir, { withFileTypes: true })) {
      if (paths.length >= 500) break
      const p = join(dir, e.name)
      if (e.isDirectory()) walk(p)
      else if (/\.(ts|tsx)$/.test(e.name) && !e.name.endsWith('.d.ts')) {
        const sz = statSync(p).size
        if (sz > 0 && sz < 512 * 1024) paths.push(p)
      }
    }
  }
  walk(corpusDir)

  const corpus = paths.map((p) => ({
    filename: p,
    ext: p.endsWith('.tsx') ? 'tsx' : 'ts',
    code: readFileSync(p, 'utf8'),
  }))
  const totalBytes = corpus.reduce((a, f) => a + Buffer.byteLength(f.code), 0)
  const totalMB = totalBytes / (1024 * 1024)

  const entries = []
  for (const [prefix, runners] of [['transform', transformRunners], ['parse', parserRunners]]) {
    for (const r of runners) {
      const { median, errors } = await bench(() => r.run(corpus), 2, 7)
      entries.push({
        tool: `${prefix}:${r.name}`,
        median,
        mbs: totalMB / (median / 1000),
        errors,
      })
    }
  }

  return { fileCount: corpus.length, totalMB, entries }
}
