local Node = require('../../nodes')
local Properties = require('source.engine.nodes.core.properties')

local CanvasGroup = Node.define('CanvasGroup', 'Frame')
Properties.define(CanvasGroup, {
    { 'transparency', type = 'number', min = 0, max = 1 },
    { 'groupColor', type = 'table' },
})
-- Layout reads this: the group's own rectangle is a hard limit for ignoring descendants.
CanvasGroup.canvasGroup = true

function CanvasGroup.initialize(self)
    self.zIndex = self.zIndex or 0
    self.transparency = self.transparency or 0
    self.capture = self.capture == true
    -- Multiplies the colour of the whole group's picture (white = unchanged, and then the group
    -- costs exactly what it did without the property).
    local color = self.groupColor
    self.groupColor = color and { color[1], color[2], color[3] } or { 1, 1, 1 }
end

-- True when the group's picture must be tinted (any channel below white).
function CanvasGroup.isTinted(self)
    local color = self.groupColor
    return color ~= nil and (color[1] ~= 1 or color[2] ~= 1 or color[3] ~= 1)
end

return CanvasGroup
