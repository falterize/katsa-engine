-- Scene modules: optional features that a runtime installs from a list of module paths. The
-- engine knows nothing about the modules themselves; a runtime that is given no list behaves as
-- before, so removing a module is deleting its folder and its list entry.
--
-- A module is `require(path).install(scene)` returning a table with an optional `name` and any of
-- the hooks the runtime emits (`created`, `resize`, `update`, `keypressed`, ...). Hooks run in
-- list order; `consume` stops at the first hook that returns true.
local Array = require('../../math.array')
local Plugins = require('../../plugins')

local ipairs, pairs = Array.ipairs, Array.pairs

local Modules = { methods = {} }
local Methods = Modules.methods
local EMPTY = {}

-- The module paths a scene installs: the runtime's list, with the scene modules of the plugins the
-- scene runs with (`plugins` in conf.lua, project defaults included) put where the list says
-- '@plugins'. A list without it gets none.
function Modules.collect(scene, paths)
    local plugins =
        Plugins.sceneModules(Plugins.forScene(scene.settings and scene.settings.plugins))
    local list = {}
    for _, path in ipairs(paths or EMPTY) do
        if path == '@plugins' then
            for _, module in ipairs(plugins) do
                list[#list + 1] = module
            end
        else
            list[#list + 1] = path
        end
    end
    return list
end

function Modules.install(scene, paths)
    scene.moduleList, scene.moduleMap = {}, {}
    for _, path in ipairs(Modules.collect(scene, paths)) do
        local module = require(path).install(scene)
        if module then
            scene.moduleList[#scene.moduleList + 1] = module
            scene.moduleMap[module.name or path] = module
        end
    end
end

-- The installed module with this name, or nil when it is not installed.
function Methods:module(name)
    return self.moduleMap and self.moduleMap[name]
end

-- Runs `callback(width, height)` whenever the scene is resized (the 2D layer is fitted by then).
-- It is a small module of its own, so it goes away with the scene; the returned function takes it
-- out earlier.
function Methods:onResize(callback)
    local list = self.moduleList or {}
    self.moduleList = list
    local entry = {
        resize = function(_, width, height)
            callback(width, height)
        end,
    }
    list[#list + 1] = entry
    return function()
        for index, module in ipairs(list) do
            if module == entry then
                table.remove(list, index)
                return
            end
        end
    end
end

-- Calls the hook on every module.
function Methods:emit(hook, ...)
    for _, module in ipairs(self.moduleList or EMPTY) do
        local run = module[hook]
        if run then
            run(module, ...)
        end
    end
end

-- Calls the hook until one module returns true; true when a module took the event.
function Methods:consume(hook, ...)
    for _, module in ipairs(self.moduleList or EMPTY) do
        local run = module[hook]
        if run and run(module, ...) then
            return true
        end
    end
    return false
end

-- Copies the module methods onto a runtime class.
function Modules.extend(class)
    for name, method in pairs(Methods) do
        class[name] = method
    end
end

return Modules
