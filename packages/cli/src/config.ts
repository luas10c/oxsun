import { access } from 'node:fs/promises'
import { isAbsolute, resolve } from 'node:path'
import { pathToFileURL } from 'node:url'
import type { TransformOptions } from '@oxsun/transform'

export interface Config extends TransformOptions {
  outDir?: string
  stripLeadingPaths?: boolean
  cache?: boolean | string
  cacheDir?: string
  watch?: boolean
  quiet?: boolean
}

export type ConfigFn = () => Config | Promise<Config>
export type UserConfigExport = Config | Promise<Config> | ConfigFn

export function defineConfig(config: UserConfigExport): UserConfigExport {
  return config
}

async function fileExists(path: string): Promise<boolean> {
  try {
    await access(path)
    return true
  } catch {
    return false
  }
}

export async function loadConfig(customPath?: string, cwd: string = process.cwd()): Promise<Config | null> {
  const candidates = customPath ? [customPath] : ['oxsun.config.js', 'dyndot.config.js']
  let fullPath: string | null = null
  for (const target of candidates) {
    const p = isAbsolute(target) ? target : resolve(cwd, target)
    if (await fileExists(p)) {
      fullPath = p
      break
    }
  }
  if (!fullPath) return null

  try {
    const fileUrl = pathToFileURL(fullPath).href + `?t=${Date.now()}`
    const mod = await import(fileUrl)
    let conf = mod.default ?? mod
    if (typeof conf === 'function') {
      conf = await conf()
    }
    return (await conf) ?? {}
  } catch (err) {
    console.error(`dyndot: failed to load config from ${fullPath}:`, err)
    process.exit(1)
  }
}

export default defineConfig
