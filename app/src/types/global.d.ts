import type { AppInfo, BackendError, BackendEvent, BackendState } from './lazyfish'

type Reply = BackendState | BackendError | { type: string; [key: string]: unknown }

declare global {
  interface Window {
    /** Injected by app/electron/preload.ts. */
    lazyfish: {
      request: (type: string, payload?: Record<string, unknown>) => Promise<Reply>
      joinDiscord: () => Promise<void>
      openGithub: () => Promise<void>
      installUpdate: () => Promise<void>
      info: () => Promise<AppInfo>
      openDataFolder: () => Promise<string>
      windowControl: (action: 'minimize' | 'close' | 'top' | 'untop') => void
      setBackendBadge: (on: boolean) => void
      setRunningBadge: (on: boolean) => void
      onEvent: (callback: (msg: BackendEvent) => void) => () => void
    }
  }
}

export {}
