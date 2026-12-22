import { createRequire } from 'node:module'
import { join } from 'node:path'

const require = createRequire(import.meta.url)

const { transform } = require('./zig-out/transform.node')

const start = performance.now()
const { code, map, declaration } = await transform(join(import.meta.dirname, 'ex01.ts'))
const end = performance.now()
const total = (end - start).toFixed(2)

console.log('code', code)
console.log('map', map)
console.log('declaration', declaration)
console.log(`Completed: ${total}ms\n`)
