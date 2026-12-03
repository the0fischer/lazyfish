import { app, BrowserWindow, ipcMain, shell } from 'electron'
import type { IpcMainEvent, IpcMainInvokeEvent } from 'electron'
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { pathToFileURL } from 'node:url'
import { Backend, type BackendMessage } from './backend'
import { validBackendRequest } from './ipcSecurity'
import { readAppConfig, resolvePaths } from './paths'
import { RELEASES_URL, checkForUpdate, installUpdate, type UpdateState } from './update'
import { watchRoblox } from './roblox'

const paths = resolvePaths()
const config = readAppConfig(paths)
const backend = new Backend(paths, config.backend)

const devUrl = process.env.LAZYFISH_DEV_URL ?? ''
let win: BrowserWindow | null = null
// Extra design px below the frame per badge (keep in sync with RobloxBadge / RunningBadge).
const BADGE_SPACE = 40
let robloxOpen: boolean | null = null
let runningBadge = false
let backendBadge = false
// newer release found on GitHub (and how far installing it has got), or null
let update: UpdateState | null = null

function allowedRendererUrl(raw: string) {
  try {
    if (devUrl) return new URL(raw).origin === new URL(devUrl).origin
    return new URL(raw).href === pathToFileURL(path.join(__dirname, '..', 'dist-ui', 'index.html')).href
  } catch {
    return false
  }
}

function trustedSender(event: IpcMainEvent | IpcMainInvokeEvent) {
  const frame = event.senderFrame
  return !!win && event.sender === win.webContents && !!frame && frame === win.webContents.mainFrame && allowedRendererUrl(frame.url)
}

/** Grow/shrink the window for the badge and tell the UI. */
function applyRoblox() {
  if (!win) return
  const w = config.window
  const badges = (robloxOpen === false ? 1 : 0) + (runningBadge ? 1 : 0) + (backendBadge ? 1 : 0) + (update ? 1 : 0)
  win.setContentSize(w.width * w.scale, (w.height + badges * BADGE_SPACE) * w.scale)
  if (robloxOpen !== null) win.webContents.send('lf:event', { type: 'roblox', open: robloxOpen })
}

if (!app.requestSingleInstanceLock()) {
  app.quit()
}

app.on('second-instance', () => {
  if (!win) return
  if (win.isMinimized()) win.restore()
  win.focus()
})

function createWindow() {
  const w = config.window
  win = new BrowserWindow({
    width: w.width * w.scale,
    height: w.height * w.scale,
    useContentSize: true,
    resizable: w.resizable,
    maximizable: false,
    fullscreenable: false,
    frame: w.frame,
    transparent: w.transparent,
    hasShadow: false,
    backgroundColor: w.backgroundColor,
    show: false,
    ...(paths.packaged ? {} : { icon: path.join(paths.dirs.images, 'fish-black.ico') }),
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
    },
  })

  // Lay the 502x308 design out at scale x; fixed so Ctrl+wheel / Ctrl+/- can't change it.
  win.webContents.on('did-finish-load', () => {
    win?.webContents.setZoomFactor(w.scale)
    applyRoblox()
    win?.webContents.setVisualZoomLevelLimits(1, 1).catch(() => {})
  })
  win.webContents.on('before-input-event', (e, i) => {
    if (i.control && ['+', '-', '=', '0'].includes(i.key)) e.preventDefault()
  })
  win.webContents.setWindowOpenHandler(() => ({ action: 'deny' }))
  win.webContents.on('will-navigate', (e, url) => {
    if (!allowedRendererUrl(url)) e.preventDefault()
  })

  win.once('ready-to-show', () => win?.show())
  win.on('closed', () => {
    win = null
  })

  if (devUrl) void win.loadURL(devUrl)
  else void win.loadFile(path.join(__dirname, '..', 'dist-ui', 'index.html'))
}

function broadcast(channel: string, payload: unknown) {
  for (const w of BrowserWindow.getAllWindows()) {
    if (!w.isDestroyed()) w.webContents.send(channel, payload)
  }
}

backend.on('event', (msg: BackendMessage) => {
  // The Exit hotkey (F3) in the backend closes the whole app.
  if (msg.type === 'quit') app.quit()
  else broadcast('lf:event', msg)
})

ipcMain.handle('lf:request', async (e, type: string, payload?: Record<string, unknown>) => {
  if (!trustedSender(e)) return { type: 'error', error: 'unavailable' }
  if (!validBackendRequest(type, payload)) return { type: 'error', error: 'invalid request' }
  try {
    return await backend.request(type, payload)
  } catch (err) {
    return { type: 'error', error: err instanceof Error ? err.message : String(err) }
  }
})

ipcMain.handle('lf:info', (e) => {
  if (!trustedSender(e)) return null
  return {
    version: app.getVersion(),
    packaged: app.isPackaged,
    backendKind: backend.kind,
    backendState: backend.state,
    dataDir: paths.dirs.data,
    roblox: robloxOpen,
    update,
  }
})

ipcMain.on('lf:window', (e, action: string) => {
  if (!trustedSender(e)) return
  if (!win) return
  if (action === 'minimize') win.minimize()
  else if (action === 'close') win.close()
  else if (action === 'top' || action === 'untop') win.setAlwaysOnTop(action === 'top')
})

ipcMain.on('lf:backendBadge', (e, on: boolean) => {
  if (!trustedSender(e)) return
  backendBadge = !!on
  applyRoblox()
})

ipcMain.on('lf:runningBadge', (e, on: boolean) => {
  if (!trustedSender(e)) return
  runningBadge = !!on
  applyRoblox()
})

// Server id only: ask Discord's widget API for the server's current invite so nothing expires in the app.
const DISCORD_GUILD = '1576440769248497816'
ipcMain.handle('lf:discord', async (e) => {
  if (!trustedSender(e)) return
  let url = `https://discord.com/channels/${DISCORD_GUILD}` // members land in the server; needs the widget on for non-members
  try {
    const r = await fetch(`https://discord.com/api/guilds/${DISCORD_GUILD}/widget.json`, { signal: AbortSignal.timeout(5000) })
    const invite = ((await r.json()) as { instant_invite?: unknown }).instant_invite
    if (typeof invite === 'string' && /^https:\/\/discord\.(gg|com)\//.test(invite)) url = invite
  } catch {
    /* offline: fall back to the channel link */
  }
  void shell.openExternal(url)
})
ipcMain.handle('lf:github', (e) => {
  if (trustedSender(e)) void shell.openExternal('https://github.com/the0fischer/lazyfish')
})

// Click on the update badge: packaged builds download + install + restart; a dev checkout just opens the releases page.
ipcMain.handle('lf:installUpdate', async (e) => {
  if (!trustedSender(e) || !update || update.stage === 'downloading' || update.stage === 'installing') return
  if (!app.isPackaged) return void shell.openExternal(RELEASES_URL)
  const setStage = (s: Omit<UpdateState, 'version'>) => {
    update = { version: update?.version ?? '', ...s }
    broadcast('lf:event', { type: 'update', ...update })
  }
  try {
    await installUpdate(app.getVersion(), paths.root, setStage)
    app.quit() // the helper waits for us, swaps the files and starts the launcher again
  } catch (err) {
    fs.appendFileSync(path.join(os.tmpdir(), 'lazyfish-update.log'), `${new Date().toISOString().slice(0, 19)} app: update failed: ${String(err)}
`)
    setStage({ stage: 'failed', error: err instanceof Error ? err.message : String(err) })
  }
})

ipcMain.handle('lf:openData', (e) => trustedSender(e) ? shell.openPath(paths.dirs.data) : '')

async function pollUpdate() {
  const v = await checkForUpdate(app.getVersion())
  if (!v || update) return
  update = { version: v, stage: 'available' }
  applyRoblox()
  broadcast('lf:event', { type: 'update', ...update })
}

void app.whenReady().then(() => {
  createWindow()
  backend.start()
  void pollUpdate()
  setInterval(() => void pollUpdate(), 6 * 60 * 60 * 1000)
  watchRoblox((open) => {
    robloxOpen = open
    applyRoblox()
  })
  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow()
  })
})

app.on('before-quit', () => backend.stop())
app.on('window-all-closed', () => {
  backend.stop()
  app.quit()
})
