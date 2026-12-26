-- Where the player looks: yaw and pitch in degrees, turned by the mouse and the right stick.
local PlayerLook = { className = 'PlayerLook' }
PlayerLook.__index = PlayerLook

function PlayerLook.new(yaw, pitch)
    return setmetatable({ yaw = yaw or 0, pitch = pitch or 0 }, PlayerLook)
end

-- Turns by `dx` degrees to the right and `dy` degrees down (screen directions).
function PlayerLook:turn(dx, dy)
    local look = Config.look
    self.yaw = (self.yaw + dx) % 360
    self.pitch = Mathx.clamp(self.pitch - dy, look.minPitch, look.maxPitch)
end

return PlayerLook
