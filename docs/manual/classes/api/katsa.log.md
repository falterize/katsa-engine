# katsa.log

*API module*

The single log: levels, history, listeners and files.

<!-- generated:begin -->
Low-level API `katsa.log`.

## `capturePrint`

Source: source/katsa/core/system/log.lua:154

    function Log.capturePrint()

Routes the global print into the log (level 'log') while still printing.

## `clear`

Source: source/katsa/core/system/log.lua:116

    function Log.clear()

Removes every stored entry. The log file keeps what it already wrote.

## `count`

Source: source/katsa/core/system/log.lua:105

    function Log.count(level, window)

Counts the stored entries, optionally only those of one level ('log', 'warn' or 'error') or of
one window key.

## `entries`

Source: source/katsa/core/system/log.lua:79

    function Log.entries(minimum, text, window)

Entries at or above `minimum` (default all), optionally containing `text` (plain match) and
written by the window with this key.

## `error`

Source: source/katsa/core/system/log.lua:66

    Log[level] = function(message, source, silent)

Log.log, Log.warn and Log.error(message, source, silent) write a message at that level
(see write). `source` names where it came from; `silent` skips the console echo.

## `getFile`

Source: source/katsa/core/system/log.lua:149

    function Log.getFile()

Returns the path of the log file the entries are written to, or nil when file logging is off.

## `log`

Source: source/katsa/core/system/log.lua:66

    Log[level] = function(message, source, silent)

Log.log, Log.warn and Log.error(message, source, silent) write a message at that level
(see write). `source` names where it came from; `silent` skips the console echo.

## `releasePrint`

Source: source/katsa/core/system/log.lua:170

    function Log.releasePrint()

Undoes capturePrint: the global print goes back to the original function.

## `setContext`

Source: source/katsa/core/system/log.lua:73

    function Log.setContext(fn)

Every entry remembers the window that was current when it was written (`entry.window`, the key
of katsa.window.get(...):getKey()); `fn` returns that key. Set by katsa.window.

## `setFile`

Source: source/katsa/core/system/log.lua:144

    function Log.setFile(path)

Appends every entry to `path` in the save directory; nil stops file logging.

## `setLimit`

Source: source/katsa/core/system/log.lua:122

    function Log.setLimit(value)

Sets how many entries are kept in memory (at least 1, rounded down); the oldest entries are
dropped when the log is longer.

## `subscribe`

Source: source/katsa/core/system/log.lua:131

    function Log.subscribe(listener)

Returns a function that removes the listener.

## `tail`

Source: source/katsa/core/system/log.lua:95

    function Log.tail(count)

The newest `count` entries, oldest first.

## `warn`

Source: source/katsa/core/system/log.lua:66

    Log[level] = function(message, source, silent)

Log.log, Log.warn and Log.error(message, source, silent) write a message at that level
(see write). `source` names where it came from; `silent` skips the console echo.

## `write`

Source: source/katsa/core/system/log.lua:37

    function Log.write(level, message, source, silent)

`silent` skips the stdout/stderr echo (the caller already printed the text).
<!-- generated:end -->
