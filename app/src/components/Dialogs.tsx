import { useEffect, useRef, useState } from 'react'
import { useUi } from '../bridge/ui'
import { Img } from '../lib/icons'
import { Btn, TextBox } from './Controls'

function DialogCard({ id }: { id: number }) {
  const d = useUi((s) => s.dialogs.find((x) => x.id === id))!
  const close = useUi((s) => s.close)
  const [text, setText] = useState(d.initial ?? '')
  const field = useRef<HTMLInputElement>(null)
  const ok = () => close(id, d.kind === 'prompt' ? text : true)
  const no = () => close(id, d.kind === 'prompt' ? null : d.kind === 'confirm' ? false : true)

  useEffect(() => {
    field.current?.focus()
    const key = (e: KeyboardEvent) => {
      if (e.key === 'Enter') ok()
      else if (e.key === 'Escape') no()
    }
    window.addEventListener('keydown', key)
    return () => window.removeEventListener('keydown', key)
  })

  return (
    <div className="relative flex w-[330px] flex-col gap-2 overflow-clip rounded-box border border-line bg-panel px-3 pt-[14px] pb-3 shadow-2xl">
      <div className="flex w-full items-start gap-1.5">
        <Img name="warn-13" className="mt-px" />
        <p className="min-w-0 flex-1">{d.text}</p>
      </div>
      {d.items && (
        <ul className="-mt-1 flex flex-col gap-0.5 pl-[19px] text-[10.5px] text-soft">
          {d.items.map((i) => (
            <li key={i}>• {i}</li>
          ))}
        </ul>
      )}
      {d.kind === 'prompt' && (
        <TextBox
          ref={field}
          value={text}
          placeholder={d.placeholder}
          onChange={setText}
          className="w-[306px]"
        />
      )}
      <div className="flex w-full justify-end gap-1.5">
        {d.kind === 'confirm' ? (
          <>
            <Btn variant="danger" onClick={ok}>
              Yes
            </Btn>
            <Btn onClick={no}>No</Btn>
          </>
        ) : (
          <>
            <Btn variant="accent" onClick={ok}>
              OK
            </Btn>
            {d.kind === 'prompt' && <Btn onClick={no}>Cancel</Btn>}
          </>
        )}
      </div>
      <div className="absolute inset-x-[-1px] top-[-1px] h-[6px] overflow-clip">
        <div className="absolute inset-x-0 top-0 h-[40px] rounded-box border-2 border-accent" />
      </div>
    </div>
  )
}

/** Modal host: shows the oldest queued dialog over a dimmed window. */
export function Dialogs() {
  const first = useUi((s) => s.dialogs[0])
  if (!first) return null
  return (
    <div className="absolute inset-0 z-50 flex items-center justify-center bg-black/55">
      <DialogCard key={first.id} id={first.id} />
    </div>
  )
}
