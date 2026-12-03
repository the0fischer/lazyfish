import { alertBox, confirmBox } from '../bridge/ui'
import { useBackendStore } from '../bridge/store'
import type { UpdateState } from '../types/lazyfish'
import { Glyph } from '../lib/icons'

const LABEL = (u: UpdateState) =>
  u.stage === 'downloading'
    ? `Downloading v${u.version}... ${u.percent ?? 0}%`
    : u.stage === 'installing'
      ? `Installing v${u.version}, restarting...`
      : u.stage === 'failed'
        ? `Update failed: ${u.error ?? 'unknown error'} - click to retry`
        : `Update available: v${u.version} - click to install`

/** Heads-up under the app frame when a newer release exists; click installs it and restarts. Electron adds BADGE_SPACE (40px) of window for it. */
export function UpdateBadge({ update }: { update: UpdateState }) {
  const running = useBackendStore((s) => s.running)
  const busy = update.stage === 'downloading' || update.stage === 'installing'
  const click = async () => {
    if (running) return void alertBox('Stop the macro first, then update.')
    if (await confirmBox(`Install LazyFish v${update.version} now? The app restarts and your settings are kept.`))
      void window.lazyfish.installUpdate()
  }
  return (
    <div className="mt-2 flex w-[502px] justify-center">
      <button
        disabled={busy}
        onClick={() => void click()}
        title={update.error}
        className="flex h-[26px] max-w-full items-center gap-1.5 truncate rounded-ctl border border-accent bg-bg px-3 text-[11px] font-medium disabled:opacity-70"
      >
        <Glyph name="warn-13" className="shrink-0 text-accent" />
        <span className="truncate">{LABEL(update)}</span>
      </button>
    </div>
  )
}
