import { transformSync } from '@oxsun/transform'
import { buildCachePrefix, computeCacheKey } from './cache.js'
import {
  JS_PARSER,
  JSX_PARSER,
  TS_PARSER,
  TSX_PARSER,
  classifyExtension,
  withParser,
} from './extension.js'
import type {
  JestTransformOptions,
  OxsunJestTransformer,
  TransformOptions,
  TransformedSource,
} from './types.js'

export function createTransformer(options: TransformOptions = {}): OxsunJestTransformer {
  const baseOptions: TransformOptions =
    options.sourcemap === undefined && options.inlineSourceMap === undefined
      ? { ...options, sourcemap: true }
      : options

  const userParser = baseOptions.jsc?.parser
  const hasExplicitSyntax = userParser?.syntax != null

  const optsByExt: readonly [TransformOptions, TransformOptions, TransformOptions, TransformOptions] =
    hasExplicitSyntax
      ? [baseOptions, baseOptions, baseOptions, baseOptions]
      : [
          withParser(baseOptions, { ...TS_PARSER, ...userParser }),
          withParser(baseOptions, { ...TSX_PARSER, ...userParser }),
          withParser(baseOptions, { ...JS_PARSER, ...userParser }),
          withParser(baseOptions, { ...JSX_PARSER, ...userParser }),
        ]

  const cachePrefix = buildCachePrefix(baseOptions)

  return {
    canInstrument: false,

    process(sourceText: string, sourcePath: string, transformOptions?: JestTransformOptions): TransformedSource {
      const baseOpts = hasExplicitSyntax ? baseOptions : optsByExt[classifyExtension(sourcePath)]
      const rootDir = transformOptions?.config?.rootDir
      const opts =
        rootDir && baseOpts.rootDir === undefined
          ? { ...baseOpts, rootDir }
          : baseOpts
      const result = transformSync(sourcePath, sourceText, opts)
      if (result.map != null) {
        return { code: result.code, map: result.map }
      }
      return { code: result.code }
    },

    getCacheKey(sourceText: string, sourcePath: string, transformOptions?: JestTransformOptions): string {
      return computeCacheKey(cachePrefix, sourceText, sourcePath, transformOptions)
    },

    createTransformer,
  }
}

export const defaultTransformer = createTransformer()

export const canInstrument = defaultTransformer.canInstrument
export const process = defaultTransformer.process
export const getCacheKey = defaultTransformer.getCacheKey
