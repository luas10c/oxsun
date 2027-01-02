# `@oxsun/jest`

Ultra-fast Jest transformer powered by [`@oxsun/transform`](../transform) (written in Zig).

Same idea as `@swc/jest`, built for minimal JS overhead:
- Calls native `transformSync` directly (zero async/thread-pool scheduling overhead per file, since Jest already parallelizes across workers).
- Pre-computes per-extension transform options and config hash once in `createTransformer()`.
- Suffix-based extension classification (`.ts`, `.cts`, `.tsx`, `.js`, `.mjs`, `.cjs`, `.jsx`) with zero regex or `path.extname` allocations on the hot path.
- Zero extra runtime dependencies besides `@oxsun/transform`.

> **Note:** `@oxsun/transform` is currently ESM-only. Use this transformer with Jest's native ESM mode (`NODE_OPTIONS=--experimental-vm-modules jest`).

## Installation

```bash
npm install -D @oxsun/jest
```

## Usage

In `jest.config.js` / `jest.config.mjs`:

```js
export default {
  extensionsToTreatAsEsm: ['.ts', '.tsx'],
  transform: {
    '^.+\\.(t|j)sx?$': '@oxsun/jest',
  },
}
```

With custom `@oxsun/transform` options:

```js
export default {
  extensionsToTreatAsEsm: ['.ts', '.tsx'],
  transform: {
    '^.+\\.(t|j)sx?$': [
      '@oxsun/jest',
      {
        jsc: {
          target: 'es2022',
          transform: {
            react: {
              runtime: 'automatic',
            },
          },
        },
        sourcemap: true,
      },
    ],
  },
}
```

### Path aliases (`jsc.paths`)

You can configure relative `jsc.paths` directly without `baseUrl` or absolute path workarounds:

```js
export default {
  extensionsToTreatAsEsm: ['.ts', '.tsx'],
  transform: {
    '^.+\\.(t|j)sx?$': [
      '@oxsun/jest',
      {
        jsc: {
          paths: { '#/*': ['./src/*'] },
        },
      },
    ],
  },
}
```

When resolving relative `paths` targets, `@oxsun/transform` uses the following resolution order (no filesystem `tsconfig.json` or `jest.config.js` search):

1. **Explicit `jsc.baseUrl`** if provided (absolute paths are used directly; relative paths are resolved against Jest's `rootDir` or `process.cwd()`).
2. **Jest `rootDir`** passed via `transformOptions.config.rootDir`.
3. **`process.cwd()`** as the last fallback.

The transformer never resolves relative targets against the filesystem root. Rewritten specifiers are emitted as relative POSIX paths from the importing file's directory.

### Programmatic API

```ts
import { createTransformer } from '@oxsun/jest'

const transformer = createTransformer({
  jsc: { target: 'es2022' },
  sourcemap: true,
})

const { code, map } = transformer.process('export const x: number = 1', 'file.ts')
const key = transformer.getCacheKey('export const x: number = 1', 'file.ts', {
  supportsStaticESM: true,
})
```
