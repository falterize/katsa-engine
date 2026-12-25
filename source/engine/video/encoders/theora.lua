-- Built-in Ogg Theora + Vorbis encoder (katsa_video, native/source/video/writer.c). Same interface
-- as an encoder plugin's modules; it needs no external library, so `.ogv` records on every
-- platform.
--
--   local encoder = Theora.open(path, settings)   -- or nil, message
--   encoder:frame(rgbaPointer, stride, flip)       -- one picture, shown for 1 / fps seconds
--   encoder:audio(pcmPointer, frames)              -- interleaved int16
--   encoder:close()                                -- true, or nil and a message
--
-- settings: width, height, fps (as fpsNumerator / fpsDenominator), quality (0..1), bitrate (bits per second, overrides quality),
-- keyframeInterval (frames), audio = { rate, channels, quality (0..1) } or nil for no sound.
local ffi = require('ffi')
local VideoLib = require('source.katsa.core.native.videoLib')

local Theora = { formats = { ogv = true, ogg = true } }
local Encoder = {}
Encoder.__index = Encoder

function Theora.open(path, settings)
    local lib, reason = VideoLib.get()
    if not lib then
        return nil, 'katsa_video is not available: ' .. tostring(reason)
    end
    local info = ffi.new('KatsaOgvWriterInfo')
    local audio = settings.audio
    info.width, info.height = settings.width, settings.height
    info.fps_numerator, info.fps_denominator = settings.fpsNumerator, settings.fpsDenominator
    info.quality = math.floor((settings.quality or 0.75) * 63 + 0.5)
    info.bitrate = settings.bitrate or 0
    info.keyframe_interval = settings.keyframeInterval or 0
    info.sample_rate = audio and audio.rate or 0
    info.channels = audio and audio.channels or 0
    -- Vorbis quality runs from -0.1 to 1.
    info.audio_quality = audio and (audio.quality or 0.4) * 1.1 - 0.1 or 0
    local problem = ffi.new('char[128]')
    local handle = lib.katsa_ogv_writer_open(path, info, problem, 128)
    if handle == nil then
        return nil, ffi.string(problem) .. ': ' .. path
    end
    return setmetatable({ lib = lib, handle = handle, path = path }, Encoder)
end

function Encoder:frame(rgba, stride, flip)
    if self.lib.katsa_ogv_writer_frame(self.handle, rgba, stride, flip and 1 or 0) == 0 then
        self.failed = true
    end
end

function Encoder:audio(pcm, frames)
    if self.lib.katsa_ogv_writer_audio(self.handle, pcm, frames) == 0 then
        self.failed = true
    end
end

function Encoder:close()
    if not self.handle then
        return true
    end
    local ok = self.lib.katsa_ogv_writer_close(self.handle) ~= 0 and not self.failed
    self.handle = nil
    if not ok then
        return nil, 'Could not write the video (is the disk full?): ' .. self.path
    end
    return true
end

return Theora
