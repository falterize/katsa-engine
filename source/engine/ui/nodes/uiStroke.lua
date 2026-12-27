local Node = require('../../nodes')
local Properties = require('source.engine.nodes.core.properties')

local Stroke = Node.define('UIStroke', 'UINode')
Properties.define(Stroke, {
    { 'target', type = 'string', options = { 'Border', 'Text' } },
    { 'color', type = 'color' },
    { 'transparency', type = 'number', min = 0, max = 1 },
    { 'thickness', type = 'vector2', min = 0 },
})
Stroke.modifier = true

function Stroke.initialize(self)
    self.target = self.target or 'Border'
    self.color = self.color or { 0, 0, 0 }
    self.thickness = type(self.thickness) == 'number' and { 0, self.thickness }
        or self.thickness
        or { 0, 2 }
    self.transparency = self.transparency or 0
end

-- Strokes the border or the text of the parent with colour, thickness and transparency. target must
-- be Border or Text.
function Stroke:applyLayout(parent)
    assert(
        self.target == 'Border' or self.target == 'Text',
        'UIStroke.target must be Border or Text'
    )
end

-- Draws nothing itself: a UIStroke only changes how its parent is drawn.
function Stroke:drawSelf(ui) end
return Stroke
