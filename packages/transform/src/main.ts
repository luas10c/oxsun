import { createRequire } from 'node:module'
import { arch, platform, report } from 'node:process'
import { fileURLToPath } from 'node:url'
import { dirname, join } from 'node:path'

export interface TransformOptions {
  jsc?: {
    parser?:
      | {
          syntax?: 'typescript'
          tsx?: boolean
          decorators?: boolean
        }
      | {
          syntax: 'ecmascript'
          jsx?: boolean
          decorators?: boolean
        }
    keepClassNames?: boolean
    transform?: {
      treatConstEnumAsEnum?: boolean
      react?: {
        runtime?: 'classic' | 'automatic' | 'automatic_dev' | 'jsxdev'
        factory?: string
        fragment?: string
        importSource?: string
        refresh?: boolean
        compiler?: boolean | { enabled?: boolean; target?: '17' | '18' | '19' }
      }
      legacyDecorator?: boolean
      decoratorMetadata?: boolean
    }
    target?: 'es2020' | 'es2022' | 'es2024' | 'esnext'
    declaration?: boolean
    emitDeclarationOnly?: boolean
    check?: boolean
    baseUrl?: string
    paths?: Record<string, string | string[]>
  }
  module?: {
    type?: 'esm'
    strict?: boolean
    noInterop?: boolean
  }
  sourcemap?: boolean
  inlineSourceMap?: boolean
  inlineSources?: boolean
  keepImportAttributes?: boolean
  minify?: boolean
  removeComments?: boolean
  rootDir?: string
  define?: Record<string, string>
}

export interface TransformDiagnostic {
  message: string
  filename: string
  severity: 'err' | 'warn' | 'hint'
  line: number
  column: number
  sourceLine?: string
  length?: number
}

export interface TransformResult {
  filename: string
  code: string
  map: string | null
  declaration: string | null
  diagnostics: TransformDiagnostic[]
}

type NativeBinding = {
  transform: (filename: string, sourceText: string, options?: TransformOptions) => Promise<TransformResult>
  transformSync: (filename: string, sourceText: string, options?: TransformOptions) => TransformResult
  transformFile: (filename: string, options?: TransformOptions) => Promise<TransformResult>
  transformFileSync: (filename: string, options?: TransformOptions) => TransformResult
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
        if (arch === 'arm64') return 'transform-darwin-arm64'
        if (arch === 'x64') return 'transform-darwin-x64'
        return null
      case 'linux':
        if (arch === 'x64') return isMusl() ? 'transform-linux-x64-musl' : 'transform-linux-x64-gnu'
        if (arch === 'arm64') return isMusl() ? 'transform-linux-arm64-musl' : 'transform-linux-arm64-gnu'
        if (arch === 'arm') return 'transform-linux-arm-gnueabihf'
        if (arch === 'ppc64') return 'transform-linux-ppc64-gnu'
        if (arch === 's390x') return 'transform-linux-s390x-gnu'
        return null
      case 'win32':
        if (arch === 'x64') return 'transform-win32-x64-msvc'
        if (arch === 'arm64') return 'transform-win32-arm64-msvc'
        if (arch === 'ia32') return 'transform-win32-ia32-msvc'
        return null
      default:
        return null
    }
  })()
  return triple == null ? null : `@oxsun/${triple}`
}

function loadBinding(): NativeBinding {
  const require = createRequire(import.meta.url)
  const pkg = platformPackage()
  if (pkg != null) {
    try {
      return require(pkg) as NativeBinding
    } catch {}
  }
  try {
    const here = dirname(fileURLToPath(import.meta.url))
    return require(join(here, '..', 'bin', 'transform.node')) as NativeBinding
  } catch {}
  throw new Error(
    `transform: no native binding found for ${platform}-${arch}` +
      (pkg != null ? ` (tried optional dependency "${pkg}" and local bin/transform.node)` : ' (tried local bin/transform.node)') +
      '. Build it with `zig build --release=fast` or run `./build_platforms.sh`.'
  )
}

const binding = loadBinding()
/// Runs compilation asynchronously on a libuv worker thread (requires `await`).
export const { transform } = binding
/// Runs compilation synchronously on the calling thread (no `await`).
export const { transformSync } = binding
/// Reads the file natively and runs compilation asynchronously on a libuv worker thread (requires `await`).
export const { transformFile } = binding
/// Reads the file natively and runs compilation synchronously on the calling thread (no `await`).
export const { transformFileSync } = binding
