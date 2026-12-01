import { N, S, T } from '../components/Fields'
import { Box, Note } from '../components/Layout'

export default function Shake() {
  return (
    <>
      <Box icon="ti-shake-mode" title="Mode">
        <S
          k="ShakeMode"
          label="Shake mode"
          options={['Navigation', 'Disabled']}
          help="Navigation = press the in-game navigation key to hit the shake button. Disabled = the macro does not shake."
        />
        <T
          k="NavigationKey"
          label="In-game navigation key"
          max={1}
          help="The key that selects the shake button in Fisch."
        />
      </Box>
      <Box icon="ti-shake-area" title="Search area">
        <Note>Limits where the macro looks, as % of the Roblox window.</Note>
        <N
          k="NavigationShakeFailsafe"
          label="Navigation failsafe (s)"
          help="Give up shaking after this many seconds."
        />
        <N
          k="NavigationSpamDelay"
          label="Navigation spam delay (ms)"
          help="Pause between navigation key presses."
        />
        <N k="ShakeAreaLeftPct" label="Search area left (%)" />
        <N k="ShakeAreaRightPct" label="Search area right (%)" />
        <N k="ShakeAreaTopPct" label="Search area top (%)" />
        <N k="ShakeAreaBottomPct" label="Search area bottom (%)" />
      </Box>
    </>
  )
}
