-- The screen orientations a game may ask for (conf.lua `app.orientation`,
-- katsa.window.setOrientation), with what each means to the platforms. One table, read by the
-- runtime (SDL's hint, the Android activity) and by the packager (the APK manifest).
--   android  android:screenOrientation, and the activity's orientation at run time
--   sdl      SDL's orientation hint: SDL sets the activity's orientation when it creates the window
--            and, without a hint, allows every side for a resizable window
-- A fixed orientation allows both sides of it. Any follows the sensor and the person's rotation
-- lock, as SDL itself does.
local Orientations = {}

local KINDS = {
    Any = { android = 'fullUser', sdl = '' },
    Landscape = { android = 'sensorLandscape', sdl = 'LandscapeLeft LandscapeRight' },
    Portrait = { android = 'sensorPortrait', sdl = 'Portrait PortraitUpsideDown' },
}

-- 'Any, Landscape or Portrait'
local function names()
    local list = {}
    for name in pairs(KINDS) do
        list[#list + 1] = name
    end
    table.sort(list)
    return table.concat(list, ', ', 1, #list - 1) .. ' or ' .. list[#list]
end

-- Returns the entry of `name`; an unknown name raises an error that starts with `what` (the
-- setting or function it came from) and lists the valid names.
function Orientations.get(name, what)
    local kind = KINDS[name]
    if not kind then
        error(('%s must be %s, got %s'):format(what, names(), tostring(name)), 0)
    end
    return kind
end

return Orientations
