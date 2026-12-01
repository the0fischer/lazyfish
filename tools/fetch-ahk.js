// pnpm fetch-ahk : puts AutoHotkeyU64.exe into resources/ahk so the app ships its own AutoHotkey.
// Uses the local install when present, otherwise downloads the official zip (config/tools.json).
const fs = require('fs')
const path = require('path')
const os = require('os')
const { rel, toolsConfig, log, run } = require('./lib')

async function main() {
  const cfg = toolsConfig().ahk
  const outDir = rel('resources', 'ahk')
  const target = path.join(outDir, cfg.exe)
  fs.mkdirSync(outDir, { recursive: true })

  if (fs.existsSync(target) && !process.argv.includes('--force')) {
    log(`already present: ${target}`)
    return
  }

  const installed = path.join(cfg.installedDir, cfg.exe)
  if (fs.existsSync(installed)) {
    fs.copyFileSync(installed, target)
    const lic = path.join(cfg.installedDir, 'license.txt')
    if (fs.existsSync(lic)) fs.copyFileSync(lic, path.join(outDir, 'AutoHotkey-license.txt'))
    log(`copied from ${installed}`)
    return
  }

  log(`downloading ${cfg.downloadUrl}`)
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'lazyfish-ahk-'))
  const zip = path.join(tmp, 'ahk.zip')
  const res = await fetch(cfg.downloadUrl)
  if (!res.ok) throw new Error(`download failed: ${res.status}`)
  fs.writeFileSync(zip, Buffer.from(await res.arrayBuffer()))
  run('powershell', ['-NoProfile', '-Command', `Expand-Archive -Force -Path '${zip}' -DestinationPath '${tmp}'`])
  const found = path.join(tmp, cfg.exe)
  if (!fs.existsSync(found)) throw new Error(`${cfg.exe} not found in the downloaded archive`)
  fs.copyFileSync(found, target)
  const lic = path.join(tmp, 'license.txt')
  if (fs.existsSync(lic)) fs.copyFileSync(lic, path.join(outDir, 'AutoHotkey-license.txt'))
  log(`downloaded to ${target}`)
}

main().catch((e) => {
  console.error(e)
  process.exit(1)
})
