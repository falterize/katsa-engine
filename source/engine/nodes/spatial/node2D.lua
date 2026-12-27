local Node = require('../core.baseNode')
local Properties = require('source.engine.nodes.core.properties')

local Node2D = Node.define('Node2D', 'Node')
Properties.define(Node2D, {
    { 'position', type = 'vector2', kind = 'vector' },
    { 'rotation', type = 'number' },
    { 'size', type = 'vector2', kind = 'vector' },
    { 'scale', type = 'vector2', kind = 'vector', min = 1e-06 },
    { 'visible', type = 'boolean' },
    { 'transparency', type = 'number', min = 0, max = 1 },
})

function Node2D.initialize(self)
    self.position = self.position or { 0, 0 }
    self.rotation = self.rotation or 0
    local omitted = require('source.engine.nodes.core.classPolicy').omitted(self._class)
    self.scale = self.scale or { 1, 1 }
    self.enabled = self.enabled ~= false
    if not omitted.size then
        self.size = self.size or { 32, 32 }
    end
    if not omitted.visible then
        self.visible = self.visible ~= false
    end
    if not omitted.transparency then
        self.transparency = self.transparency or 0
    end
end

function Node2D.mount(context, properties, parent)
    parent = parent or context
    local owner = parent
    while owner and not owner:isA('World2D') do
        owner = owner.parent
    end
    assert(owner and not owner.owner, 'Node2D requires a screen World2D ancestor')
    local node = Node.new(properties.className or 'Node2D', properties, parent)
    node._plane = owner
    return node
end

-- Six affine components preserve rotated nonuniform groups, including shear.
-- Native bodies retain rigid poses; the remaining linear transform is baked into fixtures.
function Node2D:getWorldTransform()
    local sx, sy = self.scale[1], self.scale[2]
    assert(
        math.abs(sx) > 0.000001
            and math.abs(sy) > 0.000001
            and math.abs(sx) < math.huge
            and math.abs(sy) < math.huge,
        'Node2D scale must be finite and nonzero'
    )
    local angle = self.rotation
    local c, s = math.cos(math.rad(angle)), math.sin(math.rad(angle))
    local a, b, d, e = c * sx, s * sx, -s * sy, c * sy
    local x, y = self.position[1], self.position[2]
    local parent = self.parent
    while parent and not parent:isA('Node2D') and not parent:isA('World2D') do
        parent = parent.parent
    end
    if parent and parent:isA('Node2D') then
        local pa, pb, pd, pe, px, py, rotation = parent:getWorldTransform()
        return pa * a + pd * b,
            pb * a + pe * b,
            pa * d + pd * e,
            pb * d + pe * e,
            px + pa * x + pd * y,
            py + pb * x + pe * y,
            angle + rotation
    end
    return a, b, d, e, x, y, angle
end

-- Returns the node pose in world space: x, y and the angle in degrees.
function Node2D:getWorldPose()
    local _, _, _, _, x, y, angle = self:getWorldTransform()
    return x, y, angle
end

-- Returns the world pose the renderer uses this frame: x, y and the angle in degrees. With physics
-- interpolation it is a blend of the last two physics steps (smooth to follow with a camera);
-- otherwise the same as getWorldPose.
function Node2D:getRenderWorldPose()
    local x, y, angle = require('source.engine.ui.spatial.plane').pose(self)
    return x, y, math.deg(angle)
end

-- Moves and turns the node so its world pose is x, y and angle in degrees; the local position is
-- derived through the parents.
function Node2D:setWorldPose(x, y, angle)
    local parent = self.parent
    while parent and not parent:isA('Node2D') and not parent:isA('World2D') do
        parent = parent.parent
    end
    if parent and parent:isA('Node2D') then
        local a, b, c, d, px, py, rotation = parent:getWorldTransform()
        local determinant, dx, dy = a * d - b * c, x - px, y - py
        x, y, angle =
            (d * dx - c * dy) / determinant, (-b * dx + a * dy) / determinant, angle - rotation
    end
    self.position[1], self.position[2], self.rotation = x, y, angle
end

-- Converts a point { x, y } of this node's space (position, rotation and scale) to the world;
-- returns `out`, or a new table.
function Node2D:pointToWorldSpace(point, out)
    out = out or {}
    local a, b, c, d, x, y = self:getWorldTransform()
    out[1], out[2] = x + a * point[1] + c * point[2], y + b * point[1] + d * point[2]
    return out
end

-- Converts a world point { x, y } to this node's space.
function Node2D:pointToLocalSpace(point, out)
    out = out or {}
    local a, b, c, d, x, y = self:getWorldTransform()
    local determinant, dx, dy = a * d - b * c, point[1] - x, point[2] - y
    out[1], out[2] = (d * dx - c * dy) / determinant, (-b * dx + a * dy) / determinant
    return out
end

-- Converts a direction { x, y } of this node's space to the world: turned and scaled, not moved.
function Node2D:vectorToWorldSpace(vector, out)
    out = out or {}
    local a, b, c, d = self:getWorldTransform()
    out[1], out[2] = a * vector[1] + c * vector[2], b * vector[1] + d * vector[2]
    return out
end

-- Converts a world direction { x, y } to this node's space.
function Node2D:vectorToLocalSpace(vector, out)
    out = out or {}
    local a, b, c, d = self:getWorldTransform()
    local determinant = a * d - b * c
    out[1], out[2] =
        (d * vector[1] - c * vector[2]) / determinant,
        (-b * vector[1] + a * vector[2]) / determinant
    return out
end

-- Returns true when the node and all its ancestors are visible.
function Node2D:isVisible()
    local node = self
    while node do
        if node.visible == false then
            return false
        end
        node = node.parent
    end
    return true
end

local Attachment2D = Node.define('Attachment2D', 'Node2D')
Attachment2D.mount = Node2D.mount

return Node2D
