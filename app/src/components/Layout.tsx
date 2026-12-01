import {
  createContext,
  useCallback,
  useEffect,
  useId,
  useRef,
  useState,
  type PointerEvent,
  type ReactNode,
} from 'react'
import { useUi } from '../bridge/ui'
import { cn } from '../lib/cn'
import { Img } from '../lib/icons'
import { Help } from './Controls'

export const BoxCtx = createContext('')

/** Bordered group box with an icon + bold title. Shows the "not a number" notes of its own fields. */
export function Box({
  icon,
  title,
  children,
  warn,
  className,
}: {
  icon?: string
  title?: string
  children: ReactNode
  warn?: boolean
  className?: string
}) {
  const id = useId()
  const invalid = useUi((s) => s.invalid)
  const notes = Object.values(invalid).filter((i) => i.box === id)
  return (
    <BoxCtx.Provider value={id}>
      <section
        className={cn(
          'flex w-full shrink-0 flex-col gap-[2px] overflow-clip rounded-box border bg-bg px-[10px] pt-2 pb-[9px]',
          warn ? 'border-warn-line' : 'border-line',
          className,
        )}
      >
        {title && (
          <>
            <div className="flex items-center gap-[5px]">
              {icon && <Img name={icon} />}
              <h2 className="text-[11px] font-bold">{title}</h2>
            </div>
            <div className="h-[3px]" />
          </>
        )}
        {children}
        {notes.map((n) => (
          <p key={n.text} className="w-full text-[10px] text-danger">
            {n.text}
          </p>
        ))}
      </section>
    </BoxCtx.Provider>
  )
}

/** label ... control ... help slot. `lock` greys the label and shows why the row is disabled. */
export function Row({
  label,
  help,
  lock,
  children,
}: {
  label: ReactNode
  help?: string
  lock?: string
  children?: ReactNode
}) {
  return (
    <div className="flex h-[24px] w-full shrink-0 items-center gap-1.5">
      <div className="flex min-w-0 flex-1 items-center gap-1.5 whitespace-nowrap">
        <p className={cn('text-[11px]', lock && 'text-mute')}>{label}</p>
        {lock && <p className="text-[9px] text-accent">{lock}</p>}
      </div>
      <div className="flex items-center justify-end gap-[5px]">{children}</div>
      <Help text={help} />
    </div>
  )
}

export const Note = ({ children, className }: { children: ReactNode; className?: string }) => (
  <p className={cn('w-full text-[10px] text-mute', className)}>{children}</p>
)

export const Lines = ({ items }: { items: string[] }) => (
  <div className="flex w-full flex-col gap-[2px] text-[10.5px] text-soft">
    {items.map((t) => (
      <p key={t}>• {t}</p>
    ))}
  </div>
)

/** 202px page body with the Figma-style 4px scrollbar thumb (wheel or drag). */
export function Scroll({ children }: { children: ReactNode }) {
  const el = useRef<HTMLDivElement>(null)
  const [thumb, setThumb] = useState({ h: 0, top: 0 })
  const update = useCallback(() => {
    const e = el.current
    if (!e) return
    const { clientHeight: c, scrollHeight: s, scrollTop: t } = e
    if (s <= c + 1) return setThumb({ h: 0, top: 0 })
    const track = c - 4
    const h = Math.max(24, (track * c) / s)
    setThumb({ h, top: 2 + ((track - h) * t) / (s - c) })
  }, [])
  useEffect(() => {
    const e = el.current
    if (!e) return
    const ro = new ResizeObserver(update)
    ro.observe(e)
    if (e.firstElementChild) ro.observe(e.firstElementChild)
    update()
    return () => ro.disconnect()
  }, [update])

  const drag = (ev: PointerEvent<HTMLDivElement>) => {
    const e = el.current!
    ev.currentTarget.setPointerCapture(ev.pointerId)
    const y0 = ev.clientY
    const t0 = e.scrollTop
    const ratio = (e.scrollHeight - e.clientHeight) / (e.clientHeight - 4 - thumb.h)
    const move = (m: globalThis.PointerEvent) => (e.scrollTop = t0 + (m.clientY - y0) * ratio)
    const up = () => {
      window.removeEventListener('pointermove', move)
      window.removeEventListener('pointerup', up)
    }
    window.addEventListener('pointermove', move)
    window.addEventListener('pointerup', up)
  }

  return (
    <div className="relative h-[202px] shrink-0 bg-panel">
      <div ref={el} onScroll={update} className="h-full [scrollbar-width:none] overflow-y-scroll">
        <div className="flex flex-col gap-2 px-[10px] pt-2 pb-[10px]">{children}</div>
      </div>
      {thumb.h > 0 && (
        <div
          onPointerDown={drag}
          style={{ height: thumb.h, top: thumb.top }}
          className="absolute right-[3px] w-[4px] rounded-[2px] bg-line"
        />
      )}
    </div>
  )
}
