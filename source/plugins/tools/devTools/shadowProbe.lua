-- Scene module: the Debug windows ask for a shadow measurement by setting `scene.pendingShadowProbe`;
-- it runs right after the 3D frame it should measure and leaves `scene.shadowProbe`.
local ShadowProbe = { name = 'shadowProbe' }
ShadowProbe.__index = ShadowProbe

function ShadowProbe.install(scene)
    return setmetatable({ scene = scene }, ShadowProbe)
end

function ShadowProbe:afterRender()
    local scene = self.scene
    if scene.pendingShadowProbe then
        scene.pendingShadowProbe = nil
        scene.shadowProbe = require('source.engine.graphics.debug.shadowProbe').measure(
            scene.renderer,
            scene.world,
            scene.camera,
            scene.time.elapsed,
            3
        )
    end
end

return ShadowProbe
