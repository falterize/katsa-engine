-- Small math helpers shared by the scene's scripts.
local Mathx = { className = 'Mathx' }

function Mathx.clamp(x, low, high)
    return math.max(low, math.min(high, x))
end

function Mathx.lerp(a, b, t)
    return a + (b - a) * t
end

-- Frame-rate independent exponential smoothing factor: `current + (target - current) * damp(rate, dt)`.
function Mathx.damp(rate, dt)
    return 1 - math.exp(-rate * dt)
end

function Mathx.approach(current, target, delta)
    if current < target then
        return math.min(target, current + delta)
    end
    return math.max(target, current - delta)
end

-- Shortest signed difference between two angles in degrees.
function Mathx.angleDelta(from, to)
    return (to - from + 180) % 360 - 180
end

function Mathx.smoothstep(low, high, x)
    local t = Mathx.clamp((x - low) / (high - low), 0, 1)
    return t * t * (3 - 2 * t)
end

function Mathx.randomRange(low, high)
    return low + math.random() * (high - low)
end

return Mathx
