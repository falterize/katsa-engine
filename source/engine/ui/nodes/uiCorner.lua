local readValue = require('../../math.managedValue').read
local Node = require('../../nodes')

local Class = Node.define('UICorner', 'UINode')
Class.modifier = true

function Class.initialize(self)
    self.radius = self.radius or { self.radiusScale or 0, self.cornerRadius or 12 }
    self.radiusScale, self.cornerRadius = nil, nil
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
