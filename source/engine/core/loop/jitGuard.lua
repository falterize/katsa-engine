-- Watches LuaJIT's trace events. A healthy run flushes the trace cache a handful of times (scene
-- changes); a run that flushes it dozens of times a second spends nearly all its time compiling
-- the same code again (seen on a phone: 0.3 fps while dragging a menu). The guard then turns the
-- JIT off for the rest of the run, so the game stays playable in the interpreter.
local JitGuard = {
    -- `causes`: why each flush happened (see `cause` below).
    stats = { started = 0, stopped = 0, aborted = 0, flushes = 0, reasons = {}, causes = {} },
    -- LuaJIT's trace limit (maxtrace); Runtime.initialize passes the one it sets.
    traceLimit = 1000,
    window = 2, -- seconds
    limit = 30, -- flushes within one window
    disabled = false,
}

local installed = false
local recent, windowStart = 0, nil

-- LuaJIT 2.1's abort codes (lj_traceerr.h), for builds that do not ship `jit.vmdef` (Android):
-- a phone log then names the reason instead of a number.
local ABORTS = {
    [0] = 'error thrown or hook called during recording',
    'trace too short',
    'trace too long',
    'trace too deep',
    'too many snapshots',
    'blacklisted',
    'retry recording',
    'NYI: bytecode',
    'leaving loop in root trace',
    'inner loop in root trace',
    'loop unroll limit reached',
    'bad argument type',
    'JIT compilation disabled for function',
    'call unroll limit reached',
    'down-recursion, restarting',
    'NYI: unsupported variant of FastFunc',
    'NYI: return to lower frame',
    'store with nil or NaN key',
    'missing metamethod',
    'looping index lookup',
    'NYI: mixed sparse/dense table',
    'symbol not in cache',
    'NYI: unsupported C type conversion',
    'NYI: unsupported C function type',
    'guard would always fail',
    'too many PHIs',
    'persistent type instability',
    'failed to allocate mcode memory',
    'machine code too long',
    'hit mcode limit (retrying)',
    'too many spill slots',
    'inconsistent register allocation',
    'NYI: cannot assemble IR instruction',
    'NYI: PHI shuffling too complex',
    'NYI: register coalescing too complex',
}

-- Names of the abort codes: LuaJIT's own table when the build ships it, else the copy above (flush
-- causes are names already).
local function reasonName(code)
    if type(code) ~= 'number' then
        return code
    end
    local ok, vmdef = pcall(require, 'jit.vmdef')
    local name = ok and vmdef.traceerr and vmdef.traceerr[code]
    name = name and name:gsub(' %%[sd]$', '') or ABORTS[code]
    return name or ('code ' .. tostring(code))
end

local explicit, finishedSinceFlush = false, 0

-- Runs `fn` as an intended flush (jit.flush, stopping jit.profile): such flushes are counted
-- apart from the ones LuaJIT makes by itself.
function JitGuard.intended(fn, ...)
    local was = explicit
    explicit = true
    local ok, message = pcall(fn, ...)
    explicit = was
    if not ok then
        error(message, 2)
    end
end

-- LuaJIT flushes the whole trace cache in three places only: jit.flush (and jit.profile.stop),
-- running out of trace numbers (possible only once `traceLimit` traces were finished since the
-- last flush), and a failed machine-code allocation (MCODEAL).
local function cause()
    if explicit then
        return 'intended'
    elseif finishedSinceFlush >= JitGuard.traceLimit - 1 then
        return 'trace limit'
    end
    return 'machine code memory'
end

function JitGuard.install(traceLimit)
    JitGuard.traceLimit = traceLimit or JitGuard.traceLimit
    if installed or not jit or not jit.attach then
        return false
    end
    installed = true
    local stats = JitGuard.stats
    local flush = jit.flush
    jit.flush = function(...)
        JitGuard.intended(flush, ...)
    end
    -- Runs inside the compiler: only counts, never calls back into the engine.
    jit.attach(function(what, _, _, _, code)
        if what == 'start' then
            stats.started = stats.started + 1
        elseif what == 'stop' then
            stats.stopped = stats.stopped + 1
            finishedSinceFlush = finishedSinceFlush + 1
        elseif what == 'abort' then
            stats.aborted = stats.aborted + 1
            stats.reasons[code] = (stats.reasons[code] or 0) + 1
        elseif what == 'flush' then
            stats.flushes = stats.flushes + 1
            local why = cause()
            stats.causes[why] = (stats.causes[why] or 0) + 1
            -- Intended flushes (scene changes) are not a sign of a compiling storm.
            if why ~= 'intended' then
                recent = recent + 1
            end
            finishedSinceFlush = 0
        end
    end, 'trace')
    return true
end

-- Called once per frame with the current time in seconds.
function JitGuard.update(now)
    if JitGuard.disabled or not installed then
        return
    end
    windowStart = windowStart or now
    if now - windowStart < JitGuard.window then
        return
    end
    local flushes = recent
    recent, windowStart = 0, now
    if flushes >= JitGuard.limit then
        JitGuard.disabled = true
        jit.off()
        jit.flush()
        if katsa and katsa.log then
            katsa.log.warn(
                ('LuaJIT flushed its trace cache %d times in %d s (%s); the JIT is turned off'):format(
                    flushes,
                    JitGuard.window,
                    table.concat(JitGuard.topCauses(3), '; ')
                ),
                'jit',
                false
            )
        end
    end
end

local function top(counts, count)
    local rows = {}
    for code, total in pairs(counts) do
        rows[#rows + 1] = { code, total }
    end
    table.sort(rows, function(a, b)
        return a[2] > b[2]
    end)
    local list = {}
    for i = 1, math.min(count, #rows) do
        local code = rows[i][1]
        list[i] = ('%s x%d'):format(reasonName(code), rows[i][2])
    end
    return list
end

-- The commonest abort reasons as "name xN" strings, most frequent first.
function JitGuard.topReasons(count)
    return top(JitGuard.stats.reasons, count)
end

-- Why the trace cache was flushed, the same way: 'machine code memory', 'trace limit' or
-- 'intended'.
function JitGuard.topCauses(count)
    return top(JitGuard.stats.causes, count)
end

return JitGuard
