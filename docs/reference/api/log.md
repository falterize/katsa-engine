# katsa.log

In-memory log with levels and windows.

leveled log with a bounded in-memory history, live listeners and an optional `.log` file in the save directory. Levels: 'log', 'warn', 'error'. Host output goes to stdout (log) and stderr (warn/error) so a launcher can pipe it.

## Functions

| Function | Description |
| --- | --- |
| `katsa.log.error(message, source, silent)` | Writes an entry of level 'error' (stderr). `source` names the subsystem; `silent` skips the stdout/stderr echo. |
| `katsa.log.capturePrint()` | Routes the global print into the log (level 'log') while still printing. |
| `katsa.log.clear()` | Removes all contents. |
| `katsa.log.count(level, window)` | Returns the number of log entries, optionally only of one level and one window. |
| `katsa.log.entries(minimum, text, window)` | Entries at or above `minimum` (default all), optionally containing `text` (plain match) and written by the window with this key. |
| `katsa.log.getFile()` | Returns the file. |
| `katsa.log.log(message, source, silent)` | Writes an entry of level 'log' (stdout). |
| `katsa.log.releasePrint()` | Restores the original `print` function. |
| `katsa.log.setContext(fn)` | Every entry remembers the window that was current when it was written (`entry.window`, the key of katsa.window.get(...):getKey()); `fn` returns that key. Set by katsa.window. |
| `katsa.log.setFile(path)` | Appends every entry to `path` in the save directory; nil stops file logging. |
| `katsa.log.setLimit(value)` | Sets the limit. |
| `katsa.log.subscribe(listener)` | Returns a function that removes the listener. |
| `katsa.log.tail(count)` | The newest `count` entries, oldest first. |
| `katsa.log.warn(message, source, silent)` | Writes an entry of level 'warn' (stderr). |
| `katsa.log.write(level, message, source, silent)` | `silent` skips the stdout/stderr echo (the caller already printed the text). |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 13 of 25

[← katsa.keyboard](keyboard.md) · [Contents](../../book/README.md) · [katsa.math →](math.md)
<!-- /book:nav -->
