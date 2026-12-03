import { spawn, type ChildProcessWithoutNullStreams } from 'node:child_process'
import { EventEmitter } from 'node:events'
import fs from 'node:fs'
import readline from 'node:readline'
import type { BackendConfig, Paths } from './paths'

// `--dev` on the command line (or LAZYFISH_DEV=1, set by `pnpm dev`) starts the backend with its dev console.
const devMode = () => process.argv.includes('--dev') || !!process.env.LAZYFISH_DEV_URL || process.env.LAZYFISH_DEV === '1'

export type BackendMessage = { type: string; id?: number; [key: string]: unknown }

interface Pending {
  resolve: (msg: BackendMessage) => void
  reject: (err: Error) => void
  timer: NodeJS.Timeout
}

// Talks to the AutoHotkey backend over stdin/stdout, one JSON object per line.
// Requests carry an `id`; replies echo it. Anything without an id is an event.
export class Backend extends EventEmitter {
  child: ChildProcessWithoutNullStreams | null = null
  kind: 'exe' | 'ahk' | null = null
  state = 'stopped'
  private nextId = 1
  private pending = new Map<number, Pending>()
  private stopping = false
  private restarts = 0

  constructor(
    private paths: Paths,
    private config: BackendConfig,
  ) {
    super()
  }

  private launchCommand() {
    const { mode } = this.config
    const exeOk = fs.existsSync(this.paths.compiledExe)
    const useExe = this.paths.packaged || mode === 'exe' || (mode === 'auto' && exeOk)
    const args = ['--ipc', `--data=${this.paths.dirs.data}`]
    if (devMode()) args.push('--dev')
    if (useExe) {
      return { cmd: this.paths.compiledExe, args, cwd: this.paths.dirs.compiled, kind: 'exe' as const }
    }
    return {
      cmd: this.paths.ahkExe,
      args: [this.paths.script, ...args],
      cwd: this.paths.dirs.backend,
      kind: 'ahk' as const,
    }
  }

  private setState(state: string) {
    this.state = state
    this.emit('event', { type: 'backend', state })
  }

  start() {
    if (this.child) return
    this.stopping = false
    fs.mkdirSync(this.paths.dirs.data, { recursive: true })
    const { cmd, args, cwd, kind } = this.launchCommand()
    if (!fs.existsSync(cmd)) {
      this.emit('event', { type: 'backend', state: 'missing', error: `Backend not found: ${cmd}` })
      return
    }
    this.setState('starting')
    const child = spawn(cmd, args, { cwd, stdio: ['pipe', 'pipe', 'pipe'], windowsHide: !devMode() })
    this.child = child
    this.kind = kind

    readline.createInterface({ input: child.stdout }).on('line', (line) => this.onLine(line))
    child.stderr.on('data', (d: Buffer) => this.emit('event', { type: 'log', text: String(d) }))
    child.on('error', (err) => this.emit('event', { type: 'backend', state: 'error', error: String(err) }))
    child.on('exit', (code) => this.onExit(child, code))
  }

  private onLine(line: string) {
    let msg: BackendMessage
    try {
      msg = JSON.parse(line) as BackendMessage
    } catch {
      this.emit('event', { type: 'log', text: line })
      return
    }
    if (msg.id !== undefined && this.pending.has(msg.id)) {
      const entry = this.pending.get(msg.id)!
      clearTimeout(entry.timer)
      this.pending.delete(msg.id)
      entry.resolve(msg)
      return
    }
    if (msg.type === 'ready') this.setState('ready')
    this.emit('event', msg)
  }

  private onExit(child: ChildProcessWithoutNullStreams, code: number | null) {
    if (this.child !== child) return
    this.child = null
    for (const { reject, timer } of this.pending.values()) {
      clearTimeout(timer)
      reject(new Error('backend exited'))
    }
    this.pending.clear()
    this.setState(this.stopping ? 'stopped' : 'crashed')
    if (!this.stopping && this.config.restartOnCrash && this.restarts < 5) {
      this.restarts += 1
      setTimeout(() => this.start(), 500 * this.restarts)
    }
    this.emit('event', { type: 'backend', state: 'exit', code })
  }

  request(type: string, payload: Record<string, unknown> = {}): Promise<BackendMessage> {
    return new Promise((resolve, reject) => {
      if (!this.child || !this.child.stdin.writable) {
        reject(new Error('backend not running'))
        return
      }
      const id = this.nextId++
      const timer = setTimeout(() => {
        this.pending.delete(id)
        reject(new Error(`backend request timed out: ${type}`))
      }, this.config.requestTimeoutMs)
      this.pending.set(id, { resolve, reject, timer })
      this.child.stdin.write(JSON.stringify({ id, type, ...payload }) + '\n')
    })
  }

  stop() {
    this.stopping = true
    const child = this.child
    if (!child) return
    try {
      child.stdin.write(JSON.stringify({ type: 'quit' }) + '\n')
    } catch {
      /* already closed */
    }
    setTimeout(() => {
      try {
        child.kill()
      } catch {
        /* already gone */
      }
    }, 400)
  }
}
