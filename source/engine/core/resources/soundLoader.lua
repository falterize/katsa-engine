-- SoundLoader: decodes sound files (Ogg Vorbis and WAV) on worker threads.
--
--   local loader = SoundLoader.new()
--   loader:load('assets/audio/theme.ogg', function(ok, soundData) ... end)
--   loader:update()                                   -- every frame; callbacks run here
--
-- A long Ogg or a large WAV (decoded sample by sample in Lua) can take long enough to hitch a
-- frame; here the decoding runs on a worker and the samples come back through shared memory as an
-- ordinary `katsa.sound` SoundData (one memory copy). Reading the file stays on the calling thread.
local ffi = require('ffi')
local DecodeLoader = require('source.engine.core.resources.decodeLoader')

local SCRIPT = [[
local ffi = require('ffi')
local Sound = require('source.katsa.sound')
local SharedArray = require('source.katsa.thread.sharedArray')
Actor.on('decode', function(bytes)
    local sound = Sound.newSoundData(bytes)
    local size = sound:getSampleCount() * sound:getChannelCount() * 2
    local shared = SharedArray.new('uint8_t', size)
    ffi.copy(shared.data, sound:getFFIPointer(), size)
    return {
        handle = shared:giveAway(),
        size = size,
        frames = sound:getSampleCount(),
        rate = sound:getSampleRate(),
        bits = sound:getBitDepth(),
        channels = sound:getChannelCount(),
    }
end)
]]

return DecodeLoader.class({
    name = 'sounds',
    maxWorkers = 2,
    script = SCRIPT,
    size = function(result)
        return result.size
    end,
    build = function(result, shared)
        local sound =
            katsa.sound.newSoundData(result.frames, result.rate, result.bits, result.channels)
        ffi.copy(sound:getFFIPointer(), shared.data, result.size)
        return sound
    end,
})
