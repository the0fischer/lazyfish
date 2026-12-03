// Shapes of the messages exchanged with the AutoHotkey backend (see docs/IPC.md).

export type SettingValue = string | boolean

export interface BackendState {
  type: 'state'
  version: string
  running: boolean
  status: string
  activeProfile: string
  profiles: string[]
  hotkeys: { start: string; reload: string; stop: string }
  /** Every profile field from config/schema/settings.schema.json, keyed by field name. */
  settings: Record<string, SettingValue>
  /** App-level values: ReadThisAccepted, GuiAutoSave, Webhook*, hotkey editors. */
  app: Record<string, SettingValue>
}

export interface BackendError {
  type: 'error'
  error: string
}

/** A newer release and how far installing it has got. */
export interface UpdateState {
  version: string
  stage: 'available' | 'downloading' | 'installing' | 'failed'
  percent?: number
  error?: string
}

export type BackendEvent =
  | { type: 'backend'; state: string; error?: string; code?: number }
  | { type: 'ready'; version: string; ipc: number }
  | { type: 'status'; text: string }
  | { type: 'running'; value: boolean }
  | { type: 'notice'; text: string }
  | { type: 'saved' }
  | { type: 'roblox'; open: boolean }
  | ({ type: 'update' } & UpdateState)
  | { type: 'log'; text: string }

export type ConnectionState =
  'connecting' | 'starting' | 'ready' | 'crashed' | 'missing' | 'error' | 'stopped'

export interface AppInfo {
  version: string
  packaged: boolean
  backendKind: 'exe' | 'ahk' | null
  backendState: string
  dataDir: string
  /** null until the first Roblox check finished */
  roblox: boolean | null
  update: UpdateState | null
}
