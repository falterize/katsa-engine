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
local VideoLib = require('source.katsa.core.videoLib')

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
    end
    return self
end

-- Hands the sound decoded so far to `sink(time, pcmString, frames)`.
local function drainAudio(self, sink)
    local lib, bytes = self.lib, self.channels * 2
    while true do
        local frames = lib.katsa_ogv_audio(self.handle, self.pcm, AUDIO_CHUNK, self.time)
        if frames <= 0 then
            return
        end
        if sink then
            sink(self.time[0], ffi.string(self.pcm, frames * bytes), frames)
        end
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
    if time > 0 then
        lib.katsa_ogv_skip_to(self.handle, time)
    end
end

function Decoder:close()
    if self.handle then
        ffi.gc(self.handle, nil)
        self.lib.katsa_ogv_close(self.handle)
        self.handle = nil
    end
end

return Theora
