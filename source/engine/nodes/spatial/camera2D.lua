local Node = require('../core.baseNode')
local Spatial = require('./node2D')
local Describe = require('../../core.util.describe')
local GroupOptions = require('source.engine.nodes.core.groupOptions')
local Properties = require('source.engine.nodes.core.properties')

local Camera2D = Node.define('Camera2D', 'Node2D')
Properties.define(Camera2D, {
    { 'layerGroup', type = 'string', options = GroupOptions.layer },
    { 'zoom', type = 'number', min = 0.001 },
    { 'followTarget', type = 'node', kind = 'node', nodeClass = 'Node2D' },
    { 'fov', type = 'number', min = 1, max = 179 },
    { 'referenceHeight', type = 'number', min = 1 },
    { 'drawDistance', type = 'number', min = 0 },
    { 'offset', type = 'table', kind = 'vector' },
})

function Camera2D.initialize(self)
    self.layerGroup = self.layerGroup or 'Default'
    self.zoom = self.zoom or 1
    self.fov = self.fov or 60
    self.referenceHeight = self.referenceHeight or 720
    self.drawDistance = self.drawDistance or 100000
    self.offset = self.offset or { 0, 0 }
end

function Camera2D.mount(context, properties, parent)
    local node = Spatial.mount(context, properties, parent)
    if properties.current ~= false then
        node._plane:setCurrentCamera(node)
    end
    node:onDestroy(function()
        if node._plane.currentCamera == node then
            node._plane.currentCamera = nil
        end
    end)
    return node
end

-- Moves the camera to its follow target (plus offset), using the target's interpolated pose. The
-- world calls it every frame after physics.
function Camera2D:updateFollow()
    local target = self.followTarget
    if not target or target.destroyed then
        return
    end
    if not (target._plane == self._plane) then
        error(
            ('%s: the target %s is in another World2D'):format(
                Describe.node(self),
                Describe.node(target)
            )
        )
    end
    -- Follow the pose that is drawn: interpolated bodies show a blend of the last two solver
    -- steps, and a camera locked to the raw step pose would drift against them each frame.
    local x, y = require('source.engine.ui.spatial.plane').pose(target)
    local _, _, angle = self:getWorldPose()
    self:setWorldPose(x + self.offset[1], y + self.offset[2], angle)
end

-- Returns the pixels per world unit for a view of that height, from zoom and fov. Both must be
-- finite and positive.
function Camera2D:projectionScale(height)
    if not (self.zoom > 0 and self.zoom < math.huge) then
        error(
            ('%s: zoom must be finite and positive, got %s'):format(
                Describe.node(self),
                tostring(self.zoom)
            )
        )
    end
    if not (self.fov > 0 and self.fov < 180) then
        error(
            ('%s: fov must be between 0 and 180 degrees, got %s'):format(
                Describe.node(self),
                tostring(self.fov)
            )
        )
    end
    if not (self.referenceHeight > 0) then
        error(
            ('%s: referenceHeight must be positive, got %s'):format(
                Describe.node(self),
                tostring(self.referenceHeight)
            )
        )
    end
    return self.zoom
        * height
        / self.referenceHeight
        * math.tan(math.rad(30))
        / math.tan(math.rad(self.fov / 2))
end

-- Returns the focal length in pixels that matches fov for the reference height.
function Camera2D:getFocalLength()
    return self.referenceHeight / (2 * math.tan(math.rad(self.fov / 2)))
end

-- Sets fov so the camera has this focal length in pixels at the reference height.
function Camera2D:setFocalLength(value)
    if not (value > 0 and value < math.huge) then
        error(
            ('%s: the focal length must be finite and positive, got %s'):format(
                Describe.node(self),
                Describe.value(value)
            )
        )
    end
    self.fov = math.deg(2 * math.atan(self.referenceHeight / (2 * value)))
end

-- Returns the width and height of the world area the camera shows in a view of width x height
-- pixels, in world units.
function Camera2D:getVisibleSize(width, height)
    local scale = self:projectionScale(height)
    return width / scale, height / scale
end

-- Applies the camera transform (centre, zoom, rotation) to the graphics state for a view of width x
-- height pixels.
function Camera2D:apply(width, height)
    local x, y, angle = self:getWorldPose()
    local g = katsa.graphics
    g.translate(width / 2, height / 2)
    local scale = self:projectionScale(height)
    g.scale(scale, -scale)
    g.rotate(-math.rad(angle))
    g.translate(-x, -y)
end

-- Converts a screen point to a world point for a view of width x height pixels: returns x, y.
function Camera2D:screenToWorld(x, y, width, height)
    local cx, cy, angle = self:getWorldPose()
    local c, s, scale =
        math.cos(math.rad(angle)), math.sin(math.rad(angle)), self:projectionScale(height)
    x, y = (x - width / 2) / scale, -(y - height / 2) / scale
    return cx + x * c - y * s, cy + x * s + y * c
end

-- Converts a world point to a screen point for a view of width x height pixels: returns x, y.
function Camera2D:worldToScreen(x, y, width, height)
    local cx, cy, angle = self:getWorldPose()
    local c, s, dx, dy = math.cos(math.rad(-angle)), math.sin(math.rad(-angle)), x - cx, y - cy
    local scale = self:projectionScale(height)
    return width / 2 + (dx * c - dy * s) * scale, height / 2 - (dx * s + dy * c) * scale
end

-- Converts a world point { x, y } to a pixel of the window: returns x, y, like Camera3D:project.
-- The layout scale and offset of the camera's 2D world are applied (`layoutMode = 'Fit'`).
function Camera2D:project(point)
    local plane = self._plane
    local x, y = self:worldToScreen(point[1], point[2], plane.width, plane.height)
    return x * plane.scale + plane.offsetX, y * plane.scale + plane.offsetY
end

-- Converts a pixel of the window (a pointer position) to a world point { x, y }.
function Camera2D:unproject(x, y)
    local plane = self._plane
    x, y = plane:screenToLayout(x, y)
    local wx, wy = self:screenToWorld(x, y, plane.width, plane.height)
    return { wx, wy }
end

return Camera2D
