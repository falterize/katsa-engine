-- Distance model and Doppler scale.

local State = require('source.katsa.audio.state')
local Audio = State.Audio

-- Returns the distance attenuation model, 'inverseclamped' by default.
function Audio.getDistanceModel()
    return State.distanceModel or 'inverseclamped'
end

-- Sets how volume falls with distance: 'none', 'inverse', 'inverseclamped', 'linear',
-- 'linearclamped', 'exponent' or 'exponentclamped'.
function Audio.setDistanceModel(model)
    State.distanceModel = model
    if State.driver.updateGlobal then
        State.driver.updateGlobal(State)
    end
end

-- Returns the Doppler effect scale (1 is realistic, 0 turns it off).
function Audio.getDopplerScale()
    return State.doppler or 1
end

-- Sets the Doppler effect scale: 1 is realistic, 0 turns it off.
function Audio.setDopplerScale(value)
    State.doppler = value
    if State.driver.updateGlobal then
        State.driver.updateGlobal(State)
    end
end
