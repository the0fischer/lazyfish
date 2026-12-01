import { cn } from './cn'

// Every icon in assets/icons was exported from Figma, so these render the exact artwork.
const urls = import.meta.glob('../assets/icons/*.svg', {
  eager: true,
  query: '?url',
  import: 'default',
}) as Record<string, string>
const raws = import.meta.glob('../assets/icons/*.svg', {
  eager: true,
  query: '?raw',
  import: 'default',
}) as Record<string, string>

const byName = <T,>(m: Record<string, T>) =>
  Object.fromEntries(
    Object.entries(m).map(([p, v]) => [p.split('/').pop()!.replace('.svg', ''), v]),
  ) as Record<string, T>
const URL_OF = byName(urls)
const RAW_OF = byName(raws)

/** Fixed-colour icon (brand marks, window orbs, title icons). Keeps the SVG's own width/height. */
export function Img({ name, className }: { name: string; className?: string }) {
  return (
    <img src={URL_OF[name]} alt="" draggable={false} className={cn('block max-w-none shrink-0', className)} />
  )
}

/** Single-colour icon that follows the surrounding `color` (the Figma icons are all one flat colour). */
export function Glyph({ name, className }: { name: string; className?: string }) {
  const svg = (RAW_OF[name] ?? '').replace(/(fill|stroke)="#[0-9a-fA-F]{3,8}"/g, '$1="currentColor"')
  // The markup is our own bundled asset, never user input.
  return (
    <span
      aria-hidden
      className={cn('inline-flex shrink-0', className)}
      dangerouslySetInnerHTML={{ __html: svg }}
    />
  )
}
