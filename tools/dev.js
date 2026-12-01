// pnpm dev : Vite dev server + Electron (hot reload for the React UI, real AHK backend).
const { spawn } = require('child_process')
const net = require('net')
const path = require('path')
const { appDir, ensureAppDeps, log, run } = require('./lib')

const port = 5173

function waitForPort(timeoutMs = 30000) {
  const started = Date.now()
  return new Promise((resolve, reject) => {
    const tryOnce = () => {
      const s = net.connect(port, 'localhost')
      s.on('connect', () => {
        s.destroy()
        resolve()
      })
      s.on('error', () => {
        s.destroy()
        if (Date.now() - started > timeoutMs) reject(new Error('vite did not start'))
        else setTimeout(tryOnce, 250)
      })
    }
    tryOnce()
  })
}

async function main() {
  ensureAppDeps()
  run('pnpm', ['run', 'build:electron'], { cwd: appDir })
  const vite = spawn('pnpm', ['exec', 'vite'], { cwd: appDir, stdio: 'inherit', shell: true })
  await waitForPort()
  log('starting electron')
  const electronBin = require(path.join(appDir, 'node_modules', 'electron'))
  const electron = spawn(electronBin, ['.'], {
    cwd: appDir,
    stdio: 'inherit',
    env: { ...process.env, LAZYFISH_DEV_URL: `http://localhost:${port}` },
  })
  const stop = () => {
    try {
      vite.kill()
    } catch {}
    process.exit(0)
  }
  electron.on('exit', stop)
  process.on('SIGINT', stop)
}

main().catch((e) => {
  console.error(e)
  process.exit(1)
})
