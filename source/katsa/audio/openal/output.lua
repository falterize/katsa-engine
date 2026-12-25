-- One OpenAL output: a device, its context and the objects that belong to them. The driver
-- (openal/init.lua) has the sound card's output and, while a recording runs, a loopback output
-- that renders the same mix into memory (ALC_SOFT_loopback). OpenAL sources, buffers, effect
-- slots and filters are objects of one context, so each output keeps its own maps, keyed by the
-- object that owns them (a Source, a live queue, a SoundData).
--
-- Exactly one context is current at a time; `Output.select` switches it. A finalizer may run in
-- the middle of driver work on another output, so it selects its own output and puts the
-- previous one back (`within`).
local ffi = require('ffi')
local Api = require('./api')
local Efx = require('./efx')

local AL = Api.AL
local Output = {}
Output.__index = Output

local current -- the output whose context is current
local id = ffi.new('unsigned int[1]')
local value = ffi.new('int[1]')

local function weak()
    return setmetatable({}, { __mode = 'k' })
end

function Output:select()
    if current ~= self then
        self.lib.alcMakeContextCurrent(self.context)
        current = self
    end
end

-- Runs `fn(...)` with this output current and makes the previous output current again.
local function within(self, fn, ...)
    local previous = current
    if self.context then
        self:select()
        fn(...)
    end
    if previous and previous ~= current and previous.context then
        previous:select()
    end
end

local function deleteSource(lib, voice)
    lib.alSourceStop(voice)
    lib.alSourcei(voice, AL.BUFFER, 0)
    id[0] = voice
    lib.alDeleteSources(1, id)
end

-- The finalizer's work: the source of a collected owner and its filter (`ids` holds both).
local function deleteCollected(self, ids)
    if ids.filter then
        id[0] = ids.filter
        self.efx.deleteFilters(1, id)
    end
    deleteSource(self.lib, ids.voice)
end

-- Creates the context of `device` with `attributes` (a Lua list, may be empty) and fills the
-- output. Returns the output or nil plus the reason.
local function create(lib, device, attributes)
    local efxPresent = lib.alcIsExtensionPresent(device, 'ALC_EXT_EFX') ~= 0
    if efxPresent then
        attributes[#attributes + 1] = Efx.MAX_SENDS
        attributes[#attributes + 1] = 4
    end
    attributes[#attributes + 1] = 0
    local context = lib.alcCreateContext(device, ffi.new('int[?]', #attributes, attributes))
    if context == nil then
        lib.alcCloseDevice(device)
        return nil, 'cannot create an OpenAL context'
    end
    local self = setmetatable({
        lib = lib,
        device = device,
        context = context,
        sends = 0,
        voices = weak(), -- owner -> OpenAL source id
        guards = weak(), -- owner -> { ids = { voice, filter }, guard } (collected unreleased)
        buffers = weak(), -- SoundData -> { id, guard }
        slots = {}, -- effect name -> { effect, slot }
        filters = weak(), -- owner -> dry-path filter id
        queues = weak(), -- owner -> { free, sizes, played } of a queued voice
        streams = weak(), -- owner -> the decoder slot of a streaming voice (see Driver.feed)
    }, Output)
    local previous = current
    self:select()
    if efxPresent then
        self.efx = Efx.load(lib)
        lib.alcGetIntegerv(device, Efx.MAX_SENDS, 1, value)
        self.sends = self.efx and math.min(4, value[0]) or 0
    end
    if previous then
        previous:select()
    end
    return self
end

-- The sound card's output (`name` nil for the default device).
function Output.open(lib, name)
    local device = lib.alcOpenDevice(name)
    if device == nil then
        return nil, 'no audio output device'
    end
    return create(lib, device, {})
end

-- A loopback output rendering int16 frames with `channels` (1 or 2) at `rate` Hz, or nil plus
-- the reason (OpenAL Soft has ALC_SOFT_loopback; other implementations may not).
function Output.openLoopback(lib, rate, channels)
    local L = Api.LOOPBACK
    local openDevice = Api.proc(lib, 'alcLoopbackOpenDeviceSOFT', 'KLoopbackOpen', ffi.NULL)
    if not openDevice then
        return nil, 'this OpenAL cannot render into memory (no ALC_SOFT_loopback)'
    end
    local device = openDevice(nil)
    if device == nil then
        return nil, 'cannot open an OpenAL loopback device'
    end
    local supported =
        Api.proc(lib, 'alcIsRenderFormatSupportedSOFT', 'KRenderFormatSupported', device)
    local render = Api.proc(lib, 'alcRenderSamplesSOFT', 'KRenderSamples', device)
    local layout = channels == 1 and L.MONO or L.STEREO
    if not (supported and render) or supported(device, rate, layout, L.SHORT) == 0 then
        lib.alcCloseDevice(device)
        return nil, 'the OpenAL loopback device cannot render ' .. rate .. ' Hz int16'
    end
    local self, problem = create(lib, device, {
        L.FREQUENCY,
        rate,
        L.FORMAT_CHANNELS,
        layout,
        L.FORMAT_TYPE,
        L.SHORT,
    })
    if self then
        self.render = render
    end
    return self, problem
end

-- The shared AL buffer of `data` (a SoundData) in this output, deleted when the data is
-- collected.
function Output:buffer(data)
    local holder = self.buffers[data]
    if holder then
        return holder.id
    end
    local lib = self.lib
    lib.alGenBuffers(1, id)
    holder = { id = id[0] }
    lib.alBufferData(
        holder.id,
        Api.format(data:getChannelCount()),
        data:getFFIPointer(),
        data:getSize(),
        data:getSampleRate()
    )
    local buffer = holder.id
    holder.guard = ffi.gc(ffi.new('char[1]'), function()
        within(self, function()
            id[0] = buffer
            lib.alDeleteBuffers(1, id)
        end)
    end)
    self.buffers[data] = holder
    return holder.id
end

-- Creates the OpenAL source of `owner`. The finalizer frees it (and its filter) when the owner
-- is collected without being released; it holds only ids, never the owner.
function Output:addVoice(owner)
    self.lib.alGenSources(1, id)
    local ids = { voice = id[0] }
    self.voices[owner] = ids.voice
    self.guards[owner] = {
        ids = ids,
        guard = ffi.gc(ffi.new('char[1]'), function()
            within(self, deleteCollected, self, ids)
        end),
    }
    return ids.voice
end

-- Records the filter of `owner` for its finalizer (nil when the filter is deleted).
function Output:noteFilter(owner, filter)
    local entry = self.guards[owner]
    if entry then
        entry.ids.filter = filter
    end
end

-- Deletes the source of `owner` with its queued buffers and filter.
function Output:removeVoice(owner)
    local voice = self.voices[owner]
    if not voice then
        return
    end
    local lib = self.lib
    local entry = self.guards[owner]
    if entry then
        ffi.gc(entry.guard, nil)
        self.guards[owner] = nil
    end
    deleteSource(lib, voice)
    local queue = self.queues[owner]
    if queue then
        self:recycle(owner)
        for _, buffer in ipairs(queue.free) do
            id[0] = buffer
            lib.alDeleteBuffers(1, id)
        end
        self.queues[owner] = nil
    end
    if self.efx then
        Efx.dropFilter(self, owner)
    end
    self.voices[owner], self.streams[owner] = nil, nil
end

-- Queued voices ---------------------------------------------------------------------------------

-- Makes the source of `owner` a queued one (no static buffer).
function Output:addQueue(owner)
    self.queues[owner] = { free = {}, sizes = {}, played = 0 }
end

-- Takes back the buffers that finished playing and counts their frames as played.
function Output:recycle(owner)
    local queue, voice = self.queues[owner], self.voices[owner]
    local lib = self.lib
    lib.alGetSourcei(voice, AL.BUFFERS_PROCESSED, value)
    for _ = 1, value[0] do
        lib.alSourceUnqueueBuffers(voice, 1, id)
        queue.played = queue.played + (queue.sizes[id[0]] or 0)
        queue.free[#queue.free + 1] = id[0]
    end
end

-- Appends `frames` int16 frames at `pcm` (`channels` 1 or 2, `rate` Hz) to the queue of `owner`.
function Output:enqueue(owner, pcm, frames, channels, rate)
    self:recycle(owner)
    local queue, lib = self.queues[owner], self.lib
    local buffer = table.remove(queue.free)
    if not buffer then
        lib.alGenBuffers(1, id)
        buffer = id[0]
    end
    queue.sizes[buffer] = frames
    lib.alBufferData(buffer, Api.format(channels), pcm, frames * 2 * channels, rate)
    id[0] = buffer
    lib.alSourceQueueBuffers(self.voices[owner], 1, id)
end

-- Stops the queue of `owner` and drops what it holds; the played counter restarts at zero.
function Output:clearQueue(owner)
    self.lib.alSourceStop(self.voices[owner])
    self:recycle(owner)
    self.queues[owner].played = 0
end

-- Buffers of `owner` that are queued and not yet played.
function Output:pending(owner)
    self:recycle(owner)
    self.lib.alGetSourcei(self.voices[owner], AL.BUFFERS_QUEUED, value)
    return value[0]
end

-- Frames of the queue of `owner` played since it started or was cleared.
function Output:played(owner)
    self:recycle(owner)
    self.lib.alGetSourcei(self.voices[owner], AL.SAMPLE_OFFSET, value)
    return self.queues[owner].played + value[0]
end

-- True while the source of `owner` plays.
function Output:isPlaying(owner)
    local voice = self.voices[owner]
    if not voice then
        return false
    end
    self.lib.alGetSourcei(voice, AL.SOURCE_STATE, value)
    return value[0] == AL.PLAYING
end

-- Deletes everything of this output and closes its device.
function Output:close()
    if not self.context then
        return
    end
    local previous = current
    self:select()
    for owner in pairs(self.voices) do
        self:removeVoice(owner)
    end
    for name in pairs(self.slots) do
        Efx.remove(self, name)
    end
    for _, holder in pairs(self.buffers) do
        ffi.gc(holder.guard, nil)
        id[0] = holder.id
        self.lib.alDeleteBuffers(1, id)
    end
    self.lib.alcMakeContextCurrent(nil)
    current = nil
    self.lib.alcDestroyContext(self.context)
    self.lib.alcCloseDevice(self.device)
    self.context, self.device = nil, nil
    if previous and previous ~= self and previous.context then
        previous:select()
    end
end

return Output
