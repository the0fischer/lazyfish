import { useState } from 'react'
import schema from '../../../config/schema/settings.schema.json'
import { useBackendStore } from '../bridge/store'
import { ask, openColorManager, useUi } from '../bridge/ui'
import { Btn } from '../components/Controls'
import { C, F, N, S, useStr } from '../components/Fields'
import { Box, Lines, Note } from '../components/Layout'
import { cn } from '../lib/cn'
import ColorManager from './ColorManager'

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
]

const ROD_HELP =
  'Extra behaviour for rods with their own mechanics; always use the default rod skin because other skins change how the bar looks and break detection. Choosing a rod sets the Detection mode and loads its recommended colours. Splitbranch Twig clicks one of two fish when asked; Stellarwave Melody clicks zodiac signs.'

const DETECT_HELP =
  "Precision looks at the bar every frame and tracks how fast the fish is moving, so it aims where the fish is going; almost no tuning needed. Lines reads the bar's edges instead of matching colours, so colours don't need picking. Manual is the older steering with many tuning numbers."

// Everything "Restore defaults" resets: Minigame, Rods, Tuning, fish-line tolerance and the two cast-bar colours.
const RESET_SECTIONS = ['Minigame', 'Rods', 'Tuning']
const RESET_EXTRA = ['FishBarColorTolerance', 'PerfectGreenColor', 'PerfectWhiteColor']
const resetValues = () =>
  Object.fromEntries(
    (schema.fields as { section: string; key: string; default: string }[])
      .filter((f) => RESET_SECTIONS.includes(f.section) || RESET_EXTRA.includes(f.key))
      .map((f) => [f.key, f.default]),
  )

const CM_NOTE = 'Every entry holds a LIST - add each shade.'

function DetectionCheck() {
  const running = useBackendStore((s) => s.running)
  const [on, setOn] = useState(false)
  const [out, setOut] = useState('')
  const toggle = async () => {
    if (on) {
      setOn(false)
      setOut('Test stopped.')
      return void ask('detect.stop')
    }
    if (running) return setOut('Stop the macro first - the test needs the capture to itself.')
    setOut('')
    const r = await ask('detect.start')
    setOn(r.type !== 'error')
  }
  return (
    <Box icon="ti-detect" title="Detection check">
      <div className="flex w-full items-center gap-2">
        <Btn onClick={toggle}>{on ? 'Stop test' : 'Test detection'}</Btn>
        <p className="min-w-0 flex-1 truncate text-[10.5px] text-soft">{out}</p>
      </div>
      <Note>Press Test, then cast your rod and play a minigame to see what it picks up.</Note>
    </Box>
  )
}

function Setup() {
  const rod = useStr('SpecialRod')
  const mode = useStr('ControlMode')
  const restoreDefaults = async () => {
    await ask('setMany', { values: resetValues() })
    await useBackendStore.getState().refresh()
  }
  const showColours =
    !['Pinions Aria', 'Tryhard Rod', 'Stellarwave Melody'].includes(rod) &&
    (mode !== 'Lines' || rod === 'Remembrance')
  const manual = mode === 'Manual'

  return (
    <>
      <Box icon="ti-detect" title="Detection">
        <S
          k="ControlMode"
          label="Detection mode"
          options={['Manual', 'Precision', 'Lines']}
          help={DETECT_HELP}
        />
        <S
          k="SpecialRod"
          label="Special rod (use default skin)"
          options={RODS}
          className="w-[150px]"
          help={ROD_HELP}
        />
      </Box>

      {showColours && (
        <Box icon="ti-colours" title="Colours">
          <C k="FishColor" label="Fish line colour" help="The thin marker that slides along the bar." />
          <C
            k="BarLeftColor"
            label="Bar left-end colour"
            help="Left end of the reeling bar. Each entry is a LIST: if the bar changes shade as it fills, add every shade its left end takes."
          />
          <C k="BarRightColor" label="Bar right-end colour" help="Right end of the bar; same idea as left." />
          <C k="ArrowColor" label="Bar arrow colour" help="The small arrow drawn inside the bar." />
          <N
            k="BarColorTolerance"
            label="Bar colour tolerance"
            help="How closely picked colours must match. Higher = more forgiving; too high matches the wrong thing. Better to add another shade in the Color Manager than to widen this."
          />
          <N
            k="FishBarColorTolerance"
            label="Fish line tolerance"
            help="How closely a pixel must match the fish-line colour. Raise it if the minigame is never detected; too high mistakes scenery for the fish."
          />
          <N
            k="ArrowColorTolerance"
            label="Arrow tolerance"
            help="How closely the arrow's colour must match. Higher helps if the rod shifts hue or the screen shakes."
          />
          <div className="flex w-full items-center gap-2 pt-1">
            <Btn onClick={() => openColorManager()}>Color Manager (F9)</Btn>
            <Note className="w-auto">{CM_NOTE}</Note>
          </div>
          <div className="flex w-full items-center gap-2 pt-1">
            <Btn onClick={restoreDefaults}>Restore defaults</Btn>
            <Note className="w-auto">Resets Setup and every Color Manager colour.</Note>
          </div>
        </Box>
      )}

      {rod === 'Pinions Aria' && (
        <Box icon="ti-notes" title="NOTES">
          <C k="NoteColor" label="Note colour" help="Colour of the falling notes." />
          <N
            k="NoteColorTolerance"
            label="Note tolerance"
            help="Leave at 15. Pink note line missing while notes fall: raise to 18-22. Fish icon getting marked as a note: lower to 10-12. (Capped at 25.)"
          />
          <N
            k="NoteBias"
            label="Note priority"
            help="Leave at 100. 0 = ignore notes. Lower to 80 or 60 if fish are lost while the bar is off chasing a note."
          />
          <N
            k="NoteHandoff"
            label="Resonance hand-off (px)"
            help="Resonance state only. Pixels before a note lands to start moving to the next one. 0 = never leave early."
          />
          <div className="flex w-full items-center gap-2 pt-1">
            <Btn onClick={() => openColorManager('NoteColor')}>Color Manager (F9)</Btn>
            <Note className="w-auto">Notes are hunted across the Shake search area.</Note>
          </div>
        </Box>
      )}

      {rod === 'Halibut Harpoon' && (
        <Box icon="ti-rod-a" title="HALIBUT HARPOON">
          <F
            k="HalibutPlayMinigame"
            label="Play minigame"
            help="On = the bar goes for the exclamation mark when it appears (harpoon minigame). Off = the bar stays on the fish line and ignores the mark."
          />
        </Box>
      )}

      {rod === 'Remembrance' && (
        <Box icon="ti-rod-b" title="REMEMBRANCE">
          <S
            k="RemembranceMode"
            label="Rod state"
            options={['Living', 'Departed']}
            help="Which state the rod is in. Both put a second black fish line on the bar. Living: sitting on both lines pauses progress. Departed: sitting on both loses progress, so the bar keeps clear of the black line."
          />
          <Note>Switching state re-fills the bar colours - they differ between the two.</Note>
        </Box>
      )}

      {rod === 'Stellarwave Melody' && (
        <>
          <Box icon="ti-rod-b" title="STELLARWAVE MELODY">
            <F
              k="SwClickSigns"
              label="Click the signs"
              help="On = clicks the zodiac signs on the bar in the order shown above it while still reeling. Off = only reels."
            />
            <F
              k="SwFastClicks"
              label="Fast sign clicks"
              help="On = clicks each sign as soon as it appears with a shorter click. Off = waits until each sign is fully drawn. Turning it on/off also reloads the rod preset."
            />
            <F
              k="SwRetryClicks"
              label="Retry failed clicks"
              help="On = keeps trying a sign whose click did not go through (up to 3 more times) and clicks a sign that does not look like the expected one. Off = fewer retries."
            />
          </Box>
          <Box icon="ti-rod-c" title="STELLARWAVE COLORS - ONLY IF THE BAR OR FISH IS NOT PICKED UP">
            <Note>Filled in with the rod's own colours. Empty a box to go back to its normal colour.</Note>
            <C
              k="StellarBarColors"
              label="Bar colour"
              allowEmpty
              help="The thin dark purple frame around the bar (not the colourful inside). Normal colour 0x55446D."
            />
            <N
              k="StellarBarTol"
              label="Bar tolerance"
              help="How closely a pixel must match. Leave at the default."
            />
            <C
              k="StellarFishColors"
              label="Fish colour"
              allowEmpty
              help="The light-blue line of the fish. Normal colour 0xAFDAE8."
            />
            <N k="StellarFishTol" label="Fish tolerance" />
            <C
              k="StellarHeadColors"
              label="Fish head colour"
              allowEmpty
              help="The white note head just above the bar. Normal colour 0xFFFFFF."
            />
            <N k="StellarHeadTol" label="Fish head tolerance" />
            <div className="flex w-full items-center gap-2 pt-1">
              <Btn onClick={() => openColorManager('StellarBarColors')}>Color Manager (F9)</Btn>
              <Note className="w-auto">Pick from screen, then click that part in game.</Note>
            </div>
          </Box>
        </>
      )}

      {rod === 'Tryhard Rod' && (
        <Box icon="ti-rod-c" title="EXTRA COLORS (TRYHARD ROD) - ONLY IF THE BAR OR FISH IS NOT PICKED UP">
          <Note>Empty = the rod's own detection, exactly as before. These are added on top of it.</Note>
          <C
            k="TryhardBarColors"
            label="Extra bar colours"
            allowEmpty
            help="Click the bar while the fish is inside it (bright red) and while it is outside (dark red). e.g. 0x9E0406, 0x37080C."
          />
          <N k="TryhardBarTol" label="Bar tolerance" help="Leave at the default." />
          <C
            k="TryhardFishColors"
            label="Extra fish colours"
            allowEmpty
            help="Click the dark marker that sticks out above the bar. e.g. 0x30070C."
          />
          <N k="TryhardFishTol" label="Fish tolerance" />
          <C
            k="TryhardTrackColors"
            label="Extra track colours"
            allowEmpty
            help="Only if the bar is still not found: click the dark red track beside the bar. e.g. 0x1F121A."
          />
          <N k="TryhardTrackTol" label="Track tolerance" />
          <div className="pt-1">
            <Btn onClick={() => openColorManager('TryhardBarColors')}>Color Manager (F9)</Btn>
          </div>
        </Box>
      )}

      {rod === 'Castbound' && (
        <Box icon="ti-rod-a" title="EXTRA COLORS (CASTBOUND) - ONLY IF THE BAR OR SWORD IS NOT PICKED UP">
          <Note>Empty = the rod's own detection, exactly as before. These are added on top of it.</Note>
          <C
            k="CastboundTrackColors"
            label="Extra track colours"
            allowEmpty
            help="Pick this first. Click the purple track the bar slides on; add a click where it runs over bright scenery too."
          />
          <N k="CastboundTrackTol" label="Track tolerance" />
          <C
            k="CastboundFishColors"
            label="Extra sword colours"
            allowEmpty
            help="0x5522A3 is the normal sword colour and changes nothing on its own. Add your own picks after it: click the purple sword marker the bar chases."
          />
          <N k="CastboundFishTol" label="Sword tolerance" />
          <C
            k="CastboundBarColors"
            label="Extra bar colours"
            allowEmpty
            help="Only helps if the bar looks very dark on your screen. Click the bar."
          />
          <N k="CastboundBarTol" label="Bar tolerance" />
          <div className="pt-1">
            <Btn onClick={() => openColorManager('CastboundTrackColors')}>Color Manager (F9)</Btn>
          </div>
        </Box>
      )}

      {rod === 'Requiem' && (
        <Box icon="ti-rod-d" title="REQUIEM REEL">
          <N
            k="ReelMinHold"
            label="Min hold (ms)"
            help="Once the mouse is pressed it will not release for at least this long. Raise it if the reel keeps snapping; too high is sluggish."
          />
          <N
            k="ReelMinRelease"
            label="Min release (ms)"
            help="Once released it will not press again for at least this long."
          />
        </Box>
      )}

      {rod === 'Black Fairy' && (
        <Box icon="ti-rod-d" title="BLACK FAIRY">
          <N
            k="FairyKeyMs"
            label="Key timing (ms)"
            help="Presses this many ms earlier. Raise it if the needle stops after the star, lower it if it stops before."
          />
        </Box>
      )}

      {rod === 'Recordbreaker' && (
        <Box icon="ti-rod-d" title="RECORDBREAKER">
          <N k="RecordKeyMs" label="Key timing (ms)" help="Same idea; relative to the yellow part." />
        </Box>
      )}

      {manual ? (
        <>
          <Box icon="ti-steer" title="MANUAL STEERING">
            <p className="w-full text-[10px] text-danger">
              Wrong values break tracking. Hover a ? to learn more.
            </p>
            <N
              dec
              k="StableRightMultiplier"
              label="Stable Right Multiplier"
              help="Gas pedal for moving right. Too high = shoots past the fish, too low = never catches up."
            />
            <N
              dec
              k="StableRightDivision"
              label="Stable Right Division"
              help="Brakes after moving right. Bigger = weaker brakes (slides past); smaller = stronger (stops early). Works backwards."
            />
            <N
              dec
              k="StableLeftMultiplier"
              label="Stable Left Multiplier"
              help="Gas pedal for moving left."
            />
            <N dec k="StableLeftDivision" label="Stable Left Division" help="Brakes after moving left." />
            <N
              dec
              k="UnstableRightMultiplier"
              label="Unstable Right Multiplier"
              help="Gas pedal for right, used only when the macro cannot see the bar and is guessing."
            />
            <N
              dec
              k="UnstableRightDivision"
              label="Unstable Right Division"
              help="Brakes for the guessing right move."
            />
            <N
              dec
              k="UnstableLeftMultiplier"
              label="Unstable Left Multiplier"
              help="Gas pedal for left while guessing."
            />
            <N
              dec
              k="UnstableLeftDivision"
              label="Unstable Left Division"
              help="Brakes for the guessing left move."
            />
            <N
              dec
              k="RightAnkleBreakMultiplier"
              label="Right Ankle Break Multiplier"
              help="Tiny pause before turning round to go right. Too high = smooth but slow; too low = jittery."
            />
            <N
              dec
              k="LeftAnkleBreakMultiplier"
              label="Left Ankle Break Multiplier"
              help="Tiny pause before turning round to go left."
            />
          </Box>
          <Box icon="ti-rules" title="Quick rules - Manual">
            <Lines
              items={[
                'Right values should be higher than left values.',
                'Unstable values higher than stable.',
                'Keep every Division between 1.0 and 1.5.',
                'Overshoots the fish? Lower the multiplier. Too slow to catch up? Raise it.',
                'Change one value at a time, by about 15%.',
              ]}
            />
          </Box>
        </>
      ) : (
        <>
          <Box icon="ti-steer" title="PRECISION STEERING">
            <N
              dec
              k="Kp"
              label="Kp"
              help="How hard it steers based on distance from the fish. Too high = overshoots and wobbles; too low = drifts. Safe range 0.3-0.8."
            />
            <N
              dec
              k="Kd"
              label="Kd"
              help="How hard it steers based on speed (the most important value). Too high = sluggish; too low = oscillates."
            />
            <N
              dec
              k="VelocitySmoothing"
              label="Velocity Smoothing"
              help="How much it trusts the newest speed reading (0.2 = 20% new). Higher reacts faster but jitters. 0-1."
            />
            <N
              dec
              k="StoppingDistanceMultiplier"
              label="Stopping Distance"
              help="How early it starts braking. Too high = crawls; too low = sails past."
            />
          </Box>
          <Box icon="ti-rules" title="Quick rules - Precision / Lines">
            <Lines
              items={[
                'Try the defaults first.',
                'Wobbles on the fish? Raise Kd.',
                'Slow to catch a fish that bolts? Raise Kp.',
                'Sails past? Raise Stopping Distance. Crawls? Lower it.',
                'Kd matters most; Kp near 0.5 and Kd near 0.3 is a good start.',
                'Change one value at a time, by about 0.1.',
              ]}
            />
          </Box>
        </>
      )}

      <Box icon="ti-steer" title="Bar behaviour">
        <N
          k="BarCalculationFailsafe"
          label="Minigame failsafe (s)"
          help="Max seconds for one minigame including waiting for the bar. If exceeded the macro re-equips the rod and starts a fresh cast."
        />
        <N
          k="StabilizerLoop"
          label="Stabilizer clicks"
          help="Rapid clicks after each move to hold the bar still. Higher = steadier; lower = reacts faster."
        />
        <N
          dec
          k="SideBarRatio"
          label="Side bar ratio"
          help="How far in from the edges the amber markers sit. 0-1."
        />
        <N
          dec
          k="SideBarWaitMultiplier"
          label="Side wait multiplier"
          help="How long it waits at the far edges before coming back."
        />
      </Box>

      <DetectionCheck />
    </>
  )
}

const VIEW =
  'flex h-[22px] min-w-0 flex-1 items-center justify-center gap-[5px] rounded-ctl border text-[11px]'

export default function Minigame() {
  const view = useUi((s) => s.view)
  const pick = (v: 'setup' | 'colour') => useUi.setState({ view: v })
  return (
    <>
      <div className="flex h-[24px] w-full shrink-0 items-start gap-2">
        {(
          [
            ['setup', 'Setup', 'view-setup'],
            ['colour', 'Color Manager', 'view-colour'],
          ] as const
        ).map(([v, label, icon]) => (
          <Btn
            key={v}
            variant={view === v ? 'accent' : 'default'}
            icon={view === v ? icon : 'btn-caret'}
            onClick={() => pick(v)}
            className={cn(VIEW, 'px-3')}
          >
            {label}
          </Btn>
        ))}
      </div>
      {view === 'setup' ? <Setup /> : <ColorManager />}
    </>
  )
}
