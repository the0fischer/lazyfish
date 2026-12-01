import { useContext, useEffect, useState } from 'react'
import { useBackendStore } from '../bridge/store'
import { useUi } from '../bridge/ui'
import { cn } from '../lib/cn'
import { Checkbox, Select, Swatch, TextBox, type Option } from './Controls'
import { BoxCtx, Row } from './Layout'

/** One saved setting (profile field or app value); optimistic updates land in `settings`. */
export function useVal(key: string) {
  return useBackendStore((s) => s.state?.settings[key] ?? s.state?.app[key])
}
export const useSet = () => useBackendStore((s) => s.set)
export const useFlag = (key: string) => useVal(key) === true
export const useStr = (key: string) => String(useVal(key) ?? '')

const WHOLE = /^-?\d+$/
const DECIMAL = /^-?\d+(\.\d+)?$/

/** Number box: a non-number is flagged (note in the box) and never sent to the backend. */
export function NumField({
  k,
  label,
  dec,
  className = 'w-[64px]',
  locked,
}: {
  k: string
  label: string
  dec?: boolean
  className?: string
  locked?: boolean
}) {
  const stored = useStr(k)
  const set = useSet()
  const box = useContext(BoxCtx)
  const setInvalid = useUi((s) => s.setInvalid)
  const [draft, setDraft] = useState<string | null>(null)
  const text = draft ?? stored
  const ok = (dec ? DECIMAL : WHOLE).test(text)
  useEffect(() => () => setInvalid(k, null), [k, setInvalid])
  return (
    <TextBox
      value={text}
      disabled={locked}
      invalid={!ok}
      inputMode="decimal"
      className={cn(className, 'text-right', locked && 'opacity-40')}
      onChange={(v) => {
        setDraft(v)
        if ((dec ? DECIMAL : WHOLE).test(v)) {
          setInvalid(k, null)
          void set(k, v)
        } else setInvalid(k, { box, text: `${label}: not a number - will not be saved.` })
      }}
      onBlur={() => ok && setDraft(null)}
    />
  )
}

export function StrField({
  k,
  className = 'w-[40px]',
  max,
  required,
  placeholder,
  type,
}: {
  k: string
  className?: string
  max?: number
  required?: boolean
  placeholder?: string
  type?: string
}) {
  const v = useStr(k)
  const set = useSet()
  return (
    <TextBox
      value={v}
      type={type}
      maxLength={max}
      placeholder={placeholder}
      invalid={required && v === ''}
      className={className}
      onChange={(x) => void set(k, x)}
    />
  )
}

export function FlagField({ k, locked }: { k: string; locked?: boolean }) {
  const on = useFlag(k)
  const set = useSet()
  return <Checkbox checked={on && !locked} disabled={locked} onChange={(v) => void set(k, v)} />
}

export function SelectField({
  k,
  options,
  className = 'w-[120px]',
}: {
  k: string
  options: (string | Option)[]
  className?: string
}) {
  const v = useStr(k)
  const set = useSet()
  return <Select value={v} options={options} className={className} onChange={(x) => void set(k, x)} />
}

export const parseColours = (s: string) =>
  s
    .split(',')
    .map((c) => c.trim())
    .filter(Boolean)
export const swatchOf = (s: string) => {
  const m = /^(?:0x|#)?([0-9a-f]{6})$/i.exec(parseColours(s)[0] ?? '')
  return m ? `#${m[1]}` : '#2a2a2a'
}
const HEX_LIST = /^\s*(0x[0-9a-f]{6}\s*(,\s*0x[0-9a-f]{6}\s*)*)?$/i

export function ColorField({ k, allowEmpty }: { k: string; allowEmpty?: boolean }) {
  const v = useStr(k)
  const set = useSet()
  return (
    <div className="flex items-center gap-[5px]">
      <Swatch hex={swatchOf(v)} />
      <TextBox
        value={v}
        invalid={!HEX_LIST.test(v) || (!allowEmpty && v.trim() === '')}
        className="w-[128px]"
        onChange={(x) => void set(k, x)}
      />
    </div>
  )
}

/* Row shorthands: label + bound control + optional (?) help. */
export const N = ({
  k,
  label,
  help,
  dec,
  className,
}: {
  k: string
  label: string
  help?: string
  dec?: boolean
  className?: string
}) => (
  <Row label={label} help={help}>
    <NumField k={k} label={label} dec={dec} className={className} />
  </Row>
)
export const T = ({
  k,
  label,
  help,
  className,
  max,
  required,
}: {
  k: string
  label: string
  help?: string
  className?: string
  max?: number
  required?: boolean
}) => (
  <Row label={label} help={help}>
    <StrField k={k} className={className} max={max} required={required} />
  </Row>
)
export const C = ({
  k,
  label,
  help,
  allowEmpty,
}: {
  k: string
  label: string
  help?: string
  allowEmpty?: boolean
}) => (
  <Row label={label} help={help}>
    <ColorField k={k} allowEmpty={allowEmpty} />
  </Row>
)
export const S = ({
  k,
  label,
  help,
  options,
  className,
}: {
  k: string
  label: string
  help?: string
  options: (string | Option)[]
  className?: string
}) => (
  <Row label={label} help={help}>
    <SelectField k={k} options={options} className={className} />
  </Row>
)
export const F = ({ k, label, help }: { k: string; label: string; help?: string }) => (
  <Row label={label} help={help}>
    <FlagField k={k} />
  </Row>
)
