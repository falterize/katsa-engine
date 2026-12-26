-- A critically tunable spring for juicy motion: `Spring.new(stiffness, damping)`, push it with
-- `impulse`, read `value`. Frame-rate independent (it sub-steps large frames). Used for weapon sway,
-- recoil, crosshair kicks and anything that should overshoot and settle.
local Spring = { className = 'Spring' }
Spring.__index = Spring

local MAX_STEP = 1 / 120

function Spring.new(stiffness, damping, value)
    return setmetatable({
        stiffness = stiffness or 120,
        damping = damping or 12,
        value = value or 0,
        target = value or 0,
        velocity = 0,
    }, Spring)
end

function Spring:impulse(amount)
    self.velocity = self.velocity + amount
end

function Spring:update(dt)
    while dt > 0 do
        local step = math.min(dt, MAX_STEP)
        local force = (self.target - self.value) * self.stiffness - self.velocity * self.damping
        self.velocity = self.velocity + force * step
        self.value = self.value + self.velocity * step
        dt = dt - step
    end
    return self.value
end

function Spring:reset(value)
    self.value, self.target, self.velocity = value or 0, value or 0, 0
end

return Spring
