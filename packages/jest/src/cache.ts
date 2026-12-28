import { createHash } from 'node:crypto'
import type { JestTransformOptions } from './types.js'
import { TRANSFORMER_VERSION, TRANSFORM_VERSION } from './version.js'

export { TRANSFORMER_VERSION, TRANSFORM_VERSION }

export function stableHash(value: unknown): string {
  return createHash('sha1').update(JSON.stringify(value) ?? '').digest('hex')
}

export function buildCachePrefix(options: unknown): string {
  return `@oxsun/jest:${TRANSFORMER_VERSION}:@oxsun/transform:${TRANSFORM_VERSION}:${stableHash(options)}\0`
}

export function computeCacheKey(
  cachePrefix: string,
  sourceText: string,
  sourcePath: string,
  transformOptions?: JestTransformOptions,
): string {
  const hash = createHash('sha1')
  hash.update(cachePrefix)
  hash.update(sourceText)
  hash.update('\0')
  hash.update(sourcePath)
  hash.update('\0')
  hash.update(transformOptions?.supportsStaticESM ? '1' : '0')
  hash.update(transformOptions?.instrument ? '1' : '0')
  if (transformOptions?.configString) {
    hash.update('\0')
    hash.update(transformOptions.configString)
  }
  return hash.digest('hex')
}
