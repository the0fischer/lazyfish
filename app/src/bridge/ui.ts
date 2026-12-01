import { create } from 'zustand'

export type Page = 'readme' | 'general' | 'cast' | 'shake' | 'minigame' | 'utilities' | 'profiles'
export type Sub = 'totem' | 'aquarium' | 'keeper' | 'webhook' | null

export interface DialogSpec {
  kind: 'message' | 'confirm' | 'prompt'
  text: string
  items?: string[]
  initial?: string
  placeholder?: string
}
interface Dialog extends DialogSpec {
  id: number
  resolve: (v: unknown) => void
}

interface UiStore {
  page: Page
  sub: Sub
  view: 'setup' | 'colour'
  target: string
  dialogs: Dialog[]
  /** Fields holding a non-number, keyed by setting; `box` is the group box that shows the note. */
  invalid: Record<string, { box: string; text: string }>
  setInvalid: (key: string, v: { box: string; text: string } | null) => void
  show: (d: DialogSpec) => Promise<unknown>
  close: (id: number, v: unknown) => void
}

let nextId = 1

export const useUi = create<UiStore>((set, get) => ({
  page: 'general',
  sub: null,
  view: 'setup',
  target: 'FishColor',
  dialogs: [],
  invalid: {},
  setInvalid: (key, v) =>
    set((s) => {
      const { [key]: _drop, ...rest } = s.invalid
      void _drop
      return { invalid: v ? { ...rest, [key]: v } : rest }
    }),
  show: (d) =>
    new Promise((resolve) => set({ dialogs: [...get().dialogs, { ...d, id: nextId++, resolve }] })),
  close: (id, v) => {
    const d = get().dialogs.find((x) => x.id === id)
    set({ dialogs: get().dialogs.filter((x) => x.id !== id) })
    d?.resolve(v)
  },
}))

export const alertBox = (text: string, items?: string[]) =>
  useUi.getState().show({ kind: 'message', text, items }) as Promise<void>
export const confirmBox = (text: string) =>
  useUi.getState().show({ kind: 'confirm', text }) as Promise<boolean>
export const promptBox = (text: string, initial = '', placeholder = '') =>
  useUi.getState().show({ kind: 'prompt', text, initial, placeholder }) as Promise<string | null>

/** Tab navigation. */
export function navigate(page: Page, sub: Sub = null) {
  useUi.setState({ page, sub })
}

/** Open the Color Manager view of Minigame (every "Color Manager (F9)" button does this). */
export function openColorManager(target?: string) {
  useUi.setState({ page: 'minigame', sub: null, view: 'colour', ...(target ? { target } : {}) })
}

/** Send a backend request; an error reply (including "unknown message type") is shown as a dialog. */
export async function ask(type: string, payload?: Record<string, unknown>) {
  const r = await window.lazyfish.request(type, payload)
  if (r.type === 'error') await alertBox(String((r as { error?: string }).error ?? 'Backend error'))
  return r
}
