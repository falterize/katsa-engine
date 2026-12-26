-- Lights, sky, fog and every post-processing effect: the look of the game in one module. Tunables
-- are plain tables at the top; `apply` pushes them to the world's Environment.
local Atmosphere = { className = 'Atmosphere' }

function Atmosphere.apply(world)
    world:create('DirectionalLight3D', {
        name = 'Sun',
        rotation = { 52, 28, 0 },
        color = { 255, 232, 200 },
        brightness = 1.35,
        castShadow = true,
    })
    world:create('DirectionalLight3D', {
        name = 'SkyFill',
        rotation = { 40, -150, 0 },
        color = { 120, 160, 255 },
        brightness = 0.35,
        castShadow = false,
    })
    local e = world:find('Environment')
    e.ambient = { 92, 100, 122 }
    e.exposure = 1.0
    e.sky.enabled = true
    e.shadows.enabled = true
    e.fog.enabled = true
    e.fog.color = { 176, 196, 224 }
    e.fog.density = 0.004
    e.glow.enabled = true
    e.glow.intensity = 0.55
    e.glow.bloom = 0.25
    e.glow.hdrThreshold = 0.78
    e.ssao.enabled = true
    e.ssao.radius = 2.5
    e.ssao.intensity = 1.1
    e.adjustments.enabled = true
    e.adjustments.contrast = 1.08
    e.adjustments.saturation = 1.18
    Atmosphere.setStyle(e, 'psx')
    return e
end

-- The two looks of the game. 'psx': a low internal resolution scaled up with hard pixels, no
-- smoothing, thick close fog, no ambient occlusion and a dithered 5-bit colour pass (see the
-- screen shader). 'modern': full resolution, FXAA and soft occlusion. F5 switches between them.
local STYLES = {
    psx = {
        density = 0.5, -- of the window (the engine minimum): 640 x 360 on a 1280 x 720 window
        msaa = 0,
        fxaa = 'Disabled',
        ssao = false,
        fogDensity = 0.012,
        glow = 0.4,
        saturation = 1.25,
    },
    modern = {
        density = 1,
        msaa = 2,
        fxaa = 'FXAA',
        ssao = true,
        fogDensity = 0.004,
        glow = 0.55,
        saturation = 1.18,
    },
}

function Atmosphere.setStyle(e, name)
    local style = STYLES[name]
    e.render.renderDensity = style.density
    e.render.msaa = style.msaa
    e.render.screenSpaceAA = style.fxaa
    e.ssao.enabled = style.ssao
    e.fog.density = style.fogDensity
    e.glow.intensity = style.glow
    e.adjustments.saturation = style.saturation
end

return Atmosphere
