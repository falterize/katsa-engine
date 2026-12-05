-- `camera3D = false` in a scene's conf.lua leaves the world without an active camera, which skips
-- the 3D pass; scenes with 3D content keep theirs.
local Module = {}

function Module.run(self)
    local flat = assert(self.manager:switch(require('source.runtime.game').new, 'physics2D'))
    flat:update(0.05, 0.05)
    self:check(flat.world.activeCamera == nil, 'A scene with camera3D = false has no active camera')
    katsa.graphics.clear(0, 0, 0, 1)
    flat:draw()
    self:check(flat._ui.backgroundCanvas == nil, 'Its frame is drawn without a 3D canvas')
    local solid = assert(self.manager:switch(require('source.runtime.game').new, 'objects'))
    solid:update(0.05, 0.05)
    self:check(solid.world.activeCamera ~= nil, 'A 3D scene keeps its camera')
    self.manager:switch(require('source.runtime.menu').new)
end

return Module
