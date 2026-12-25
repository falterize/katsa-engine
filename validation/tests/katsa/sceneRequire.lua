-- Loads pure-Lua scene modules outside a scene package, resolving `scene.` requires and the
-- scene's className globals the way Package does. Usage:
--   local load = require('validation.tests.katsa.sceneRequire')
--   local Arena = load('multiplayerCars', 'scene.scripts.arena')
local ClassNames = require('source.engine.core.classNames')
local nativeLib = require('source.katsa.core.native.nativeLib')
local cache, classes = {}, {}

-- className -> module name (`scene.scripts.x`) of the scene's scripts folder.
local function classIndex(root, sceneName)
    if classes[sceneName] then
        return classes[sceneName]
    end
    local index = {}
    local function visit(relative)
        for _, name in ipairs(nativeLib.list(root .. relative) or {}) do
            local path = relative .. '/' .. name
            if name:match('%.lua$') then
                local file = assert(io.open(root .. path, 'rb'))
                local declared = ClassNames.parse(file:read('*a'))
                file:close()
                if declared then
                    index[declared] = 'scene.' .. path:gsub('%.lua$', ''):gsub('/', '.')
                end
            elseif not name:find('.', 1, true) then
                visit(path)
            end
        end
    end
    visit('scripts')
    classes[sceneName] = index
    return index
end

return function(sceneName, name)
    local root = require('validation.tests.project') .. '/game/scenes/' .. sceneName .. '/'
    local Relative = require('source.katsa.core.native.relativeRequire')
    local resolve
    local env = setmetatable({}, {
        __index = function(_, key)
            local module = classIndex(root, sceneName)[key]
            if module then
                return resolve(module)
            end
            return _G[key]
        end,
    })
    function resolve(module)
        if Relative.isRelative(module) then
            local path = Relative.callerPath(2)
            return resolve('scene.' .. Relative.resolve(module, path:sub(#root + 1)))
        end
        if module:sub(1, 6) ~= 'scene.' then
            return require(module)
        end
        local relative = module:sub(7):gsub('%.', '/')
        local key = sceneName .. '/' .. relative
        if cache[key] == nil then
            local path = root .. relative .. '.lua'
            local file = io.open(path)
            if not file then
                path = root .. relative .. '/init.lua'
            else
                file:close()
            end
            local chunk = assert(loadfile(path))
            setfenv(chunk, setmetatable({ require = resolve }, { __index = env }))
            cache[key] = false
            cache[key] = chunk()
        end
        return cache[key]
    end
    return resolve(name)
end
