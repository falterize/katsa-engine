-- Chooses the video decoder for a file. Ogg Theora/Vorbis (.ogv) plays on the built-in decoder
-- (decoders/theora.lua, no external library). Other formats need a decoder that a plugin
-- registered (the `ffmpeg` plugin: WebM, MKV, MP4 ...); the core never requires a plugin.
--
-- Main thread:
--   Decoder.register('ffmpeg', { module = 'source.plugins.ffmpeg.decoder', preload = { ... },
--                                locate = function() return config | nil, message end })
--   local plan, message = Decoder.plan(path)    -- before the decoder thread starts
-- Decoder thread:
--   local decoder, message = Decoder.open(path, { maxHeight = 720, plan = plan })
--
-- A decoder module has `open(path, options)` (options.library = what `locate` returned) and the
-- shared interface described in plugins/ffmpeg/decoder.lua. A plan is plain data, so it can cross
-- into the thread. This module runs inside the thread too, whose preloaded modules have no
-- calling file for relative requires: absolute names only.
local Theora = require('source.engine.video.decoders.theora')

local Decoder = {}

local registered, order = {}, {}

-- Registers (or replaces) a decoder. `entry.module` is the absolute module name,
-- `entry.preload` the absolute names of every module the decoder thread must have.
function Decoder.register(name, entry)
    assert(type(entry.module) == 'string' and type(entry.locate) == 'function', 'Invalid video decoder')
    if not registered[name] then
        order[#order + 1] = name
    end
    registered[name] = entry
end

function Decoder.registered(name)
    return registered[name] ~= nil
end

-- Module names the decoder thread needs, as a set.
function Decoder.modules()
    local modules = {
        ['source.engine.video.decoder'] = true,
        ['source.engine.video.decoders.theora'] = true,
    }
    for _, name in ipairs(order) do
        for _, module in ipairs(registered[name].preload or { registered[name].module }) do
            modules[module] = true
        end
    end
    return modules
end

-- What can play `path`: { engines = { { module, library } ... } } or nil plus the reason.
function Decoder.plan(path)
    local plan = { engines = {} }
    local reason
    for _, name in ipairs(order) do
        local entry = registered[name]
        local config, message = entry.locate()
        if config then
            plan.engines[#plan.engines + 1] = { module = entry.module, library = config }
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
        or 'Only Ogg Theora .ogv plays without a plugin: enable plugins = { ffmpeg = true } for WebM, MP4 and others'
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
