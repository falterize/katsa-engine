local Node = require('../../nodes')
local Properties = require('source.engine.nodes.core.properties')

local Class = Node.define('Label', 'Frame')
Properties.define(Class, {
    { 'text', type = 'string' },
    { 'textKey', type = 'string' },
    { 'font', type = 'string' },
    { 'fontSize', type = 'number', min = 1, max = 120 },
    { 'textColor', type = 'color', min = 0, max = 1 },
    { 'textTransparency', type = 'number', min = 0, max = 1 },
    { 'textScaled', type = 'boolean' },
    { 'richText', type = 'boolean' },
    { 'minTextSize', type = 'number', min = 1, max = 200 },
    { 'maxTextSize', type = 'number', min = 1, max = 200 },
    { 'align', type = 'string', options = { 'Left', 'Center', 'Right', 'Justify' } },
    { 'verticalAlign', type = 'string', options = { 'Top', 'Center', 'Bottom' } },
    { 'padding', type = 'number' },
    { 'textParams', type = 'table' },
})

-- Draws the background, then the text.
function Class:drawSelf(ui)
    Class.base.drawSelf(self, ui)
    ui:drawText(self)
end

return Class
