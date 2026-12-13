# katsa.log

In-memory log with levels and windows.

leveled log with a bounded in-memory history, live listeners and an optional `.log` file in the save directory. Levels: 'log', 'warn', 'error'. Host output goes to stdout (log) and stderr (warn/error) so a launcher can pipe it.

## Functions

| Function | Description |
| --- | --- |
| `katsa.log.error(message, source, silent)` | Log.log, Log.warn and Log.error(message, source, silent) write a message at that level (see write). `source` names where it came from; `silent` skips the console echo. |
| `katsa.log.capturePrint()` | Routes the global print into the log (level 'log') while still printing. |
| `katsa.log.clear()` | Removes every stored entry. The log file keeps what it already wrote. |
| `katsa.log.count(level, window)` | Counts the stored entries, optionally only those of one level ('log', 'warn' or 'error') or of one window key. |
| `katsa.log.entries(minimum, text, window)` | Entries at or above `minimum` (default all), optionally containing `text` (plain match) and written by the window with this key. |
| `katsa.log.getFile()` | Returns the path of the log file the entries are written to, or nil when file logging is off. |
| `katsa.log.log(message, source, silent)` | Log.log, Log.warn and Log.error(message, source, silent) write a message at that level (see write). `source` names where it came from; `silent` skips the console echo. |
| `katsa.log.releasePrint()` | Undoes capturePrint: the global print goes back to the original function. |
| `katsa.log.setContext(fn)` | Every entry remembers the window that was current when it was written (`entry.window`, the key of katsa.window.get(...):getKey()); `fn` returns that key. Set by katsa.window. |
| `katsa.log.setFile(path)` | Appends every entry to `path` in the save directory; nil stops file logging. |
| `katsa.log.setLimit(value)` | Sets how many entries are kept in memory (at least 1, rounded down); the oldest entries are dropped when the log is longer. |
| `katsa.log.subscribe(listener)` | Returns a function that removes the listener. |
| `katsa.log.tail(count)` | The newest `count` entries, oldest first. |
| `katsa.log.warn(message, source, silent)` | Log.log, Log.warn and Log.error(message, source, silent) write a message at that level (see write). `source` names where it came from; `silent` skips the console echo. |
| `katsa.log.write(level, message, source, silent)` | `silent` skips the stdout/stderr echo (the caller already printed the text). |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 13 of 25

[← katsa.keyboard](keyboard.md) · [Contents](../../book/README.md) · [katsa.math →](math.md)
<!-- /book:nav -->
