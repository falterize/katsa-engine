-- RemoteTransform3D: pushes the pose of this node onto another node every frame, so the target
-- follows without becoming a child (the Godot node of the same name).
--
--   world:create('RemoteTransform3D', {
--       target = camera,           -- any Node3D of the same world
--       updateScale = false,       -- copy only position and rotation
--       useGlobal = true,          -- false copies the local pose instead
--   }, bone)
--
-- Only the selected components are written; the others keep the target's own values.
local Node = require('../core.baseNode')

local Class = Node.define('RemoteTransform3D', 'Node3D')
Class.propertySchema = {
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

-- The target must be a live node of the same world that is neither this node nor one of its
-- ancestors (an ancestor would move this node in turn and the pose would never settle).
local function usable(self, target)
    return target
        and target._node
        and not target.destroyed
        and target ~= self
        and not self:isDescendantOf(target)
        and (target._world or target._sceneWorld) == (self._world or self._sceneWorld)
end

-- Copies the pose now. Returns true when the target moved.
function Class:apply()
    local target = self.target
    if not self.enabled or not usable(self, target) then
        return false
    end
    if self.useGlobal then
        local pose = target:getWorldTransform()
        if merge(self, self:getWorldTransform(), pose) then
            target:setWorldTransform(pose)
            return true
        end
    else
        local pose = target:getLocalTransform()
        if merge(self, self:getLocalTransform(), pose) then
            target:setLocalTransform(pose)
            return true
        end
    end
    return false
end

-- Runs in the node tree order, so create this node after the one whose pose it reads (a Body3D,
-- an Animator model) to follow it in the same frame.
function Class:update()
    self:apply()
end

return Class
