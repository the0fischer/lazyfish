// pnpm clean : removes generated output (not data/, not node_modules unless --all)
const fs = require('fs')
const { rel, log } = require('./lib')

const targets = [rel('app', 'dist-ui'), rel('app', 'electron-dist'), rel('build'), rel('dist'), rel('release')]
if (process.argv.includes('--all')) targets.push(rel('app', 'node_modules'), rel('node_modules'))

for (const t of targets) {
  if (fs.existsSync(t)) {
    fs.rmSync(t, { recursive: true, force: true })
    log(`removed ${t}`)
  }
}
