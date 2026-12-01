import type { ReactNode } from 'react'
import { Img } from '../lib/icons'

const orb = 'absolute top-[8.5px] size-[11px] p-0'

/** The 502x308 frameless window: rounded frame, Figma title bar (fish tab, title, orbs), then the content. */
export function WindowFrame({ children }: { children: ReactNode }) {
  const { windowControl } = window.lazyfish
  return (
    <div className="relative flex h-[308px] w-[502px] flex-col overflow-clip rounded-[14px] border border-line bg-bg">
      <div className="relative h-[28px] w-[500px] shrink-0 overflow-clip bg-titlebar [-webkit-app-region:drag]">
        <Img name="fish-tab" className="absolute top-0 left-0" />
        <div className="absolute top-[4px] left-[6px] h-[19px] w-[30px] overflow-clip">
          <Img name="logo" className="absolute top-0 left-[4px]" />
        </div>
        <div className="pointer-events-none absolute top-[7px] left-[204px] flex items-center gap-1.5">
          <span className="text-[12px] font-semibold tracking-[0.3px]">LazyFish</span>
          <span className="rounded-full bg-accent px-[5px] py-px text-[8px] font-bold tracking-[0.6px] text-bg">
            BETA
          </span>
        </div>
        <button
          title="Minimize"
          onClick={() => windowControl('minimize')}
          className={`${orb} left-[444px] [-webkit-app-region:no-drag]`}
        >
          <Img name="minimize" />
        </button>
        <button title="Maximize (disabled)" disabled className={`${orb} left-[461px]`}>
          <Img name="maximize-disabled" />
        </button>
        <button
          title="Close"
          onClick={() => windowControl('close')}
          className={`${orb} left-[478px] [-webkit-app-region:no-drag]`}
        >
          <Img name="close" />
        </button>
        <div className="absolute top-[27px] left-0 h-px w-[500px] bg-[linear-gradient(90deg,#ffcf31_0%,rgba(255,207,49,0.25)_45%,#333_80%,#333_100%)]" />
      </div>
      {children}
    </div>
  )
}
