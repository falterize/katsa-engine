-- Built-in Ogg Theora + Vorbis decoder (katsa_video, native/source/video/video.c). Same interface
-- as a decoder plugin's modules, but it needs no external library, so `.ogv` plays on every platform.
--
--   local decoder = Theora.open(path)            -- or nil, message
--   decoder:readFrame(rgbaPointer, sink)         -- time of the frame, nil at the end
--   decoder:seek(seconds)                        -- rewinds, then skips to the first frame >= seconds
--   decoder:close()
--
-- `options.maxHeight` is ignored: pictures are always decoded at their own size.
local ffi = require('ffi')
local VideoLib = require('source.katsa.core.native.videoLib')

local Theora = {}
local Decoder = {}
Decoder.__index = Decoder

local AUDIO_CHUNK = 8192 -- sound frames taken from the decoder at a time

-- True for files that start like an Ogg container (the only thing this decoder reads).
function Theora.accepts(path)
    local file = io.open(path, 'rb')
    if not file then
        return false
    end
    local head = file:read(4)
    file:close()
    return head == 'OggS'
end

function Theora.open(path)
    local lib, reason = VideoLib.get()
    if not lib then
        return nil, 'katsa_video is not available: ' .. tostring(reason)
    end
    local info = ffi.new('KatsaOgvInfo[1]')
    local handle = lib.katsa_ogv_open(path, info)
    if handle == nil then
        return nil, 'No Ogg Theora video in ' .. path
    end
    local data = info[0]
    local self = setmetatable({
        lib = lib,
        handle = ffi.gc(handle, lib.katsa_ogv_close),
        width = data.width,
        height = data.height,
        fps = data.fps,
        duration = data.duration,
        hasAudio = data.has_audio ~= 0,
        sampleRate = data.sample_rate,
        channels = data.channels,
        time = ffi.new('double[1]'),
    }, Decoder)
    if self.hasAudio then
        self.pcm = ffi.new('int16_t[?]', AUDIO_CHUNK * self.channels)
        -- The sound has its own handle on the file: in the Ogg the audio pages trail the pictures
        -- by about a second, so reading it with the pictures would starve the audio queue.
        local audio = lib.katsa_ogv_open(path, ffi.new('KatsaOgvInfo[1]'))
        if audio ~= nil then
            self.audioHandle = ffi.gc(audio, lib.katsa_ogv_close)
            lib.katsa_ogv_set_sound(self.handle, 0)
            self.audioSkip = 0
            self.audioEnd = 0
        end
    end
    return self
end

-- Hands the sound decoded so far to `sink(time, pcmString, frames)`.
local function drainAudio(self, sink)
    local lib, bytes = self.lib, self.channels * 2
    local handle = self.audioHandle or self.handle
    while true do
        local frames = lib.katsa_ogv_audio(handle, self.pcm, AUDIO_CHUNK, self.time)
        if frames <= 0 then
            return
        end
        local first, time = 0, self.time[0]
        if self.audioSkip and self.audioSkip > time then
            -- After a seek: drop the sound before the target time.
            first = math.min(frames, math.floor((self.audioSkip - time) * self.sampleRate))
        end
        if sink and first < frames then
            local from = first * bytes
            sink(
                time + first / self.sampleRate,
                ffi.string(self.pcm, frames * bytes):sub(from + 1),
                frames - first
            )
        end
        self.audioEnd = time + frames / self.sampleRate
    end
end

-- Keeps the sound decoded up to `time` seconds (the player asks for a little more than the picture
-- it has just read), independently of the pictures. Does nothing without a separate sound handle.
function Decoder:feedAudio(sink, time)
    local handle = self.audioHandle
    if not handle then
        return
    end
    local lib = self.lib
    while self.audioEnd < time do
        if lib.katsa_ogv_pump_audio(handle, AUDIO_CHUNK) <= 0 then
            return
        end
        drainAudio(self, sink)
    end
end

function Decoder:readFrame(target, sink)
    if self.lib.katsa_ogv_next(self.handle, target, self.time) == 0 then
        if self.hasAudio then
            drainAudio(self, sink)
        end
        return nil
    end
    local time = self.time[0]
    if self.hasAudio then
        drainAudio(self, sink)
    end
    return time
end

function Decoder:seek(time)
    local lib = self.lib
    lib.katsa_ogv_rewind(self.handle)
    if self.audioHandle then
        lib.katsa_ogv_rewind(self.audioHandle)
        self.audioSkip, self.audioEnd = time, 0
    end
    if time > 0 then
        lib.katsa_ogv_skip_to(self.handle, time)
    end
end

function Decoder:close()
    if self.handle then
        ffi.gc(self.handle, nil)
        self.lib.katsa_ogv_close(self.handle)
        self.handle = nil
        if self.audioHandle then
            ffi.gc(self.audioHandle, nil)
            self.lib.katsa_ogv_close(self.audioHandle)
            self.audioHandle = nil
        end
    end
end

return Theora
