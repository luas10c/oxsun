import { createRequire } from 'node:module'
import { arch, platform, report } from 'node:process'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

export interface ParserOptions {
  typescript?: boolean
  jsx?: boolean
  decorators?: boolean
  sourceType?: 'module' | 'script'
  ast?: boolean
}

export interface Diagnostic {
  severity: 'error' | 'warning' | 'hint'
  message: string
  line: number
  col: number
  len: number
}

export interface ParseResult {
  ok: boolean
  hasDecorators: boolean
  hasModuleSpecifiers: boolean
  nodeCount: number
  errors: number
  warnings: number
  sourceType: 'module' | 'script'
  diagnostics: Diagnostic[]
  astJson?: string
}

interface NativeParserAddon {
  parse(filename: string, source: string, options?: ParserOptions): Promise<ParseResult>
  parseSync(filename: string, source: string, options?: ParserOptions): ParseResult
}

function isMusl(): boolean {
  if (platform !== 'linux') return false
  try {
    const runtime = (report.getReport() as { header: { glibcVersionRuntime?: string } }).header.glibcVersionRuntime
    return runtime == null
  } catch {
    return true
  }
}

function platformPackage(): string | null {
  const triple = (() => {
    switch (platform) {
      case 'darwin':
        if (arch === 'arm64') return 'parser-darwin-arm64'
        if (arch === 'x64') return 'parser-darwin-x64'
        return null
      case 'linux':
        if (arch === 'x64') return isMusl() ? 'parser-linux-x64-musl' : 'parser-linux-x64-gnu'
        if (arch === 'arm64') return isMusl() ? 'parser-linux-arm64-musl' : 'parser-linux-arm64-gnu'
        if (arch === 'arm') return 'parser-linux-arm-gnueabihf'
        if (arch === 'ppc64') return 'parser-linux-ppc64-gnu'
        if (arch === 's390x') return 'parser-linux-s390x-gnu'
        return null
      case 'win32':
        if (arch === 'x64') return 'parser-win32-x64-msvc'
        if (arch === 'arm64') return 'parser-win32-arm64-msvc'
        if (arch === 'ia32') return 'parser-win32-ia32-msvc'
        return null
      default:
        return null
    }
  })()
  return triple == null ? null : `@oxsun/${triple}`
}

function loadBinding(): NativeParserAddon {
  const require = createRequire(import.meta.url)
  const pkg = platformPackage()
  if (pkg != null) {
    try {
      return require(pkg) as NativeParserAddon
    } catch {}
  }
  const here = dirname(fileURLToPath(import.meta.url))
  for (const candidate of [join(here, '..', 'bin', 'parser.node'), resolve(here, '../../../zig-out/parser.node')]) {
    try {
      return require(candidate) as NativeParserAddon
    } catch {}
  }
  throw new Error(
    `parser: no native binding found for ${platform}-${arch}` +
      (pkg != null ? ` (tried optional dependency "${pkg}" and local parser.node)` : ' (tried local parser.node)') +
      '. Build it with `zig build --release=fast` or run `./build_platforms.sh`.'
  )
}

const addon = loadBinding()

export function parse(filename: string, source: string, options?: ParserOptions): Promise<ParseResult> {
  return addon.parse(filename, source, options)
}

export function parseSync(filename: string, source: string, options?: ParserOptions): ParseResult {
  return addon.parseSync(filename, source, options)
}
