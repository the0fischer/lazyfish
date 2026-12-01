import { useEffect, useState, type ButtonHTMLAttributes, type ComponentProps, type ReactNode } from 'react'
import { Glyph, Img } from '../lib/icons'
import { cn } from '../lib/cn'

const ctl = 'h-[22px] rounded-ctl border bg-bg px-2 text-[11px] outline-none'

export function Checkbox({
  checked,
  onChange,
  disabled,
  className,
}: {
  checked: boolean
  onChange?: (v: boolean) => void
  disabled?: boolean
  className?: string
}) {
  return (
    <button
      type="button"
      role="checkbox"
      aria-checked={checked}
      disabled={disabled}
      onClick={() => onChange?.(!checked)}
      className={cn(
        'relative size-[15px] shrink-0 rounded-[4px] border p-0',
        checked ? 'border-accent bg-accent' : 'border-line bg-bg',
        disabled && 'opacity-40',
        className,
      )}
    >
      {checked && <Img name="tick-on" className="absolute top-[2px] left-[2px]" />}
    </button>
  )
}

type InputProps = Omit<ComponentProps<'input'>, 'onChange'> & {
  onChange?: (v: string) => void
  invalid?: boolean
  readOnly?: boolean
}

/** White-on-black text box. Width comes from the caller's className (w-[64px], w-[40px], ...). */
export function TextBox({ onChange, invalid, readOnly, className, ...rest }: InputProps) {
  return (
    <input
      {...rest}
      readOnly={readOnly}
      spellCheck={false}
      onChange={(e) => onChange?.(e.target.value)}
      className={cn(
        ctl,
        invalid ? 'border-danger text-danger' : 'border-line text-text',
        !invalid && !readOnly && 'focus:border-accent',
        readOnly && 'bg-ro',
        'disabled:opacity-40',
        className,
      )}
    />
  )
}

type Variant = 'default' | 'accent' | 'danger'
const variants: Record<Variant, string> = {
  default: 'border-line bg-raise font-medium text-text',
  accent: 'border-accent bg-accent font-semibold text-bg',
  danger: 'border-danger bg-danger font-semibold text-white',
}

export function Btn({
  variant = 'default',
  icon = 'btn-caret',
  className,
  children,
  ...rest
}: ButtonHTMLAttributes<HTMLButtonElement> & { variant?: Variant; icon?: string | false }) {
  return (
    <button
      type="button"
      {...rest}
      className={cn(
        'inline-flex h-[22px] shrink-0 items-center justify-center gap-[5px] rounded-ctl border px-3 text-[11px] whitespace-nowrap enabled:hover:brightness-125 disabled:opacity-40',
        variants[variant],
        className,
      )}
    >
      {icon && <Glyph name={icon} />}
      {children}
    </button>
  )
}

/** Fixed-position popup anchored under an element; flips above when there is no room below. */
function useAnchor<T extends HTMLElement>() {
  const [el, setEl] = useState<T | null>(null)
  const [rect, setRect] = useState<DOMRect | null>(null)
  const open = () => setRect(el?.getBoundingClientRect() ?? null)
  const close = () => setRect(null)
  return [setEl, rect, open, close] as const
}

const FRAME_H = 308

export function Help({ text }: { text?: string }) {
  const [setEl, r, open, close] = useAnchor<HTMLDivElement>()
  if (!text) return <div className="size-[14px] shrink-0" />
  return (
    <div
      ref={setEl}
      onMouseEnter={open}
      onMouseLeave={close}
      className="flex size-[14px] shrink-0 items-center justify-center rounded-ctl border border-help text-[9px] leading-none font-bold text-mute"
    >
      ?
      {r && (
        <div
          style={{
            left: Math.min(Math.max(8, r.right - 210), 502 - 218),
            ...(r.bottom + 70 > FRAME_H ? { bottom: FRAME_H - r.top + 4 } : { top: r.bottom + 4 }),
          }}
          className="pointer-events-none fixed z-40 w-[210px] rounded-ctl border border-line bg-raise px-2 py-[5px] text-left text-[10px] font-normal text-text shadow-lg"
        >
          {text}
        </div>
      )}
    </div>
  )
}

export interface Option {
  value: string
  label?: string
}

export function Select({
  value,
  options,
  onChange,
  className,
  disabled,
}: {
  value: string
  options: (string | Option)[]
  onChange: (v: string) => void
  className?: string
  disabled?: boolean
}) {
  const [setEl, r, open, close] = useAnchor<HTMLDivElement>()
  const opts = options.map((o) => (typeof o === 'string' ? { value: o, label: o } : { label: o.value, ...o }))
  const shown = opts.find((o) => o.value === value)?.label ?? value
  useEffect(() => {
    if (!r) return
    const off = () => close()
    window.addEventListener('blur', off)
    return () => window.removeEventListener('blur', off)
  })
  return (
    <div ref={setEl} className={cn('relative', className)}>
      <button
        type="button"
        disabled={disabled}
        onClick={() => (r ? close() : open())}
        className={cn(
          'flex h-[22px] w-full items-center overflow-clip rounded-ctl border border-line bg-bg pl-2 text-left text-[11px] text-text disabled:opacity-40',
          r && 'border-accent',
        )}
      >
        <span className="min-w-0 flex-1 truncate">{shown}</span>
        <span className="flex size-[22px] shrink-0 items-center justify-center border-l border-line">
          <Img name="select-caret" />
        </span>
      </button>
      {r && (
        <>
          <div className="fixed inset-0 z-40" onMouseDown={close} />
          <ul
            style={{
              left: r.left,
              width: r.width,
              ...(r.bottom + 128 > FRAME_H ? { bottom: FRAME_H - r.top + 2 } : { top: r.bottom + 2 }),
            }}
            className="fixed z-50 max-h-[120px] [scrollbar-width:none] overflow-y-auto rounded-ctl border border-line bg-raise py-[2px]"
          >
            {opts.map((o) => (
              <li
                key={o.value}
                onMouseDown={() => {
                  onChange(o.value)
                  close()
                }}
                className={cn(
                  'truncate px-2 py-[3px] text-[11px] hover:bg-accent hover:text-bg',
                  o.value === value && 'text-accent hover:text-bg',
                )}
              >
                {o.label}
              </li>
            ))}
          </ul>
        </>
      )}
    </div>
  )
}

export function Swatch({ hex }: { hex: string }) {
  return (
    <span
      style={{ background: hex }}
      className="block size-[14px] shrink-0 rounded-[4px] border border-[#444]"
    />
  )
}

export const Muted = ({ children, className }: { children: ReactNode; className?: string }) => (
  <p className={cn('text-[10px] text-mute', className)}>{children}</p>
)
