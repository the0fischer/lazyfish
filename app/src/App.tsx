import { useEffect } from 'react'
import { useBackendStore } from './bridge/store'
import { useBackendInit } from './bridge/useBackend'
import { alertBox, useUi, type Page } from './bridge/ui'
import { BottomBar } from './components/BottomBar'
import { BackendBadge } from './components/BackendBadge'
import { Dialogs } from './components/Dialogs'
import { RobloxBadge } from './components/RobloxBadge'
import { RunningBadge } from './components/RunningBadge'
import { UpdateBadge } from './components/UpdateBadge'
import { Scroll } from './components/Layout'
import { TabStrip } from './components/TabStrip'
import { WindowFrame } from './components/WindowFrame'
import Cast from './pages/Cast'
import General from './pages/General'
import Minigame from './pages/Minigame'
import Profiles from './pages/Profiles'
import README from './pages/README'
import Shake from './pages/Shake'
import Utilities from './pages/Utilities'

const PAGES: Record<Page, () => React.ReactNode> = {
  readme: README,
  general: General,
  cast: Cast,
  shake: Shake,
  minigame: Minigame,
  utilities: Utilities,
  profiles: Profiles,
}

const BACKEND_MSG: Record<string, string> = {
  connecting: 'Connecting to the backend...',
  starting: 'Backend starting...',
  crashed: 'Backend crashed - restarting...',
  missing: 'Backend not found.',
  error: 'Backend error.',
  stopped: 'Backend stopped.',
}

export default function App() {
  useBackendInit()
  const { connection, running, notice, clearNotice, roblox, update } = useBackendStore()
  const page = useUi((s) => s.page)
  const sub = useUi((s) => s.sub)
  const view = useUi((s) => s.view)
  const ready = connection === 'ready'
  const showRunning = ready && running && page !== 'readme'

  // Electron grows the window to make room for the badges under the frame.
  useEffect(() => window.lazyfish.setRunningBadge(showRunning), [showRunning])
  useEffect(() => window.lazyfish.setBackendBadge(!ready), [ready])

  // Backend notices (e.g. Roblox not found) become dialogs.
  useEffect(() => {
    if (!notice) return
    void alertBox(notice)
    clearNotice()
  }, [notice, clearNotice])

  useEffect(() => {
    try {
      if (localStorage.getItem('alwaysOnTop') === 'true') window.lazyfish.windowControl('top')
    } catch {
      /* storage blocked: stays off */
    }
  }, [])

  const Page = PAGES[page]
  return (
    <>
      <WindowFrame>
        <TabStrip />
        <Scroll key={`${page}${sub}${view}`}>
          <div className={ready ? 'contents' : 'pointer-events-none contents opacity-50'}>
            <Page />
          </div>
        </Scroll>
        <BottomBar />
        <Dialogs />
      </WindowFrame>
      {!ready && <BackendBadge text={BACKEND_MSG[connection] ?? 'Backend unavailable.'} />}
      {roblox === false && <RobloxBadge />}
      {showRunning && <RunningBadge />}
      {update && <UpdateBadge update={update} />}
    </>
  )
}
