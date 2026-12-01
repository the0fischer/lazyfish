# tools/

Plain Node scripts (no extra dependencies). Run them through the root `package.json` (`pnpm <script>`).

| script               | file                 | notes                                                                 |
| -------------------- | -------------------- | --------------------------------------------------------------------- |
| `dev`                | `dev.js`             | builds the Electron main process, starts Vite, launches Electron      |
| `build*`             | `build.js`           | fetch AHK -> schema -> (compile) -> UI -> Electron -> electron-builder |
| `compile-backend`    | `compile-backend.js` | Ahk2Exe: `backend/LazyFish.ahk` -> `build/backend/LazyFishBackend.exe` |
| `fetch-ahk`          | `fetch-ahk.js`       | embeds `AutoHotkeyU64.exe` into `resources/ahk` (local install or download) |
| `schema`             | `gen-schema.js`      | settings schema + default ini from the AHK field table                |
| `clean`              | `clean.js`           | removes generated output                                              |
| (library)            | `lib.js`             | paths, config, `run()` helper                                         |

`ahk2exe/` holds the AutoHotkey compiler and the Unicode 64-bit base file used by `compile-backend`.
Paths and versions are configured in `config/tools.json`.
