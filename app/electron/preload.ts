import { contextBridge, ipcRenderer } from 'electron'

// The only surface the React UI can touch. Keep it small.
// The matching type lives in src/types/global.d.ts.
contextBridge.exposeInMainWorld('lazyfish', {
  request: (type: string, payload?: Record<string, unknown>) =>
    ipcRenderer.invoke('lf:request', type, payload),
  joinDiscord: () => ipcRenderer.invoke('lf:discord'),
  openGithub: () => ipcRenderer.invoke('lf:github'),
  installUpdate: () => ipcRenderer.invoke('lf:installUpdate'),
  info: () => ipcRenderer.invoke('lf:info'),
  openDataFolder: () => ipcRenderer.invoke('lf:openData'),
  windowControl: (action: 'minimize' | 'close' | 'top' | 'untop') => ipcRenderer.send('lf:window', action),
  setBackendBadge: (on: boolean) => ipcRenderer.send('lf:backendBadge', on),
  setRunningBadge: (on: boolean) => ipcRenderer.send('lf:runningBadge', on),
  onEvent: (callback: (msg: unknown) => void) => {
    const handler = (_e: unknown, msg: unknown) => callback(msg)
    ipcRenderer.on('lf:event', handler)
    return () => ipcRenderer.removeListener('lf:event', handler)
  },
})
