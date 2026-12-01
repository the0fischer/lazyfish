import { Glyph } from '../lib/icons'

/** Shown under the app frame while Roblox isn't running. Electron adds BADGE_SPACE (40px) of window for it. */
export function RobloxBadge() {
  return (
    <div className="mt-2 flex w-[502px] justify-center">
      <div className="flex h-[26px] items-center gap-1.5 rounded-ctl border border-danger bg-bg px-3 text-[11px] font-medium">
        <Glyph name="warn-13" className="text-danger" />
        Roblox not found
      </div>
    </div>
  )
}
