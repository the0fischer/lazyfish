# Architecture

```
React UI (renderer)  --window.lazyfish-->  Electron main  --stdin/stdout JSON lines-->  AutoHotkey backend
 app/src                  app/electron                                                       backend/
```

- **Renderer** (`app/src`): React 19, TypeScript, Tailwind v4. All backend data lives in one zustand store
  (`src/bridge/store.ts`); components use `useBackend()`. The renderer never touches Node: the preload script
  (`electron/preload.ts`) exposes `window.lazyfish` only (typed in `src/types/global.d.ts`).
- **Main** (`app/electron`): creates the 502x308 frameless window, spawns the backend, forwards requests/events.
  `backend.ts` owns the child process, request ids, timeouts and crash restarts. `paths.ts` resolves dev vs packaged layouts.
- **Backend** (`backend`): the existing macro code. With `--ipc` it skips the native GUI and talks JSON on stdin/stdout
  (`src/ipc`). The macro loops, hotkeys (F1/F2/F3) and the in-game overlay are unchanged.

## Data and settings

- Settings still live in `Settings.ini` and `Profiles\*.ini` (written by the backend). The shell passes `--data=<dir>`:
  `data/` in dev, `%APPDATA%\LazyFish\data` when packaged.
- Every profile field (section, key, default, type) is declared once in
  `backend/src/app/startup/bootstrap/01_bootstrapPart.ahk`; `pnpm schema` exports it to `config/schema/`.
- The UI sends `set` for a field, then `save`. With auto-save on, the backend saves 1.2 s after the last change.

## Embedded AutoHotkey

`resources/ahk/AutoHotkeyU64.exe` (GPL, license included) is copied into the package as `resources/ahk`. Run
`pnpm fetch-ahk` to refresh it from a local install or the official zip (`config/tools.json`).

## Still to port from the old AHK window

Pages that exist only in `backend/src/gui` for now: Cast, Shake, Minigame (rod-specific blocks), Utilities
(Totem, Aquarium, Keeper, Webhook), Color Manager, Read-this. The backend already exposes every field they need through
`getState` / `set`. Things that need a native helper instead of a plain field (screen colour picker F9, Keeper position
picking, minigame share codes) need dedicated IPC messages when those screens are built.
