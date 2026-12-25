-- Starts a video worker thread (decoding for the player, encoding for the recorder). Worker
-- scripts and the modules they need are read as source and preloaded into the thread, because a
-- thread has no access to the game's file system mounts.
local VideoThread = {}

local function readSource(path)
    local data = katsa.filesystem.read(path)
    if not data then
        local file = io.open(path, 'rb')
        if file then
            data = file:read('*a')
            file:close()
        end
    end
    return data
end

-- `script` is the worker's path, `modules` a set of module names to preload.
function VideoThread.spawn(name, script, modules)
    local sources = {}
    for module in pairs(modules) do
        sources[module] = readSource((module:gsub('%.', '/')) .. '.lua')
    end
    return katsa.thread.spawn({
        name = name,
        script = assert(readSource(script), 'Worker script missing: ' .. script),
        scriptName = name .. ' worker',
        modules = sources,
    })
end

return VideoThread
