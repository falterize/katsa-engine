-- Chooses the video encoder for a file name, by its extension. Ogg Theora/Vorbis (.ogv, .ogg)
-- records with the built-in encoder (encoders/theora.lua). Other formats need an encoder that a
-- plugin added as an extension (the ffmpeg plugin: .webm, .mp4, .mkv); the core never requires a
-- plugin.
--
-- Main thread:
--   local plan, message = Encoder.plan(path)     -- before the encoder thread starts
-- Encoder thread:
--   local encoder, message = Encoder.open(path, settings, plan)
--
-- Encoders are entries of the `videoEncoder` extension point (plugins/extensions.lua):
-- { module = '<encoder module>', library = '<module with locate()>', preload = { modules },
--   formats = { 'webm', ... } }. An encoder module has `open(path, settings)` (settings.library =
-- what `locate` returned) and the interface of encoders/theora.lua. This module runs inside the
-- thread too: absolute requires only.
local Theora = require('source.engine.video.encoders.theora')
local Extensions = require('source.engine.plugins.extensions')

local Encoder = {}

local KIND = 'videoEncoder'

local function extension(path)
    return (path:match('%.([%w]+)$') or ''):lower()
end

-- Module names the encoder thread needs, as a set.
function Encoder.modules()
    local modules = {
        ['source.engine.video.encoder'] = true,
        ['source.engine.video.encoders.theora'] = true,
        ['source.engine.plugins.extensions'] = true,
        ['source.katsa.core.native.videoLib'] = true,
    }
    for _, entry in ipairs(Extensions.list(KIND)) do
        for _, module in ipairs(entry.spec.preload or { entry.spec.module }) do
            modules[module] = true
        end
    end
    return modules
end

local function supports(entry, format)
    for _, name in ipairs(entry.spec.formats or {}) do
        if name == format then
            return true
        end
    end
    return false
end

-- What records `path`: { module, library } (plain data for the thread) or nil plus the reason.
function Encoder.plan(path)
    local format = extension(path)
    if Theora.formats[format] then
        return { module = 'source.engine.video.encoders.theora' }
    end
    local reason
    for _, entry in ipairs(Extensions.list(KIND)) do
        if supports(entry, format) then
            local config, message = require(entry.spec.library).locate()
            if config then
                return { module = entry.spec.module, library = config }
            end
            reason = reason or message
        end
    end
    return nil,
        ('Cannot record .%s: %s'):format(
            format,
            reason or 'only Ogg Theora .ogv records without a video encoder plugin'
        )
end

-- A frame rate as a fraction (30 -> 30/1, 29.97 -> 2997/100), as encoders store it.
local function fraction(fps)
    local denominator = 1
    while fps * denominator % 1 ~= 0 and denominator < 1000 do
        denominator = denominator * 10
    end
    return math.floor(fps * denominator + 0.5), denominator
end

function Encoder.open(path, settings, plan)
    settings.library = plan.library
    settings.fpsNumerator, settings.fpsDenominator = fraction(settings.fps)
    return require(plan.module).open(path, settings)
end

return Encoder
