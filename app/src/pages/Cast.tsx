import { openColorManager } from '../bridge/ui'
import { Btn } from '../components/Controls'
import { C, N, S } from '../components/Fields'
import { useStr } from '../components/Fields'
import { Box, Lines } from '../components/Layout'

export default function Cast() {
  const perfect = useStr('CastMode') === 'Perfect'
  return (
    <>
      <Box icon="ti-cast-mode" title="Cast mode">
        <S
          k="CastMode"
          label="Cast mode"
          options={['Normal', 'Perfect']}
          help="Normal holds the mouse for a fixed time then lets go (simple, reliable). Perfect watches the cast power bar and lets go the instant it fills, for a perfect cast every time; needs the green and white bar colours picked."
        />
      </Box>

      {perfect ? (
        <>
          <Box icon="ti-cast-perfect" title="Perfect cast">
            <N
              k="PerfectGreenTolerance"
              label="Green tolerance"
              help="How closely the green marker on the cast bar must match. Higher = more forgiving; too high matches the wrong thing."
            />
            <N
              k="PerfectWhiteTolerance"
              label="White tolerance"
              help="How closely the white fill bar must match. Too high matches other white UI."
            />
            <N
              k="PerfectFailTimeout"
              label="Fail timeout (s)"
              help="How long to wait for a perfect release before giving up and letting go anyway. Stops the macro hanging if the bar is never found."
            />
            <N
              k="PerfectReleaseTiming"
              label="Release timing"
              dec
              help="Nudges when it lets go. Negative = release earlier (if it releases too late), positive = later (if too early). 0 = default."
            />
            <N
              k="PerfectWaitCycles"
              label="Wait swings"
              help="How many full up-and-down swings of the white bar to watch before releasing. 1 = steadier but about 0.8 s slower per cast; 0 = release on the first swing."
            />
            <C
              k="PerfectGreenColor"
              label="Green bar colour"
              help="Colour of the green marker; picked with the Color Manager."
            />
            <C
              k="PerfectWhiteColor"
              label="White bar colour"
              help="Colour of the white fill; picked with the Color Manager."
            />
            <div className="pt-1">
              <Btn onClick={() => openColorManager('PerfectGreenColor')}>Color Manager (F9)</Btn>
            </div>
          </Box>
          <Box icon="ti-rules" title="Quick rules - Perfect">
            <Lines
              items={[
                'Releases too late? Lower Release timing by 0.5.',
                'Releases too early? Raise it by 0.5.',
                'Never releases at all? Re-pick the green and white colours in the Color Manager, or raise the tolerances.',
                'Falls back to a normal cast if the bar is never found, so a bad calibration cannot hang it.',
              ]}
            />
          </Box>
        </>
      ) : (
        <>
          <Box icon="ti-cast-normal" title="Normal cast">
            <N
              k="HoldRodCastDuration"
              label="Hold rod cast duration (ms)"
              help="How long the mouse is held to cast. Higher = casts further out, lower = closer in."
            />
            <N
              k="WaitForBobberDelay"
              label="Wait for bobber delay (ms)"
              help="How long to wait after casting before looking for the shake button. Raise it if shaking starts before the bobber has landed."
            />
          </Box>
          <Box icon="ti-rules" title="Quick rules - Normal">
            <Lines
              items={[
                'Casts a fixed distance every time.',
                'Raise the hold duration to cast further out.',
                'Raise the bobber delay on laggy servers.',
                'No colours to calibrate - this always works.',
              ]}
            />
          </Box>
        </>
      )}
    </>
  )
}
