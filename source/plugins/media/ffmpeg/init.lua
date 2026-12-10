-- FFmpeg video decoder for VideoFrame. Enable it with `plugins = { ffmpeg = true }` in conf.lua;
-- activation registers the decoder (see plugin.lua). The binaries are not part of the core:
-- `native/<os>-<arch>/` of this plugin (Windows: ffmpeg_merged.dll) or the system's FFmpeg.
local Library = require('./binding.library')

local Ffmpeg = {}

-- True when FFmpeg can be loaded on this machine.
function Ffmpeg.available()
    return Library.locate() ~= nil
end

-- Why it cannot (nil when it can).
function Ffmpeg.reason()
    local _, reason = Library.locate()
    return reason
end

return Ffmpeg
