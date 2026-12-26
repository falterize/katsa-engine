-- Shot geometry without any engine objects: the same seed gives the same pellets on every machine,
-- so a client can send "I fired with seed S" and every peer (and a server) rebuilds the exact
-- shot. Directions are plain { x, y, z } tables; yaw 0 looks along +Z, positive pitch looks up.
local Ballistics = { className = 'Ballistics' }

local rad, deg = math.rad, math.deg

-- A tiny deterministic random stream (LCG), independent of math.random.
local function stream(seed)
    local state = (seed * 2654435761 + 12345) % 4294967296
    return function()
        state = (state * 1664525 + 1013904223) % 4294967296
        return state / 4294967296
    end
end

Ballistics.stream = stream

-- The forward vector of a look direction in degrees.
function Ballistics.forward(yaw, pitch, out)
    out = out or {}
    local cp = math.cos(rad(pitch))
    out[1], out[2], out[3] = cp * math.sin(rad(yaw)), math.sin(rad(pitch)), cp * math.cos(rad(yaw))
    return out
end

-- The direction a vector points in, as yaw and pitch degrees.
function Ballistics.angles(x, y, z)
    return deg(math.atan2(x, z)), deg(math.asin(math.max(-1, math.min(1, y))))
end

-- Fills `out` with `count` unit directions inside a cone of `spread` degrees around the aim. The
-- first pellet flies dead center and the rest fill the cone evenly (a golden-angle spiral with a
-- little random jitter), so a shot always feels like a pattern, never like one unlucky pellet.
function Ballistics.pellets(yaw, pitch, spread, count, seed, out)
    out = out or {}
    local random = stream(seed)
    local forward = Ballistics.forward(yaw, pitch, {})
    -- Right and up of the aim, from the angles.
    local right = { math.cos(rad(yaw)), 0, -math.sin(rad(yaw)) }
    -- Up is perpendicular to both: forward x right.
    local up = {
        forward[2] * right[3] - forward[3] * right[2],
        forward[3] * right[1] - forward[1] * right[3],
        forward[1] * right[2] - forward[2] * right[1],
    }
    local tanSpread = math.tan(rad(spread))
    local golden = 2.399963229728653
    local phase = random() * math.pi * 2
    for i = 1, count do
        local direction = out[i] or {}
        out[i] = direction
        if i == 1 then
            direction[1], direction[2], direction[3] = forward[1], forward[2], forward[3]
        else
            local radius = math.sqrt((i - 1) / (count - 1)) * tanSpread
            radius = radius * (0.85 + random() * 0.3)
            local angle = phase + (i - 1) * golden + (random() - 0.5) * 0.5
            local dx, dy = math.cos(angle) * radius, math.sin(angle) * radius
            local x = forward[1] + right[1] * dx + up[1] * dy
            local y = forward[2] + right[2] * dx + up[2] * dy
            local z = forward[3] + right[3] * dx + up[3] * dy
            local length = math.sqrt(x * x + y * y + z * z)
            direction[1], direction[2], direction[3] = x / length, y / length, z / length
        end
    end
    for i = count + 1, #out do
        out[i] = nil
    end
    return out
end

return Ballistics
