-- Which way a phone may turn the window (conf.lua `app.orientation`, katsa.window.setOrientation).
-- SDL's hint covers the window SDL creates; the Android activity takes a change at once.
local Orientations = require('source.katsa.core.system.orientations')
local Android = require('source.katsa.host.android')

local Platform = {}

-- `name`: 'Any', 'Landscape' or 'Portrait' (see Orientations); `what` names the caller in the error
-- for an unknown one. Returns true when the screen follows it now (Android); false where nothing
-- turns the window (desktop), with the setting kept for getOrientation.
function Platform:setOrientation(name, what)
    local orientation = Orientations.get(name, what or 'The orientation')
    self.orientation = name
    self.sdl.SDL_SetHint('SDL_IOS_ORIENTATIONS', orientation.sdl)
    local host = Android.host()
    return host ~= nil and host.katsa_android_set_orientation(orientation.android) == 1
end

function Platform:getOrientation()
    return self.orientation
end

return Platform
