-- katsa.app: what the application says about itself (name, company, version, icon). The values come
-- from the `app` block of conf.lua (docs/manual/core-concepts/10-conf-lua.md) and are the same ones the packager writes
-- into the .exe, Info.plist, AndroidManifest and .desktop file. At run time the window icon, the
-- window title and (on Linux) the process name can be changed; the properties baked into the
-- executable by the packager cannot.
local ffi = require('ffi')

local AppInfo = require('./appInfo')
local RuntimeAsset = require('../files.runtimeAsset')

-- Declaring it is harmless everywhere; only Linux calls it.
ffi.cdef([[
int prctl(int option, unsigned long a2, unsigned long a3, unsigned long a4, unsigned long a5);
]])

local App = {}

local DEFAULT_ICON = 'assets/branding/icon.png'

local info = {}
local currentIcon

-- Fills the defaults and validates `conf.app`. `conf` is the whole project table.
function App.configure(conf)
    local problems
    info, problems = AppInfo.resolve(conf)
    for _, problem in ipairs(problems) do
        katsa.log.warn(problem .. ' and was cut', 'app')
    end
    return info
end

-- A copy of the resolved settings.
function App.get()
    local copy = {}
    for key, value in pairs(info) do
        copy[key] = value
    end
    return copy
end

-- Returns the product name from the project configuration.
function App.getName()
    return info.product
end

-- Returns the product version from the project configuration, a string such as '1.2.0'.
function App.getVersion()
    return info.version
end

-- The engine's own icon, shipped with the runtime like the default font.
local function defaultIconData()
    local bytes = RuntimeAsset.read(DEFAULT_ICON)
    return bytes and katsa.image.newImageData(bytes)
end

-- Sets the window icon at run time: an image path of the project, an ImageData, or nil for the
-- project's configured icon (and the engine's default if there is none).
function App.setIcon(source)
    local data = source
    if data == nil then
        local path = info.icon
        if path and katsa.filesystem.getInfo(path, 'file') then
            data = katsa.image.newImageData(path)
        else
            if path then
                katsa.log.warn('App icon "' .. path .. '" was not found, using the default', 'app')
            end
            data = defaultIconData()
        end
    end
    if data == nil then
        return false
    end
    local ok = katsa.window.setIcon(data)
    if ok then
        currentIcon = data
    end
    return ok
end

-- Returns the current window icon as an image, or nil when the default one is in use.
function App.getIcon()
    return currentIcon
end

-- Changes the window title (what the taskbar and alt-tab show next to the icon).
function App.setTitle(text)
    katsa.window.setTitle(text)
end

-- Renames the process as `top`, `ps` and the Linux system monitor show it (15 bytes at most).
-- Windows and macOS take the name from the executable, so this returns false there.
function App.setProcessName(name)
    if ffi.os ~= 'Linux' then
        return false
    end
    local buffer = ffi.new('char[16]')
    ffi.copy(buffer, tostring(name):sub(1, 15))
    return ffi.C.prctl(15, ffi.cast('unsigned long', buffer), 0, 0, 0) == 0
end

return App
