-- Listener position, orientation, velocity and master volume.

local State = require('source.katsa.audio.state')
local Audio = State.Audio

local function setListener(field, ...)
    State.listener[field] = { ... }
    State.driver.updateListener(State.listener)
end

-- Sets the listener position in 3D world units.
function Audio.setPosition(x, y, z)
    setListener('position', x, y, z)
end

-- Returns the listener position: x, y, z.
function Audio.getPosition()
    return unpack(State.listener.position)
end

-- Sets the listener orientation: forward vector fx, fy, fz and up vector ux, uy, uz.
function Audio.setOrientation(fx, fy, fz, ux, uy, uz)
    setListener('orientation', fx, fy, fz, ux, uy, uz)
end

-- Returns the listener orientation: forward x, y, z and up x, y, z.
function Audio.getOrientation()
    return unpack(State.listener.orientation)
end

-- Sets the listener velocity used by the Doppler effect.
function Audio.setVelocity(x, y, z)
    setListener('velocity', x, y, z)
end

-- Returns the listener velocity used for the Doppler effect: x, y, z.
function Audio.getVelocity()
    return unpack(State.listener.velocity)
end

-- Sets the master volume, 0 (silent) to 1 (full).
function Audio.setVolume(value)
    State.listener.volume = value
    State.driver.updateListener(State.listener)
end

-- Returns the master volume, 0 to 1.
function Audio.getVolume()
    return State.listener.volume
end
