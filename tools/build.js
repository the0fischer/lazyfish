// pnpm build            : installer + portable exe (AHK script shipped next to an embedded AutoHotkey.exe)
// pnpm build -- --compile : same, but the backend is compiled to LazyFishBackend.exe first
// pnpm build -- --dir     : unpacked app only (fast check, no installer)
const fs = require('fs')
const path = require('path')
const { appDir, rel, toolsConfig, ensureAppDeps, log, run } = require('./lib')

const compile = process.argv.includes('--compile')
const dirOnly = process.argv.includes('--dir')

function node(script, args = []) {
  run(process.execPath, [rel('tools', script), ...args])
}

ensureAppDeps()
node('fetch-ahk.js')
node('gen-schema.js')
if (compile) node('compile-backend.js')
fs.mkdirSync(rel('build', 'backend'), { recursive: true })

const backendExe = rel('build', 'backend', 'LazyFishBackend.exe')
if (!fs.existsSync(backendExe)) {
  throw new Error('A compiled backend is required for a release build. Run pnpm build:compiled.')
}

log('building UI + Electron main')
run('pnpm', ['run', 'build:ui'], { cwd: appDir })
run('pnpm', ['run', 'build:electron'], { cwd: appDir })

log('packaging')
run('pnpm', ['exec', 'electron-builder', '--config', 'electron-builder.yml', ...(dirOnly ? ['--dir'] : [])], { cwd: appDir })

// Final layout: LazyFish.exe (launcher) + LazyFishBackend.exe + config.json + packages/ (Electron runtime).
const out = rel('release', 'LazyFish')
fs.rmSync(out, { recursive: true, force: true })
fs.mkdirSync(out, { recursive: true })
fs.renameSync(rel('build', 'electron', 'win-unpacked'), path.join(out, 'packages'))
fs.copyFileSync(backendExe, path.join(out, 'LazyFishBackend.exe'))
fs.copyFileSync(rel('config', 'app.json'), path.join(out, 'config.json'))
fs.copyFileSync(rel('LICENSE'), path.join(out, 'LICENSE'))
const c = toolsConfig().compile
run(rel(c.ahk2exe), ['/in', rel('tools', 'launcher.ahk'), '/out', path.join(out, 'LazyFish.exe'), '/bin', rel(c.bin), '/icon', rel(c.icon)])
log(`done -> ${out}`)
