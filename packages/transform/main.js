import { transform } from './dist/main.js'

const { code, map, declaration } = await transform('./main.ts', { typescript: true })
console.log('code', code)
