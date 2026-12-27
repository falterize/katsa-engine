local Node = require('../../nodes')
local Properties = require('source.engine.nodes.core.properties')

local Class = Node.define('ImageRect', 'Frame')
Properties.define(Class, {
    { 'image', type = 'string' },
    { 'imageColor', type = 'color', min = 0, max = 1 },
    { 'imageTransparency', type = 'number', min = 0, max = 1 },
    { 'fitMode', type = 'string', options = { 'Fit', 'Crop', 'Stretch', 'Tile' } },
    { 'pixelate', type = 'boolean' },
    { 'tileSize', type = 'udim2' },
    { 'tileOffset', type = 'vector2' },
    { 'atlasFrame', type = 'number' },
    { 'atlasGrid', type = 'vector2' },
    { 'imageMode', type = 'string' },
    { 'textureOffset', type = 'vector2' },
    { 'textureSize', type = 'vector2' },
    { 'xml', type = 'string' },
})
require('../../components.media.image').describe(Class)

function Class.initialize(self)
    require('source.engine.components.media.image').initialize(self)
end

-- Draws the background, then the image fitted by imageMode and fitMode, then the text when there is
-- one.
function Class:drawSelf(ui)
    Class.base.drawSelf(self, ui)
    require('source.engine.ui.drawing.image').draw(ui, self)
    if self.text then
        ui:drawText(self)
    end
end

return Class
