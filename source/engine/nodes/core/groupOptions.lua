-- Options of the properties that name a group of the node's world: the lists change as a scene
-- adds groups, so a property descriptor gives one of these functions as its `options`
-- (nodes/core/properties.lua).
local bodyOf = require('source.engine.physics.bodyOf')

local GroupOptions = {}

local function worldOf(node)
    return node._world or node._sceneWorld
end

-- Layer groups (layerGroup, shadowGroup).
function GroupOptions.layer(node)
    local world = worldOf(node)
    return world and world.layerGroups and world.layerGroups.names
end

-- Shader layers (shaderLayer of Shader2D and Shader3D).
function GroupOptions.shader(node)
    local world = worldOf(node)
    return world and world.shaderLayers and world.shaderLayers.names
end

-- Collision groups of the physics space the node belongs to (its body's, or the world's).
function GroupOptions.collision(node)
    local body = bodyOf(node) or node.parent and bodyOf(node.parent)
    local world = worldOf(node)
    local physics = body and body.space or world and world.physics
    return physics and physics.collisionGroups and physics.collisionGroups.names
end

return GroupOptions
