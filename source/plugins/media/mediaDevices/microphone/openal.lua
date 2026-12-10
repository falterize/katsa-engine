-- Microphone backend on OpenAL capture (Windows, macOS, Linux). Without OpenAL (servers, CI,
-- KATSA_AUDIO=null) no device is listed and opening fails with a reason.
local ffi = require('ffi')
local Native = require('source.katsa.core.native.native')

local OpenAL = { name = 'OpenAL' }

local FORMAT_MONO16 = 0x1101
local CAPTURE_SAMPLES = 0x312
local CAPTURE_DEVICE_SPECIFIER = 0x310
local CAPTURE_DEFAULT_DEVICE_SPECIFIER = 0x311

local declared = false

local function library()
    if os.getenv('KATSA_AUDIO') == 'null' then
        return nil
    end
    local lib = Native.load('OpenAL')
    if lib and not declared then
        declared = true
        for _, line in ipairs({
            'typedef struct ALCdevice ALCdevice;',
            'ALCdevice* alcCaptureOpenDevice(const char* name, unsigned int frequency, '
                .. 'int format, int size);',
            'int alcCaptureCloseDevice(ALCdevice* device);',
            'void alcCaptureStart(ALCdevice* device);',
            'void alcCaptureStop(ALCdevice* device);',
            'void alcCaptureSamples(ALCdevice* device, void* buffer, int samples);',
            'const char* alcGetString(ALCdevice* device, int parameter);',
            'void alcGetIntegerv(ALCdevice* device, int parameter, int size, int* values);',
        }) do
            pcall(ffi.cdef, line) -- already declared by the audio driver: fine
        end
    end
    return lib
end

-- Names of the microphones and the default one.
function OpenAL.list()
    local lib = library()
    if not lib then
        return {}, nil
    end
    local list = {}
    local pointer = lib.alcGetString(nil, CAPTURE_DEVICE_SPECIFIER)
    if pointer ~= nil then
        local offset = 0
        while pointer[offset] ~= 0 do
            local name = ffi.string(pointer + offset)
            list[#list + 1] = name
            offset = offset + #name + 1
        end
    end
    local default = lib.alcGetString(nil, CAPTURE_DEFAULT_DEVICE_SPECIFIER)
    return list, default ~= nil and ffi.string(default) or nil
end

local Capture = {}
Capture.__index = Capture

-- Opens the named microphone (nil = the system default). Returns a capture or nil, reason.
function OpenAL.open(name, sampleRate)
    local lib = library()
    if not lib then
        return nil, 'OpenAL is not available'
    end
    local ok, device = pcall(lib.alcCaptureOpenDevice, name, sampleRate, FORMAT_MONO16, sampleRate)
    if not ok or device == nil then
        return nil,
            'the microphone could not be opened '
                .. '(is it in use, or blocked in the system privacy settings?)'
    end
    return setmetatable({ lib = lib, device = device, running = false }, Capture)
end

function Capture:start()
    if not self.running then
        self.lib.alcCaptureStart(self.device)
        self.running = true
    end
end

function Capture:stop()
    if self.running then
        self.lib.alcCaptureStop(self.device)
        self.running = false
    end
end

-- Everything recorded since the last read: int16 cdata and the sample count; nil when empty.
function Capture:read()
    local available = ffi.new('int[1]')
    self.lib.alcGetIntegerv(self.device, CAPTURE_SAMPLES, 1, available)
    local count = available[0]
    if count <= 0 then
        return nil
    end
    local buffer = ffi.new('int16_t[?]', count)
    self.lib.alcCaptureSamples(self.device, buffer, count)
    return buffer, count
end

function Capture:close()
    if self.device ~= nil then
        self:stop()
        self.lib.alcCaptureCloseDevice(self.device)
        self.device = nil
    end
end

return OpenAL
