-- Live audio: microphone capture and queue-fed playback, the pieces voice chat is built from.
--
--   local mic = katsa.audio.openCapture(12000)     -- mono, 16-bit; nil, reason when there is no device
--   mic:start()
--   local pcm, count = mic:read()                  -- int16 cdata and sample count (nil when empty)
--   mic:stop(); mic:close()
--
--   local speaker = katsa.audio.newQueueSource(12000)
--   speaker:queue(pcm, count)                      -- plays gaplessly after the queued data
--   speaker:setPosition(x, y, z)                   -- 3D, like any Source (distance attenuated)
--   speaker:release()
--
-- Without OpenAL (servers, CI, KATSA_AUDIO=null) opening a capture returns nil and a queue source
-- silently swallows its data, so game code needs no special cases.
local ffi = require('ffi')
local Native = require('source.katsa.core.native')
local State = require('source.katsa.audio.state')

local Audio = State.Audio

local declared = false
local function declare()
    if declared then
        return
    end
    declared = true
    for _, line in ipairs({
        'typedef struct ALCdevice ALCdevice;',
        'ALCdevice* alcCaptureOpenDevice(const char* name, unsigned int frequency, int format, int size);',
        'int alcCaptureCloseDevice(ALCdevice* device);',
        'void alcCaptureStart(ALCdevice* device);',
        'void alcCaptureStop(ALCdevice* device);',
        'void alcCaptureSamples(ALCdevice* device, void* buffer, int samples);',
        'const char* alcGetString(ALCdevice* device, int parameter);',
        'void alcGetIntegerv(ALCdevice* device, int parameter, int size, int* values);',
        'void alGenSources(int count, unsigned int* sources);',
        'void alDeleteSources(int count, const unsigned int* sources);',
        'void alGenBuffers(int count, unsigned int* buffers);',
        'void alDeleteBuffers(int count, const unsigned int* buffers);',
        'void alBufferData(unsigned int buffer, int format, const void* data, int size, int frequency);',
        'void alSourcei(unsigned int source, int parameter, int value);',
        'void alSourcef(unsigned int source, int parameter, float value);',
        'void alSource3f(unsigned int source, int parameter, float x, float y, float z);',
        'void alSourcePlay(unsigned int source);',
        'void alSourceStop(unsigned int source);',
        'void alGetSourcei(unsigned int source, int parameter, int* value);',
        'void alSourceQueueBuffers(unsigned int source, int count, const unsigned int* buffers);',
        'void alSourceUnqueueBuffers(unsigned int source, int count, unsigned int* buffers);',
        'void alSourcePause(unsigned int source);',
    }) do
        pcall(ffi.cdef, line) -- already declared by the OpenAL driver: fine
    end
end

local FORMAT_MONO16 = 0x1101
local FORMAT_STEREO16 = 0x1103
local CAPTURE_SAMPLES = 0x312
local AL = {
    POSITION = 0x1004,
    GAIN = 0x100A,
    SOURCE_STATE = 0x1010,
    PLAYING = 0x1012,
    REFERENCE_DISTANCE = 0x1020,
    ROLLOFF_FACTOR = 0x1021,
    MAX_DISTANCE = 0x1023,
    BUFFERS_QUEUED = 0x1015,
    BUFFERS_PROCESSED = 0x1016,
    SOURCE_RELATIVE = 0x202,
    SAMPLE_OFFSET = 0x1025,
    PAUSED = 0x1013,
}

local function library()
    if os.getenv('KATSA_AUDIO') == 'null' then
        return nil
    end
    local lib = Native.load('OpenAL')
    if lib then
        declare()
    end
    return lib
end

-- Names of the capture devices (microphones) OpenAL can see, and the default one.
function Audio.getCaptureDevices()
    local lib = library()
    if not lib then
        return {}, nil
    end
    local list = {}
    local pointer = lib.alcGetString(nil, 0x310) -- ALC_CAPTURE_DEVICE_SPECIFIER
    if pointer ~= nil then
        local offset = 0
        while pointer[offset] ~= 0 do
            local name = ffi.string(pointer + offset)
            list[#list + 1] = name
            offset = offset + #name + 1
        end
    end
    local default = lib.alcGetString(nil, 0x311)
    return list, default ~= nil and ffi.string(default) or nil
end

-- Capture ---------------------------------------------------------------------------------------
local Capture = {}
Capture.__index = Capture

function Audio.openCapture(sampleRate, deviceName)
    local lib = library()
    if not lib then
        return nil, 'OpenAL is not available'
    end
    sampleRate = sampleRate or 12000
    if #Audio.getCaptureDevices() == 0 then
        return nil, 'no microphone found'
    end
    local ok, device =
        pcall(lib.alcCaptureOpenDevice, deviceName, sampleRate, FORMAT_MONO16, sampleRate)
    if not ok or device == nil then
        return nil,
            'the microphone could not be opened (is it in use, or blocked in the system privacy settings?)'
    end
    return setmetatable({ lib = lib, device = device, rate = sampleRate, running = false }, Capture)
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

function Capture:isRunning()
    return self.running
end

-- Takes everything recorded since the last read: int16 cdata, sample count; nil when empty.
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

-- Queue playback --------------------------------------------------------------------------------
local Queue = {}
Queue.__index = Queue

local function swallow() end
local Silent = setmetatable({}, {
    __index = function()
        return swallow
    end,
})

-- `channels` is 1 (default, positional) or 2 (stereo, not positioned).
function Audio.newQueueSource(sampleRate, channels)
    State.ensureDriver()
    local lib = State.driver.name == 'openal' and library()
    if not lib then
        return Silent
    end
    local id = ffi.new('unsigned int[1]')
    lib.alGenSources(1, id)
    -- The Source-style fields below are applied by the driver (State.driver.update), so a queue
    -- source has the same properties, filter and effects as a loaded Source.
    local queue = setmetatable({
        lib = lib,
        id = id[0],
        rate = sampleRate or 12000,
        channels = channels == 2 and 2 or 1,
        free = {},
        sizes = {}, -- frames in each buffer, by buffer id
        played = 0, -- frames of buffers that finished playing
        _looping = false,
        _volume = 1,
        _pitch = 1,
        _position = { 0, 0, 0 },
        _velocity = { 0, 0, 0 },
        _direction = { 0, 0, 0 },
        _cone = { 6.2831855, 6.2831855, 0 },
        _relative = false,
        _rolloff = 1,
        _refDistance = 4,
        _maxDistance = 80,
        _airAbsorption = 0,
        _minVolume = 0,
        _maxVolume = 1,
        _effects = {},
    }, Queue)
    State.driver.adopt(queue, id[0])
    return queue
end

local function recycle(self)
    local processed = ffi.new('int[1]')
    self.lib.alGetSourcei(self.id, AL.BUFFERS_PROCESSED, processed)
    for _ = 1, processed[0] do
        local buffer = ffi.new('unsigned int[1]')
        self.lib.alSourceUnqueueBuffers(self.id, 1, buffer)
        self.played = self.played + (self.sizes[buffer[0]] or 0)
        self.free[#self.free + 1] = buffer[0]
    end
end

-- Appends int16 samples; starts (or restarts after an underrun) playback.
function Queue:queue(pcm, count)
    recycle(self)
    local buffer = table.remove(self.free)
    if not buffer then
        local id = ffi.new('unsigned int[1]')
        self.lib.alGenBuffers(1, id)
        buffer = id[0]
    end
    local format = self.channels == 2 and FORMAT_STEREO16 or FORMAT_MONO16
    self.sizes[buffer] = count
    self.lib.alBufferData(buffer, format, pcm, count * 2 * self.channels, self.rate)
    local ids = ffi.new('unsigned int[1]', buffer)
    self.lib.alSourceQueueBuffers(self.id, 1, ids)
    local state = ffi.new('int[1]')
    self.lib.alGetSourcei(self.id, AL.SOURCE_STATE, state)
    -- `running` (set by resume) keeps a manually started source alive: after an underrun OpenAL
    -- leaves it STOPPED and newly queued buffers stay silent until it is played again.
    if (self.autoplay ~= false or self.running) and state[0] ~= AL.PLAYING then
        self.lib.alSourcePlay(self.id)
    end
end

-- Seconds of audio that have actually played since the start (or the last clear): the master
-- clock of video playback.
function Queue:getPlayedSeconds()
    recycle(self)
    local offset = ffi.new('int[1]')
    self.lib.alGetSourcei(self.id, AL.SAMPLE_OFFSET, offset)
    return (self.played + offset[0]) / self.rate
end

function Queue:isPlaying()
    local state = ffi.new('int[1]')
    self.lib.alGetSourcei(self.id, AL.SOURCE_STATE, state)
    return state[0] == AL.PLAYING
end

function Queue:pause()
    self.running = false
    self.lib.alSourcePause(self.id)
end

-- Starts a source that was paused or whose first buffers are queued but not yet playing.
function Queue:resume()
    self.running = true
    self.lib.alSourcePlay(self.id)
end

-- Stops and drops everything queued (a seek); the played-time counter restarts at zero.
function Queue:clear()
    -- `epoch` counts clears, so a feeder can notice that someone else cleared its queue.
    self.epoch = (self.epoch or 0) + 1
    self.running = false
    self.lib.alSourceStop(self.id)
    recycle(self)
    self.played = 0
end

-- Samples' worth of audio still waiting to play (drives the jitter buffer).
function Queue:getQueued()
    recycle(self)
    local queued = ffi.new('int[1]')
    self.lib.alGetSourcei(self.id, AL.BUFFERS_QUEUED, queued)
    return queued[0]
end

local function refresh(self)
    State.driver.update(self)
end

function Queue:setPosition(x, y, z)
    self._position = { x, y, z or 0 }
    refresh(self)
end

function Queue:setVolume(volume)
    self._volume = volume
    refresh(self)
end

function Queue:setPitch(value)
    self._pitch = value
    refresh(self)
end

function Queue:setRelative(value)
    self._relative = not not value
    refresh(self)
end

function Queue:setRolloff(value)
    self._rolloff = value
    refresh(self)
end

function Queue:setAttenuationDistances(reference, maximum)
    self._refDistance, self._maxDistance = reference, maximum
    refresh(self)
end

-- A live queue does not loop: the feeder queues the data again. Asking for a loop is reported once
-- instead of being ignored silently.
local warnedLoop = false

function Queue:setLooping(looping)
    if looping and not warnedLoop then
        warnedLoop = true
        katsa.log.warn('A queue cannot loop: queue the data again from the feeder', 'Audio', false)
    end
end

function Queue:setFilter(settings)
    self._filter = settings
    refresh(self)
    return true
end

function Queue:setEffect(name, filter)
    if filter == false then
        self._effects[name] = nil
    else
        if not State.effects[name] then
            error(('Effect %s has not been defined.'):format(tostring(name)), 2)
        end
        self._effects[name] = filter or true
    end
    refresh(self)
    return true
end

function Queue:getChannelCount()
    return self.channels
end

-- Source-style play: starts (or resumes) the queue, keeping it alive across underruns.
function Queue:play()
    self:resume()
    return true
end

-- Source-style stop: halts playback and keeps nothing queued.
function Queue:stop()
    self:clear()
end

function Queue:release()
    if self.id then
        State.driver.forget(self)
        self.lib.alSourceStop(self.id)
        recycle(self)
        local buffers = ffi.new('unsigned int[?]', math.max(1, #self.free))
        for index, buffer in ipairs(self.free) do
            buffers[index - 1] = buffer
        end
        self.lib.alDeleteBuffers(#self.free, buffers)
        local ids = ffi.new('unsigned int[1]', self.id)
        self.lib.alDeleteSources(1, ids)
        self.id = nil
    end
end

Audio.Queue = Queue

return Audio
