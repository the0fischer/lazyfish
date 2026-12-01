import type { ReactNode } from 'react'
import { useBackendStore } from '../bridge/store'
import { alertBox, useUi, type Sub } from '../bridge/ui'
import { Btn, Checkbox, Select, TextBox } from '../components/Controls'
import { F, N, StrField, T, useFlag, useStr, useSet } from '../components/Fields'
import { Box, Note, Row } from '../components/Layout'
import { Img } from '../lib/icons'

type AddOn = Exclude<Sub, null>
const ADDONS: { sub: AddOn; key: string; name: string }[] = [
  { sub: 'totem', key: 'TotemAuto', name: 'Auto Totem' },
  { sub: 'aquarium', key: 'AquariumAuto', name: 'Auto Aquarium' },
  { sub: 'keeper', key: 'KeeperAuto', name: 'Auto Keeperbound Recharge' },
  { sub: 'webhook', key: 'WebhookOn', name: 'Discord Webhook' },
]

const open = (sub: Sub) => useUi.setState({ sub })

/** The "On" checkbox shared by the hub row and the add-on header: same setting, so they always agree. */
function OnToggle({ k }: { k: string }) {
  const on = useFlag(k)
  const set = useSet()
  return (
    <label className="flex items-center gap-[5px]">
      <Checkbox checked={on} onChange={(v) => void set(k, v)} />
      <span className="text-mute">On</span>
    </label>
  )
}

const bar =
  'flex w-full shrink-0 items-center gap-2 overflow-clip rounded-box border border-line bg-bg px-[10px] py-[7px]'

function Hub() {
  return (
    <>
      <h1 className="text-[13px] font-bold">Fishing Utilities</h1>
      <p className="text-mute">Extras that run alongside fishing. Turn one on and open it to set it up.</p>
      {ADDONS.map((a) => (
        <div key={a.sub} className={bar}>
          <span className="font-semibold">{a.name}</span>
          <span className="min-w-px flex-1" />
          <OnToggle k={a.key} />
          <Btn onClick={() => open(a.sub)}>Open</Btn>
        </div>
      ))}
      <Note>
        More add-ons will appear here as they are added. Auto Totem only works in a private server. Totem and
        Aquarium both turn camera mode off - it hides the UI they read.
      </Note>
    </>
  )
}

/** Back link + header box. Everything below only shows while the add-on is on. */
function AddOnPage({ name, k, children }: { name: string; k: string; children: ReactNode }) {
  const on = useFlag(k)
  return (
    <>
      <button onClick={() => open(null)} className="w-fit text-[11px] font-medium text-accent">
        {'< Fishing Add-ons'}
      </button>
      <div className={bar}>
        <span className="text-[12px] font-bold">{name}</span>
        <span className="min-w-px flex-1" />
        <OnToggle k={k} />
        <Btn onClick={() => open(null)}>Hide</Btn>
      </div>
      {on && children}
    </>
  )
}

const StatusBox = ({ text }: { text: string }) => (
  <div className="w-full rounded-ctl border border-line2 bg-ro px-2 py-[5px]">{text}</div>
)

function useRunStatus(on: boolean, idle: string) {
  const running = useBackendStore((s) => s.running)
  return !on ? 'Off.' : !running ? 'Waiting for the macro to start.' : idle
}

const EVENTS = [
  'None',
  'Day',
  'Night',
  'Clearcast',
  'Aurora',
  'Starfall',
  'Eclipse',
  'Tempest',
  'Windset',
  'Smokescreen',
  'Shiny',
  'Sparkling',
  'Mutation',
]
const TOTEM_KEYS: [string, string][] = [
  ['TotemKeySundial', 'Sundial (day/night)'],
  ['TotemKeyClearcast', 'Clearcast (clears weather)'],
  ['TotemKeyTempest', 'Tempest (Rain)'],
  ['TotemKeyWindset', 'Windset (Windy)'],
  ['TotemKeySmokescreen', 'Smokescreen (Foggy)'],
  ['TotemKeyEclipse', 'Eclipse'],
  ['TotemKeyAurora', 'Aurora'],
  ['TotemKeyStarfall', 'Starfall'],
  ['TotemKeyShiny', 'Shiny'],
  ['TotemKeySparkling', 'Sparkling'],
  ['TotemKeyMutation', 'Mutation'],
]
const SLOTS = ['TotemSel1', 'TotemSel2', 'TotemSel3']

function Totem() {
  const settings = useBackendStore((s) => s.state?.settings)
  const set = useSet()
  const on = useFlag('TotemAuto')
  // Picking an event already chosen in another slot clears that slot (the old app did the same silently).
  const pick = (slot: string, v: string) => {
    if (v !== 'None') for (const o of SLOTS) if (o !== slot && settings?.[o] === v) void set(o, 'None')
    void set(slot, v)
  }
  return (
    <AddOnPage name="Auto Totem" k="TotemAuto">
      <Box icon="ti-totem-1" title="Target events and timing">
        <F
          k="TotemShare"
          label="Share Totem settings across all profiles"
          help="On = one set of Totem settings shared by every profile. Off = each profile keeps its own."
        />
        {SLOTS.map((slot, i) => (
          <Row key={slot} label={`Target Event ${i + 1}`}>
            <Select
              value={String(settings?.[slot] ?? 'None')}
              options={EVENTS}
              className="w-[120px]"
              onChange={(v) => pick(slot, v)}
            />
          </Row>
        ))}
        <N
          k="TotemPollSec"
          label="Check every (s)"
          help="How often the macro reads the current time and weather."
        />
        <N k="TotemActDelay" label="Pop delay (ms)" help="Pause between the steps of popping a totem." />
      </Box>
      <Box icon="ti-totem-2" title="Hotbar keys">
        {TOTEM_KEYS.map(([k, label]) => (
          <T key={k} k={k} label={label} max={6} className="w-[56px]" help="Hotbar key that totem sits on." />
        ))}
      </Box>
      <Box icon="ti-totem-3" title="Status">
        <StatusBox text={on ? 'Waiting for the first check...' : 'Auto Totem is off.'} />
        <Note>
          Private servers only - totems cannot be used in public ones. Camera mode hides the weather icons, so
          it stays off while Auto Totem is on.
        </Note>
      </Box>
    </AddOnPage>
  )
}

function Aquarium() {
  const text = useRunStatus(useFlag('AquariumAuto'), 'Running.')
  return (
    <AddOnPage name="Auto Aquarium" k="AquariumAuto">
      <Box icon="ti-aqua-1" title="Trip settings">
        <N
          k="AquariumEveryMin"
          label="Run every (minutes)"
          help="How long to fish between aquarium trips. Fish food lasts one hour, so 60 keeps it always active."
        />
        <N
          k="AquariumFoodCount"
          label="Cards per trip"
          help="Safety cap on how many cards are pressed in one trip (10 or more). The row holds owned foods first and then the shop; the sweep stops on its own at the end of the row."
        />
        <N
          k="AquariumMaxBuys"
          label="Buy limit per trip"
          help="Most Buy buttons pressed in one trip. Every card is pressed once, so keep it above the number of foods on sale; it only stops a runaway from spending."
        />
        <N
          k="AquariumStepDelay"
          label="Step delay (ms)"
          help="Pause after each click so the button can change from Buy to Use."
        />
        <N
          k="AquariumOpenDelay"
          label="Menu delay (ms)"
          help="Pause after opening or closing the Aquariums menu. Raise it if the panel is slow to appear."
        />
        <N
          k="AquariumScrollSteps"
          label="Scroll sweep (notches)"
          help="Wheel notches per nudge when winding the row back to the start; it keeps nudging until the row stops moving."
        />
      </Box>
      <Box icon="ti-aqua-2" title="Status">
        <StatusBox text={text} />
        <Note>
          Presses Aquariums at the top of the screen, buys each fish food and uses it, then closes the menu
          and carries on fishing. It only runs between casts, never during a minigame. Camera mode is forced
          off.
        </Note>
      </Box>
    </AddOnPage>
  )
}

function PositionRow({ label, kx, ky, which }: { label: string; kx: string; ky: string; which: string }) {
  const x = useStr(kx)
  const y = useStr(ky)
  const set = useSet()
  const isSet = (Number(x) || 0) !== 0 || (Number(y) || 0) !== 0
  const pick = async () => {
    const r = await window.lazyfish.request('keeper.pick', { which })
    if (r.type === 'error')
      void alertBox(String((r as { error?: string }).error ?? 'Could not pick a position.'))
  }
  return (
    <Row label={label}>
      <TextBox
        readOnly
        value={isSet ? `set to ${x}, ${y}` : 'not set - found by looking'}
        className="w-[170px]"
      />
      <Btn onClick={pick}>Set</Btn>
      <Btn
        onClick={() => {
          void set(kx, '0')
          void set(ky, '0')
        }}
      >
        Clear
      </Btn>
    </Row>
  )
}

function Keeper() {
  const on = useFlag('KeeperAuto')
  const relic = useStr('KeeperRelicKey')
  const idle = useRunStatus(on, 'Running.')
  const text = on && relic === '' ? 'Set a relic hotbar key to enable.' : idle
  return (
    <AddOnPage name="Auto Keeperbound Recharge" k="KeeperAuto">
      <Box warn>
        <div className="flex w-full items-start gap-1.5 font-semibold text-accent">
          <Img name="warn-13" className="mt-px" />
          <p>Requires the ENCHANT ANYWHERE gamepass - without it this does nothing.</p>
        </div>
        <p className="font-semibold text-accent">
          You MUST manually recharge ONCE before starting the macro.
        </p>
      </Box>
      <Box icon="ti-keeper-1" title="Recharge settings">
        <N
          k="KeeperEveryCatches"
          label="Every (catches)"
          help="Catches between recharges. A Keeperbound rod loses about 0.2% power per catch, so 50 catches is roughly 10% lost."
        />
        <N
          k="KeeperRecharges"
          label="Recharges per trip"
          help="How many times to enchant in one visit; each refills about 5%."
        />
        <T
          k="KeeperRelicKey"
          label="Relic hotbar key"
          max={1}
          required
          help="The hotbar slot the Enchant Relic sits on."
        />
        <T k="KeeperInvKey" label="Inventory key" max={1} help="Key that opens the inventory (G in Fisch)." />
        <N
          k="KeeperBetweenDelay"
          label="Between relics (ms)"
          help="Pause between one enchant and the next; too quick and only the first registers. Keep about 2000."
        />
        <N k="KeeperStepDelay" label="Step delay (ms)" help="Pause after each click." />
        <N k="KeeperOpenDelay" label="Menu delay (ms)" help="Pause after opening or closing the inventory." />
        {relic === '' && <p className="w-full text-[10px] text-danger">Set a relic hotbar key to enable.</p>}
      </Box>
      <Box icon="ti-keeper-2" title="Button positions">
        <PositionRow label="Enchant Rod" kx="KeeperEnchantX" ky="KeeperEnchantY" which="enchant" />
        <PositionRow label="Confirm" kx="KeeperConfirmX" ky="KeeperConfirmY" which="confirm" />
      </Box>
      <Box icon="ti-keeper-3" title="Status">
        <StatusBox text={text} />
      </Box>
    </AddOnPage>
  )
}

function Webhook() {
  const url = useStr('WebhookURL')
  const test = async () => {
    if (!url.trim()) return void alertBox('Enter a webhook URL first.')
    const r = await window.lazyfish.request('webhook.test')
    void alertBox(
      r.type === 'error'
        ? 'Could not send. Check the URL is a full Discord webhook link and that you are online.'
        : 'Test message sent.',
    )
  }
  return (
    <AddOnPage name="Discord Webhook" k="WebhookOn">
      <Box icon="ti-hook-1" title="Webhook URL">
        <StrField
          k="WebhookURL"
          type="password"
          className="w-full"
          placeholder="https://discord.com/api/webhooks/..."
        />
      </Box>
      <Box icon="ti-hook-2" title="Reports and alerts">
        <N k="WebhookSummaryMin" label="Status report every (min)" />
        <N k="WebhookStallMin" label="Alert if no catch for (min)" />
        <F k="WebhookOnAlert" label="Send alerts (stopped, stalled, re-equip)" />
        <F k="WebhookOnCatch" label="Send a message for every catch" />
      </Box>
      <Box icon="ti-hook-3" title="Screenshot and test">
        <F k="WebhookShot" label="Attach a screenshot to status reports" />
        <Note>
          Captures the whole screen. It shows your username, level and cash, and is deleted right after it is
          sent.
        </Note>
        <div className="pt-1">
          <Btn onClick={test}>Send test message</Btn>
        </div>
      </Box>
    </AddOnPage>
  )
}

const VIEWS: Record<AddOn, () => ReactNode> = {
  totem: Totem,
  aquarium: Aquarium,
  keeper: Keeper,
  webhook: Webhook,
}

export default function Utilities() {
  const sub = useUi((s) => s.sub)
  if (!sub) return <Hub />
  const View = VIEWS[sub]
  return <View />
}
