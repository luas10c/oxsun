import { access } from 'node:fs/promises'
import { isAbsolute, resolve } from 'node:path'
import { pathToFileURL } from 'node:url'
import type { TransformOptions } from '@bigorna/transform'

export interface VsonicConfig extends TransformOptions {
  outDir?: string
  stripLeadingPaths?: boolean
  cache?: boolean | string
  cacheDir?: string
  watch?: boolean
  quiet?: boolean
}

export type VsonicConfigFn = () => VsonicConfig | Promise<VsonicConfig>
export type UserConfigExport = VsonicConfig | Promise<VsonicConfig> | VsonicConfigFn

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

export async function loadConfig(customPath?: string, cwd: string = process.cwd()): Promise<VsonicConfig | null> {
  const target = customPath ?? 'vsonic.config.js'
  const fullPath = isAbsolute(target) ? target : resolve(cwd, target)
  if (!(await fileExists(fullPath))) return null

  try {
    const fileUrl = pathToFileURL(fullPath).href + `?t=${Date.now()}`
    const mod = await import(fileUrl)
    let conf = mod.default ?? mod
    if (typeof conf === 'function') {
      conf = await conf()
    }
    return (await conf) ?? {}
  } catch (err) {
    console.error(`vsonic: failed to load config from ${fullPath}:`, err)
    process.exit(1)
  }
}

export default defineConfig
