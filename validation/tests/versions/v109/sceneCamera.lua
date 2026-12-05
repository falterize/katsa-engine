-- The engine makes no camera: `scene.camera` follows the world's active camera, scenes add their
-- own in code, and a scene without one draws only its UI.
local Module = {}

function Module.run(self)
    local flat = assert(self.manager:switch(require('source.runtime.game').new, 'physics2D'))
    flat:update(0.05, 0.05)
    self:check(flat.camera == nil and flat.world.activeCamera == nil, 'A 2D scene has no camera')
    katsa.graphics.clear(0, 0, 0, 1)
    flat:draw()
    self:check(flat._ui.backgroundCanvas == nil, 'Its frame is drawn without a 3D canvas')

    local solid = assert(self.manager:switch(require('source.runtime.game').new, 'objects'))
    solid:update(0.05, 0.05)
    self:check(solid.camera == solid.world.activeCamera, 'scene.camera is the active camera')
    local other = solid.world:addCamera()
    solid.camera = other
    self:check(solid.world.activeCamera == other, 'Assigning scene.camera makes it active')
    self.manager:switch(require('source.runtime.menu').new)
end

return Module
