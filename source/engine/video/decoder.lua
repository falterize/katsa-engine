-- Chooses the video decoder for a file. Ogg Theora/Vorbis (.ogv) plays on the built-in decoder
-- (decoders/theora.lua, no external library). Other formats need a decoder that a plugin
-- added as an extension (a plugin with WebM, MKV, MP4 ... support); the core never requires a plugin.
--
-- Main thread:
--   local plan, message = Decoder.plan(path)    -- before the decoder thread starts
-- Decoder thread:
--   local decoder, message = Decoder.open(path, { maxHeight = 720, plan = plan })
--
-- Decoders are entries of the `videoDecoder` extension point (plugins/extensions.lua):
-- { module = '<decoder module>', library = '<module with locate()>', preload = { modules } }.
-- `locate()` returns what the decoder needs to find its binaries, or nil and a reason.
-- A decoder module has `open(path, options)` (options.library = what `locate` returned) and the
-- shared interface of decoders/theora.lua. `readFrame(target, sink)` may write up to
-- Decoder.PADDING bytes past the width * height * 4 of a picture (FFmpeg's scaler finishes a row
-- with whole SIMD blocks), so every frame buffer has that much room after it. A plan is plain
-- data, so it can cross
-- into the thread. This module runs inside the thread too, whose preloaded modules have no
-- calling file for relative requires: absolute names only.
local Theora = require('source.engine.video.decoders.theora')
local Extensions = require('source.engine.plugins.extensions')

local Decoder = {}

local KIND = 'videoDecoder'

-- Room after each frame buffer for writes past the picture (see the top of this file).
Decoder.PADDING = 64

-- Module names the decoder thread needs, as a set.
function Decoder.modules()
    local modules = {
        ['source.engine.video.decoder'] = true,
        ['source.engine.video.decoders.theora'] = true,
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

-- What can play `path`: { engines = { { module, library } ... } } or nil plus the reason.
function Decoder.plan(path)
    local plan = { engines = {} }
    local reason
    for _, entry in ipairs(Extensions.list(KIND)) do
        local config, message = require(entry.spec.library).locate()
        if config then
            plan.engines[#plan.engines + 1] = { module = entry.spec.module, library = config }
        else
            reason = reason or message
        end
    end
    if Theora.accepts(path) or #plan.engines > 0 then
        return plan
    end
    return nil,
        reason
                and ('No decoder for this video format: ' .. reason .. ' (only Ogg Theora .ogv plays without it)')
            or 'Only Ogg Theora .ogv plays without a video decoder plugin (see docs/manual/user-interface/11-video.md)'
end

function Decoder.open(path, options)
    local plan = options.plan
    if Theora.accepts(path) then
        local decoder = Theora.open(path, options)
        if decoder then
            return decoder
        end
    end
    local message
    for _, engine in ipairs(plan and plan.engines or {}) do
        local decoder, failure = require(engine.module).open(path, {
            maxHeight = options.maxHeight,
            library = engine.library,
        })
        if decoder then
            return decoder
        end
        message = message or failure
    end
    return nil, message or ('No decoder opened ' .. tostring(path))
end

return Decoder
