-- The Animator mixes rotations in the hemisphere of the first sample: a 50/50 crossfade of 179 and
-- 181 degrees about Y stays near 180 (it collapsed to the rest pose when lined up with rest).
local Class = require('source.engine.nodes').getClass('Animator')

local Module = {}

local function yRotation(degrees)
    local half = math.rad(degrees) / 2
    return { 0, math.sin(half), 0, math.cos(half) }
end

local function track(node, degrees, weight)
    local rotation = yRotation(degrees)
    local channel = { times = { { 0 }, { 1 } }, values = { rotation, rotation }, node = node }
    return {
        clip = { _lookup = { [node] = { rotation = channel } }, channels = {}, markers = {} },
        enabled = true,
        state = 'Playing',
        boneMask = {},
        order = 0,
        timePosition = 0,
        _blendWeight = weight,
        _buffers = {},
        advance = function() end,
    }
end

function Module.run(tester)
    local wheel = {
        name = 'Wheel',
        translation = { 0, 0, 0 },
        rotation = { 0, 0, 0, 1 },
        scale = { 1, 1, 1 },
        rest = { translation = { 0, 0, 0 }, rotation = { 0, 0, 0, 1 }, scale = { 1, 1, 1 } },
    }
    local animator = setmetatable({
        model = { nodes = { wheel }, update = function() end },
        modifiers = {},
        controllers = {},
        tracks = { track(wheel, 179, 0.5), track(wheel, 181, 0.5) },
        poseRate = 60,
    }, { __index = Class })
    local ok, message = pcall(animator.update, animator, 1 / 60)
    local angle = ok and math.deg(2 * math.acos(math.min(1, math.abs(wheel.rotation[4])))) or 0
    tester:check(
        ok and math.abs(angle - 180) < 1,
        ('Crossfading 179 and 181 degrees gives about 180 (%.1f) %s'):format(
            angle,
            ok and '' or tostring(message)
        )
    )
end

return Module
