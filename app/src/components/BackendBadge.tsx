import { Glyph } from '../lib/icons'

/** Red twin of RobloxBadge shown under the app frame while the backend isn't ready. Electron adds BADGE_SPACE (40px) of window for it. */
export function BackendBadge({ text }: { text: string }) {
  return (
    <div className="mt-2 flex w-[502px] justify-center">
      <div className="flex h-[26px] items-center gap-1.5 rounded-ctl border border-danger bg-bg px-3 text-[11px] font-medium">
        <Glyph name="warn-13" className="text-danger" />
        {text}
      </div>
    </div>
  )
}
