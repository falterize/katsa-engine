-- Resolves the `app` block of conf.lua: defaults and validation, with no engine dependency, so the
-- running game (katsa.app) and the packager (tools/build/appInfo.py, through LuaJIT) read the same
-- rules. Fields are documented in docs/manual/core-concepts/10-conf-lua.md.
local AppInfo = {}

local MAX_LENGTH = 250
local Orientations = require('source.katsa.core.system.orientations')

-- '1.2.3' -> '1.2.3.0'; anything else keeps its leading numbers (at most four, each below 65536).
function AppInfo.numericVersion(text)
    local parts = {}
    for number in tostring(text):gmatch('%d+') do
        parts[#parts + 1] = tostring(math.min(tonumber(number), 65535))
        if #parts == 4 then
            break
        end
    end
    while #parts < 4 do
        parts[#parts + 1] = '0'
    end
    return table.concat(parts, '.')
end

-- Returns the resolved settings and a list of problems that were repaired (cut strings).
-- `conf` is the whole conf.lua table; a field of the wrong type raises an error.
function AppInfo.resolve(conf)
    local app = conf.app or {}
    assert(type(app) == 'table', 'conf.app must be a table')
    local identity = conf.identity or 'katsa-game'
    -- `conf.version` is the engine version the game was made for, not the game's own version.
    local version = tostring(app.version or '1.0.0')
    local info = {
        product = app.product or conf.title or 'Katsa Game',
        assemblyName = app.assemblyName or identity,
        company = app.company or '',
        description = app.description or '',
        copyright = app.copyright or '',
        trademark = app.trademark or '',
        version = version,
        informationalVersion = app.informationalVersion or version,
        fileVersion = app.fileVersion or AppInfo.numericVersion(version),
        assemblyVersion = app.assemblyVersion or AppInfo.numericVersion(version),
        packageId = app.packageId or ('com.katsa.' .. identity:lower():gsub('[^%w]+', '')),
        icon = app.icon,
        orientation = app.orientation or 'Any',
    }
    local problems = {}
    for key, value in pairs(info) do
        assert(type(value) == 'string', 'conf.app.' .. key .. ' must be a string')
        if #value > MAX_LENGTH then
            info[key] = value:sub(1, MAX_LENGTH)
            problems[#problems + 1] = 'conf.app.' .. key .. ' is longer than 250 characters'
        end
    end
    -- What the packager writes into the APK manifest.
    info.screenOrientation = Orientations.get(info.orientation, 'conf.app.orientation').android
    return info, problems
end

return AppInfo
