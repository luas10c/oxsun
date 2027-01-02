import { createHash } from 'node:crypto'
import type { JestTransformOptions } from './types.js'
import { TRANSFORMER_VERSION, TRANSFORM_VERSION } from './version.js'

export { TRANSFORMER_VERSION, TRANSFORM_VERSION }

function canonicalStringify(value: unknown): string {
  if (value === null || typeof value !== 'object') return JSON.stringify(value) ?? ''
  if (Array.isArray(value)) return '[' + value.map(canonicalStringify).join(',') + ']'
  const obj = value as Record<string, unknown>
  const keys = Object.keys(obj).sort()
  const parts: string[] = []
  for (const k of keys) {
    const v = obj[k]
    if (v === undefined) continue
    parts.push(`${JSON.stringify(k)}:${canonicalStringify(v)}`)
  }
  return '{' + parts.join(',') + '}'
}

export function stableHash(value: unknown): string {
  return createHash('sha1').update(canonicalStringify(value)).digest('hex')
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
  if (transformOptions?.config?.rootDir) {
    hash.update('\0')
    hash.update(transformOptions.config.rootDir)
  }
  return hash.digest('hex')
}
