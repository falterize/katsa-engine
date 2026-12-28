-- A storm of trace-cache flushes turns the JIT off; a few flushes do not. The machine code is
-- reserved as one area, so ARM64's branch range cannot make LuaJIT flush (MCODEAL), and each flush
-- is put down to what caused it. Abort reasons are named even where the build has no jit.vmdef
-- (Android), so a phone log does not say "code 7".
local Module = {}

local function abortNames(self, Guard)
    local reasons, vmdef = Guard.stats.reasons, package.loaded['jit.vmdef']
    Guard.stats.reasons = { [7] = 5, [9] = 2 }
    package.loaded['jit.vmdef'] = {}
    local without = table.concat(Guard.topReasons(2), '; ')
    package.loaded['jit.vmdef'] = vmdef
    local with = table.concat(Guard.topReasons(2), '; ')
    Guard.stats.reasons = reasons
    self:check(
        without == 'NYI: bytecode x5; inner loop in root trace x2',
        'Without jit.vmdef the abort reasons are named: ' .. without
    )
    self:check(with == without, "LuaJIT's own names read the same: " .. with)
end

-- Distinct hot functions: each one compiles traces of its own.
local function hotFunctions(count)
    local list = {}
    for i = 1, count do
        list[i] = load(
            ('return function(n) local s = 0 for k = 1, n do s = s + k * %d %% 7 end return s end'):format(
                i
            )
        )()
    end
    return list
end

function Module.run(self)
    local Guard = require('source.engine.core.loop.jitGuard')
    abortNames(self, Guard)
    local Runtime = require('source.engine.core.loop.runtime')
    local options = require('jit.opt')
    local budget = Runtime.machineCodeKiB
    Guard.install()
    -- The whole machine-code budget is one area.
    local start, given = options.start, nil
    options.start = function(...)
        given = table.concat({ ... }, ' ')
        return start(...)
    end
    local initialized = Runtime.initialized
    Runtime.initialized = false
    Runtime.initialize()
    Runtime.initialized = initialized
    options.start = start
    self:check(
        given ~= nil
            and given:find('maxmcode=' .. budget, 1, true) ~= nil
            and given:find('sizemcode=' .. budget, 1, true) ~= nil,
        'The machine code is reserved as one area of the whole budget: ' .. tostring(given)
    )

    local causes = Guard.stats.causes
    local function clear()
        for key in pairs(causes) do
            causes[key] = nil
        end
    end
    -- Intended flushes (scene changes) are counted apart and never turn the JIT off.
    Guard.limit, Guard.window = 5, 1
    Guard.update(100)
    Guard.update(101.5)
    clear()
    for _ = 1, 8 do
        jit.flush()
    end
    Guard.update(103)
    self:check(
        not Guard.disabled and jit.status() and causes.intended == 8,
        'Intended flushes are counted apart and leave the JIT on: '
            .. table.concat(Guard.topCauses(3), '; ')
    )

    -- A storm of flushes LuaJIT makes by itself (no room for machine code) turns it off, and the
    -- log says why.
    local functions = hotFunctions(3000)
    options.start('maxmcode=64', 'sizemcode=64')
    -- Drops the current area, so the next ones are as small as the budget.
    jit.flush()
    clear()
    Guard.update(104.5)
    for i = 1, #functions do
        functions[i](200)
    end
    local text = table.concat(Guard.topCauses(3), '; ')
    local storm = (causes['machine code memory'] or 0) >= Guard.limit
    Guard.update(106)
    local off = Guard.disabled and not jit.status()
    options.start('maxmcode=' .. budget, 'sizemcode=' .. budget)
    jit.on()
    Guard.disabled, Guard.limit, Guard.window = false, 30, 2
    self:check(storm, 'A flush after a failed machine-code allocation is named so: ' .. text)
    self:check(off, 'A storm of such flushes turns the JIT off')
end

return Module
