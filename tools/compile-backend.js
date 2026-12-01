// pnpm compile-backend : compiles backend/LazyFish.ahk to build/backend/LazyFishBackend.exe
// with the bundled Ahk2Exe. The packaged app prefers this exe over running the script.
const fs = require('fs')
const path = require('path')
const { rel, toolsConfig, log, run } = require('./lib')

const c = toolsConfig().compile
const ahk2exe = rel(c.ahk2exe)
const bin = rel(c.bin)
const out = rel(c.output)

for (const f of [ahk2exe, bin, rel(c.entry)]) {
  if (!fs.existsSync(f)) throw new Error(`missing: ${f}`)
}

fs.mkdirSync(path.dirname(out), { recursive: true })
const args = ['/in', rel(c.entry), '/out', out, '/bin', bin]
if (c.icon && fs.existsSync(rel(c.icon))) args.push('/icon', rel(c.icon))

run(ahk2exe, args)

if (!fs.existsSync(out)) throw new Error('Ahk2Exe did not produce an exe')
log(`built ${out} (${Math.round(fs.statSync(out).size / 1024)} KB)`)
