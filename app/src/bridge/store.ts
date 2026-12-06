import { create } from 'zustand'
import type { AppInfo, BackendEvent, BackendState, ConnectionState, SettingValue, UpdateState } from '../types/lazyfish'

interface BackendStore {
  connection: ConnectionState
  state: BackendState | null
  running: boolean
  status: string
  notice: string
  /** null until the first check */
  roblox: boolean | null
  update: UpdateState | null
  info: AppInfo | null
  clearNotice: () => void
  init: () => () => void
  refresh: () => Promise<void>
  set: (key: string, value: SettingValue) => Promise<void>
  action: (type: 'start' | 'stop' | 'toggle' | 'save' | 'reload') => Promise<void>
  selectProfile: (name: string) => Promise<void>
}

// Single source of truth for everything that comes from the AutoHotkey backend.
export const useBackendStore = create<BackendStore>((set, get) => ({
  connection: 'connecting',
  state: null,
  running: false,
  status: 'Idle',
  notice: '',
  roblox: null,
  update: null,
  info: null,

  clearNotice: () => set({ notice: '' }),

  refresh: async () => {
    const s = await window.lazyfish.request('getState')
    if (s.type === 'state') {
      const st = s as BackendState
      set({ state: st, running: st.running, status: st.status || 'Idle', connection: 'ready' })
    }
  },

  set: async (key, value) => {
    const cur = get().state
    if (cur) set({ state: { ...cur, settings: { ...cur.settings, [key]: value } } })
    const r = await window.lazyfish.request('set', { key, value })
    if (r.type === 'error') set({ notice: String((r as { error?: string }).error ?? 'error') })
    // an error resets the optimistic value; a rod change also loads its colours and mode
    if (r.type === 'error' || key === 'SpecialRod') await get().refresh()
  },

  action: async (type) => {
    await window.lazyfish.request(type)
  },

  selectProfile: async (name) => {
    await window.lazyfish.request('profile.select', { name })
    await get().refresh()
  },

  init: () => {
    // The event may have fired before we subscribed, so also take Roblox's state from info.
    void window.lazyfish.info().then((info) => set((s) => ({ info, roblox: s.roblox ?? info.roblox, update: s.update ?? info.update })))
    const off = window.lazyfish.onEvent((msg: BackendEvent) => {
      switch (msg.type) {
        case 'backend':
          if (msg.state === 'ready') void get().refresh()
          set({ connection: msg.state === 'exit' ? 'crashed' : (msg.state as ConnectionState) })
          break
        case 'ready':
          void get().refresh()
          break
        case 'status':
          set({ status: msg.text })
          break
        case 'running':
          set({ running: !!msg.value })
          break
        case 'notice':
          set({ notice: msg.text })
          break
        case 'roblox':
          set({ roblox: msg.open })
          break
        case 'update':
          set({ update: { version: msg.version, stage: msg.stage, percent: msg.percent, error: msg.error } })
          break
      }
    })
    void get().refresh()
    return off
  },
}))
