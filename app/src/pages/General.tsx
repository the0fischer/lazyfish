import { useEffect, useState } from 'react'
import { useBackendStore } from '../bridge/store'
import { Checkbox, Help } from '../components/Controls'
import { N, NumField, S, T, useFlag, useStr } from '../components/Fields'
import { Box, Row } from '../components/Layout'
import { cn } from '../lib/cn'

const RODS = [
  'None',
  'Pinions Aria',
  'Requiem',
  'Darkheart',
  "Bellona's Waraxe",
  'Dreambreaker',
  'Tranquility',
  'Noiseform',
  'Verdant Oath',
  'Lullaby',
  'Castbound',
  'Remembrance',
  'MiguRod',
  'Halibut Harpoon',
  'Splitbranch Twig',
  'Tryhard Rod',
  'Stellarwave Melody',
  'Black Fairy',
  'Recordbreaker',
  'Xorcist',
  'Ruinous Oath',
  'Nates Blade',
]

const ROD_HELP =
  'Extra behaviour for rods with their own mechanics; always use the default rod skin because other skins change how the bar looks and break detection. Choosing a rod sets the Detection mode and loads its recommended colours. Splitbranch Twig clicks one of two fish when asked; Stellarwave Melody clicks zodiac signs; Xorcist right-clicks when its RMB prompt appears.'

const MODIFIERS = ['Control', 'Alt', 'Shift', 'Meta']
const NAMED: Record<string, string> = {
  Escape: 'Esc',
  ArrowUp: 'Up',
  ArrowDown: 'Down',
  ArrowLeft: 'Left',
  ArrowRight: 'Right',
  ' ': 'Space',
}

/** KeyboardEvent -> AutoHotkey key name, with ^ ! + # modifier prefixes. */
function ahkKey(e: KeyboardEvent): string | null {
  if (MODIFIERS.includes(e.key)) return null
  const name = NAMED[e.key] ?? (e.key.length === 1 ? e.key.toLowerCase() : e.key)
  return `${e.ctrlKey ? '^' : ''}${e.altKey ? '!' : ''}${e.shiftKey ? '+' : ''}${e.metaKey ? '#' : ''}${name}`
}

function KeyCapture({ value, onCapture }: { value: string; onCapture: (k: string) => void }) {
  const [on, setOn] = useState(false)
  useEffect(() => {
    if (!on) return
    const key = (e: KeyboardEvent) => {
      e.preventDefault()
      const k = ahkKey(e)
      if (!k) return
      setOn(false)
      onCapture(k)
    }
    window.addEventListener('keydown', key, true)
    return () => window.removeEventListener('keydown', key, true)
  })
  return (
    <button
      type="button"
      onClick={() => setOn(!on)}
      onBlur={() => setOn(false)}
      className={cn(
        'h-[22px] w-[80px] rounded-ctl border bg-bg px-2 text-[11px] font-semibold text-accent',
        on ? 'border-accent' : 'border-line',
      )}
    >
      {on ? 'press a key' : value}
    </button>
  )
}

/** checkbox + label + delay box (+ help); `lock` forces it off and says why. */
function AutoRow({
  on,
  delay,
  label,
  help,
  lock,
}: {
  on: string
  delay: string
  label: string
  help: string
  lock?: string
}) {
  const checked = useFlag(on)
  const set = useBackendStore((s) => s.set)
  return (
    <div className="flex h-[24px] w-full shrink-0 items-center gap-1.5">
      <Checkbox checked={checked && !lock} disabled={!!lock} onChange={(v) => void set(on, v)} />
      <div className="flex min-w-0 flex-1 items-center gap-1.5 whitespace-nowrap">
        <p className={cn(lock && 'text-mute')}>{label}</p>
        {lock && <p className="text-[9px] text-accent">{lock}</p>}
      </div>
      <NumField k={delay} label={`${label} delay`} locked={!!lock} />
      <Help text={help} />
    </div>
  )
}

export default function General() {
  const hk = useBackendStore((s) => s.state?.hotkeys) ?? { start: 'F1', reload: 'F2', stop: 'F3' }
  const set = useBackendStore((s) => s.set)
  const [clash, setClash] = useState(false)
  const perfect = useStr('CastMode') === 'Perfect'
  const rod = useStr('SpecialRod')
  const [rodsOn, setRodsOn] = useState(rod !== 'None')
  const needsUi = [useFlag('TotemAuto'), useFlag('AquariumAuto'), useFlag('KeeperAuto')].some(Boolean)

  const capture = (which: 'start' | 'reload' | 'stop', key: string) => {
    const next = { ...hk, [which]: key }
    const dupes = new Set([next.start, next.reload, next.stop]).size < 3
    setClash(dupes)
    if (dupes) return
    const k = { start: 'StartStopKeyCtrl', reload: 'ReloadKeyCtrl', stop: 'ExitKeyCtrl' }[which]
    void set(k, key)
  }
  const onTop = (v: boolean) => {
    window.lazyfish.windowControl(v ? 'top' : 'untop')
    try {
      localStorage.setItem('alwaysOnTop', String(v))
    } catch {
      /* storage blocked: the toggle still applies for this session */
    }
    setTop(v)
  }
  const [top, setTop] = useState(() => {
    try {
      return localStorage.getItem('alwaysOnTop') === 'true'
    } catch {
      return false
    }
  })
  return (
    <>
      <Box icon="title-hotkeys" title="Hotkeys & window">
        {(['start', 'reload', 'stop'] as const).map((w) => (
          <Row key={w} label={{ start: 'Start/Stop key', reload: 'Reload key', stop: 'Stop key' }[w]}>
            <KeyCapture value={hk[w]} onCapture={(k) => capture(w, k)} />
          </Row>
        ))}
        <Row label="Window always on top">
          <Checkbox checked={top} onChange={onTop} />
        </Row>
        {clash && (
          <p className="w-full text-[10px] text-danger">Start, Reload and Stop keys must all be different.</p>
        )}
      </Box>

      <Box icon="title-setup" title="Automatic game set-up">
        <div className="flex h-[12px] w-full shrink-0 justify-end pr-5 text-[9.5px] text-mute">delay ms</div>
        <AutoRow
          on="AutoLowerGraphics"
          delay="AutoGraphicsDelay"
          label="Auto-lower graphics"
          help="Lowers in-game graphics before fishing."
        />
        <AutoRow
          on="AutoZoomInCamera"
          delay="AutoZoomDelay"
          label="Auto-zoom camera"
          help="Zooms the camera in."
          lock={perfect ? 'Off while Perfect cast is selected' : undefined}
        />
        <AutoRow
          on="AutoEnableCameraMode"
          delay="AutoCameraDelay"
          label="Auto-enable camera mode"
          help="Turns camera mode on."
          lock={needsUi ? 'Off while an add-on needs the UI' : undefined}
        />
        <AutoRow
          on="AutoLookDownCamera"
          delay="AutoLookDelay"
          label="Auto-look down"
          help="Looks the camera down."
        />
        <AutoRow
          on="AutoBlurCamera"
          delay="AutoBlurDelay"
          label="Auto-blur camera"
          help="Turns camera blur on."
        />
      </Box>

      <Box icon="title-setup" title="Special Rods">
        <Row label="Enable special rod">
          <Checkbox
            checked={rodsOn}
            onChange={(v) => {
              setRodsOn(v)
              if (!v) void set('SpecialRod', 'None')
            }}
          />
        </Row>
        {rodsOn && (
          <S k="SpecialRod" label="Special rod (use default skin)" options={RODS} className="w-[150px]" help={ROD_HELP} />
        )}
      </Box>

      <Box icon="title-recovery" title="Recovery">
        <N k="RestartDelay" label="Restart delay (ms)" help="Pause before the macro restarts a cast cycle." />
        <N
          k="UnstickAfter"
          label="Re-equip after N failed casts"
          help="After this many casts in a row that get stuck, the rod is un-equipped and re-equipped."
        />
        <T
          k="RodSlotKey"
          label="Rod hotbar slot key"
          max={1}
          help="The hotbar key the fishing rod sits on. Used to unequip/re-equip when a cast gets stuck on the ground."
        />
        <T
          k="BagSlotKey"
          label="Equipment bag key"
          max={1}
          help="Hotbar key for the equipment bag. If set, the macro switches to it and back to the rod to un-stick a cast; if empty it just presses the rod key twice."
        />
      </Box>
    </>
  )
}
