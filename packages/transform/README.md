# @bigorna/transform

Ultra-fast TypeScript & JavaScript compiler written in Zig.

- **ESM-only** output
- **ES2020+** input; minimum output **ES2020**
- `.d.ts` declarations always `*.d.ts`
- Single API: `transform(filename, sourceText, options?)`

## Install

```bash
npm install @bigorna/transform
```

## Usage

```ts
import { transform } from '@bigorna/transform'

const result = transform('input.ts', 'const x: number = 1')
// result.code, result.map, result.declaration, result.filename
```

## Scope

- `module.type` is `'esm'` only. CommonJS output is not supported.
- TypeScript `target` must be `es2020`, `es2022`, `es2024`, or `esnext`. Pre-ES2020 targets are rejected.
- Output minimum is ES2020.
