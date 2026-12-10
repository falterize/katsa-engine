-- mediaDevices plugin: microphones and webcams in one place.
--
--   local Devices = require('source.engine.plugins').require('mediaDevices')
--   Devices.getMicrophones()                       -- { { id, name, isDefault, backend } ... }
--   local mic = Devices.openMicrophone({ device = 'USB Microphone', sampleRate = 12000 })
--   mic:start(); local pcm, count = mic:read()     -- int16 samples with the gain applied
--   mic:setDevice('Headset')                       -- switch while it runs
--
--   Devices.getWebcams()                           -- { { id, name, backend } ... }
--   local cam = Devices.openWebcam({ width = 640, height = 480, fps = 30 })
--   cam:start(); if cam:update() then draw(cam:getImage()) end
--
-- `device = nil` (or 'Default') picks the system default microphone and the first webcam.
-- Devices.devicesChanged fires after a plugged or unplugged device, polled by Devices.update(dt)
-- (the Microphone and Webcam nodes call it). Backends are replaceable:
-- registerMicrophoneBackend({ name, list() -> names, default; open(name, rate) -> capture }) and
-- registerWebcamBackend({ name, list() -> { id, name }; open(id, w, h, fps) -> capture }).
local Signal = require('source.engine.net.rpc.signal')
local OpenAL = require('./microphone.openal')
local Microphone = require('./microphone.microphone')
local Webcam = require('./webcam.webcam')
local V4L2 = require('./webcam.backends.v4l2')
local Test = require('./testDevices')

local Devices = {
    devicesChanged = Signal.new(),
    Microphone = Microphone,
    Webcam = Webcam,
}

local POLL_SECONDS = 2

local microphoneBackends = { OpenAL }
local webcamBackends = { V4L2 }

-- Another source of microphones or webcams (a network audio input, a capture card ...).
function Devices.registerMicrophoneBackend(backend)
    assert(type(backend.list) == 'function' and type(backend.open) == 'function', 'Invalid backend')
    microphoneBackends[#microphoneBackends + 1] = backend
end

function Devices.registerWebcamBackend(backend)
    assert(type(backend.list) == 'function' and type(backend.open) == 'function', 'Invalid backend')
    webcamBackends[#webcamBackends + 1] = backend
end

local testing = false

-- Adds the test tone, test silence and test pattern to the lists. For servers, tests and
-- machines without hardware.
function Devices.enableTestDevices(enabled)
    enabled = enabled ~= false
    if enabled == testing then
        return
    end
    testing = enabled
    local function toggle(list, backend)
        for index, item in ipairs(list) do
            if item == backend then
                table.remove(list, index)
                return
            end
        end
        if enabled then
            list[#list + 1] = backend
        end
    end
    toggle(microphoneBackends, Test.microphone)
    toggle(webcamBackends, Test.webcam)
    Devices.refresh()
end

if os.getenv('KATSA_MEDIA_TEST') == '1' then
    Devices.enableTestDevices(true)
end

-- Lists -----------------------------------------------------------------------------------------

local function microphoneList()
    local list = {}
    for _, backend in ipairs(microphoneBackends) do
        local names, default = backend.list()
        for _, name in ipairs(names) do
            list[#list + 1] =
                { id = name, name = name, isDefault = name == default, backend = backend.name }
        end
    end
    return list
end

local function webcamList()
    local list = {}
    for _, backend in ipairs(webcamBackends) do
        for _, device in ipairs(backend.list()) do
            list[#list + 1] = { id = device.id, name = device.name, backend = backend.name }
        end
    end
    return list
end

function Devices.getMicrophones()
    return microphoneList()
end

-- The default microphone's entry (the flagged one, else the first), or nil.
function Devices.getDefaultMicrophone()
    local list = microphoneList()
    for _, entry in ipairs(list) do
        if entry.isDefault then
            return entry
        end
    end
    return list[1]
end

function Devices.getWebcams()
    return webcamList()
end

-- Names for a dropdown: 'Default' first, then every device (what the nodes' `device` offers).
function Devices.getMicrophoneNames()
    local names = { 'Default' }
    for _, entry in ipairs(microphoneList()) do
        names[#names + 1] = entry.name
    end
    return names
end

function Devices.getWebcamNames()
    local names = { 'Default' }
    for _, entry in ipairs(webcamList()) do
        names[#names + 1] = entry.name
    end
    return names
end

local function isDefault(name)
    return name == nil or name == '' or name == 'Default'
end

-- Opening --------------------------------------------------------------------------------------

local function findBackend(backends, name)
    for _, backend in ipairs(backends) do
        if backend.name == name then
            return backend
        end
    end
end

-- Finds the device and opens it. Returns { backend, id, capture } or nil, reason.
function Devices.resolveMicrophone(name, sampleRate)
    local list = microphoneList()
    if #list == 0 then
        return nil, 'no microphone found'
    end
    local entry
    if isDefault(name) then
        entry = Devices.getDefaultMicrophone()
    else
        for _, candidate in ipairs(list) do
            if candidate.name == name then
                entry = candidate
                break
            end
        end
        if not entry then
            return nil, 'no microphone named "' .. tostring(name) .. '"'
        end
    end
    local backend = findBackend(microphoneBackends, entry.backend)
    local capture, reason = backend.open(entry.id, sampleRate)
    if not capture then
        return nil, reason
    end
    return { backend = backend, id = entry.name, capture = capture }
end

-- options: device (name, default: the system default), sampleRate (default 12000), gain
-- (default 1). Returns a microphone, or nil and the reason.
function Devices.openMicrophone(options)
    options = options or {}
    local rate = options.sampleRate or 12000
    local source, reason = Devices.resolveMicrophone(options.device, rate)
    if not source then
        return nil, reason
    end
    return Microphone.new(Devices, source, { sampleRate = rate, gain = options.gain })
end

function Devices.resolveWebcam(name, options)
    local list = webcamList()
    if #list == 0 then
        return nil, 'no webcam found'
    end
    local entry = list[1]
    if not isDefault(name) then
        entry = nil
        for _, candidate in ipairs(list) do
            if candidate.name == name or candidate.id == name then
                entry = candidate
                break
            end
        end
        if not entry then
            return nil, 'no webcam named "' .. tostring(name) .. '"'
        end
    end
    local backend = findBackend(webcamBackends, entry.backend)
    local capture, reason =
        backend.open(entry.id, options.width or 640, options.height or 480, options.fps or 30)
    if not capture then
        return nil, reason
    end
    return { backend = backend, id = entry.name, capture = capture }
end

-- options: device (name or path, default: the first webcam), width, height (default 640x480),
-- fps (default 30). The camera may deliver another size; ask the webcam. Returns a webcam, or
-- nil and the reason.
function Devices.openWebcam(options)
    options = options or {}
    local source, reason = Devices.resolveWebcam(options.device, options)
    if not source then
        return nil, reason
    end
    return Webcam.new(Devices, source, options)
end

-- Access ---------------------------------------------------------------------------------------

-- Desktop systems need no permission request from the program: the operating system asks (or
-- blocks) when a device opens, and openMicrophone / openWebcam return that as the reason.
-- Returns true when the kind is usable at all on this system.
function Devices.isSupported(kind)
    if kind == 'microphone' then
        return #microphoneList() > 0 or os.getenv('KATSA_AUDIO') ~= 'null'
    elseif kind == 'webcam' then
        return V4L2.supported == true or testing
    end
    error('Unknown device kind: ' .. tostring(kind) .. ' (microphone or webcam)', 2)
end

-- Hot plug ---------------------------------------------------------------------------------------

local known, elapsed

local function signature()
    local parts = {}
    for _, entry in ipairs(microphoneList()) do
        parts[#parts + 1] = 'm:' .. entry.name
    end
    for _, entry in ipairs(webcamList()) do
        parts[#parts + 1] = 'w:' .. entry.id
    end
    return table.concat(parts, '\n')
end

-- Looks at the lists now; fires devicesChanged when they differ from the last look.
function Devices.refresh()
    local now = signature()
    local changed = known ~= nil and now ~= known
    known, elapsed = now, 0
    if changed then
        Devices.devicesChanged:fire()
    end
    return changed
end

-- Call every frame (or less often): refreshes the lists every couple of seconds.
function Devices.update(dt)
    if not known then
        Devices.refresh()
        return
    end
    elapsed = elapsed + dt
    if elapsed >= POLL_SECONDS then
        Devices.refresh()
    end
end

return Devices
