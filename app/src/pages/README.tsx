import { Box, Lines } from '../components/Layout'
import { Img } from '../lib/icons'

const FISCH = [
  'Extra Brightness: slider all the way to the right (max)',
  'Camera Shake: off',
  'Fishing Minigame Shake: slider all the way to the left (0)',
  'Show Enchant Info: off',
]
const WINDOWS = [
  'Run Roblox in fullscreen; if detection fails use windowed fullscreen instead.',
  'Windows display scale must be 100% (Settings > System > Display > Scale), then restart the PC.',
  'Turn off HDR in Windows; HDR changes the colours the macro looks for.',
  'Do not resize, move or un-fullscreen the Roblox window while the macro runs; it is measured once at Start.',
  'Set Roblox graphics quality to low, or leave "Auto-lower graphics" ticked on the General page.',
]

export default function README() {
  return (
    <>
      <div className="flex items-center gap-1.5">
        <Img name="warn-16" />
        <h1 className="text-[13px] font-bold">Read this first</h1>
      </div>
      <p className="text-[11px] text-mute">These must be set exactly like this before you press Start.</p>
      <Box icon="ti-readme-2" title="Fisch settings (Menu)">
        <Lines items={FISCH} />
      </Box>
      <Box icon="ti-readme-3" title="Windows / Roblox">
        <Lines items={WINDOWS} />
      </Box>
    </>
  )
}
