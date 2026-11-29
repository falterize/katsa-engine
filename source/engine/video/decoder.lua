-- Chooses the video decoder for a file. Ogg Theora/Vorbis (.ogv) plays on the built-in decoder
-- (decoders/theora.lua, no external library); everything else (WebM, MP4, ...) goes through
-- FFmpeg (decoders/ffmpeg.lua) when its libraries are installed.
--
--   local decoder, message = Decoder.open(path, { maxHeight = 720 })
--
-- Both decoders share one interface, described in decoders/ffmpeg.lua.
-- Absolute names: this module runs inside the decoder thread, whose preloaded modules have no
-- calling file for relative requires.
local Theora = require('source.engine.video.decoders.theora')
local Ffmpeg = require('source.engine.video.decoders.ffmpeg')

local Decoder = {}

function Decoder.open(path, options)
    if Theora.accepts(path) then
        local decoder = Theora.open(path, options)
        if decoder then
            return decoder
        end
    end
    local decoder, message = Ffmpeg.open(path, options)
    if not decoder and message and message:find('libraries are not available', 1, true) then
        message = message .. ' (without FFmpeg only Ogg Theora .ogv files play)'
    end
    return decoder, message
end

return Decoder
