import { useBackendStore } from '../bridge/store'
import { alertBox, ask, promptBox, useUi } from '../bridge/ui'
import { Btn } from '../components/Controls'
import { parseColours, swatchOf, useStr } from '../components/Fields'
import { cn } from '../lib/cn'

interface Target {
  key: string
  label: string
  hint: string
  when?: (rod: string) => boolean
  /** The opposite bar end, for "Copy to the other end". */
  other?: string
}

const TARGETS: Target[] = [
  {
    key: 'FishColor',
    label: 'Fish line',
    hint: 'The thin marker that slides along the bar - the fish you are chasing.',
  },
  {
    key: 'BarLeftColor',
    label: 'Bar - left end',
    other: 'BarRightColor',
    hint: 'The LEFT end of the reeling bar. Add every shade it takes if the bar changes colour as it fills.',
  },
  {
    key: 'BarRightColor',
    label: 'Bar - right end',
    other: 'BarLeftColor',
    hint: 'The RIGHT end of the reeling bar. Add every shade it takes if the bar changes colour as it fills.',
  },
  { key: 'ArrowColor', label: 'Bar arrow', hint: 'The small arrow drawn inside the reeling bar.' },
  {
    key: 'NoteColor',
    label: 'Falling note',
    when: (r) => r === 'Pinions Aria',
    hint: 'A falling note. Pinions Aria only.',
  },
  {
    key: 'PerfectGreenColor',
    label: 'Cast bar - green',
    hint: 'The green perfect-cast marker on the cast power bar.',
  },
  { key: 'PerfectWhiteColor', label: 'Cast bar - white', hint: 'The white fill of the cast power bar.' },
  {
    key: 'TryhardBarColors',
    label: 'Tryhard bar',
    when: (r) => r === 'Tryhard Rod',
    hint: 'Click the bar while the fish is inside it (bright red) and while it is outside (dark red).',
  },
  {
    key: 'TryhardFishColors',
    label: 'Tryhard fish',
    when: (r) => r === 'Tryhard Rod',
    hint: 'Click the dark marker that sticks out above the bar.',
  },
  {
    key: 'TryhardTrackColors',
    label: 'Tryhard track',
    when: (r) => r === 'Tryhard Rod',
    hint: 'Only if the bar is still not found: click the dark red track beside the bar.',
  },
  {
    key: 'CastboundBarColors',
    label: 'Castbound bar',
    when: (r) => r === 'Castbound',
    hint: 'Only helps if the bar looks very dark on your screen. Click the bar.',
  },
  {
    key: 'CastboundFishColors',
    label: 'Castbound sword',
    when: (r) => r === 'Castbound',
    hint: 'Click the purple sword marker the bar chases.',
  },
  {
    key: 'CastboundTrackColors',
    label: 'Castbound track',
    when: (r) => r === 'Castbound',
    hint: 'Click the purple track the bar slides on; add a click where it runs over bright scenery too.',
  },
  {
    key: 'StellarBarColors',
    label: 'Stellarwave bar',
    when: (r) => r === 'Stellarwave Melody',
    hint: 'The thin dark purple frame around the bar (not the colourful inside).',
  },
  {
    key: 'StellarFishColors',
    label: 'Stellarwave fish',
    when: (r) => r === 'Stellarwave Melody',
    hint: 'The light-blue line of the fish.',
  },
  {
    key: 'StellarHeadColors',
    label: 'Stellarwave fish head',
    when: (r) => r === 'Stellarwave Melody',
    hint: 'The white note head just above the bar.',
  },
]

const MAX = 9
const BAD_HEX = 'That is not a hex color. Use six hex digits, like 0xF1F1F1.'

/** 0xRRGGBB, plain RRGGBB, or a decimal number up to 16777215 -> "0xRRGGBB". */
function toHex(raw: string): string | null {
  const t = raw.trim()
  let n: number
  if (/^(0x)?[0-9a-f]{6}$/i.test(t)) n = parseInt(t.replace(/^0x/i, ''), 16)
  else if (/^\d+$/.test(t) && Number(t) <= 0xffffff) n = Number(t)
  else return null
  return '0x' + n.toString(16).toUpperCase().padStart(6, '0')
}

const side = 'flex h-[21px] w-[124px] shrink-0 items-center rounded-[6px] px-[7px] text-left text-[11px]'

export default function ColorManager() {
  const rod = useStr('SpecialRod')
  const key = useUi((s) => s.target)
  const set = useBackendStore((s) => s.set)
  const targets = TARGETS.filter((t) => !t.when || t.when(rod))
  const cur = targets.find((t) => t.key === key) ?? targets[0]
  const list = parseColours(useStr(cur.key))
  const write = (k: string, l: string[]) => void set(k, l.join(','))

  const add = (c: string) => {
    if (list.map((x) => x.toUpperCase()).includes(c.toUpperCase())) return
    if (list.length >= MAX) return void alertBox(`A list holds up to ${MAX} colours.`)
    write(cur.key, [...list, c])
  }
  const typeHex = async () => {
    const v = await promptBox('Type a colour as 0xRRGGBB:', '0xF1F1F1')
    if (v === null) return
    const hex = toHex(v)
    if (hex) add(hex)
    else void alertBox(BAD_HEX)
  }

  return (
    <div className="flex w-full shrink-0 items-start gap-2">
      <div className="flex w-[140px] shrink-0 flex-col gap-[2px] overflow-clip rounded-box border border-line bg-bg p-[7px]">
        <p className="font-bold">COLOR</p>
        <div className="h-[3px]" />
        {targets.map((t) => (
          <button
            key={t.key}
            onClick={() => useUi.setState({ target: t.key })}
            className={cn(
              side,
              t.key === cur.key ? 'bg-accent font-semibold text-bg' : 'text-text hover:bg-raise',
            )}
          >
            {t.label}
          </button>
        ))}
        <div className="h-[4px]" />
        <Btn className="w-full px-3 text-[10px]" onClick={() => void ask('picker.start', { key: cur.key })}>
          Pick from screen (F9)
        </Btn>
        <Btn className="w-full px-3 text-[10px]" onClick={typeHex}>
          Type a hex value
        </Btn>
        <Btn className="w-full px-3 text-[10px]" onClick={() => write(cur.key, [])}>
          Clear this list
        </Btn>
      </div>

      <div className="flex min-w-0 flex-1 flex-col gap-[2px] overflow-clip rounded-box border border-line bg-bg p-[7px]">
        <p className="font-bold">{cur.label}</p>
        <p className="text-[10px] text-mute">{cur.hint}</p>
        <div className="h-[4px]" />
        {list.map((c, i) => (
          <div key={c} className="flex h-[23px] w-full shrink-0 items-center gap-[7px] border-b border-line2">
            <span
              style={{ background: swatchOf(c) }}
              className="block size-[16px] shrink-0 rounded-[4px] border border-[#444]"
            />
            <span className="text-[10.5px]">{c}</span>
            <span className="flex-1" />
            <button
              title="Remove"
              onClick={() =>
                write(
                  cur.key,
                  list.filter((_, j) => j !== i),
                )
              }
              className="text-[11px] font-semibold text-mute hover:text-danger"
            >
              x
            </button>
          </div>
        ))}
        {list.length === 0 && (
          <p className="text-[10px] text-mute">
            Nothing picked for this one yet. Use "Pick from screen" and click the colour in game.
          </p>
        )}
        {cur.other && (
          <div className="pt-1">
            <Btn onClick={() => write(cur.other!, list)}>Copy to the other end</Btn>
          </div>
        )}
      </div>
    </div>
  )
}
