-- The engine makes no camera: a scene creates a Camera3D and sets World3D.currentCamera;
-- `scene.camera` follows it, and a scene without one draws only its UI.
local Module = {}

function Module.run(self)
    local flat = assert(self.manager:switch(require('game.runtime.application').new, 'physics2D'))
    flat:update(0.05, 0.05)
    self:check(flat.camera == nil and flat.world.activeCamera == nil, 'A 2D scene has no camera')
    katsa.graphics.clear(0, 0, 0, 1)
    flat:draw()
    self:check(flat._ui.backgroundCanvas == nil, 'Its frame is drawn without a 3D canvas')

    local solid = assert(self.manager:switch(require('game.runtime.application').new, 'objects'))
    solid:update(0.05, 0.05)
    self:check(solid.camera == solid.world.activeCamera, 'scene.camera is the active camera')
    local world = solid.root:find('World3D')
    local other = world:create('Camera3D', {})
    self:check(solid.camera ~= other, 'A new Camera3D does not take over by itself')
    world.currentCamera = other
    self:check(solid.camera == other, 'World3D.currentCamera makes it the active camera')
    self:check(not pcall(function()
        solid.camera = other
    end), 'scene.camera is read-only')
    self.manager:switch(require('game.runtime.menu').new)
end

return Module
