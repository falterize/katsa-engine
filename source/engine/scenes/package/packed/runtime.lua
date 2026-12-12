local Cleanup = require('source.engine.core.util.cleanup')
local Clock = require('source.engine.world.simulation.clock')
local Loader = require('../loader')
local Systems = require('../../runtime.systems')
local WorldView = require('./worldView')

-- The scripts of a prefab scene running inside the scene that holds a copy ("a scene in a scene").
-- A prefab scene whose `main.lua` has a `build` hook (docs/guides/development/prefabs.md) keeps the rest of the usual
-- scene lifecycle for every copy: `create(scene, context)` once, then `update` every frame,
-- `destroy` when the copy is destroyed, plus the modules of its `systems/` folder.
-- `scene` is the host scene with its own `world` (WorldView), `resources`, `settings`, `package`,
-- `systems` and `node` (the copy's Node3D).
local Runtime = {}
Runtime.__index = Runtime

-- Starts the scripts for the copy `node` (packed.scripted: the scene has a `build` hook and something to run).
-- host: the scene that holds the copy (may be nil, e.g. a headless server world).
-- ui: the copy's World2D when the prefab has one; scripts get one on first use otherwise.
function Runtime.start(packed, world, node, host, ui)
    local package = packed.package
    local lifecycle = package:require('main')
    local resources = world.resources:scope({}, package.paths)
    local scope
    scope = {
        node = node,
        world2d = function()
            if not ui or ui.destroyed then
                ui = world:create('World2D', {}, node)
            end
            return ui
        end,
        current2D = function()
            return ui
        end,
        paths = package.paths,
        context = { resources = resources, id = package.id, aliases = {} },
    }
    local scene = setmetatable({
        world = WorldView.new(world, scope),
        resources = resources,
        settings = package.settings,
        package = package,
        node = node,
        host = host,
    }, { __index = host or {} })
    -- `scene:world2d()`: the copy's own World2D (HUD and 2D nodes), made on first use.
    scene.world2d = function()
        return scope.world2d()
    end
    scene.systems = Systems.new(scene)
    local self =
        setmetatable({ scene = scene, lifecycle = lifecycle, resources = resources }, Runtime)
    self.scope = scope
    self.state = lifecycle.create(scene, package) or {}
    Systems.discover(scene, package, self.state, lifecycle.systems)
    node:onDestroy(function()
        self:release()
    end)
    return self
end

-- `dt` is the holding World3D's delta (already scaled by that world's TimeScale), the same as
-- every scene gets in `update3D`. The 2D phase gets the application delta scaled by the copy's own
-- World2D, like a scene's `update2D`; without a holding scene it falls back to `dt`.
function Runtime:update(dt)
    local lifecycle, state, systems = self.lifecycle, self.state, self.scene.systems
    local ui, host = self.scope.current2D(), self.scene.host
    local dt2D = dt
    if ui and not ui.destroyed and host and host.time and host.time.delta then
        dt2D = Clock.delta(ui, host.time.delta)
    end
    lifecycle.update(state, dt)
    systems:update(dt)
    systems:update3D(dt)
    systems:update2D(dt2D)
end

function Runtime:release()
    if self.released then
        return
    end
    self.released = true
    Cleanup.run({
        function()
            self.lifecycle.destroy(self.state)
        end,
        function()
            self.scene.systems:release()
        end,
        function()
            self.resources:release()
        end,
    })
end

return Runtime
