# Console, logs and crash reports

`katsa.log` is the single sink for diagnostics. It has three levels (`log`, `warn`,
`error`), a bounded in-memory history (2000 entries, `katsa.log.setLimit`), listeners and
an optional file sink.

```lua
katsa.log.warn('Texture missing', 'Resources')
katsa.log.error('Unrecoverable', 'Physics')
local errors = katsa.log.entries('error')     -- at or above a level
local hits = katsa.log.entries(nil, 'Texture') -- plain-text filter
local stop = katsa.log.subscribe(function(entry) end)
```

Warnings and errors go to stderr, `log` to stdout, so a launcher can pipe them. The
`print` function is captured (level `log`, source `print`) while a normal run is active.
Automated test and smoke runs do not capture `print` or write log files.

## Files (save directory)

| File | Content |
| --- | --- |
| `logs/latest.log` | Current run, one line per entry: `UTC [level] message` |
| `logs/previous.log` | The run before |
| `logs/console-<UTC>.json` / `.csv` | Manual exports (`source/engine/debug/log/logExport.lua`) |
| `crashes/crash-01.log` … `crash-10.log` | Lua error reports, newest first, with the last 50 log lines |
| `last-error.log` | Copy of the newest crash report |

JSON exports contain `schema`, `app_version` and `entries` (`id`, `utc`, `time`, `level`,
`source`, `message`). CSV uses the same columns with RFC 4180 quoting.

The runtime journal (`manager.journal`) mirrors every recorded error into `katsa.log` as
level `error`. A native process fault cannot be logged by Lua.

## On-screen console

Every window has its own console. The F1 panel of a window shows only the entries written
while that window was current (`entry.window`) and is titled `Console - <window title>`; the
`Window` button switches to all windows. With `console = true` in `conf.lua` each window also
opens a system console, see [windows](../katsa/windows.md).

Standalone scenes (`Host`) own the panel (`source/engine/debug/console/consolePanel.lua`).
F1 toggles it. The panel redraws only while it is visible and only after new entries arrive.

| Button | Does |
| --- | --- |
| All / Warn+ / Errors | Filters the list |
| JSON, CSV | Exports the filtered view |
| Copy | Puts the filtered log on the clipboard, ready to paste into a message or an issue |
| Window | Switches between this window and all windows |
| Clear | Empties the history |

## On a phone

There is no F1: touch the screen with three fingers at once to open and close the console.

- When no scene can be started (nothing to run, or no start scene named) the window shows
  "Could not start a scene" with the last log lines; a tap copies the whole log. A scene that
  fails to load is an error like any other and shows the crash screen.
- The crash screen copies its report on a tap.
- If a run is killed (a crash, or a hang that Android ends), the next start first shows "The
  last run ended unexpectedly" with the tail of `logs/previous.log`. Tap the top to copy the log,
  the bottom to continue. The run is marked by `logs/running`, which is removed on a clean quit
  and while the app is in the background.

<!-- book:nav -->
---
**Katsa book** · chapter 10, Tools and workflow · page 5 of 13

[← ImGui plugin](imgui.md) · [Contents](../../book/README.md) · [Debug settings and error reports →](debugging.md)
<!-- /book:nav -->
