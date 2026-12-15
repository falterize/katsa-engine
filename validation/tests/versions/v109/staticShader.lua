-- A static Shader3D must not force every mesh through a full refresh and regrouping each frame
-- (voxelWorld has one Shader3D over ~180 chunk meshes); an animated one still does.
local Application = require('game.runtime.application')
local Module = {}

function Module.run(self)
    local scene = Application.new(self.manager, 'voxelWorld')
    scene:load()
    for _ = 1, 900 do
        scene:update(1 / 60, 1 / 60)
    end
    for _ = 1, 8 do
        scene:draw()
        scene:update(1 / 60, 1 / 60)
    end
    local renderer = scene.renderer
    self:check(
        renderer.stats.updatedMeshes == 0 and renderer.batches.comparisons == 0,
        'A static Shader3D keeps mesh snapshots and batches between frames ('
            .. tostring(renderer.stats.updatedMeshes)
            .. ', '
            .. tostring(renderer.batches.comparisons)
            .. ')'
    )
    local shader = scene.state.voxels.group
    shader.animated = true
    scene:draw()
    scene:draw()
    self:check(
        renderer.stats.updatedMeshes > 0 and renderer.batches.comparisons > 0,
        'An animated Shader3D still refreshes and regroups meshes every frame'
    )
    scene:release()
end

return Module
