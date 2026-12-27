local ipairs = require('../../math.array').ipairs
local Node = require('../core.baseNode')
local Properties = require('source.engine.nodes.core.properties')

local C = Node.define('World3D', 'Node3D')
Properties.define(C, {
    -- World3D defines the fixed coordinate system of its scene: it has no transform to edit.
    { 'position', hidden = true },
    { 'rotation', hidden = true },
    { 'scale', hidden = true },
    { 'currentCamera', type = 'node' },
    { 'timeScale', type = 'number', min = 0, max = 100 },
    { 'gravity', type = 'number', min = 0 },
    { 'gravityDirection', type = 'vector3', kind = 'vector' },
})

-- The world's services are reached through the node, never through a second "world" object:
-- `world3D.environment`, `world3D.physics = physics3D`, `world3D.byName.Cube`, `world3D.lights`.
local function forward(key)
    return {
        readOnly = true,
        get = function(self)
            return self._world[key]
        end,
    }
end

C.computed = {
    environment = forward('environment'),
    resources = forward('resources'),
    prefabs = forward('prefabs'),
    byName = forward('byName'),
    lights = forward('lights'),
    particles = forward('particles'),
    shaderLayers = forward('shaderLayers'),
    layerGroups = forward('layerGroups'),
    audio = forward('audio'),
    physics = {
        get = function(self)
            return self._world.physics
        end,
        set = function(self, value)
            self._world.physics = value
        end,
    },
}

function C.initialize(self)
    require('source.engine.world.simulation.gravity').initialize(self, 3)
    self.timeScale = self.timeScale or 1
end

function C.mount(context, properties, parent)
    assert(
        parent and parent:isA('ViewportFrame'),
        'Additional World3D roots require a ViewportFrame parent'
    )
    assert(not parent:getWorld(), 'ViewportFrame owns at most one World3D')
    local scope = context.resources:scope()
    local world = require('source.engine.world.world').new(
        scope,
        require('source.engine.graphics.lighting.defaults').create()
    )
    world.hostWorld = context._world or context._sceneWorld
    -- The viewport loads packed scenes with the same scene manager as the world that holds it.
    local hostScene = world.hostWorld and world.hostWorld.prefabs
    if hostScene and hostScene.manager then
        world.prefabs.manager, world.prefabs.scene = hostScene.manager, hostScene.scene
    end
    world._node.name = properties.name or 'ViewportWorld'
    world._node.timeScale = properties.timeScale or 1
    if properties.gravity ~= nil or properties.gravityDirection then
        world._node.gravity = properties.gravity or world._node.gravity
        world._node.gravityDirection = properties.gravityDirection or world._node.gravityDirection
        world._node._gravityConfigured = true
    end
    world._node._worldBoundary = true
    world._node.parent = parent
    world._node._ownsScope = true
    world._node:onDestroy(function()
        world.prefabs:release()
        world.animations:release()
        world.nodeTree:release()
        if world.renderer then
            world.renderer:release()
            world.renderer = nil
        end
        scope:release()
    end)
    return world._node
end

-- Creates a node of a class inside this world: world:create('Mesh3D', { shape = 'Box' }, parent).
-- Without a parent the node goes to the world root.
function C:create(name, properties, parent)
    return self._world:create(name, properties, parent)
end

-- Loads a model file (GLB, OBJ, ...) and builds its nodes in this world: returns the root Node3D,
-- the model (animator, clips, bones) and the Mesh3D parts. settings: name, position, rotation,
-- scale, parent, colorMap. The file is imported once per scene and shared by every copy.
function C:loadModel(path, settings)
    return self._world:loadModel(path, settings)
end

-- Steps the world's scripts, animations, particles and other processed nodes by `dt` (seconds,
-- already scaled by this world's TimeScale). A scene calls it once per frame after the physics.
function C:updateNodes(dt)
    return self._world:updateNodes(dt)
end

-- `seconds` blends from the previous camera when it has a controller.
function C:setCurrentCamera(camera, seconds)
    if camera == nil then
        self._world.activeCamera = nil
        return
    end
    return self._world:setCamera(camera, seconds)
end

-- Defines a custom node class for this world (see docs/manual/plugins-and-tools/01-plugins.md).
function C:registerNodeType(name, definition)
    return self._world:registerNodeType(name, definition)
end

-- Merges lighting/environment settings (`{ sky = { enabled = false } }`) into this world.
function C:configure(values)
    self._world:configure(values)
    return self
end

-- The Node3D whose interaction (pick/hover) range is measured from, for example the player.
function C:setInteractionSource(node)
    return self._world:setInteractionSource(node)
end

-- A World3D with no scene to step it (a nested viewport): its physics, UI, nodes and cameras by its
-- own TimeScale. The 2D counterpart is World2D:advance; a scene steps its own worlds itself.
function C:advance(dt)
    local world = self._world
    local realDt = dt
    world.frameRealDelta = realDt
    dt = require('source.engine.world.simulation.clock').delta(self, dt)
    if world.physics then
        world.physics:update(dt)
    end
    world.viewportTime = (world.viewportTime or 0) + dt
    for _, ui in ipairs(world.uis or {}) do
        -- The UI of a frozen Window node stands still with it.
        if not (ui._window and ui._window.enabled == false) then
            ui:advance(realDt)
        end
    end
    world:updateNodes(dt)
    world:updateCameras(dt)
end

return C
