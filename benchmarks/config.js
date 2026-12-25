import { existsSync, readFileSync } from 'node:fs'
import { join } from 'node:path'

export const EXTS = ['ts', 'tsx', 'js', 'jsx']
export const PROFILES = ['small', 'medium', 'large', 'xlarge']

export const BATCH_COUNTS = {
  small: 200,
  medium: 50,
  large: 10,
  xlarge: 4,
}

export function isJs(ext) {
  return ext === 'js' || ext === 'jsx'
}

export function hasJsx(ext) {
  return ext === 'tsx' || ext === 'jsx'
}

export function loadFixtures(benchmarksDir) {
  const out = {}
  for (const ext of EXTS) {
    out[ext] = {}
    for (const profile of PROFILES) {
      const filePath = join(benchmarksDir, profile, `index.${ext}`)
      if (!existsSync(filePath)) {
        throw new Error(`Missing fixture ${filePath}`)
      }
      const code = readFileSync(filePath, 'utf8')
      out[ext][profile] = {
        ext,
        profile,
        filename: `${profile}/index.${ext}`,
        code,
        bytes: Buffer.byteLength(code),
      }
    }
  }
  return out
}

export function dyndotTransformOpts(ext) {
  return {
    sourcemap: false,
    jsc: {
      target: 'es2022',
      parser: isJs(ext)
        ? {
            syntax: 'ecmascript',
            jsx: ext === 'jsx',
            decorators: false,
          }
        : {
            syntax: 'typescript',
            tsx: ext === 'tsx',
            decorators: false,
          },
      transform: hasJsx(ext) ? { react: { runtime: 'automatic' } } : undefined,
    },
  }
}

export function oxcTransformOpts(ext) {
  return {
    sourcemap: false,
    target: 'es2022',
    lang: ext,
    jsx: hasJsx(ext) ? { runtime: 'automatic' } : undefined,
  }
}

export function swcTransformOpts(ext, filename) {
  return {
    filename,
    sourceMaps: false,
    jsc: {
      target: 'es2022',
      parser: {
        syntax: isJs(ext) ? 'ecmascript' : 'typescript',
        tsx: ext === 'tsx',
        jsx: ext === 'jsx',
      },
      transform: hasJsx(ext) ? { react: { runtime: 'automatic' } } : undefined,
    },
  }
}

export function dyndotParseOpts(ext) {
  return {
    typescript: !isJs(ext),
    jsx: hasJsx(ext),
    decorators: false,
    sourceType: 'module',
    ast: false,
  }
}

export function oxcParseOpts(ext) {
  return {
    sourceType: 'module',
    lang: ext,
    astType: isJs(ext) ? 'js' : 'ts',
  }
}

export function swcParseOpts(ext) {
  return {
    syntax: isJs(ext) ? 'ecmascript' : 'typescript',
    tsx: ext === 'tsx',
    jsx: ext === 'jsx',
    target: 'es2022',
    isModule: true,
  }
}
