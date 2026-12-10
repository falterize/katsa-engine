-- Scene module: after a 3D frame, samples the renderer's own timings (culling, occlusion, lights,
-- submission, shadows), the particle systems and the physics solver into the profiler.
local Stages = { name = 'profilerStages' }
Stages.__index = Stages

function Stages.install(scene)
    return setmetatable({ scene = scene }, Stages)
end

function Stages:afterRender()
    local scene = self.scene
    local p, r = scene.manager.profiler, scene.renderer.stats
    p:sample('Render prepare', r.cullingMilliseconds or 0)
    p:sample('Occlusion culling', r.occlusionMilliseconds or 0)
    p:sample('Light selection', r.lightSelectionMilliseconds or 0)
    p:sample('Main submission', r.mainSubmissionMilliseconds or 0)
    p:sample('Shadow build', r.shadowBuildMilliseconds or 0)
    local particles = scene.world.particles
    if particles then
        p:sample('Particles simulation', particles.stats.updateMilliseconds or 0)
        p:sample('Particles submission', particles.stats.drawMilliseconds or 0)
    end
    if scene.physics3D then
        p:sample('Physics solver', scene.physics3D.stats.solverMilliseconds or 0)
    end
end

return Stages
