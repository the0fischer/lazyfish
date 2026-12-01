# Figma hand-off

Window: designed at **502 x 308**, shown at 2x (1004 x 616, `window.scale` in `config/app.json`), frameless, fixed size. The custom title bar (gradient, fish icon, centred title, three orbs) is
`app/src/components/WindowFrame.tsx`; the content area below it is 496 x ~284.

## Design in Figma, then drop it in

1. **Variables -> tokens.** Export colours/radii/fonts and paste them into the `@theme` block of
   `app/src/styles/index.css`. A token named `--color-page` becomes the utilities `bg-page`, `text-page`, `border-page`.
2. **Components.** One Figma component per React component in `app/src/components` (Button, Tab, Checkbox, Select, Field,
   Card, StatusBar). Use variants that match the props (e.g. `size`, `state`). Buttons already use `class-variance-authority`.
3. **Pages.** One frame per page; the page list to cover is in `docs/ARCHITECTURE.md` ("Still to port").
4. **Field list.** `config/schema/settings.schema.json` (135 fields, 9 sections) is the exact set of settings, with default
   and type (`bool`, `num`, `str`, plus enum types like `castmode`, `controlmode`, `specialrod`, `totemsel`).
   Group them by `section`, and note which screen each belongs on.
5. **States to design:** backend connecting/crashed, macro running/idle, status text, validation error on a number field,
   disabled controls (e.g. Cast page when the cast mode doesn't use them), "read this first" lock.

## Wiring a screen

```tsx
const { state, set, action } = useBackend()
<Checkbox checked={state?.settings.AutoBlurCamera === true} onChange={(v) => set('AutoBlurCamera', v)} />
<Button onClick={() => action('start')}>Start (F1)</Button>
```

Everything the screen needs is already in `state` (see `docs/IPC.md`); no extra plumbing for plain fields.

## Handy

- `pnpm dev` hot-reloads the UI inside the real window with the real backend.
- Tailwind classes are auto-sorted on `pnpm format`.
- The old AutoHotkey window (`backend\LazyFish.ahk` with no flags) is the reference for what each page contains.
