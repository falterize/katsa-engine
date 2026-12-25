-- RemoteTransform3D: pushes a pose onto another node every frame, so the target follows without
-- becoming a child (the Godot node of the same name). The pose is the one of this node, or of
-- `source` when that is set, so the node can live anywhere in the tree.
--
--   world:create('RemoteTransform3D', {
--       target = camera,           -- any Node3D of the same world
--       updateScale = false,       -- copy only position and rotation
--       useGlobal = true,          -- false copies the local pose instead
--   }, bone)                       -- or: source = bone, created anywhere
--
-- Only the selected components are written; the others keep the target's own values. It runs
-- after the other processed nodes (lateUpdate), so it never lags behind bodies or animators.
local Node = require('../core.baseNode')

local Class = Node.define('RemoteTransform3D', 'Node3D')
Class.lateUpdate = true
Class.propertySchema = {
    source = {
        kind = 'node',
        nodeClass = 'Node3D',
    },
    target = {
        kind = 'node',
        nodeClass = 'Node3D',
    },
    enabled = { default = true },
    useGlobal = { default = true },
    updatePosition = { default = true },
    updateRotation = { default = true },
    updateScale = { default = true },
}

-- Components of a transform table, in the order they are copied.
local COMPONENTS = {
    { flag = 'updatePosition', key = 'position' },
    { flag = 'updateRotation', key = 'rotation' },
    { flag = 'updateScale', key = 'scale' },
}

function Class.initialize(self)
    self.enabled = self.enabled ~= false
    self.useGlobal = self.useGlobal ~= false
    for _, part in ipairs(COMPONENTS) do
        self[part.flag] = self[part.flag] ~= false
    end
end

function Class.mount(world, properties, parent)
    local node = Node.new('RemoteTransform3D', properties, parent)
    node._world = world
    node:setProcess(true)
    return node
end

-- Copies the selected components of `source` into `result`; true when a value changed.
local function merge(self, source, result)
    local changed = false
    for _, part in ipairs(COMPONENTS) do
        if self[part.flag] then
            local from, to = source[part.key], result[part.key]
            for i = 1, 3 do
                if to[i] ~= from[i] then
                    to[i], changed = from[i], true
                end
            end
        end
    end
    return changed
end

local function live(node, world)
    return node ~= nil
        and node._node ~= nil
        and not node.destroyed
        and (node._world or node._sceneWorld) == world
end

-- Both ends must be live nodes of this world, and the target must be neither the source nor one
-- of its ancestors (an ancestor would move the source in turn and the pose would never settle).
local function usable(self, source, target)
    local world = self._world or self._sceneWorld
    return live(source, world)
        and live(target, world)
        and target ~= source
        and not source:isDescendantOf(target)
end

-- Copies the pose now. Returns true when the target moved.
function Class:apply()
    local source, target = self.source or self, self.target
    if not self.enabled or not usable(self, source, target) then
        return false
    end
    -- The source pose is read in the target's rotation convention, so a Camera3D target (whose
    -- rotation is its look direction) ends up with the source's orientation.
    if self.useGlobal then
        local pose = target:getWorldTransform()
        if merge(self, target:decomposeMatrix(source:getWorldMatrix()), pose) then
            target:setWorldTransform(pose)
            return true
        end
    else
        local pose = target:getLocalTransform()
        if merge(self, target:decomposeMatrix(source:getLocalMatrix()), pose) then
            target:setLocalTransform(pose)
            return true
        end
    end
    return false
end

function Class:update()
    self:apply()
end

return Class
