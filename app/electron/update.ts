import { execFile, spawn } from 'node:child_process'
import crypto from 'node:crypto'
import fs from 'node:fs'
import http from 'node:http'
import https from 'node:https'
import os from 'node:os'
import path from 'node:path'
import { Transform } from 'node:stream'
import { pipeline } from 'node:stream/promises'
import { promisify } from 'node:util'

// Update flow: version.txt on main says whether something newer exists (cheap check); installing reads the GitHub releases
// list, downloads the release zip, checks it, and hands the file swap to a detached helper that restarts the app.
const REPO = 'the0fischer/lazyfish'
export const RELEASES_URL = `https://github.com/${REPO}/releases/`
const VERSION_URL = process.env.LAZYFISH_VERSION_URL ?? `https://raw.githubusercontent.com/${REPO}/main/version.txt`
// The listing (not /releases/latest) because the releases are marked pre-release. The env override is for local testing only.
const RELEASES_API = process.env.LAZYFISH_RELEASES_API ?? `https://api.github.com/repos/${REPO}/releases?per_page=20`
const MAX_BYTES = 1.5 * 1024 ** 3
// Keep in step with tools/zip-release.js.
const REQUIRED = ['LazyFish.exe', 'LazyFishBackend.exe', 'packages/LazyFishApp.exe', 'packages/resources/app.asar']

export interface UpdateState {
  version: string
  stage: 'available' | 'downloading' | 'installing' | 'failed'
  percent?: number
  error?: string
}

const parse = (v: string) => (/^\d+(\.\d+){0,3}$/.test(v.trim()) ? v.trim().split('.').map(Number) : null)

/** True only when both are plain dotted numbers and `remote` is higher; anything else (HTML error page, garbage) is "no update". */
export function isNewer(remote: string, local: string) {
  const r = parse(remote)
  const l = parse(local)
  if (!r || !l) return false
  for (let i = 0; i < Math.max(r.length, l.length); i++) {
    const d = (r[i] ?? 0) - (l[i] ?? 0)
    if (d !== 0) return d > 0
  }
  return false
}

/** "beta-v1.3.2" -> "1.3.2" */
export const tagVersion = (tag: string) => /\d+(?:\.\d+){1,3}/.exec(tag)?.[0] ?? ''

/** The newer version string, or null when up to date / offline / unreadable. Never throws. */
export async function checkForUpdate(current: string): Promise<string | null> {
  try {
    const res = await fetch(VERSION_URL, { signal: AbortSignal.timeout(8000), cache: 'no-store' })
    if (!res.ok) return null
    const remote = (await res.text()).trim()
    return isNewer(remote, current) ? remote : null
  } catch {
    return null
  }
}

interface Asset {
  name: string
  browser_download_url: string
  size: number
  digest?: string | null
}

async function findRelease(current: string) {
  const res = await fetch(RELEASES_API, { headers: { Accept: 'application/vnd.github+json' }, signal: AbortSignal.timeout(10000) })
  if (!res.ok) throw new Error(`GitHub answered ${res.status}`)
  const list = (await res.json()) as { tag_name: string; draft: boolean; assets: Asset[] }[]
  let best: { version: string; asset: Asset } | null = null
  for (const r of list) {
    const version = tagVersion(r.tag_name)
    const asset = r.assets.find((a) => /^LazyFish.*\.zip$/i.test(a.name))
    if (r.draft || !asset || !isNewer(version, current)) continue
    if (!best || isNewer(version, best.version)) best = { version, asset }
  }
  if (!best) throw new Error('The new release is not published on GitHub yet')
  return best
}

function trustedDownload(raw: string) {
  if (process.env.LAZYFISH_RELEASES_API) return true
  try {
    const u = new URL(raw)
    return u.protocol === 'https:' && u.hostname === 'github.com' && u.pathname.startsWith(`/${REPO}/releases/download/`)
  } catch {
    return false
  }
}

// GitHub serves release assets through a redirect to its CDN; only follow it to GitHub hosts.
function trustedRedirect(raw: string) {
  if (process.env.LAZYFISH_RELEASES_API) return true
  try {
    const u = new URL(raw)
    const on = (h: string) => u.hostname === h || u.hostname.endsWith(`.${h}`)
    return u.protocol === 'https:' && (on('github.com') || on('githubusercontent.com'))
  } catch {
    return false
  }
}

// Plain http(s) rather than fetch: undici asserts (and kills the main process) when its stream is paused for backpressure on a big download.
function open(url: string, hops = 0): Promise<http.IncomingMessage> {
  return new Promise((resolve, reject) => {
    const req = (url.startsWith('https:') ? https : http).get(url, { headers: { 'User-Agent': 'LazyFish-updater' } }, (res) => {
      const next = res.headers.location
      if (res.statusCode && res.statusCode >= 300 && res.statusCode < 400 && next) {
        res.resume()
        const target = new URL(next, url).href
        if (hops >= 5 || !trustedRedirect(target)) return reject(new Error('Unexpected redirect'))
        return resolve(open(target, hops + 1))
      }
      if (res.statusCode !== 200) {
        res.resume()
        return reject(new Error(`Download failed (${res.statusCode})`))
      }
      resolve(res)
    })
    req.setTimeout(30000, () => req.destroy(new Error('Download timed out')))
    req.on('error', reject)
  })
}

async function download(asset: Asset, dest: string, onPercent: (p: number) => void) {
  if (!trustedDownload(asset.browser_download_url)) throw new Error('Unexpected download address')
  const res = await open(asset.browser_download_url)
  const total = Number(res.headers['content-length']) || asset.size || 0
  if (total > MAX_BYTES) throw new Error('Download is too large')
  const hash = crypto.createHash('sha256')
  let got = 0
  let last = -1
  const tap = new Transform({
    transform(chunk: Buffer, _enc, cb) {
      hash.update(chunk)
      got += chunk.length
      if (got > MAX_BYTES) return cb(new Error('Download is too large'))
      const p = total ? Math.floor((got * 100) / total) : 0
      if (p !== last) onPercent((last = p))
      cb(null, chunk)
    },
  })
  await pipeline(res, tap, fs.createWriteStream(dest))
  // GitHub publishes a sha256 for every asset; verify it when present.
  const want = asset.digest?.startsWith('sha256:') ? asset.digest.slice(7).toLowerCase() : ''
  if (want && hash.digest('hex') !== want) throw new Error('The download is corrupt (checksum mismatch)')
}

async function extract(zip: string, dir: string) {
  const tar = path.join(process.env.SystemRoot ?? 'C:\\Windows', 'System32', 'tar.exe')
  await promisify(execFile)(tar, ['-xf', zip, '-C', dir])
  const roots = [dir, ...fs.readdirSync(dir, { withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => path.join(dir, d.name))]
  const root = roots.find((r) => REQUIRED.every((f) => fs.existsSync(path.join(r, f))))
  if (!root) throw new Error('The update package is missing files')
  return root
}

// Runs detached after the app quits: waits for it, swaps the exes + packages/ (config.json only if missing, data lives
// elsewhere), rolls back on any failure, then starts the launcher again.
const HELPER = `param([string]$Root, [string]$New, [string]$Log)
$ErrorActionPreference = 'Stop'
# The app was started with packages/ as its working directory and we inherit it, which would block renaming that folder.
Set-Location $env:TEMP
[Environment]::CurrentDirectory = $env:TEMP
function Log($m) { Add-Content -Path $Log -Value ("{0} {1}" -f (Get-Date -Format s), $m) }
$exes = 'LazyFish.exe', 'LazyFishBackend.exe'
$pk = Join-Path $Root 'packages'
$pkOld = Join-Path $Root 'packages.old'
try {
  Log "update: waiting for LazyFish to exit"
  $until = (Get-Date).AddSeconds(30)
  do {
    $running = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith($Root, [StringComparison]::OrdinalIgnoreCase) })
    if ($running.Count -eq 0) { break }
    Start-Sleep -Milliseconds 500
  } while ((Get-Date) -lt $until)
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  Start-Sleep -Seconds 1
  if (Test-Path $pkOld) { Remove-Item $pkOld -Recurse -Force }
  foreach ($f in $exes) { Copy-Item (Join-Path $Root $f) (Join-Path $Root "$f.old") -Force }
  $swapped = $false
  try {
    for ($i = 0; ; $i++) {
      try { Rename-Item -LiteralPath $pk -NewName 'packages.old'; break } catch { if ($i -ge 15) { throw }; Start-Sleep -Seconds 1 }
    }
    $swapped = $true
    Move-Item (Join-Path $New 'packages') $pk
    foreach ($f in $exes) { Copy-Item (Join-Path $New $f) (Join-Path $Root $f) -Force }
    foreach ($f in 'config.json', 'LICENSE') {
      if ((Test-Path (Join-Path $New $f)) -and -not (Test-Path (Join-Path $Root $f))) { Copy-Item (Join-Path $New $f) (Join-Path $Root $f) }
    }
    Log "update: applied"
  } catch {
    Log "update: failed, rolling back: $_"
    if ($swapped) {
      if (Test-Path $pk) { Remove-Item $pk -Recurse -Force -ErrorAction SilentlyContinue }
      Rename-Item -LiteralPath $pkOld -NewName 'packages'
    }
    foreach ($f in $exes) { Copy-Item (Join-Path $Root "$f.old") (Join-Path $Root $f) -Force }
  }
  foreach ($f in $exes) { Remove-Item (Join-Path $Root "$f.old") -Force -ErrorAction SilentlyContinue }
  Remove-Item $pkOld -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item $New -Recurse -Force -ErrorAction SilentlyContinue
} catch { Log "update: error: $_" }
Start-Process (Join-Path $Root 'LazyFish.exe')
`

/**
 * cmd.exe command line that starts the helper as an independent process. spawn({ detached }) can't do it: Windows PowerShell
 * exits at once when started without a console. `start` returns as soon as PowerShell is launched. Paths are quoted by hand
 * (the command line goes to cmd verbatim) so folders with spaces work; `"` and `%` can't be quoted safely, so they are refused.
 */
export function helperCommandLine(script: string, root: string, newRoot: string, log: string) {
  const q = (p: string) => {
    if (/["%]/.test(p)) throw new Error(`Can't update from a folder whose path contains " or %: ${p}`)
    return `"${p}"`
  }
  const ps = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden'
  return `/d /s /c "start "" /b powershell.exe ${ps} -File ${q(script)} -Root ${q(root)} -New ${q(newRoot)} -Log ${q(log)}"`
}

/** Downloads + verifies + stages the newest release, then starts the helper. Resolves once the app should quit. Throws a readable Error. */
export async function installUpdate(current: string, installRoot: string, onState: (s: Omit<UpdateState, 'version'>) => void) {
  const log = path.join(os.tmpdir(), 'lazyfish-update.log')
  const note = (m: string) => fs.appendFileSync(log, `${new Date().toISOString().slice(0, 19)} app: ${m}
`)
  note(`update requested (current ${current}, install dir ${installRoot})`)
  onState({ stage: 'downloading', percent: 0 })
  const { version, asset } = await findRelease(current)
  note(`downloading ${asset.name}`)
  const work = path.join(os.tmpdir(), 'lazyfish-update')
  fs.rmSync(work, { recursive: true, force: true })
  fs.mkdirSync(path.join(work, 'new'), { recursive: true })
  const zip = path.join(work, 'update.zip')
  await download(asset, zip, (percent) => onState({ stage: 'downloading', percent }))
  note('downloaded + verified, extracting')
  onState({ stage: 'installing' })
  const newRoot = await extract(zip, path.join(work, 'new'))
  fs.rmSync(zip)
  const script = path.join(work, 'apply-update.ps1')
  fs.writeFileSync(script, HELPER)
  note('starting helper')
  const launcher = spawn('cmd.exe', [helperCommandLine(script, installRoot, newRoot, log)], {
    cwd: os.tmpdir(), // not packages/, which the helper has to rename
    stdio: 'ignore',
    windowsHide: true,
    windowsVerbatimArguments: true,
  })
  // cmd exits only after `start` has launched PowerShell. Quitting any earlier races the helper's start, and the helper is what relaunches the app.
  await new Promise<void>((resolve, reject) => {
    launcher.once('error', reject)
    launcher.once('exit', (code) => (code === 0 ? resolve() : reject(new Error(`could not start the update helper (code ${code})`))))
  })
  note('helper launched, quitting')
  return version
}
