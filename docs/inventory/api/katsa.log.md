# katsa.log

Low-level API `katsa.log`.

## `capturePrint`

Source: source/katsa/core/system/log.lua:146

    function Log.capturePrint()

Routes the global print into the log (level 'log') while still printing.

## `clear`

Source: source/katsa/core/system/log.lua:111

    function Log.clear()

NO COMMENT

## `count`

Source: source/katsa/core/system/log.lua:101

    function Log.count(level, window)

NO COMMENT

## `entries`

Source: source/katsa/core/system/log.lua:77

    function Log.entries(minimum, text, window)

Entries at or above `minimum` (default all), optionally containing `text` (plain match) and
written by the window with this key.

## `error`

Source: source/katsa/core/system/log.lua:64

    Log[level] = function(message, source, silent)

NO COMMENT

## `getFile`

Source: source/katsa/core/system/log.lua:141

    function Log.getFile()

NO COMMENT

## `log`

Source: source/katsa/core/system/log.lua:64

    Log[level] = function(message, source, silent)

NO COMMENT

## `releasePrint`

Source: source/katsa/core/system/log.lua:161

    function Log.releasePrint()

NO COMMENT

## `setContext`

Source: source/katsa/core/system/log.lua:71

    function Log.setContext(fn)

Every entry remembers the window that was current when it was written (`entry.window`, the key
of katsa.window.get(...):getKey()); `fn` returns that key. Set by katsa.window.

## `setFile`

Source: source/katsa/core/system/log.lua:137

    function Log.setFile(path)

Appends every entry to `path` in the save directory; nil stops file logging.

## `setLimit`

Source: source/katsa/core/system/log.lua:115

    function Log.setLimit(value)

NO COMMENT

## `subscribe`

Source: source/katsa/core/system/log.lua:124

    function Log.subscribe(listener)

Returns a function that removes the listener.

## `tail`

Source: source/katsa/core/system/log.lua:93

    function Log.tail(count)

The newest `count` entries, oldest first.

## `warn`

Source: source/katsa/core/system/log.lua:64

    Log[level] = function(message, source, silent)

NO COMMENT

## `write`

Source: source/katsa/core/system/log.lua:37

    function Log.write(level, message, source, silent)

`silent` skips the stdout/stderr echo (the caller already printed the text).
