const fs = require('fs')
const path = require('path')
const { spawnSync } = require('child_process')

const root = path.resolve(__dirname, '..')
const appDir = path.join(root, 'app')

function rel(...p) {
  return path.join(root, ...p)
}

function toolsConfig() {
  return JSON.parse(fs.readFileSync(rel('config', 'tools.json'), 'utf8'))
}

function log(msg) {
  console.log(`[tools] ${msg}`)
}

const shims = new Set(['pnpm', 'npm', 'npx'])

function run(cmd, args, opts = {}) {
  log(`> ${cmd} ${args.join(' ')}`)
  // .cmd shims (pnpm/npm/npx) need a shell on Windows; real executables must not use one
  // (paths with spaces, like "C:\Program Files", break otherwise).
  const shell = process.platform === 'win32' && shims.has(cmd)
  const r = spawnSync(cmd, args, { stdio: 'inherit', shell, ...opts })
  if (r.error) throw r.error
  if (r.status !== 0) {
    throw new Error(`${cmd} exited with ${r.status}`)
  }
}

function ensureAppDeps() {
  if (!fs.existsSync(path.join(appDir, 'node_modules', 'electron'))) {
    log('installing app dependencies')
    run('pnpm', ['install'], { cwd: appDir })
  }
  // pnpm skips Electron's postinstall download unless builds are approved; make sure the binary exists.
  if (!fs.existsSync(path.join(appDir, 'node_modules', 'electron', 'dist'))) {
    log('downloading the Electron binary')
    run(process.execPath, [path.join(appDir, 'node_modules', 'electron', 'install.js')], { cwd: appDir })
  }
}

module.exports = { root, appDir, rel, toolsConfig, log, run, ensureAppDeps }
