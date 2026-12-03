// pnpm zip : release/LazyFish -> release/LazyFish-beta-v<version>.zip, after checking every file the app needs is there.
// The auto-updater (app/electron/update.ts) unpacks this zip, so the layout (one top-level LazyFish/ folder) matters.
const fs = require('fs')
const path = require('path')
const { execFileSync } = require('child_process')
const { rel, log } = require('./lib')

const REQUIRED = ['LazyFish.exe', 'LazyFishBackend.exe', 'config.json', 'LICENSE', 'packages/LazyFishApp.exe', 'packages/resources/app.asar']
const dir = rel('release', 'LazyFish')
const missing = REQUIRED.filter((f) => !fs.existsSync(path.join(dir, f)))
if (missing.length) throw new Error(`release/LazyFish is missing: ${missing.join(', ')}. Run pnpm build:compiled first.`)

const version = fs.readFileSync(rel('version.txt'), 'utf8').trim()
const out = rel('release', `LazyFish-beta-v${version}.zip`)
fs.rmSync(out, { force: true })
// Windows' bsdtar writes zips with -a; the folder name inside the zip is LazyFish/.
execFileSync(path.join(process.env.SystemRoot || 'C:\Windows', 'System32', 'tar.exe'), ['-a', '-cf', out, '-C', rel('release'), 'LazyFish'])
log(`done -> ${out} (${(fs.statSync(out).size / 1024 / 1024).toFixed(0)} MB)`)
