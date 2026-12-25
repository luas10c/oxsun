import { writeFileSync } from 'node:fs'
import { join, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'
import { loadFixtures } from './config.js'
import { getPkgVersion, transformRunners, parserRunners } from './runners.js'
import { runSuite, runCorpus } from './bench.js'
import { buildHeader, buildSummary, formatSuiteTable, formatCorpusTable } from './report.js'

const __dirname = dirname(fileURLToPath(import.meta.url))
const repo = dirname(__dirname)
const resultsMdPath = join(__dirname, 'results.md')

const fixtures = loadFixtures(__dirname)
const versions = {
  oxcTransform: getPkgVersion('oxc-transform'),
  oxcParser: getPkgVersion('oxc-parser'),
  swc: getPkgVersion('@swc/core'),
}

const transformSingle = await runSuite(fixtures, transformRunners, 'single')
const transformBatch = await runSuite(fixtures, transformRunners, 'batch')
const parserSingle = await runSuite(fixtures, parserRunners, 'single')
const parserBatch = await runSuite(fixtures, parserRunners, 'batch')

const sections = [
  buildHeader(fixtures, versions),
  buildSummary([
    { title: 'Transform — Single File', mode: 'single', rows: transformSingle },
    { title: 'Transform — Batch', mode: 'batch', rows: transformBatch },
    { title: 'Parser — Single File (`ast: false`)', mode: 'single', rows: parserSingle },
    { title: 'Parser — Batch (`ast: false`)', mode: 'batch', rows: parserBatch },
  ]),
  formatSuiteTable('Transform — Single File', transformSingle, transformRunners, 'single'),
  formatSuiteTable('Transform — Batch', transformBatch, transformRunners, 'batch'),
  formatSuiteTable('Parser — Single File (`ast: false`)', parserSingle, parserRunners, 'single'),
  formatSuiteTable('Parser — Batch (`ast: false`)', parserBatch, parserRunners, 'batch'),
]

const corpusDir = join(repo, '.cache/fixtures/typescript/tests/cases/conformance')
const corpus = await runCorpus(corpusDir, transformRunners, parserRunners)
if (corpus) {
  sections.push(formatCorpusTable(corpus.fileCount, corpus.totalMB, corpus.entries))
}

const output = sections.join('\n')
writeFileSync(resultsMdPath, output, 'utf8')
console.log(output)
