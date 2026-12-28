import { describe, expect, it } from '@jest/globals'
import { buildCachePrefix, computeCacheKey, stableHash } from '../src/cache.js'
import { createTransformer } from '../src/transformer.js'
import { TRANSFORMER_VERSION, TRANSFORM_VERSION } from '../src/version.js'

describe('cache', () => {
  it('produces deterministic hashes and prefixes', () => {
    expect(stableHash({ a: 1 })).toBe(stableHash({ a: 1 }))
    expect(stableHash({ a: 1 })).not.toBe(stableHash({ a: 2 }))
    expect(buildCachePrefix({ sourcemap: false })).toBe(buildCachePrefix({ sourcemap: false }))
    expect(buildCachePrefix({ sourcemap: false })).not.toBe(buildCachePrefix({ sourcemap: true }))
  })

  it('includes @oxsun/jest and @oxsun/transform versions in the cache prefix', () => {
    expect(TRANSFORMER_VERSION).not.toBe('unknown')
    expect(TRANSFORM_VERSION).not.toBe('unknown')
    const prefix = buildCachePrefix({ sourcemap: false })
    expect(prefix).toContain(`@oxsun/jest:${TRANSFORMER_VERSION}:`)
    expect(prefix).toContain(`@oxsun/transform:${TRANSFORM_VERSION}:`)
  })

  it('computes deterministic cache keys that vary with inputs and options', () => {
    const t1 = createTransformer({ sourcemap: false })
    const t2 = createTransformer({ sourcemap: true })

    const base = t1.getCacheKey('export const a = 1', 'a.ts', { supportsStaticESM: true })
    const same = t1.getCacheKey('export const a = 1', 'a.ts', { supportsStaticESM: true })
    expect(base).toBe(same)

    expect(base).not.toBe(t2.getCacheKey('export const a = 1', 'a.ts', { supportsStaticESM: true }))
    expect(base).not.toBe(t1.getCacheKey('export const a = 2', 'a.ts', { supportsStaticESM: true }))
    expect(base).not.toBe(t1.getCacheKey('export const a = 1', 'b.ts', { supportsStaticESM: true }))
    expect(base).not.toBe(t1.getCacheKey('export const a = 1', 'a.ts', { supportsStaticESM: false }))
    expect(base).not.toBe(t1.getCacheKey('export const a = 1', 'a.ts', { supportsStaticESM: true, instrument: true }))
    expect(base).not.toBe(
      t1.getCacheKey('export const a = 1', 'a.ts', { supportsStaticESM: true, configString: '{"x":1}' }),
    )
  })

  it('uses prefix in computeCacheKey', () => {
    const prefix = buildCachePrefix({ sourcemap: false })
    const key = computeCacheKey(prefix, 'export const x = 1', 'x.ts', { supportsStaticESM: true })
    expect(key).toHaveLength(40)
  })
})
