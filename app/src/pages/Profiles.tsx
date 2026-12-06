import { useEffect, useRef, useState } from 'react'
import { useBackendStore } from '../bridge/store'
import { alertBox, ask, confirmBox, promptBox } from '../bridge/ui'
import { Btn, Select, TextBox } from '../components/Controls'
import { FlagField } from '../components/Fields'
import { Box, Row } from '../components/Layout'

const BAD_NAME = /[\\/:*?"<>|]/

/** Asks for a name; returns it only when it is allowed and unused. */
async function askName(text: string, taken: string[], initial = '') {
  const name = (await promptBox(text, initial, 'Profile name'))?.trim()
  if (!name) return null
  if (BAD_NAME.test(name)) {
    await alertBox(`Profile names can't contain \\ / : * ? " < > |`)
    return null
  }
  if (taken.some((p) => p.toLowerCase() === name.toLowerCase())) {
    await alertBox(`A profile named ${name} already exists.`)
    return null
  }
  return name
}

/** Label of a button that briefly reads something else ("Saved", "Undone"). */
function useFlash(base: string): [string, (t: string) => void] {
  const [text, setText] = useState(base)
  const timer = useRef<number>(0)
  useEffect(() => () => window.clearTimeout(timer.current), [])
  return [
    text,
    (t) => {
      setText(t)
      window.clearTimeout(timer.current)
      timer.current = window.setTimeout(() => setText(base), 1500)
    },
  ]
}

function Stats() {
  const [s, setS] = useState({ level: '?', money: '?' })
  useEffect(() => {
    const load = async () => {
      // the backend's JSON may send a numeric-looking level (1052) as a number
      const r = (await window.lazyfish.request('stats.get')) as { level?: string | number; money?: string | number }
      if (r.level !== undefined && r.money !== undefined) setS({ level: String(r.level), money: String(r.money) })
    }
    void load()
    const t = window.setInterval(load, 15000)
    return () => window.clearInterval(t)
  }, [])
  return (
    <Box icon="ti-detect" title="Statistics">
      <Row label="Level">{s.level}</Row>
      <Row label="Money">{s.money}</Row>
      <p className="w-full text-[10px] text-mute">
        Read from the screen once a minute while Roblox is open; this only refreshes every minute. The last
        value is kept when it can't be read.
      </p>
    </Box>
  )
}

export default function Profiles() {
  const { state, action, selectProfile, refresh } = useBackendStore()
  const profiles = state?.profiles ?? []
  const active = state?.activeProfile ?? ''
  const [saveLabel, flashSave] = useFlash('Save')
  const [undoLabel, flashUndo] = useFlash('Undo last save')
  const [code, setCode] = useState('')

  const create = async () => {
    const name = await askName('Name for the new profile:', profiles)
    if (name && (await ask('profile.new', { name })).type !== 'error') await selectProfile(name)
  }
  const duplicate = async () => {
    const name = await askName('Name for the copy:', profiles, `${active} copy`)
    if (name && (await ask('profile.duplicate', { name, from: active })).type !== 'error')
      await selectProfile(name)
  }
  const remove = async () => {
    if (active === 'Default') return void alertBox("The Default profile can't be deleted.")
    if (profiles.length <= 1) return void alertBox("You can't delete the only remaining profile.")
    if (!(await confirmBox(`Delete profile ${active}? This can't be undone.`))) return
    if ((await ask('profile.delete', { name: active })).type !== 'error') await selectProfile('Default')
  }
  // A paste is a jump of 10+ characters; typing a few characters does nothing.
  const onCode = async (v: string) => {
    const pasted = v.length - code.length >= 10
    setCode(v)
    if (!pasted) return
    const r = await ask('code.import', { code: v.trim() })
    if (r.type !== 'error') {
      setCode('')
      void refresh()
    }
  }
  const copyCode = async () => {
    const r = await ask('code.export')
    const text = (r as { code?: unknown }).code
    if (r.type !== 'error' && typeof text === 'string') await navigator.clipboard.writeText(text)
  }
  const undo = async () => {
    const r = await window.lazyfish.request('undo')
    if (r.type === 'error') return flashUndo('Nothing to undo')
    flashUndo('Undone')
    void refresh()
  }
  const save = async () => {
    await action('save')
    flashSave('Saved')
  }

  return (
    <>
      <Stats />
      <Box icon="ti-prof-1" title="Profile">
        <Row label="Active profile">
          <Select
            value={active}
            options={profiles}
            className="w-[180px]"
            onChange={(v) => void selectProfile(v)}
          />
        </Row>
        <div className="flex w-full gap-2">
          <Btn onClick={create}>New</Btn>
          <Btn onClick={duplicate}>Duplicate</Btn>
          <Btn onClick={remove}>Delete</Btn>
        </div>
      </Box>

      <Box icon="ti-prof-2" title="Minigame code">
        <TextBox
          value={code}
          placeholder="Paste minigame code here"
          title="Paste a Minigame settings code someone sent you. It is applied and saved as soon as you paste it."
          onChange={onCode}
          className="w-full"
        />
        <div className="flex w-full items-center">
          <Btn title="Copy your Minigame settings as a code." onClick={copyCode}>
            Copy my Minigame code
          </Btn>
        </div>
      </Box>

      <Box icon="ti-prof-3" title="Save">
        <div className="flex w-full items-center gap-2">
          <Btn variant="accent" icon="check" onClick={save}>
            {saveLabel}
          </Btn>
          <Btn onClick={undo}>{undoLabel}</Btn>
          <span className="min-w-px flex-1" />
          <label className="flex items-center gap-1.5">
            <FlagField k="GuiAutoSave" />
            Auto-save
          </label>
        </div>
      </Box>
    </>
  )
}
