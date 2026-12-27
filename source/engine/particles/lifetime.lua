local pairs = require('../math.array').pairs
local Sequence = require('../animation.clips.sequence')

local Lifetime = {}

function Lifetime.defaults()
    return {
        size = { { time = 0, value = 1 }, { time = 0.5, value = 1.5 }, { time = 1, value = 0 } },
        transparency = {
            { time = 0, value = 0 },
            { time = 0.5, value = 0.2 },
            { time = 1, value = 1 },
        },
        color = Sequence.linear({ 1, 1, 1 }, { 1, 1, 1 }),
        rotation = Sequence.linear(0, 0),
    }
end

function Lifetime.configure(emitter, bindings)
    local values = Lifetime.defaults()
    for key, points in pairs(bindings or {}) do
        values[key] = points
    end
    -- create names the emitter in front of the message.
    for key, points in pairs(values) do
        local ok, message = pcall(Sequence.validate, points)
        if not ok then
            error(
                ('lifetimeBindings.%s: %s'):format(
                    key,
                    (tostring(message):gsub('^[^:]*:%d+: ', ''))
                ),
                0
            )
        end
    end
    emitter.lifetimeRamp.bindings = values
end

return Lifetime
