import { execFile } from 'node:child_process'

const listed = (filter: string) =>
  new Promise<boolean>((resolve) =>
    execFile(
      'tasklist',
      ['/FI', filter, '/NH', '/FO', 'CSV'],
      { windowsHide: true, timeout: 5000 },
      (_err, out) =>
        // A match is a CSV row; "no tasks" is a localized sentence that never starts with a quote.
        resolve(out.trimStart().startsWith('"')),
    ),
  )

/** Same rule as the backend: the RobloxPlayerBeta.exe process, else a window titled "Roblox". */
export async function robloxOpen(): Promise<boolean> {
  return (await listed('IMAGENAME eq RobloxPlayerBeta.exe')) || (await listed('WINDOWTITLE eq Roblox'))
}

/** Polls and calls `onChange` on the first reading and whenever the state flips. Returns a stop function. */
export function watchRoblox(onChange: (open: boolean) => void, everyMs = 2000): () => void {
  let last: boolean | null = null
  let busy = false
  const tick = async () => {
    if (busy) return
    busy = true
    const open = await robloxOpen()
    busy = false
    if (open !== last) {
      last = open
      onChange(open)
    }
  }
  void tick()
  const timer = setInterval(tick, everyMs)
  return () => clearInterval(timer)
}
