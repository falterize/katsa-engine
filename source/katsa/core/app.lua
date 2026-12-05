-- katsa.app: what the application says about itself (name, company, version, icon). The values come
-- from the `app` block of conf.lua (docs/book/conf.md) and are the same ones the packager writes
-- into the .exe, Info.plist, AndroidManifest and .desktop file. At run time the window icon, the
-- window title and (on Linux) the process name can be changed; the properties baked into the
-- executable by the packager cannot.
local ffi = require('ffi')

local App = {}

local DEFAULT_ICON = 'assets/branding/icon.png'

local info = {}
local currentIcon
local prctlDeclared = false

-- '1.2.3' -> '1.2.3.0'; anything that is not dotted numbers falls back to its leading numbers.
local function numericVersion(text)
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

local function sanitize(text)
    return (tostring(text):lower():gsub('[^%w]+', ''))
end

-- Fills the defaults and validates `conf.app`. `conf` is the whole project table.
function App.configure(conf)
    local app = conf.app or {}
    assert(type(app) == 'table', 'conf.app must be a table')
    local identity = conf.identity or 'katsa-game'
    local version = tostring(app.version or conf.version or '1.0.0')
    info = {
        product = app.product or conf.title or 'Katsa Game',
        assemblyName = app.assemblyName or identity,
        company = app.company or '',
        description = app.description or '',
        copyright = app.copyright or '',
        trademark = app.trademark or '',
        version = version,
        informationalVersion = app.informationalVersion or version,
        fileVersion = app.fileVersion or numericVersion(version),
        assemblyVersion = app.assemblyVersion or numericVersion(version),
        packageId = app.packageId or ('com.katsa.' .. sanitize(identity)),
        icon = app.icon,
    }
    for key, value in pairs(info) do
        assert(type(value) == 'string' or key == 'icon', 'conf.app.' .. key .. ' must be a string')
        if type(value) == 'string' and #value > 250 then
            katsa.log.warn('conf.app.' .. key .. ' is longer than 250 characters and will be cut', 'app')
            info[key] = value:sub(1, 250)
        end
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

function App.getName()
    return info.product
end

function App.getVersion()
    return info.version
end

-- Reads the engine's own default icon (shipped with the runtime, like the default font).
local function defaultIconData()
    local host = rawget(_G, 'katsa_host')
    local bytes = host and host.read and host.read(DEFAULT_ICON)
    if not bytes then
        local source = debug.getinfo(1, 'S').source:gsub('^@', '')
        local directory = source:match('^(.*)[/\\][^/\\]*$') or '.'
        local file = io.open(directory .. '/../../../' .. DEFAULT_ICON, 'rb')
        if file then
            bytes = file:read('*a')
            file:close()
        end
    end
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
    if not prctlDeclared then
        ffi.cdef('int prctl(int option, unsigned long a2, unsigned long a3, unsigned long a4, unsigned long a5);')
        prctlDeclared = true
    end
    local buffer = ffi.new('char[16]')
    ffi.copy(buffer, tostring(name):sub(1, 15))
    return ffi.C.prctl(15, ffi.cast('unsigned long', buffer), 0, 0, 0) == 0
end

return App
