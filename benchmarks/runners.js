import { createRequire } from 'node:module'
import { join, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'
import {
  dyndotTransformOpts,
  oxcTransformOpts,
  swcTransformOpts,
  dyndotParseOpts,
  oxcParseOpts,
  swcParseOpts,
} from './config.js'

const __dirname = dirname(fileURLToPath(import.meta.url))
const repo = dirname(__dirname)
const require = createRequire(import.meta.url)

function loadCompetitor(name) {
  try {
    return require(name)
  } catch {
    return require(join('/tmp/dyndot-bench/node_modules', name))
  }
}

const dyndotTransform = require(join(repo, 'packages/transform-linux-x64-gnu/transform-linux-x64-gnu.node'))
const dyndotParser = require(join(repo, 'packages/parser-linux-x64-gnu/parser-linux-x64-gnu.node'))
const oxcTransform = loadCompetitor('oxc-transform')
const oxcParser = loadCompetitor('oxc-parser')
const swc = loadCompetitor('@swc/core')

export function getPkgVersion(pkgName) {
  try {
    return loadCompetitor(`${pkgName}/package.json`).version
  } catch {
    return 'unknown'
  }
}

export const transformRunners = [
  {
    name: 'dyndot.sync',
    run: (files) => {
      let errs = 0
      for (const f of files) {
        try { dyndotTransform.transformSync(f.filename, f.code, dyndotTransformOpts(f.ext)) } catch { errs++ }
      }
      return errs
    },
  },
  {
    name: 'dyndot.async',
    run: async (files) => {
      const res = await Promise.all(
        files.map((f) => dyndotTransform.transform(f.filename, f.code, dyndotTransformOpts(f.ext)).then(() => 0, () => 1)),
      )
      return res.reduce((a, b) => a + b, 0)
    },
  },
  {
    name: 'oxc.sync',
    run: (files) => {
      let errs = 0
      for (const f of files) {
        const r = oxcTransform.transformSync(f.filename, f.code, oxcTransformOpts(f.ext))
        if (r.errors && r.errors.length > 0) errs++
      }
      return errs
    },
  },
  {
    name: 'oxc.async',
    run: async (files) => {
      const res = await Promise.all(
        files.map((f) => oxcTransform.transform(f.filename, f.code, oxcTransformOpts(f.ext)).then((r) => (r.errors?.length ? 1 : 0), () => 1)),
      )
      return res.reduce((a, b) => a + b, 0)
    },
  },
  {
    name: 'swc.sync',
    run: (files) => {
      let errs = 0
      for (const f of files) {
        try { swc.transformSync(f.code, swcTransformOpts(f.ext, f.filename)) } catch { errs++ }
      }
      return errs
    },
  },
  {
    name: 'swc.async',
    run: async (files) => {
      const res = await Promise.all(
        files.map((f) => swc.transform(f.code, swcTransformOpts(f.ext, f.filename)).then(() => 0, () => 1)),
      )
      return res.reduce((a, b) => a + b, 0)
    },
  },
]

export const parserRunners = [
  {
    name: 'dyndot.sync',
    run: (files) => {
      let errs = 0
      for (const f of files) {
        const r = dyndotParser.parseSync(f.filename, f.code, dyndotParseOpts(f.ext))
        if (!r.ok || r.errors > 0) errs++
      }
      return errs
    },
  },
  {
    name: 'dyndot.async',
    run: async (files) => {
      const res = await Promise.all(
        files.map((f) => dyndotParser.parse(f.filename, f.code, dyndotParseOpts(f.ext)).then((r) => (!r.ok || r.errors > 0 ? 1 : 0), () => 1)),
      )
      return res.reduce((a, b) => a + b, 0)
    },
  },
  {
    name: 'oxc.sync',
    run: (files) => {
      let errs = 0
      for (const f of files) {
        const r = oxcParser.parseSync(f.filename, f.code, oxcParseOpts(f.ext))
        if (r.errors && r.errors.length > 0) errs++
      }
      return errs
    },
  },
  {
    name: 'oxc.async',
    run: async (files) => {
      const res = await Promise.all(
        files.map((f) => oxcParser.parse(f.filename, f.code, oxcParseOpts(f.ext)).then((r) => (r.errors?.length ? 1 : 0), () => 1)),
      )
      return res.reduce((a, b) => a + b, 0)
    },
  },
  {
    name: 'swc.sync',
    run: (files) => {
      let errs = 0
      for (const f of files) {
        try { swc.parseSync(f.code, swcParseOpts(f.ext)) } catch { errs++ }
      }
      return errs
    },
  },
  {
    name: 'swc.async',
    run: async (files) => {
      const res = await Promise.all(
        files.map((f) => swc.parse(f.code, swcParseOpts(f.ext)).then(() => 0, () => 1)),
      )
      return res.reduce((a, b) => a + b, 0)
    },
  },
]
