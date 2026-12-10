-- The profiler every scene manager starts with: it measures nothing and every call is free. The
-- `profiler` plugin replaces it with the real one (plugins/tools/profiler). Engine code calls the
-- profiler unconditionally; tools that need real data check `isNull`.
local function noop() end

local Null = {
    isNull = true,
    enabled = false,
    loading = {},
    history = {},
    begin = noop,
    finish = noop,
    sample = noop,
    start = noop,
    stop = noop,
    frame = noop,
    beginLoad = noop,
    markLoad = noop,
    finishLoad = noop,
    startRecording = noop,
    stopRecording = noop,
    isRecording = function()
        return false
    end,
}

-- A task body still runs.
function Null:scope(_, fn, ...)
    return fn(...)
end

return Null
