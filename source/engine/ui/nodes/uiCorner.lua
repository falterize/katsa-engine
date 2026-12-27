local readValue = require('../../math.managedValue').read
local Node = require('../../nodes')
local Properties = require('source.engine.nodes.core.properties')

local Class = Node.define('UICorner', 'UINode')
Properties.define(Class, {
    { 'radius', type = 'vector2', min = 0 },
})
Class.modifier = true

function Class.initialize(self)
    self.radius = self.radius or { 0, 12 }
end

-- Rounds the corners of the parent: the radius is a share of its shorter side plus pixels.
function Class:applyLayout(parent)
    local side = math.min(parent._width, parent._height)
    local radius = readValue(self.radius)
    parent._rounded = true
    parent._radius = math.max(0, math.min(side * 0.5, radius[1] * side + radius[2]))
end

-- Draws nothing itself: a UICorner only changes how its parent is drawn.
function Class:drawSelf(ui) end
return Class
