local Node = require('../../nodes')

local Class = Node.define('Label', 'Frame')
Class.propertySchema = {
    textKey = {},
}

-- Draws the background, then the text.
function Class:drawSelf(ui)
    Class.base.drawSelf(self, ui)
    ui:drawText(self)
end

return Class
