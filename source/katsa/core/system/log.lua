-- katsa.log: leveled log with a bounded in-memory history, live listeners and an optional
-- `.log` file in the save directory. Levels: 'log', 'warn', 'error'. Host output goes to
-- stdout (log) and stderr (warn/error) so a launcher can pipe it.
local Log = {}

local LEVELS = { log = 1, warn = 2, error = 3 }
local limit, sequence = 2000, 0
local entries, listeners = {}, {}
local filePath
local originalPrint
local context -- function returning the key of the window that is logging

Log.levels = LEVELS

local function stamp()
    return os.date('!%Y-%m-%dT%H:%M:%SZ')
end

local function toFile(entry)
    if not filePath then
        return
    end
    -- A failing sink must never raise into the code that is logging.
    pcall(
        katsa.filesystem.append,
        filePath,
        string.format('%s [%s] %s\n', entry.utc, entry.level, entry.message)
    )
end

local function toStream(entry)
    local stream = entry.level == 'log' and io.stdout or io.stderr
    stream:write(entry.message, '\n')
end

-- `silent` skips the stdout/stderr echo (the caller already printed the text).
function Log.write(level, message, source, silent)
    assert(LEVELS[level], 'Unknown log level: ' .. tostring(level))
    sequence = sequence + 1
    local entry = {
        id = sequence,
        level = level,
        message = tostring(message),
        source = source or '',
        time = katsa.timer.getTime(),
        utc = stamp(),
        window = context and context() or nil,
    }
    entries[#entries + 1] = entry
    if #entries > limit then
        table.remove(entries, 1)
    end
    toFile(entry)
    if not silent then
        toStream(entry)
    end
    for _, listener in ipairs(listeners) do
        listener(entry)
    end
    return entry
end

for level in pairs(LEVELS) do
    -- Log.log, Log.warn and Log.error(message, source, silent) write a message at that level
    -- (see write). `source` names where it came from; `silent` skips the console echo.
    Log[level] = function(message, source, silent)
        return Log.write(level, message, source, silent)
    end
end

-- Every entry remembers the window that was current when it was written (`entry.window`, the key
-- of katsa.window.get(...):getKey()); `fn` returns that key. Set by katsa.window.
function Log.setContext(fn)
    context = fn
end

-- Entries at or above `minimum` (default all), optionally containing `text` (plain match) and
-- written by the window with this key.
function Log.entries(minimum, text, window)
    local floor = minimum and LEVELS[minimum] or 1
    local result = {}
    for _, entry in ipairs(entries) do
        if
            LEVELS[entry.level] >= floor
            and (not text or entry.message:find(text, 1, true))
            and (not window or entry.window == window)
        then
            result[#result + 1] = entry
        end
    end
    return result
end

-- The newest `count` entries, oldest first.
function Log.tail(count)
    local result = {}
    for index = math.max(1, #entries - count + 1), #entries do
        result[#result + 1] = entries[index]
    end
    return result
end

-- Counts the stored entries, optionally only those of one level ('log', 'warn' or 'error') or of
-- one window key.
function Log.count(level, window)
    local total = 0
    for _, entry in ipairs(entries) do
        if (not level or entry.level == level) and (not window or entry.window == window) then
            total = total + 1
        end
    end
    return total
end

-- Removes every stored entry. The log file keeps what it already wrote.
function Log.clear()
    entries = {}
end

-- Sets how many entries are kept in memory (at least 1, rounded down); the oldest entries are
-- dropped when the log is longer.
function Log.setLimit(value)
    assert(type(value) == 'number' and value >= 1, 'Log limit must be at least 1')
    limit = math.floor(value)
    while #entries > limit do
        table.remove(entries, 1)
    end
end

-- Returns a function that removes the listener.
function Log.subscribe(listener)
    listeners[#listeners + 1] = listener
    return function()
        for index, item in ipairs(listeners) do
            if item == listener then
                table.remove(listeners, index)
                return
            end
        end
    end
end

-- Appends every entry to `path` in the save directory; nil stops file logging.
function Log.setFile(path)
    filePath = path
end

-- Returns the path of the log file the entries are written to, or nil when file logging is off.
function Log.getFile()
    return filePath
end

-- Routes the global print into the log (level 'log') while still printing.
function Log.capturePrint()
    if originalPrint then
        return
    end
    originalPrint = print
    print = function(...)
        local parts = {}
        for index = 1, select('#', ...) do
            parts[index] = tostring((select(index, ...)))
        end
        originalPrint(...)
        Log.write('log', table.concat(parts, '\t'), 'print', true)
    end
end

-- Undoes capturePrint: the global print goes back to the original function.
function Log.releasePrint()
    if originalPrint then
        print = originalPrint
        originalPrint = nil
    end
end

return Log
