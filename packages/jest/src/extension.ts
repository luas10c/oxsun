import type { TransformOptions } from './types.js'

export const TS_PARSER = { syntax: 'typescript' as const, tsx: false }
export const TSX_PARSER = { syntax: 'typescript' as const, tsx: true }
export const JS_PARSER = { syntax: 'ecmascript' as const, jsx: false }
export const JSX_PARSER = { syntax: 'ecmascript' as const, jsx: true }

export const EXT_TS = 0
export const EXT_TSX = 1
export const EXT_JS = 2
export const EXT_JSX = 3

export function classifyExtension(sourcePath: string): number {
  const len = sourcePath.length
  if (len === 0) return EXT_TS

  const dot = sourcePath.lastIndexOf('.')
  if (dot < 0 || dot === len - 1) return EXT_TS
  const ext = sourcePath.slice(dot + 1).toLowerCase()
  switch (ext) {
    case 'tsx':
      return EXT_TSX
    case 'jsx':
      return EXT_JSX
    case 'js':
    case 'mjs':
    case 'cjs':
      return EXT_JS
    case 'ts':
    case 'mts':
    case 'cts':
    default:
      return EXT_TS
  }
}

export function withParser(
  base: TransformOptions,
  parser: NonNullable<NonNullable<TransformOptions['jsc']>['parser']>,
): TransformOptions {
  return {
    ...base,
    jsc: {
      ...base.jsc,
      parser,
    },
  }
}
