import { Glyph } from '../lib/icons'

/** Non-critical heads-up (yellow twin of RobloxBadge) shown under the app frame while the macro runs. Electron adds BADGE_SPACE (40px) of window for it. */
export function RunningBadge() {
  return (
    <div className="mt-2 flex w-[502px] justify-center">
      <div className="flex h-[26px] items-center gap-1.5 rounded-ctl border border-accent bg-bg px-3 text-[11px] font-medium">
        <Glyph name="warn-13" className="text-accent" />
        Macro running - changes apply on next start
      </div>
    </div>
  )
}
