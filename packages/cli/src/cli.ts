#!/usr/bin/env node

import { parseArgs } from 'node:util'
import { mkdir, readFile, readdir, stat, watch, writeFile } from 'node:fs/promises'
import { createHash } from 'node:crypto'
import { basename, dirname, isAbsolute, join, relative, resolve, sep } from 'node:path'
import { transform, type TransformOptions } from '@oxsun/transform'
import { loadConfig } from './config.js'

const RELEVANT_EXTS = new Set(['.ts', '.tsx', '.mts', '.cts', '.js', '.jsx', '.mjs', '.cjs'])
const IGNORED_DIRS = new Set(['node_modules', '.git', '.cache', 'zig-out', '.zig-cache'])
const DEBOUNCE_MS = 150

function usage(): string {
  return `
Usage:
  oxsun <input> [options]

  <input> can be a single file or a directory.

Options:
  -c, --config <file>        Custom config file path (default: oxsun.config.js)
  -o, --out-dir <dir>        Output directory (filenames are remapped into it,
                             preserving relative structure for directories)
  --check                    Run built-in scope & type checking (opt-in)
  -s, --strip-leading-paths  Drop the leading directory segment from each
                             relative output path.
                             Ex. input ".", src/a.ts, -o dist -s
                             -> dist/a.js instead of dist/src/a.js
  --cache                    Incremental cache (directories only) in
                             node_modules/.cache/transform: unmodified files
                             with intact outputs are skipped, not recompiled
  --cache-dir <dir>          Cache directory (implies --cache)
  -w, --watch                Recompile on changes (stays running).
                             Combine with --cache for fast rebuilds
  -q, --quiet                Suppress compilation output (errors still
                             go to stderr, exit codes unchanged)
  -h, --help                 Show help
  -v, --version              Show version
`
}

let parsed
try {
  parsed = parseArgs({
    options: {
      config: { type: 'string', short: 'c' },
      'out-dir': { type: 'string', short: 'o' },
      check: { type: 'boolean' },
      'strip-leading-paths': { type: 'boolean', short: 's' },
      cache: { type: 'boolean' },
      'cache-dir': { type: 'string' },
      watch: { type: 'boolean', short: 'w' },
      quiet: { type: 'boolean', short: 'q' },
      help: { type: 'boolean', short: 'h' },
      version: { type: 'boolean', short: 'v' }
    },
    allowPositionals: true
  })
} catch (err) {
  console.error(err instanceof Error ? err.message : String(err))
  console.error(usage())
  process.exit(1)
}
const { values, positionals } = parsed

let quiet = values.quiet ?? false
function log(msg: string): void {
  if (!quiet) console.log(msg)
}

if (values.help) {
  console.log(usage())
  process.exit(0)
}

if (values.version) {
  console.log('oxsun 0.2.0')
  process.exit(0)
}

const input = positionals[0]
if (input == null) {
  console.error('transform: missing <input> (file or directory)')
  console.error(usage())
  process.exit(1)
}

const userConfig = (await loadConfig(values.config)) ?? {}

if (userConfig.quiet !== undefined && values.quiet === undefined) {
  quiet = userConfig.quiet
}

const outDir = values['out-dir'] ?? userConfig.outDir
const cacheDirOpt = values['cache-dir'] ?? userConfig.cacheDir
const cacheOpt: boolean | string | undefined =
  cacheDirOpt ?? (values.cache ?? userConfig.cache ? true : undefined)
const stripLeading = values['strip-leading-paths'] ?? userConfig.stripLeadingPaths ?? false
const {
  cache: _userCache,
  cacheDir: _userCacheDir,
  stripLeadingPaths: _userStrip,
  outDir: _userOutDir,
  watch: _userWatch,
  quiet: _userQuiet,
  ...restUserConfig
} = userConfig

// Native transform handles one file at a time (filename + sourceText).
const baseTransformOptions: TransformOptions = {
  ...restUserConfig,
  jsc: {
    parser: { syntax: 'typescript', tsx: true, decorators: true },
    ...restUserConfig.jsc,
    ...(values.check ? { check: true } : {})
  }
}
const singleFileOptions: TransformOptions = {
  ...baseTransformOptions,
  ...(outDir != null ? { outDir } : {})
}
const watching = values.watch ?? userConfig.watch ?? false
const compareBeforeWrite = watching

function declarationPath(filename: string): string {
  if (filename.endsWith('.mjs')) return `${filename.slice(0, -4)}.d.mts`
  if (filename.endsWith('.cjs')) return `${filename.slice(0, -4)}.d.cts`
  if (filename.endsWith('.js')) return `${filename.slice(0, -3)}.d.ts`
  return `${filename}.d.ts`
}

async function writeIfChanged(path: string, content: string, compare: boolean): Promise<boolean> {
  if (compare) {
    const prev = await readFile(path, 'utf8').catch(() => null)
    if (prev === content) return false
  }
  await mkdir(dirname(path), { recursive: true })
  await writeFile(path, content)
  return true
}

async function writeResult(
  filename: string,
  code: string,
  map: string | null,
  declaration: string | null,
  compare: boolean
): Promise<void> {
  await writeIfChanged(filename, code, compare)
  if (map != null) await writeIfChanged(`${filename}.map`, map, compare)
  if (declaration != null) await writeIfChanged(declarationPath(filename), declaration, compare)
}

function extOf(p: string): string {
  const base = basename(p)
  const dot = base.lastIndexOf('.')
  return dot < 0 ? '' : base.slice(dot)
}

function isRelevantFile(p: string): boolean {
  if (basename(p) === '.DS_Store') return false
  if (p.endsWith('.map')) return false
  return RELEVANT_EXTS.has(extOf(p).toLowerCase())
}

async function collectWatchDirs(root: string, extraIgnored: Set<string>): Promise<string[]> {
  const dirs: string[] = [root]
  const queue: string[] = [root]
  while (queue.length > 0) {
    const dir = queue.pop() as string
    let entries
    try {
      entries = await readdir(dir, { withFileTypes: true })
    } catch {
      continue
    }
    for (const e of entries) {
      if (!e.isDirectory()) continue
      if (IGNORED_DIRS.has(e.name) || extraIgnored.has(e.name)) continue
      const full = join(dir, e.name)
      dirs.push(full)
      queue.push(full)
    }
  }
  return dirs
}

const watchers = new Map<string, AbortController>()
let buildPending = false
let debounceTimer: ReturnType<typeof setTimeout> | null = null

function closeStaleWatchers(active: Set<string>): void {
  for (const [dir, ac] of watchers) {
    if (!active.has(dir)) {
      ac.abort()
      watchers.delete(dir)
    }
  }
}

function fmtElapsed(ms: number): string {
  if (ms < 1000) return `${Math.round(ms)}ms`
  return `${(ms / 1000).toFixed(2)}s`
}

// --- Directory-level parallelism (native transform handles one file) ---

interface DirSuccess {
  path: string
  filename: string
  cached: boolean
  code: string
  map: string | null
  declaration: string | null
}

interface DirError {
  path: string
  filename: string
  cached: false
  error: string
  code: null
  map: null
  declaration: null
}

type DirEntry = DirSuccess | DirError

function jsOutputPath(p: string): string {
  if (p.endsWith('.d.mts')) return `${p.slice(0, -6)}.mjs`
  if (p.endsWith('.d.cts')) return `${p.slice(0, -6)}.cjs`
  if (p.endsWith('.d.ts')) return `${p.slice(0, -5)}.js`
  if (p.endsWith('.mts')) return `${p.slice(0, -4)}.mjs`
  if (p.endsWith('.cts')) return `${p.slice(0, -4)}.cjs`
  if (p.endsWith('.tsx') || p.endsWith('.jsx')) return `${p.slice(0, -4)}.js`
  if (p.endsWith('.ts')) return `${p.slice(0, -3)}.js`
  if (p.endsWith('.js') || p.endsWith('.mjs') || p.endsWith('.cjs')) return p
  return `${p}.js`
}

function stripLeadingSegments(rel: string, n: number): string {
  if (n <= 0) return rel
  let rest = rel
  let remaining = n
  while (remaining > 0) {
    const idx = rest.indexOf(sep)
    if (idx < 0) break
    rest = rest.slice(idx + 1)
    remaining -= 1
  }
  return rest
}

function mapOutputPath(dirAbs: string, outDirOpt: string | undefined, strip: boolean, absFile: string): string {
  const rel = relative(dirAbs, absFile)
  const stripped = stripLeadingSegments(rel, strip ? 1 : 0)
  const mappedRel = jsOutputPath(stripped)
  const base = outDirOpt ?? dirAbs
  return join(base, mappedRel)
}

async function collectFiles(rootAbs: string): Promise<string[]> {
  const excludedAbs: string[] = []
  if (outDir != null && outDir !== '') excludedAbs.push(isAbsolute(outDir) ? outDir : resolve(outDir))
  const cDir = resolveCacheDir()
  if (cDir != null && cDir !== '') excludedAbs.push(isAbsolute(cDir) ? cDir : resolve(cDir))
  const isExcluded = (p: string): boolean =>
    excludedAbs.some((ex) => p === ex || p.startsWith(ex + sep))

  const out: string[] = []
  const queue: string[] = [rootAbs]
  while (queue.length > 0) {
    const dir = queue.pop() as string
    if (isExcluded(dir)) continue
    let entries
    try {
      entries = await readdir(dir, { withFileTypes: true })
    } catch {
      continue
    }
    for (const e of entries) {
      const full = join(dir, e.name)
      if (e.isDirectory()) {
        if (IGNORED_DIRS.has(e.name) || isExcluded(full)) continue
        queue.push(full)
        continue
      }
      if (!e.isFile()) continue
      if (!isRelevantFile(e.name)) continue
      out.push(full)
    }
  }
  out.sort()
  return [...new Set(out)]
}

const DEFAULT_CACHE_DIR = 'node_modules/.cache/transform'

function resolveCacheDir(): string | null {
  if (typeof cacheOpt === 'string') return cacheOpt
  if (cacheDirOpt != null) return cacheDirOpt
  if (cacheOpt === true) return DEFAULT_CACHE_DIR
  return null
}

function sha256Hex(data: string): string {
  return createHash('sha256').update(data).digest('hex')
}

function configHash(): string {
  return sha256Hex(JSON.stringify(baseTransformOptions))
}

interface CacheManifest {
  configHash: string
  entries: Record<string, { sourceHash: string; outputHash: string }>
}

async function loadManifest(cacheDir: string): Promise<CacheManifest | null> {
  try {
    const raw = await readFile(join(cacheDir, 'manifest.json'), 'utf8')
    const parsed = JSON.parse(raw) as CacheManifest
    if (typeof parsed.configHash !== 'string' || typeof parsed.entries !== 'object' || parsed.entries == null) return null
    return parsed
  } catch {
    return null
  }
}

async function saveManifest(cacheDir: string, manifest: CacheManifest): Promise<void> {
  await mkdir(cacheDir, { recursive: true })
  await writeFile(join(cacheDir, 'manifest.json'), JSON.stringify(manifest))
}

function outputHashOf(code: string, map: string | null, declaration: string | null): string {
  return sha256Hex(`${code}\0${map ?? ''}\0${declaration ?? ''}\0`)
}

async function readEmittedOutputs(filename: string): Promise<{ code: string; map: string | null; declaration: string | null } | null> {
  try {
    const code = await readFile(filename, 'utf8')
    const map = await readFile(`${filename}.map`, 'utf8').catch(() => null)
    const declaration = await readFile(declarationPath(filename), 'utf8').catch(() => null)
    return { code, map, declaration }
  } catch {
    return null
  }
}

async function compileDir(inputAbs: string): Promise<DirEntry[]> {
  const files = await collectFiles(inputAbs)
  if (files.length === 0) return []
  const cacheDir = resolveCacheDir()
  let manifest: CacheManifest | null = null
  let manifestEntries: Record<string, { sourceHash: string; outputHash: string }> = {}
  const cfgHash = configHash()
  if (cacheDir != null) {
    manifest = await loadManifest(cacheDir)
    if (manifest != null && manifest.configHash === cfgHash) {
      manifestEntries = { ...manifest.entries }
    }
  }

  const results: DirEntry[] = []
  const compiledSourceHashes = new Map<string, string>()
  for (const absPath of files) {
    const filename = mapOutputPath(inputAbs, outDir, stripLeading, absPath)
    let src: string
    try {
      src = await readFile(absPath, 'utf8')
    } catch {
      results.push({
        path: absPath,
        filename,
        cached: false,
        error: `transform: file not found: ${absPath}`,
        code: null,
        map: null,
        declaration: null
      })
      continue
    }
    // Cache: unchanged source + intact output on disk -> cached without recompile.
    if (cacheDir != null && manifestEntries[absPath] != null) {
      try {
        const sourceHash = sha256Hex(src)
        const cached = manifestEntries[absPath] as { sourceHash: string; outputHash: string }
        if (cached.sourceHash === sourceHash) {
          const emitted = await readEmittedOutputs(filename)
          if (emitted != null && outputHashOf(emitted.code, emitted.map, emitted.declaration) === cached.outputHash) {
            results.push({ path: absPath, filename, cached: true, ...emitted })
            continue
          }
        }
      } catch {}
    }
    try {
      const r = await transform(absPath, src, baseTransformOptions)
      compiledSourceHashes.set(absPath, sha256Hex(src))
      results.push({ path: absPath, filename, cached: false, code: r.code, map: r.map, declaration: r.declaration })
    } catch (err) {
      results.push({
        path: absPath,
        filename,
        cached: false,
        error: err instanceof Error ? err.message : String(err),
        code: null,
        map: null,
        declaration: null
      })
    }
  }

  // Atualiza o manifest com o que foi (re)compilado com sucesso.
  if (cacheDir != null) {
    const next: Record<string, { sourceHash: string; outputHash: string }> = { ...manifestEntries }
    // Remove entradas de arquivos deletados.
    const fileSet = new Set(files)
    for (const key of Object.keys(next)) {
      if (!fileSet.has(key)) delete next[key]
    }
    await Promise.all(
      results.map(async (entry) => {
        if ('error' in entry) return
        if (entry.cached) return
        try {
          // Hash the exact source that was compiled (captured above), not a
          // re-read: a concurrent edit would otherwise bind the new source's
          // hash to the old output (TOCTOU cache poisoning).
          const sourceHash = compiledSourceHashes.get(entry.path)
          if (sourceHash == null) return
          next[entry.path] = {
            sourceHash,
            outputHash: outputHashOf(entry.code, entry.map, entry.declaration)
          }
        } catch {}
      })
    )
    await saveManifest(cacheDir, { configHash: cfgHash, entries: next }).catch(() => {})
  }

  return results
}

async function runBuild(first: boolean): Promise<boolean> {
  try {
    const t0 = performance.now()
    let inputIsDir = false
    try {
      inputIsDir = (await stat(input)).isDirectory()
    } catch {
      inputIsDir = false
    }
    if (inputIsDir) {
      const inputAbs = resolve(input)
      const result = await compileDir(inputAbs)
      const elapsed = fmtElapsed(performance.now() - t0)
      let failed = 0
      let wrote = 0
      let cached = 0
      for (const entry of result) {
        if ('error' in entry) {
          console.error(`${entry.path}: ${entry.error}`)
          failed += 1
          continue
        }
        if (entry.cached) {
          cached += 1
          if (first) log(`${entry.path} -> ${entry.filename} (cached)`)
          continue
        }
        await writeResult(entry.filename, entry.code, entry.map, entry.declaration, compareBeforeWrite)
        wrote += 1
        if (first) log(`${entry.path} -> ${entry.filename}`)
      }
      if (failed > 0) {
        console.error(`transform: ${failed}/${result.length} files failed`)
        return false
      }
      log(
        first
          ? `transform: ${wrote} written, ${cached} cached in ${elapsed}`
          : `transform: rebuilt (${wrote} written, ${cached} cached) in ${elapsed}`
      )
      return true
    }
    let sourceText: string
    try {
      sourceText = await readFile(input, 'utf8')
    } catch {
      throw new Error(`transform: file not found: ${input}`)
    }
    const result = await transform(input, sourceText, singleFileOptions)
    const elapsed = fmtElapsed(performance.now() - t0)
    // result.filename echoes the INPUT path; never write there (.ts source
    // would be clobbered). Map to the .js name, honoring --out-dir.
    const mapped = jsOutputPath(result.filename)
    const outPath = outDir != null ? join(outDir, basename(mapped)) : mapped
    await writeResult(outPath, result.code, result.map, result.declaration, compareBeforeWrite)
    log(`${input} -> ${outPath} in ${elapsed}`)
    return true
  } catch (err) {
    console.error(err instanceof Error ? err.message : String(err))
    return false
  }
}

if (!watching) {
  const ok = await runBuild(true)
  process.exit(ok ? 0 : 1)
}

const inputAbs = resolve(input)
let inputIsDir = false
try {
  inputIsDir = (await stat(inputAbs)).isDirectory()
} catch {
  console.error(`transform: input not found: ${input}`)
  process.exit(1)
}
const watchRoot = inputIsDir ? inputAbs : dirname(inputAbs)

const extraIgnored = new Set<string>()
function ignoreSubtree(dirOpt: string | undefined): void {
  if (dirOpt == null || dirOpt === '') return
  const abs = isAbsolute(dirOpt) ? dirOpt : resolve(dirOpt)
  const rel = relative(watchRoot, abs)
  if (rel !== '' && !rel.startsWith('..') && !isAbsolute(rel)) {
    extraIgnored.add(rel.split(sep)[0] as string)
  }
}
ignoreSubtree(outDir)
if (typeof cacheOpt === 'string') ignoreSubtree(cacheOpt)

let rebuildQueued = false
function scheduleRebuild(): void {
  if (buildPending) {
    rebuildQueued = true
    return
  }
  if (debounceTimer != null) clearTimeout(debounceTimer)
  debounceTimer = setTimeout(async () => {
    debounceTimer = null
    buildPending = true
    try {
      log('change detected, rebuilding...')
      await runBuild(false)
      await syncWatchers()
    } finally {
      buildPending = false
      if (rebuildQueued) {
        rebuildQueued = false
        scheduleRebuild()
      }
    }
  }, DEBOUNCE_MS)
}

async function syncWatchers(): Promise<void> {
  const dirs = inputIsDir ? await collectWatchDirs(watchRoot, extraIgnored) : [watchRoot]
  const active = new Set(dirs)
  closeStaleWatchers(active)
  for (const dir of dirs) {
    if (watchers.has(dir)) continue
    try {
      const ac = new AbortController()
      const watcher = watch(dir, { signal: ac.signal })
      watchers.set(dir, ac)

      ;(async () => {
        try {
          for await (const event of watcher) {
            const name = typeof event.filename === 'string' ? event.filename : null
            if (name != null) {
              if (inputIsDir) {
                if (!isRelevantFile(name)) continue
              } else if (resolve(dir, name) !== inputAbs) {
                continue
              }
            }
            scheduleRebuild()
          }
        } catch (err: unknown) {
          if (err instanceof Error && err.name === 'AbortError') return
          console.error(`transform: watcher error on ${dir}: ${err instanceof Error ? err.message : String(err)}`)
        }
      })()
    } catch (err) {
      console.error(`transform: cannot watch ${dir}: ${err instanceof Error ? err.message : String(err)}`)
    }
  }
}

await runBuild(true)
await syncWatchers()
log(`watching ${input}...`)
await new Promise(() => {})
