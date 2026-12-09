-- Colour and transparency of every visual node (Mesh3D, Decal3D, SurfaceAppearance3D, ribbons).
-- `color` has exactly three channels; the alpha lives in `transparency`.
local V = require('../../core.util.validate')

local Tint = {}

-- A colour is three channels; a fourth would be an alpha, which belongs to `transparency`.
function Tint.requireRgb(color, name)
    V.vector(color, name, 3)
    assert(color[4] == nil, name .. ' has three channels (RGB); set transparency for the alpha')
end

-- Fixes up `color` and `transparency` in place. `default` is the class colour (white if omitted).
function Tint.normalize(node, name, default)
    name = name or 'Node'
    node.color = node.color or default or { 1, 1, 1 }
    node.transparency = node.transparency or 0
    Tint.requireRgb(node.color, name .. '.color')
    V.number(node.transparency, name .. '.transparency', 0, 1)
end

-- Transparency only, for nodes that carry no colour (billboards, spatial UI).
function Tint.normalizeTransparency(node, name)
    node.transparency = node.transparency or 0
    V.number(node.transparency, (name or 'Node') .. '.transparency', 0, 1)
end

return Tint
