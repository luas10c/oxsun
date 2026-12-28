import { createRequire } from 'node:module'

const require = createRequire(import.meta.url)

function readPackageVersion(specifier: string): string {
  try {
    const pkg = require(specifier) as { version?: unknown }
    return typeof pkg.version === 'string' ? pkg.version : 'unknown'
  } catch {
    return 'unknown'
  }
}

export const TRANSFORMER_VERSION = readPackageVersion('@oxsun/jest/package.json')
export const TRANSFORM_VERSION = readPackageVersion('@oxsun/transform/package.json')
