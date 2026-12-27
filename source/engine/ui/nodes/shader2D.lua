local Node = require('../../nodes')

-- A canvas_item effect on its parent: the parent and everything it draws (its descendants) is
-- rendered into a picture of its own, and the effect processes that picture. Under the World2D it
-- processes the whole screen, and also the 3D render when its shader layer reaches Default3D.
-- Like UICorner it is a modifier: it has no position, size or layer group of its own.
local Shader = Node.define('Shader2D', 'UINode')
Shader.modifier = true
Shader.propertySchema = {
    shaderPath = {},
    transparency = {
        min = 0,
        max = 1,
        hint = 'How much of the unprocessed picture shows through: 0 only the effect, 1 the '
            .. 'picture unchanged (the effect does not run).',
    },
    shaderLayer = {},
    viewLayers = {
        hint = 'Layer groups of the 3D scene this shader sees through hint_layer_texture and hint_layer_depth_texture, separated by commas (empty: it sees no layer pass).',
    },
    zIndex = { hint = 'Order among the effects on the same parent; larger runs later.' },
    uniforms = { kind = 'bindings' },
}

function Shader.initialize(self)
    self.shaderPath = self.shaderPath or ''
    self.transparency = self.transparency or 0
    -- Whether the effect also processes the 3D render is decided by the shader layer matrix:
    -- the layer must interact with Default3D (off between Default2D and Default3D at start).
    if self.shaderLayer == nil or self.shaderLayer == 'Default' then
        self.shaderLayer = 'Default2D'
    end
    self.zIndex = self.zIndex or 0
    self.uniforms = self.uniforms or {}
    -- A comma separated list of layer group names, or a table of them from code.
    self.viewLayers = self.viewLayers or ''
end

return Shader
