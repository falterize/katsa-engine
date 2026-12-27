local Node = require('../../nodes')
local ShaderNode = require('../../nodes.core.shaderNode')

-- A canvas_item effect on its parent: the parent and everything it draws (its descendants) is
-- rendered into a picture of its own, and the effect processes that picture. Under the World2D it
-- processes the whole screen, and also the 3D render when its shader layer reaches Default3D.
-- Like UICorner it is a modifier: it has no position, size or layer group of its own.
local Shader = Node.define('Shader2D', 'UINode')
Shader.modifier = true
Shader.propertySchema = ShaderNode.schema({
    viewLayers = {
        hint = 'Layer groups of the 3D scene this shader sees through hint_layer_texture and hint_layer_depth_texture, separated by commas (empty: it sees no layer pass).',
    },
})

function Shader.initialize(self)
    -- Whether the effect also processes the 3D render is decided by the shader layer matrix:
    -- the layer must interact with Default3D (off between Default2D and Default3D at start).
    ShaderNode.initialize(self, 'Default2D')
    -- A comma separated list of layer group names, or a table of them from code.
    self.viewLayers = self.viewLayers or ''
end

return Shader
