local Runtime = require('../../core.loop.runtime')
local Describe = require('../../core.util.describe')

-- What the engine's own main.lua hands to Bootstrap: the test registry (present only when
-- validation/ is packaged), the engine command-line switches and hot reload. A project adds to
-- this through `startup = 'game.runtime.startup'` in its conf.lua; that module returns
-- `{ createScene = function(manager, source, options) }` (how a scene is opened) and may add a
-- `beforeLoad(arguments)`.
local Startup = {}

-- Hot reload re-creates the running scene from disk; the scene is told apart by its zone id (or
-- the package path of a scene opened from a folder).
local function restartScene(manager, scene)
    local source = scene.options and scene.options.package or scene.zone
    if not source then
        error('This scene cannot be re-created, got ' .. Describe.value(source))
    end
    manager:switch(Runtime.createScene, source)
end

function Startup.create()
    local project = katsa.projectConfig or {}
    local hasValidation, registry = pcall(require, 'validation.tests.registry')
    local custom = project.startup and require(project.startup) or {}
    local options = {
        createScene = custom.createScene,
        registry = hasValidation and registry or nil,
        managerOptions = {},
    }
    function options.beforeLoad(arguments)
        if os.getenv('KATSA_HOTRELOAD') == '1' then
            options.managerOptions.hotReload = { restart = restartScene }
        end
        for _, argument in ipairs(arguments) do
            if argument == '--physics-oimo' then
                require('source.engine.physics.3d').setDefaultBackend('oimo')
            elseif argument == '--hot-reload' then
                options.managerOptions.hotReload = { restart = restartScene }
            elseif argument == '--physics-jolt' then
                require('source.engine.physics.3d').setDefaultBackend('jolt')
            end
        end
        if custom.beforeLoad then
            custom.beforeLoad(arguments)
        end
    end
    return options
end

return Startup
