# IPC protocol (Electron <-> AutoHotkey)

Transport: the backend's stdin/stdout, **one JSON object per line**, UTF-8. Started as
`AutoHotkeyU64.exe backend\LazyFish.ahk --ipc --data=<dir>` (or `LazyFishBackend.exe --ipc --data=<dir>`).
If stdin closes, the backend exits.

Requests carry an `id`; the reply echoes it. Messages without an `id` are events.

## Requests (UI -> backend)

| type             | payload                     | reply                                            |
| ---------------- | --------------------------- | ------------------------------------------------ |
| `hello`          |                             | `{type:"hello", app, ipc}`                       |
| `ping`           |                             | `{type:"pong"}`                                  |
| `getState`       |                             | `state` (below)                                  |
| `set`            | `key`, `value`              | `{type:"set", key}` or `{type:"error", error}`   |
| `setMany`        | `values: {key: value}`      | `{type:"setMany", errors:{key: message}}`        |
| `profile.select` | `name`                      | fresh `state`                                    |
| `start`/`stop`/`toggle` |                      | `{type:"ack", action}`; progress arrives as events |
| `save`           |                             | `ack`, then event `saved`                        |
| `reload`/`quit`  |                             | `ack` (backend restarts / exits)                 |

`set` validates the key: numbers must be numeric, booleans accept `true/false/1/0`. Unknown keys are rejected.

## `state`

```json
{
  "type": "state",
  "version": "1.2.0",
  "running": false,
  "status": "Idle",
  "activeProfile": "Default",
  "profiles": ["Default"],
  "hotkeys": { "start": "F1", "reload": "F2", "stop": "F3" },
  "settings": { "HoldRodCastDuration": 1000, "AutoBlurCamera": false },
  "app": { "ReadThisAccepted": false, "GuiAutoSave": false, "WebhookURL": "" }
}
```

`settings` has every field from `config/schema/settings.schema.json` (booleans are real JSON booleans, numbers come back as
numbers, everything else as strings). `app` has the Settings.ini values (read-this flag, auto-save, webhook, hotkey editors).

## Events (backend -> UI)

| type      | fields    | when                                                     |
| --------- | --------- | -------------------------------------------------------- |
| `ready`   | `version` | backend finished booting                                 |
| `status`  | `text`    | what the macro is doing ("Current Task: Casting Rod")    |
| `running` | `value`   | macro started/stopped                                    |
| `notice`  | `text`    | something the user should see (e.g. read-this not accepted) |
| `saved`   |           | settings written to disk                                 |
| `quit`    |           | Exit hotkey (F3) pressed: the shell closes the app (not forwarded to the UI) |

The shell adds its own `{type:"backend", state}` events (`starting`, `ready`, `crashed`, `exit`, `missing`).

## Adding a message

1. Add a branch in `IpcHandle` (`backend/src/ipc/02_Ipc.ahk`); long-running work goes through `IpcActionName` + the
   `IpcRunAction` timer so the poll loop never blocks.
2. Add the matching helper in `app/src/bridge/store.ts` and, if it returns new data, a type in `src/types/lazyfish.ts`.
