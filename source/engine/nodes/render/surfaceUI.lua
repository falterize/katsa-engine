local Node = require('../core.baseNode')
local Properties = require('source.engine.nodes.core.properties')

local Class = Node.define('SurfaceUI', 'BillboardUI')
Properties.define(Class, {
    { 'face', type = 'string', options = { 'Front', 'Back', 'Left', 'Right', 'Top', 'Bottom' } },
    { 'surfaceOffset', type = 'number', min = 0.0001 },
    { 'spatialPosition', type = 'table' },
})

function Class.mount(world, properties, parent)
    assert(
        (properties.adornee or parent)
            and (properties.adornee or parent):isA('Node3D')
            and not (properties.adornee or parent):isA('BillboardUI'),
        'SurfaceUI requires a Mesh3D, Attachment3D or Node3D parent'
    )
    if properties.position and #properties.position == 3 then
        properties.spatialPosition = properties.position
        properties.position = nil
    end
    properties.position = properties.position or { 0.5, 0, 0.5, 0 }
    properties.className = 'SurfaceUI'
    properties.parent = parent
    properties.face = properties.face or 'Front'
    require('source.engine.world.rendering.surfaces.faces').validate(properties.face)
    properties.size = properties.size or { 1, 0, 1, 0 }
    properties.sizeMode = 'World3D'
    properties.canvasSize = properties.canvasSize or { 512, 256 }
    properties.onTop = properties.onTop == true
    local node = require('source.engine.ui.spatial.billboard').new(world, properties)
    return node
end

-- Resolves the canvas for the camera and refreshes the faces the surface draws. Called by the
-- renderer.
function Class:update(world, camera)
    self:resolveCanvas(camera)
    require('source.engine.world.rendering.surfaces.faces').update(self, camera)
end

-- Converts a screen point to a point on the surface in canvas pixels, or nil when it misses.
function Class:localPoint(x, y)
    return require('source.engine.world.rendering.surfaces.faces').point(self, self._camera, x, y)
end

-- Returns the UI node under the screen point x, y on this surface, or nil when the point misses the
-- surface.
function Class:hit(world, camera, x, y)
    if not self.drawable or not self.enabled or not self.interactable then
        return
    end
    local bx, by, depth = self:localPoint(x, y)
    if
        not bx
        or bx < 0
        or by < 0
        or bx > self.resolvedCanvasSize[1]
        or by > self.resolvedCanvasSize[2]
    then
        return
    end
    if not self.onTop and world:occluded(camera, x, y, depth) then
        return
    end
    return self.ui:hit(bx, by)
end

return Class
