import { mkdtempSync, mkdirSync, rmSync, writeFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import vm from 'node:vm'
import { describe, expect, it } from '@jest/globals'
import defaultTransformer, {
  canInstrument,
  createTransformer,
  getCacheKey,
  process as processSource,
} from '../src/index.js'

describe('transformer', () => {
  it('exports default and named transformer members', () => {
    expect(canInstrument).toBe(false)
    expect(defaultTransformer.canInstrument).toBe(false)
    expect(typeof createTransformer).toBe('function')
    expect(typeof defaultTransformer.createTransformer).toBe('function')
    expect(typeof processSource).toBe('function')
    expect(typeof defaultTransformer.process).toBe('function')
    expect(typeof getCacheKey).toBe('function')
    expect(typeof defaultTransformer.getCacheKey).toBe('function')
  })

  it('transforms TypeScript with sourcemap by default', () => {
    const result = processSource('export const add = (a: number, b: number): number => a + b', 'math.ts')
    expect(result.code).toMatch(/export const add/)
    expect(result.code).not.toMatch(/: number/)
    expect(typeof result.map).toBe('string')
    const parsedMap = JSON.parse(result.map as string)
    expect(parsedMap.version).toBe(3)
  })

  it('omits map when sourcemap is false', () => {
    const transformer = createTransformer({ sourcemap: false })
    const result = transformer.process('export const value: string = "ok"', 'value.ts')
    expect(result.code).toMatch(/export const value\s*=\s*"ok"/)
    expect(result.map).toBeUndefined()
  })

  it('transforms TSX with automatic React runtime', () => {
    const transformer = createTransformer({
      jsc: {
        transform: {
          react: { runtime: 'automatic' },
        },
      },
      sourcemap: false,
    })
    const result = transformer.process(
      'export const Hello = (name: string) => <div>{name}</div>',
      'Hello.tsx',
    )
    expect(result.code).toMatch(/_jsx\("div"/)
    expect(result.code).not.toMatch(/: string/)
  })

  it('transforms plain JS, JSX and MJS files', () => {
    const transformer = createTransformer({ sourcemap: false })
    expect(transformer.process('export const x = 1 + 2', 'plain.js').code).toMatch(/export const x/)
    expect(transformer.process('export const El = () => <span />', 'el.jsx').code).toMatch(/span/)
    expect(transformer.process('export const m = 7', 'mod.mjs').code).toMatch(/export const m/)
  })

  it('resolves @oxsun/jest via require.resolve', () => {
    const require = createRequire(import.meta.url)
    expect(require.resolve('@oxsun/jest')).toMatch(/packages[\\/]jest[\\/]dist[\\/]index\.js$/)
  })

  it('strips type annotations from private class fields', () => {
    const transformer = createTransformer({ sourcemap: false })
    const source = [
      'class A {',
      "  #a: string = ''",
      '  #b: Foo | null = null',
      '  #c?: number',
      '  #d: Map<string, number> = new Map()',
      '}',
    ].join('\n')
    const result = transformer.process(source, 'private-fields.ts')
    expect(result.code).not.toMatch(/: string/)
    expect(result.code).not.toMatch(/Foo \| null/)
    expect(result.code).not.toMatch(/: number/)
    expect(result.code).not.toMatch(/Map<string, number>/)
    expect(result.code).toMatch(/#a\s*=\s*''/)
    expect(result.code).toMatch(/#b\s*=\s*null/)
    expect(result.code).toMatch(/#c;?\n/)
    expect(result.code).toMatch(/#d\s*=\s*new Map\(\)/)
    expect(() => new vm.Script(result.code)).not.toThrow()
  })

  it('preserves parentheses around assignment expressions inside await', () => {
    const transformer = createTransformer({ sourcemap: false })
    const source = [
      'async function load(filePath: string, state: unknown) {',
      '  let persistedDocumentPromise: Promise<object> | undefined',
      '  let cachedDocumentPromise: Promise<object> | undefined',
      '  const document = filePath',
      '    ? await (persistedDocumentPromise ??= (async () => {',
      '        return {}',
      '      })())',
      '    : await (cachedDocumentPromise ??= getOpenAPIDocument(state))',
      '  return document',
      '}',
    ].join('\n')
    const result = transformer.process(source, 'await-assign.ts')
    expect(result.code).toMatch(/await \(persistedDocumentPromise \?\?=/)
    expect(result.code).toMatch(/await \(cachedDocumentPromise \?\?= getOpenAPIDocument\(state\)\)/)
    expect(() => new vm.Script(result.code)).not.toThrow()
  })

  it('strips types in multiline arrow functions with defaults', () => {
    const transformer = createTransformer({ sourcemap: false })
    const source = [
      'function makeHandler(cfg = {}) {',
      '  const ctx = init(cfg)',
      '',
      '  const handle = (',
      '    a: Kind,',
      '    b: string,',
      '    c: Extra = {}',
      '  ) => {',
      '    return { a, b, c, ctx }',
      '  }',
      '  return handle',
      '}',
    ].join('\n')
    const result = transformer.process(source, 'handler.ts')
    expect(result.code).not.toMatch(/: Kind/)
    expect(result.code).not.toMatch(/: string/)
    expect(result.code).not.toMatch(/: Extra/)
    expect(result.code).toMatch(/c\s*=\s*\{\}/)
    expect(() => new vm.Script(result.code)).not.toThrow()
  })

  it('handles class methods named set and get with return types and accessors', () => {
    const transformer = createTransformer({ sourcemap: false })
    const source = [
      'class Box {',
      '  _val = 0',
      "  set(k: 'mode', v: boolean): this",
      '  set(k: string, v: unknown): this {',
      '    return this',
      '  }',
      "  get(k: 'mode'): boolean",
      '  get(k: string): unknown {',
      '    return k',
      '  }',
      '  get val(): number {',
      '    return this._val',
      '  }',
      '  set val(v: number) {',
      '    this._val = v',
      '  }',
      '}',
    ].join('\n')
    const result = transformer.process(source, 'box.ts')
    expect(result.code).not.toMatch(/: this/)
    expect(result.code).not.toMatch(/: unknown/)
    expect(result.code).not.toMatch(/: number/)
    expect(result.code).not.toMatch(/: string/)
    expect(result.code).not.toMatch(/: boolean/)
    expect(() => new vm.Script(result.code)).not.toThrow()
  })

  it('preserves await and statement keywords after types and assertions without semicolons', () => {
    const transformer = createTransformer({ sourcemap: false })
    const source = [
      'async function run(a: unknown, fn: (x: unknown) => Promise<void>, opt?: () => void) {',
      '  let t: any',
      '  await Promise.resolve(t)',
      '  let u: string | undefined',
      '  await Promise.resolve(u)',
      '  const x = a as MyType',
      '  await fn(x)',
      '  let e: Error',
      '  e = a as Error',
      '  await fn(e)',
      '  const y = a satisfies MyType',
      '  await fn(y)',
      '  const z = opt!',
      '  await z()',
      '}',
    ].join('\n')
    const result = transformer.process(source, 'asi-await.ts')
    expect(result.code).toMatch(/await Promise\.resolve\(t\)/)
    expect(result.code).toMatch(/await Promise\.resolve\(u\)/)
    expect(result.code).toMatch(/await fn\(x\)/)
    expect(result.code).toMatch(/await fn\(e\)/)
    expect(result.code).toMatch(/await fn\(y\)/)
    expect(result.code).toMatch(/await z\(\)/)
    expect(() => new vm.Script(result.code)).not.toThrow()
  })

  it('strips type annotations from catch clause bindings', () => {
    const transformer = createTransformer({ sourcemap: false })
    const cases = [
      'try { doSomething() } catch (error: unknown) { handleError(error) }',
      'try { doSomething() } catch (error: any) { handleError(error) }',
      'try { doSomething() } catch (err) { handleError(err) }',
      'try { doSomething() } catch { handleError() }',
      'try { a() } catch (error: unknown) { b(error) } finally { c() }',
    ]
    for (const source of cases) {
      const result = transformer.process(source, 'catch.ts')
      expect(result.code).not.toMatch(/: unknown/)
      expect(result.code).not.toMatch(/: any/)
      expect(result.code).not.toMatch(/catch\s*\([^)]*:/)
      expect(() => new vm.Script(result.code)).not.toThrow()
    }
  })

  describe('relative jsc.paths resolution', () => {
    const makeTempProject = (tsconfig?: Record<string, unknown>) => {
      const root = mkdtempSync(join(tmpdir(), 'oxsun-jest-paths-'))
      mkdirSync(join(root, 'src', 'foo'), { recursive: true })
      mkdirSync(join(root, 'tests'), { recursive: true })
      if (tsconfig) {
        writeFileSync(join(root, 'tsconfig.json'), JSON.stringify(tsconfig, null, 2))
      }
      return root
    }

    it('resolves relative paths against Jest rootDir without needing tsconfig.json', () => {
      const root = makeTempProject()
      try {
        const transformer = createTransformer({
          jsc: { paths: { '#/*': ['./src/*'] } },
          sourcemap: false,
        })

        const fromTests = transformer.process(
          "import { generateSalt } from '#/generateSalt'\nexport { generateSalt }\n",
          join(root, 'tests', 'generateSalt.test.ts'),
          { config: { rootDir: root } },
        )
        expect(fromTests.code).toContain('"../src/generateSalt"')

        const fromSrc = transformer.process(
          "import { computeVerifier } from '#/computeVerifier'\nexport { computeVerifier }\n",
          join(root, 'src', 'verifyPassword.ts'),
          { config: { rootDir: root } },
        )
        expect(fromSrc.code).toContain('"./computeVerifier"')

        const fromNested = transformer.process(
          "import { computeVerifier } from '#/computeVerifier'\nexport { computeVerifier }\n",
          join(root, 'src', 'foo', 'bar.ts'),
          { config: { rootDir: root } },
        )
        expect(fromNested.code).toContain('"../computeVerifier"')
      } finally {
        rmSync(root, { recursive: true, force: true })
      }
    })

    it('ignores tsconfig.json when resolving relative paths', () => {
      const root = makeTempProject({
        compilerOptions: {
          baseUrl: './other',
          paths: { '#/*': ['./other/*'] },
        },
      })
      const subRoot = join(root, 'subpkg')
      mkdirSync(join(subRoot, 'tests'), { recursive: true })
      mkdirSync(join(subRoot, 'src'), { recursive: true })
      try {
        const transformer = createTransformer({
          jsc: { paths: { '#/*': ['./src/*'] } },
          sourcemap: false,
        })

        const fromSubTests = transformer.process(
          "import { generateSalt } from '#/generateSalt'\nexport { generateSalt }\n",
          join(subRoot, 'tests', 'generateSalt.test.ts'),
          { config: { rootDir: subRoot } },
        )
        expect(fromSubTests.code).toContain('"../src/generateSalt"')
      } finally {
        rmSync(root, { recursive: true, force: true })
      }
    })

    it('honors explicit absolute jsc.baseUrl', () => {
      const root = makeTempProject({
        compilerOptions: {
          baseUrl: './other',
          paths: { '#/*': ['./src/*'] },
        },
      })
      try {
        const transformer = createTransformer({
          jsc: {
            baseUrl: root,
            paths: { '#/*': ['./src/*'] },
          },
          sourcemap: false,
        })

        const fromTests = transformer.process(
          "import { generateSalt } from '#/generateSalt'\nexport { generateSalt }\n",
          join(root, 'tests', 'generateSalt.test.ts'),
        )
        expect(fromTests.code).toContain('"../src/generateSalt"')
      } finally {
        rmSync(root, { recursive: true, force: true })
      }
    })

    it('falls back to Jest transformOptions.config.rootDir when no tsconfig.json is found', () => {
      const root = makeTempProject()
      try {
        const transformer = createTransformer({
          jsc: { paths: { '#/*': ['./src/*'] } },
          sourcemap: false,
        })

        const fromTests = transformer.process(
          "import { generateSalt } from '#/generateSalt'\nexport { generateSalt }\n",
          join(root, 'tests', 'generateSalt.test.ts'),
          { config: { rootDir: root } },
        )
        expect(fromTests.code).toContain('"../src/generateSalt"')

        const fromSrc = transformer.process(
          "import { computeVerifier } from '#/computeVerifier'\nexport { computeVerifier }\n",
          join(root, 'src', 'verifyPassword.ts'),
          { config: { rootDir: root } },
        )
        expect(fromSrc.code).toContain('"./computeVerifier"')

        const fromNested = transformer.process(
          "import { computeVerifier } from '#/computeVerifier'\nexport { computeVerifier }\n",
          join(root, 'src', 'foo', 'bar.ts'),
          { config: { rootDir: root } },
        )
        expect(fromNested.code).toContain('"../computeVerifier"')
      } finally {
        rmSync(root, { recursive: true, force: true })
      }
    })

    it('includes transformOptions.config.rootDir in cache key', () => {
      const transformer = createTransformer({ sourcemap: false })
      const keyA = transformer.getCacheKey('export const x = 1', 'tests/a.ts', {
        config: { rootDir: '/project-a' },
      })
      const keyB = transformer.getCacheKey('export const x = 1', 'tests/a.ts', {
        config: { rootDir: '/project-b' },
      })
      expect(keyA).not.toBe(keyB)
    })
  })
})
