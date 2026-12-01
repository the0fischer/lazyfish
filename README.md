<p align="center">
  <img src="resources/images/lookatme.png" alt="LazyFish" width="100%">
</p>

# LazyFish

A macro for Fisch on Roblox. It handles casting, shaking and the reel minigame, plus extras like the keeper, aquarium,
totems and Discord webhooks. Settings are saved in profiles you can switch between.

**Electron + React (TypeScript, Tailwind)** draws the UI. An **AutoHotkey backend** does the macro work (pixel scanning,
key sending, in-game overlay). The app ships its own backend exe, so you don't install AutoHotkey.

## Download and run

Build it (see below) and open the `release/LazyFish` folder:

```
LazyFish.exe          launcher, run this
LazyFishBackend.exe   the macro backend
config.json           window and backend settings
packages/             Electron runtime files
```

Keep all four together. Your settings and profiles are stored in `%APPDATA%\LazyFish\data`. There is no account,
license key or network check.

## Hotkeys

F1 start/stop, F2 reload, F3 exit. The backend registers them, so they work whichever window has focus.

## Project layout

```
app/         Electron shell + React UI (TypeScript, Vite, Tailwind v4, PostCSS, zustand)
backend/     AutoHotkey v1 backend (macro logic, profiles, IPC bridge) + the legacy AHK window
resources/   Embedded AutoHotkey (ahk/) and README images (images/)
config/      app.json (becomes config.json when packaged), tools.json, schema/, defaults/
tools/       Node scripts: dev, build, compile-backend, fetch-ahk, gen-schema, clean (+ bundled Ahk2Exe)
docs/        Architecture, IPC protocol, Figma hand-off
images/      App icons (fish.svg/ico)
data/        Dev-time profiles + Settings.ini (git-ignored)
```

## Setup

Requirements: Node 22+ and pnpm 12 (`corepack enable` or `npm i -g pnpm`).

```
pnpm run setup        # install deps, embed AutoHotkey, generate the settings schema
pnpm dev              # Vite + Electron with hot reload, talking to the real AHK backend
```

## Everyday commands

| Command                 | What it does                                                               |
| ----------------------- | -------------------------------------------------------------------------- |
| `pnpm dev`              | Hot-reload UI inside Electron, AHK backend running                         |
| `pnpm start`            | Build the UI and run Electron from the build                               |
| `pnpm typecheck`        | TypeScript for the UI and the Electron main process                        |
| `pnpm lint` / `format`  | ESLint (typescript-eslint, react-hooks) / Prettier (+ Tailwind class sort) |
| `pnpm test`             | Vitest + Testing Library                                                   |
| `pnpm schema`           | Regenerate `config/schema/settings.schema.json` from the AHK settings      |
| `pnpm compile-backend`  | Compile the backend to `build/backend/LazyFishBackend.exe` with Ahk2Exe    |
| `pnpm build`            | `release/LazyFish/`: LazyFish.exe (launcher), LazyFishBackend.exe, config.json, packages/ |
| `pnpm build:compiled`   | Same, recompiling the backend exe first                                    |
| `pnpm clean`            | Remove build output (`--all` also removes node_modules)                    |

The packaged app always runs `LazyFishBackend.exe`. In dev, `config/app.json` -> `backend.mode` (`auto`, `ahk` or `exe`) picks
the compiled exe or `AutoHotkeyU64.exe backend\LazyFish.ahk`.

## Legacy window

`backend\LazyFish.ahk` run without `--ipc` still opens the old native AutoHotkey window. It is kept as a reference for the
React port and will be removed once the UI is finished.

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), [docs/IPC.md](docs/IPC.md), [docs/FIGMA-HANDOFF-EXPLAINED.md](docs/FIGMA-HANDOFF-EXPLAINED.md) (page-by-page requirements) and
[docs/FIGMA-HANDOFF.md](docs/FIGMA-HANDOFF.md).
