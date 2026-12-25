-- OpenAL driver: turns the state of sources, live queues and streaming sources into OpenAL
-- sources. Sound data is uploaded once per SoundData and shared by every Source that plays it.
--
-- The driver plays through one or two outputs (openal/output.lua): the sound card, and while a
-- recording runs a loopback output that renders the same mix into memory, driven by game time
-- (`openCapture`, `renderCapture`). Every operation goes to each output; clocks and states are
-- read from the sound card's output.
--
-- Voices come in three kinds, all with the Source-style fields of State.newVoiceFields:
--   createVoice(source)   a Source playing a SoundData (static buffer)
--   createQueue(owner)    a live queue the owner pushes samples into (`queue`)
--   createQueue + feed    a streaming Source: `feed` pulls decoded chunks from the owner
local ffi = require('ffi')
local Api = require('./api')
local Efx = require('./efx')
local Output = require('./output')
local Native = require('source.katsa.core.native.native')

local AL = Api.AL
local Driver = { name = 'openal', effectsSupported = false, maxSourceEffects = 0 }

local lib, main, capture
local outputs = {} -- main first, then the capture output while one is open
local defined = {} -- effect name -> settings, replayed on an output opened later
-- The last listener and global state, replayed likewise (OpenAL's defaults until set).
local DEFAULT_LISTENER = {
    position = { 0, 0, 0 },
    orientation = { 0, 0, -1, 0, 1, 0 },
    velocity = { 0, 0, 0 },
    volume = 1,
}
local listener, globals = DEFAULT_LISTENER, nil
local captureVolume = 1
local offset = ffi.new('float[1]')
local orientation = ffi.new('float[6]')

local function toDegrees(radians)
    return radians * 180 / math.pi
end

local function apply(out, owner, voice)
    local p, v, d = owner._position, owner._velocity, owner._direction
    local al = out.lib
    al.alSourcef(voice, AL.GAIN, owner._volume)
    al.alSourcef(voice, AL.PITCH, owner._pitch)
    -- A queued voice never loops in OpenAL: a streaming Source loops by decoding again.
    al.alSourcei(voice, AL.LOOPING, owner._looping and not out.queues[owner] and 1 or 0)
    al.alSource3f(voice, AL.POSITION, p[1], p[2], p[3])
    al.alSource3f(voice, AL.VELOCITY, v[1], v[2], v[3])
    al.alSource3f(voice, AL.DIRECTION, d[1], d[2], d[3])
    al.alSourcef(voice, AL.CONE_INNER_ANGLE, toDegrees(owner._cone[1]))
    al.alSourcef(voice, AL.CONE_OUTER_ANGLE, toDegrees(owner._cone[2]))
    al.alSourcef(voice, AL.CONE_OUTER_GAIN, owner._cone[3])
    al.alSourcei(voice, AL.SOURCE_RELATIVE, owner._relative and 1 or 0)
    al.alSourcef(voice, AL.ROLLOFF_FACTOR, owner._rolloff)
    al.alSourcef(voice, AL.REFERENCE_DISTANCE, owner._refDistance)
    al.alSourcef(voice, AL.MAX_DISTANCE, owner._maxDistance)
    al.alSourcef(voice, AL.MIN_GAIN, owner._minVolume)
    al.alSourcef(voice, AL.MAX_GAIN, owner._maxVolume)
    if out.efx then
        Efx.apply(out, owner, voice)
    end
end

local function applyListener(out)
    local o, al = listener.orientation, out.lib
    al.alListenerf(AL.GAIN, listener.volume * (out == capture and captureVolume or 1))
    al.alListener3f(AL.POSITION, unpack(listener.position))
    al.alListener3f(AL.VELOCITY, unpack(listener.velocity))
    for k = 1, 6 do
        orientation[k - 1] = o[k]
    end
    al.alListenerfv(AL.ORIENTATION, orientation)
end

local function applyGlobals(out)
    if globals then
        out.lib.alDistanceModel(Api.DISTANCE_MODELS[globals.distanceModel or 'inverseclamped'])
        out.lib.alDopplerFactor(globals.doppler or 1)
    end
end

-- Voices --------------------------------------------------------------------------------------

local function addStatic(out, source)
    local voice = out:addVoice(source)
    out.lib.alSourcei(voice, AL.BUFFER, out:buffer(source._data))
    apply(out, source, voice)
    return voice
end

local function addQueue(out, owner)
    local voice = out:addVoice(owner)
    out:addQueue(owner)
    apply(out, owner, voice)
end

function Driver.createVoice(source)
    for i = 1, #outputs do
        local out = outputs[i]
        out:select()
        addStatic(out, source)
    end
end

function Driver.createQueue(owner)
    for i = 1, #outputs do
        local out = outputs[i]
        out:select()
        addQueue(out, owner)
    end
end

function Driver.destroyVoice(owner)
    for i = 1, #outputs do
        local out = outputs[i]
        out:select()
        out:removeVoice(owner)
    end
end

function Driver.update(owner)
    for i = 1, #outputs do
        local out = outputs[i]
        local voice = out.voices[owner]
        if voice then
            out:select()
            apply(out, owner, voice)
        end
    end
end

-- Moves a Source playing a SoundData to `seconds`.
function Driver.seek(source, seconds)
    for i = 1, #outputs do
        local out = outputs[i]
        local voice = out.voices[source]
        if voice then
            out:select()
            out.lib.alSourcef(voice, AL.SEC_OFFSET, seconds)
        end
    end
end

-- Starts (or resumes) a voice. A Source playing a SoundData starts at its `_startOffset`.
function Driver.play(owner)
    for i = 1, #outputs do
        local out = outputs[i]
        local voice = out.voices[owner]
        if voice then
            out:select()
            if not out.queues[owner] then
                apply(out, owner, voice)
                out.lib.alSourcef(voice, AL.SEC_OFFSET, owner._startOffset or 0)
            end
            out.lib.alSourcePlay(voice)
        end
    end
end

function Driver.pause(owner)
    for i = 1, #outputs do
        local out = outputs[i]
        local voice = out.voices[owner]
        if voice then
            out:select()
            out.lib.alSourcePause(voice)
        end
    end
end

function Driver.stop(owner)
    for i = 1, #outputs do
        local out = outputs[i]
        local voice = out.voices[owner]
        if voice then
            out:select()
            out.lib.alSourceStop(voice)
        end
    end
end

-- True while the sound card's output plays the voice of `owner`.
function Driver.isPlaying(owner)
    main:select()
    return main:isPlaying(owner)
end

-- Queued voices -------------------------------------------------------------------------------

-- Appends int16 frames to the queue of `owner` on every output. `start` (re)starts an output
-- whose voice is not playing (a new queue, or one that ran dry).
function Driver.queue(owner, pcm, frames, channels, rate, start)
    for i = 1, #outputs do
        local out = outputs[i]
        out:select()
        out:enqueue(owner, pcm, frames, channels, rate)
        if start and not out:isPlaying(owner) then
            out.lib.alSourcePlay(out.voices[owner])
        end
    end
end

-- Stops the queue of `owner` and drops what it holds (a seek, a stop).
function Driver.clearQueue(owner)
    for i = 1, #outputs do
        local out = outputs[i]
        out:select()
        out:clearQueue(owner)
    end
end

-- Buffers of `owner` still waiting to play on the sound card's output.
function Driver.pending(owner)
    main:select()
    return main:pending(owner)
end

-- Frames of the queue of `owner` played on the sound card's output since it started or was
-- cleared.
function Driver.played(owner)
    main:select()
    return main:played(owner)
end

-- Keeps `ahead` buffers queued on every output for a streaming voice. `produce(owner, slot)`
-- returns pcm, frames, channels, rate (nil at the end); `slot` is a table kept per output for `owner`,
-- where the producer keeps its decoder, because each output plays at its own pace. With `start`
-- a voice that is not playing (just started, or ran dry) is started once it has data.
function Driver.feed(owner, ahead, produce, start)
    for i = 1, #outputs do
        local out = outputs[i]
        if out.voices[owner] then
            out:select()
            local slot = out.streams[owner]
            if not slot then
                slot = {}
                out.streams[owner] = slot
            end
            local pending = out:pending(owner)
            while pending < ahead do
                local pcm, frames, channels, rate = produce(owner, slot)
                if not pcm then
                    break
                end
                out:enqueue(owner, pcm, frames, channels, rate)
                pending = pending + 1
            end
            if start and pending > 0 and not out:isPlaying(owner) then
                out.lib.alSourcePlay(out.voices[owner])
            end
        end
    end
end

-- Listener, globals, effects --------------------------------------------------------------------

function Driver.updateListener(state)
    listener = state
    for i = 1, #outputs do
        outputs[i]:select()
        applyListener(outputs[i])
    end
end

-- Distance model and Doppler factor are global in OpenAL.
function Driver.updateGlobal(state)
    globals = state
    for i = 1, #outputs do
        outputs[i]:select()
        applyGlobals(outputs[i])
    end
end

local function refreshUsers(out, name)
    for owner, voice in pairs(out.voices) do
        if owner._effects[name] then
            apply(out, owner, voice)
        end
    end
end

-- Defines (or updates) the named effect: `settings.type` picks the kind, `volume` is the wet gain.
function Driver.defineEffect(name, settings)
    if not Driver.effectsSupported or not Efx.known(settings) then
        return
    end
    defined[name] = settings
    for i = 1, #outputs do
        local out = outputs[i]
        if out.efx then
            out:select()
            Efx.define(out, name, settings)
            refreshUsers(out, name)
        end
    end
end

function Driver.removeEffect(name)
    defined[name] = nil
    for i = 1, #outputs do
        local out = outputs[i]
        if out.efx then
            out:select()
            Efx.remove(out, name)
        end
    end
end

-- Capture ---------------------------------------------------------------------------------------

-- Opens the loopback output a recording reads (`rate` Hz, `channels` 1 or 2, `volume` scales the
-- recorded mix) and gives it every voice, effect and listener setting of the sound card's
-- output; sounds that are playing continue from where they are. Returns true or nil plus why.
function Driver.openCapture(rate, channels, volume)
    assert(not capture, 'A capture is already open')
    local out, problem = Output.openLoopback(lib, rate, channels)
    if not out then
        return nil, problem
    end
    capture, captureVolume = out, volume or 1
    outputs[2] = out
    out:select()
    applyListener(out)
    applyGlobals(out)
    if out.efx then
        for name, settings in pairs(defined) do
            Efx.define(out, name, settings)
        end
    end
    for owner in pairs(main.voices) do
        if main.queues[owner] then
            out:select()
            addQueue(out, owner) -- filled by the next queue or feed
        else
            main:select()
            local playing = main:isPlaying(owner)
            main.lib.alGetSourcef(main.voices[owner], AL.SEC_OFFSET, offset)
            out:select()
            local voice = addStatic(out, owner)
            out.lib.alSourcef(voice, AL.SEC_OFFSET, offset[0])
            if playing then
                out.lib.alSourcePlay(voice)
            end
        end
    end
    main:select()
    return true
end

-- Renders the next `frames` frames of the recorded mix into `buffer` (int16, interleaved).
function Driver.renderCapture(buffer, frames)
    capture.render(capture.device, buffer, frames)
end

-- Changes the recorded mix's volume while capturing.
function Driver.setCaptureVolume(volume)
    captureVolume = volume
    if capture then
        capture:select()
        applyListener(capture)
        main:select()
    end
end

function Driver.closeCapture()
    if capture then
        capture:close()
        capture, outputs[2] = nil, nil
        main:select()
    end
end

-- Opening and closing ---------------------------------------------------------------------------

-- Opens the default output device (or `deviceName`). Returns the driver, or nil plus the reason.
function Driver.open(deviceName)
    local loaded, problem = Native.load('OpenAL')
    if not loaded then
        return nil, problem
    end
    lib = loaded
    local out, reason = Output.open(lib, deviceName)
    if not out then
        return nil, reason
    end
    main = out
    outputs[1] = out
    out:select()
    Driver.effectsSupported = out.efx ~= nil and out.sends > 0
    Driver.maxSourceEffects = Driver.effectsSupported and out.sends or 0
    return Driver
end

function Driver.close()
    Driver.closeCapture()
    if main then
        main:close()
        main, outputs[1] = nil, nil
    end
    defined, listener, globals = {}, DEFAULT_LISTENER, nil
end

return Driver
