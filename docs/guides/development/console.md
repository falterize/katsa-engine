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

Every window has its own console: the F1 panel of a window shows only the entries written while that window was current (`entry.window`), titled `Console - <window title>`; the `Window` button switches to all windows. With `console = true` in conf.lua each window also opens a system console, see [windows](../katsa/windows.md).

Standalone scenes (`Host`) own a console panel (`source/engine/debug/console/consolePanel.lua`).
F1 toggles it. Buttons: All / Warn+ / Errors filter, JSON and CSV export of the filtered
view, Clear. On a phone, touch three fingers at once to open and close the console (there is no F1); `Copy` puts the filtered log on the clipboard so it can be pasted into a message or an issue. The failure screens help the same way: "Could not start a scene" shows the last log lines and copies the whole log on a tap, and the error screen copies the report on a tap. If a run is killed (a crash, or a hang that Android ends), the next start on a phone first shows "The last run ended unexpectedly" with the tail of `logs/previous.log`; tap the top to copy the log, tap the bottom to continue. The run is marked by `logs/running`, which is removed on a clean quit and while the app is in the background. The panel redraws only while visible and only after new entries arrive.

<!-- book:nav -->
---
**Katsa book** · chapter 10, Tools and workflow · page 5 of 13

[← ImGui plugin](imgui.md) · [Contents](../../book/README.md) · [Debug settings and error reports →](debugging.md)
<!-- /book:nav -->
