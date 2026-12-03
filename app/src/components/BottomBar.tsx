import { useBackendStore } from '../bridge/store'
import { cn } from '../lib/cn'
import { Glyph, Img } from '../lib/icons'

const small =
  'flex h-[20px] w-[22px] shrink-0 items-center justify-center rounded-ctl border border-line bg-raise p-0 disabled:opacity-40'
const wide =
  'flex h-[20px] shrink-0 items-center justify-center gap-[5px] rounded-ctl border px-3 text-[11px] disabled:opacity-40'
const readout =
  'flex h-[20px] items-center overflow-clip rounded-ctl border border-line bg-ro px-2 text-[11px] whitespace-nowrap'

/** Always-visible footer: profile switcher, live status, Start / Reload / Exit and the version. */
export function BottomBar() {
  const { state, status, running, connection, selectProfile, action } = useBackendStore()
  const ready = connection === 'ready' && !!state
  const profiles = state?.profiles ?? []
  const cycle = (d: number) => {
    if (!profiles.length) return
    const i = profiles.indexOf(state?.activeProfile ?? '')
    void selectProfile(profiles[(i + d + profiles.length) % profiles.length])
  }
  const keys = state?.hotkeys ?? { start: 'F1', reload: 'F2', stop: 'F3' }
  const toggle = () => void action(running ? 'stop' : 'start')

  return (
    <footer className="flex h-[51px] w-[500px] shrink-0 flex-col gap-1.5 border-t border-line bg-bar pt-[2px] pr-3 pb-[3px] pl-[14px]">
      <div className="flex h-[20px] items-center gap-2.5">
        <span className="text-mute">Profile:</span>
        <button disabled={!ready} onClick={() => cycle(-1)} className={small} title="Previous profile">
          <Img name="caret-left" />
        </button>
        <div className={cn(readout, 'w-[92px]')}>{state?.activeProfile ?? ''}</div>
        <button disabled={!ready} onClick={() => cycle(1)} className={small} title="Next profile">
          <Img name="caret-right" />
        </button>
        <div className="w-[2px] shrink-0" />
        <span className="-ml-[8px] text-mute">Status:</span>
        <div className={cn(readout, 'min-w-0 flex-1')}>{status}</div>
      </div>
      <div className="flex h-[20px] items-center gap-2.5">
        <button
          disabled={!ready}
          onClick={toggle}
          className={cn(
            wide,
            running
              ? 'border-danger bg-danger font-semibold text-white'
              : 'border-accent bg-accent font-semibold text-bg',
          )}
        >
          {running ? <Img name="stop-solid" /> : <Glyph name="play" />}
          {running ? 'Stop' : 'Start'} ({keys.start})
        </button>
        <button
          disabled={!ready}
          onClick={() => void action('reload')}
          className={cn(wide, 'border-line bg-raise font-medium')}
        >
          <Img name="reload" />
          Reload ({keys.reload})
        </button>
        <button
          onClick={() => window.lazyfish.windowControl('close')}
          className={cn(wide, 'border-line bg-raise font-medium')}
        >
          <Img name="stop" />
          Exit ({keys.stop})
        </button>
        <div className="min-w-px flex-1" />
        <button title="Join the Discord server" onClick={() => void window.lazyfish.joinDiscord()} className="p-0">
          <Img name="discord" className="size-[16px]" />
        </button>
        <button title="LazyFish on GitHub" onClick={() => void window.lazyfish.openGithub()} className="p-0">
          <Img name="github" className="size-[16px]" />
        </button>
        <span className="text-[10px] text-mute">v{state?.version ?? '1.3.2'}</span>
      </div>
    </footer>
  )
}
