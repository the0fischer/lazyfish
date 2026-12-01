import { navigate, useUi, type Page } from '../bridge/ui'
import { cn } from '../lib/cn'
import { Glyph } from '../lib/icons'

const TABS: { page: Page; label: string; icon: string }[] = [
  { page: 'readme', label: 'README', icon: 'tab-readme' },
  { page: 'general', label: 'General', icon: 'tab-general' },
  { page: 'cast', label: 'Cast', icon: 'tab-cast' },
  { page: 'shake', label: 'Shake', icon: 'tab-shake' },
  { page: 'minigame', label: 'Minigame', icon: 'tab-minigame' },
  { page: 'utilities', label: 'Utilities', icon: 'tab-utilities' },
  { page: 'profiles', label: 'Profiles', icon: 'tab-profiles' },
]

export function TabStrip() {
  const page = useUi((s) => s.page)
  return (
    <nav className="flex h-[24px] w-[500px] shrink-0 items-center gap-[2px] border-b border-line bg-field px-2 py-[2px]">
      {TABS.map((t) => {
        const on = t.page === page
        return (
          <button
            key={t.page}
            onClick={() => navigate(t.page)}
            className={cn(
              'flex h-[20px] min-w-0 flex-1 items-center justify-center rounded-ctl text-[10px]',
              t.page !== 'general' && 'gap-[3px]',
              on ? 'bg-accent font-semibold text-bg' : 'font-medium text-mute hover:text-text',
            )}
          >
            <Glyph name={t.icon} />
            {t.label}
          </button>
        )
      })}
    </nav>
  )
}
