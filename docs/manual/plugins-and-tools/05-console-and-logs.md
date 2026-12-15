# Console and logs

Writing diagnostics, reading them, and what a crash leaves behind.

**You will learn**

- `katsa.log`,
- the files in the save folder,
- crash reports.

## Writing

`katsa.log` is the single sink for diagnostics: three levels (`log`, `warn`, `error`), a bounded history (2000 entries), listeners and an optional file.

```lua
-- fragment
katsa.log.warn('Texture missing', 'Resources')
katsa.log.error('Unrecoverable', 'Physics')
local errors = katsa.log.entries('error')          -- at or above a level
local hits = katsa.log.entries(nil, 'Texture')     -- a plain-text filter
local stop = katsa.log.subscribe(function(entry) end)
```

Warnings and errors go to standard error, `log` to standard output, so a launcher can pipe them. `print` is captured as level `log` while a normal run is active. Automated test and smoke runs do not capture it or write log files.

## Files in the save folder

| File | Content |
| --- | --- |
| `logs/latest.log` | the current run, one line per entry |
| `logs/previous.log` | the run before |
| `logs/console-<UTC>.json` and `.csv` | manual exports |
| `crashes/crash-01.log` to `crash-10.log` | Lua error reports, newest first, with the last 50 log lines |
| `last-error.log` | a copy of the newest crash report |

The save folder is `Katsa/katsa-engine` under the user's data folder (`%APPDATA%` on Windows).

## The console

F1 opens the console of the current window. Buttons: **All / Warn+ / Errors** filter, **JSON** and **CSV** export the filtered view, **Copy** puts it on the clipboard ready for a message or an issue, **Window** switches between this window and all windows, **Clear** empties the history. With `console = true` in `conf.lua` each window also opens a system console.

## Crashes

An error in game code shows **one crash screen** with the full report: what failed, which node and parent, the world, the file and line, and the full stack. It saves `last-error.log` and a numbered crash file, and a tap or click copies the report. The screen is independent of the scene's UI, so a failing renderer cannot hide its own report. A wrong hierarchy or a wrong path (a `require('scene/x')` with slashes) gives a clear warning that says what to do instead.

Automated test and smoke runs exit at once instead of showing the screen. A native crash of the process cannot be logged from Lua: the last lines of `logs/previous.log` (the engine writes breadcrumbs for input and loading) tell what the game was doing.

!!! tip
    When you report a bug, press F1, click **Copy** and paste the log: it is the most useful thing you can attach.

**Next:** [Profiler](06-profiler.md).
