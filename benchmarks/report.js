import os from 'node:os'
import { EXTS, PROFILES } from './config.js'

export function formatSize(bytes) {
  if (bytes >= 1024 * 1024) return `${(bytes / (1024 * 1024)).toFixed(2)} MB`
  return `${(bytes / 1024).toFixed(1)} KB`
}

export function fmtCell(median, mbs, isBest) {
  const s = `${median.toFixed(2)} ms (${mbs.toFixed(0)} MB/s)`
  return isBest ? `**${s}**` : s
}

export function fmtSpeedup(baseline, target) {
  if (!baseline || !target) return '-'
  const ratio = baseline / target
  const label = `${ratio.toFixed(2)}×`
  return ratio >= 1 ? `**${label}**` : label
}

function summarizeSuite(rows, dyndotKey, competitorKey) {
  const ratios = rows
    .map((r) => r.stats[competitorKey]?.median / r.stats[dyndotKey]?.median)
    .filter((v) => Number.isFinite(v) && v > 0)
  if (ratios.length === 0) return { avg: 0, min: 0, max: 0, wins: 0, total: 0 }
  const sum = ratios.reduce((a, b) => a + b, 0)
  const wins = ratios.filter((v) => v >= 1).length
  return {
    avg: sum / ratios.length,
    min: Math.min(...ratios),
    max: Math.max(...ratios),
    wins,
    total: ratios.length,
  }
}

export function buildHeader(fixtures, versions) {
  const lines = [
    '## Benchmarks',
    '',
    'Reproducible benchmarks running against fixed fixture files in `benchmarks/{small,medium,large,xlarge}/index.{ts,tsx,js,jsx}`.',
    '',
    `- **Date:** ${new Date().toISOString().slice(0, 10)}`,
    `- **CPU:** ${os.cpus()[0]?.model ?? 'unknown'} (${os.cpus().length} cores)`,
    `- **Node.js:** ${process.version}`,
    `- **Targets:** ES2022, automatic JSX runtime, no sourcemaps, ESM`,
    `- **Competitors:** \`oxc-transform@${versions.oxcTransform}\`, \`oxc-parser@${versions.oxcParser}\`, \`@swc/core@${versions.swc}\``,
    '',
    '### Fixture Sizes',
    '',
    `| Profile | ${EXTS.map((e) => `\`.${e}\``).join(' | ')} |`,
    `| --- | ${EXTS.map(() => '---:').join(' | ')} |`,
  ]

  for (const profile of PROFILES) {
    lines.push(`| \`${profile}\` | ${EXTS.map((ext) => formatSize(fixtures[ext][profile].bytes)).join(' | ')} |`)
  }
  lines.push('')
  return lines.join('\n')
}

export function buildSummary(suites) {
  const lines = [
    '### Summary (`@twenty` Speedup)',
    '',
    '| Suite | Mode | Wins vs `oxc` | Avg vs `oxc` | Range vs `oxc` | Avg vs `swc` | Range vs `swc` |',
    '| --- | --- | ---: | ---: | ---: | ---: | ---: |',
  ]

  for (const s of suites) {
    const modeKey = s.mode === 'batch' ? 'async' : 'sync'
    const dyndotKey = `dyndot.${modeKey}`
    const oxc = summarizeSuite(s.rows, dyndotKey, `oxc.${modeKey}`)
    const swc = summarizeSuite(s.rows, dyndotKey, `swc.${modeKey}`)
    lines.push(
      `| ${s.title} | \`${modeKey}\` | **${oxc.wins}/${oxc.total}** | **${oxc.avg.toFixed(2)}×** | ${oxc.min.toFixed(2)}×–${oxc.max.toFixed(2)}× | **${swc.avg.toFixed(2)}×** | ${swc.min.toFixed(2)}×–${swc.max.toFixed(2)}× |`,
    )
  }
  lines.push('')
  return lines.join('\n')
}

export function formatSuiteTable(title, rows, runners, mode = 'single') {
  const compareKey = mode === 'batch' ? 'async' : 'sync'
  const lines = [
    `### ${title}`,
    '',
    `| Profile | Files | Total Size | \`@twenty\` (sync) | \`@twenty\` (async) | \`oxc\` (sync) | \`oxc\` (async) | \`swc\` (sync) | \`swc\` (async) | vs \`oxc\` (${compareKey}) | vs \`swc\` (${compareKey}) |`,
    '| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |',
  ]

  for (const row of rows) {
    const cols = [
      row.label,
      `${row.filesCount}`,
      formatSize(row.totalBytes),
      ...runners.map((r) => {
        const s = row.stats[r.name]
        return fmtCell(s.median, s.mbs, s.median === row.bestMedian)
      }),
      fmtSpeedup(row.stats[`oxc.${compareKey}`].median, row.stats[`dyndot.${compareKey}`].median),
      fmtSpeedup(row.stats[`swc.${compareKey}`].median, row.stats[`dyndot.${compareKey}`].median),
    ]
    lines.push(`| ${cols.join(' | ')} |`)
  }
  lines.push('')
  return lines.join('\n')
}

export function formatCorpusTable(fileCount, totalMB, entries) {
  const byTool = Object.fromEntries(entries.map((e) => [e.tool, e]))
  const lines = [
    `### Real Corpus (${fileCount} TS/TSX files, ${totalMB.toFixed(2)} MB)`,
    '',
    '| Tool | Files | Median | Throughput | vs `oxc` | vs `swc` | Failed Files (total / 7 iters) |',
    '| --- | ---: | ---: | ---: | ---: | ---: | ---: |',
  ]

  for (const e of entries) {
    const [prefix, runner] = e.tool.split(':')
    const isDyndot = runner.startsWith('dyndot.')
    const mode = runner.split('.')[1]
    const vsOxc = isDyndot ? fmtSpeedup(byTool[`${prefix}:oxc.${mode}`]?.median, e.median) : '-'
    const vsSwc = isDyndot ? fmtSpeedup(byTool[`${prefix}:swc.${mode}`]?.median, e.median) : '-'
    lines.push(`| \`${e.tool}\` | ${fileCount} | ${e.median.toFixed(2)} ms | ${e.mbs.toFixed(1)} MB/s | ${vsOxc} | ${vsSwc} | ${e.errors} |`)
  }
  lines.push('')
  return lines.join('\n')
}
