-- ImageLoader: decodes image files (PNG, JPEG, ...) on worker threads.
--
--   local loader = ImageLoader.new()          -- one worker per spare core, at most 4
--   loader:load('assets/hero.png', function(ok, image) ... end)   -- image: an ImageData
--   loader:update()                           -- every frame; callbacks run here, on the main thread
--
-- Reading the file stays on the calling thread (so archives and the save folder work); the
-- decoding, which is the slow part, runs on a worker and hands the pixels back through shared
-- memory. The callback receives an ordinary `katsa.image` ImageData (one memory copy).
local ffi = require('ffi')
local DecodeLoader = require('source.engine.core.resources.decodeLoader')

local SCRIPT = [[
local ffi = require('ffi')
local nativeLib = require('source.katsa.core.native.nativeLib')
local SharedArray = require('source.katsa.thread.sharedArray')
Actor.on('decode', function(bytes)
    local pixels, width, height = nativeLib.decodeImage(bytes)
    if not pixels then
        error('Could not decode image: ' .. tostring(width))
    end
    local size = width * height * 4
    local shared = SharedArray.new('uint8_t', size)
    ffi.copy(shared.data, pixels, size)
    return { handle = shared:giveAway(), width = width, height = height }
end)
]]

return DecodeLoader.class({
    name = 'images',
    maxWorkers = 4,
    script = SCRIPT,
    size = function(result)
        return result.width * result.height * 4
    end,
    build = function(result, shared)
        return katsa.image.newImageData(
            result.width,
            result.height,
            'rgba8',
            ffi.string(shared.data, shared.count)
        )
    end,
})
