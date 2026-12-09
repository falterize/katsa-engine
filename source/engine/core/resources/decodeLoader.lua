-- The part ImageLoader and SoundLoader share: read a file (or take the bytes), decode it on a
-- worker pool, and turn the pixels or samples that come back through shared memory into the
-- ordinary katsa object. A loader only says what its worker runs and how to build the result.
--
--   return DecodeLoader.class({
--       name = 'images', maxWorkers = 4, script = SCRIPT,
--       size = function(result) return byteCount end,       -- of the shared block the worker made
--       build = function(result, shared) return object end, -- copy out of `shared`
--   })
local Pool = require('source.engine.core.resources.pool')
local SharedArray = require('source.katsa.thread.sharedArray')

local DecodeLoader = {}

function DecodeLoader.class(definition)
    local Loader = {}
    Loader.__index = Loader

    function Loader.new(size)
        local workers = size or math.min(definition.maxWorkers, Pool.defaultSize())
        return setmetatable({
            pool = Pool.new({ script = definition.script, size = workers, name = definition.name }),
        }, Loader)
    end

    -- `source` is a file path or the encoded bytes. callback(ok, objectOrError).
    function Loader:load(source, callback)
        local bytes = source
        if #source < 1024 and not source:find('\0', 1, true) then
            local message
            bytes, message = katsa.filesystem.read(source)
            if not bytes then
                callback(false, message)
                return
            end
        end
        self.pool:request('decode', bytes, function(ok, result)
            if not ok then
                callback(false, result)
                return
            end
            local shared = SharedArray.adopt(result.handle, 'uint8_t', definition.size(result))
            local object = definition.build(result, shared)
            shared:release()
            callback(true, object)
        end)
    end

    function Loader:update(limit)
        return self.pool:update(limit)
    end

    function Loader:getPending()
        return self.pool:getPending()
    end

    function Loader:destroy(joinMs)
        self.pool:destroy(joinMs)
    end

    return Loader
end

return DecodeLoader
