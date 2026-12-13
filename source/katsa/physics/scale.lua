-- Pixel/meter conversion. Lengths, velocities and forces scale with the meter; torque and inertia
-- scale with its square; mass does not scale.
local meter = 30

local Scale = {}

-- Sets how many world units make one metre of the simulation (1 to 1000). Set it before creating
-- any world.
function Scale.setMeter(value)
    assert(value >= 1 and value <= 1000, 'Physics error: invalid meter')
    meter = value
end

-- Returns how many world units make one metre of the Box2D simulation (30 by default).
function Scale.getMeter()
    return meter
end

function Scale.up(value)
    return value * meter
end

function Scale.down(value)
    return value / meter
end

function Scale.square(value)
    return value * meter * meter
end

function Scale.squareDown(value)
    return value / (meter * meter)
end

return Scale
