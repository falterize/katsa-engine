-- Keep compiled scene/UI traces resident. Repeated global cache flushes cause
-- periodic recompilation stalls in large polymorphic node graphs.
-- The extended rig workload exceeds 8 MiB of code before reaching the trace limit.
local Runtime = { traceBudget = 8000, machineCodeKiB = 32768, configured = false }

-- True when started with --server: no drawing or presenting, the loop only updates and sleeps (at
-- `frameRateLimit`, 60 by default), and a lost window focus never pauses the scene.
Runtime.headless = false

function Runtime.validateFrameRateLimit(value)
    assert(
        type(value) == 'number' and value >= 0 and value < math.huge and value % 1 == 0,
        'frameRateLimit must be zero or a positive integer'
    )
    return value
end

function Runtime.initialize()
    if Runtime.initialized then
        return Runtime.configured
    end
    Runtime.initialized = true
    if not jit then
        return false
    end
    local ok, options = pcall(require, 'jit.opt')
    if not ok then
        return false
    end
    -- The whole machine-code budget is reserved as one area (sizemcode = maxmcode). With small
    -- areas (64 KiB by default) every few traces need a new one, and on ARM64 it must land within
    -- the branch range (+-128 MiB) of the others; on a phone the GPU driver's mappings fill that
    -- window, the allocation fails (MCODEAL) and LuaJIT flushes every trace, dozens of times a
    -- second, until JitGuard turns the JIT off. One area is placed once, at the first trace, and
    -- the cache is flushed only when the budget is really used up. Only the pages code is written
    -- to take memory.
    local applied, message = pcall(
        options.start,
        'maxtrace=' .. Runtime.traceBudget,
        'maxmcode=' .. Runtime.machineCodeKiB,
        'sizemcode=' .. Runtime.machineCodeKiB
    )
    Runtime.configured = applied
    require('source.engine.core.loop.jitGuard').install(Runtime.traceBudget)
    Runtime.error = not applied and tostring(message) or nil
    -- Changing cache limits never enables JIT or modifies arithmetic optimizations.
    return applied
end

return Runtime
