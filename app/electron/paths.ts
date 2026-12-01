import { app } from 'electron'
import fs from 'node:fs'
import path from 'node:path'

export interface WindowConfig {
  width: number
  height: number
  /** The UI is designed at width x height; the window is shown zoomed by this factor. */
  scale: number
  frame: boolean
  transparent: boolean
  resizable: boolean
  backgroundColor: string
}

export interface BackendConfig {
  mode: 'auto' | 'ahk' | 'exe'
  requestTimeoutMs: number
  restartOnCrash: boolean
}

export interface AppConfig {
  window: WindowConfig
  backend: BackendConfig
}

export interface Paths {
  packaged: boolean
  root: string
  dirs: { ahk: string; backend: string; compiled: string; config: string; data: string; images: string }
  ahkExe: string
  script: string
  compiledExe: string
  appConfig: string
}

// Repo root in dev: app/electron-dist -> app -> repo.
export function repoRoot(): string {
  return path.resolve(__dirname, '..', '..')
}

// Resolves every file the shell needs, in dev (repo checkout) and packaged (resources/) layouts.
export function resolvePaths(): Paths {
  const packaged = app.isPackaged
  // Packaged: LazyFish.exe (launcher), LazyFishBackend.exe and config.json sit next to the packages/ folder holding this app.
  const root = packaged ? path.resolve(path.dirname(process.execPath), '..') : repoRoot()

  const dirs = {
    ahk: path.join(root, packaged ? 'ahk' : path.join('resources', 'ahk')),
    backend: path.join(root, 'backend'),
    compiled: packaged ? root : path.join(root, 'build', 'backend'),
    config: packaged ? root : path.join(root, 'config'),
    data: packaged ? path.join(app.getPath('userData'), 'data') : path.join(repoRoot(), 'data'),
    images: path.join(repoRoot(), 'images'),
  }

  return {
    packaged,
    root,
    dirs,
    ahkExe: path.join(dirs.ahk, 'AutoHotkeyU64.exe'),
    script: path.join(dirs.backend, 'LazyFish.ahk'),
    compiledExe: path.join(dirs.compiled, 'LazyFishBackend.exe'),
    appConfig: path.join(dirs.config, packaged ? 'config.json' : 'app.json'),
  }
}

export function readAppConfig(p: Paths): AppConfig {
  const defaults: AppConfig = {
    window: {
      width: 502,
      height: 308,
      scale: 2,
      frame: false,
      transparent: true,
      resizable: false,
      backgroundColor: '#00000000',
    },
    backend: { mode: 'auto', requestTimeoutMs: 8000, restartOnCrash: true },
  }
  try {
    const user = JSON.parse(fs.readFileSync(p.appConfig, 'utf8')) as Partial<AppConfig>
    return {
      window: { ...defaults.window, ...user.window },
      backend: { ...defaults.backend, ...user.backend },
    }
  } catch {
    return defaults
  }
}
