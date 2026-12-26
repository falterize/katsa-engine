-- Lights, sky, fog and every post-processing effect: the look of the game in one module. Tunables
-- are plain tables at the top; `apply` pushes them to the world's Environment.
local Atmosphere = { className = 'Atmosphere' }

function Atmosphere.apply(world)
    world:create('DirectionalLight3D', {
        name = 'Sun',
        rotation = { 38, 28, 0 },
        color = { 190, 200, 170 }, -- a weak, sickly overcast light
        brightness = 0.7,
        castShadow = true,
    })
    world:create('DirectionalLight3D', {
        name = 'SkyFill',
        rotation = { 40, -150, 0 },
        color = { 70, 90, 80 },
        brightness = 0.25,
        castShadow = false,
    })
    local e = world:find('Environment')
    e.ambient = { 70, 76, 72 }
    e.exposure = 0.9
    e.sky.enabled = true
    e.sky.color = { 120, 132, 112 } -- a dead, grey-green overcast
    e.sky.brightness = 0.28
    e.shadows.enabled = true
    e.fog.enabled = true
    e.fog.color = { 38, 44, 38 }
    e.fog.density = 0.004
    e.debug.gizmos.enabled = false -- no light cones, camera frusta or other editor drawings in the game
    e.glow.enabled = true
    e.glow.intensity = 0.55
    e.glow.bloom = 0.25
    e.glow.hdrThreshold = 0.78
    e.ssao.enabled = true
    e.ssao.radius = 2.5
    e.ssao.intensity = 1.1
    e.adjustments.enabled = true
    e.adjustments.contrast = 1.2
    e.adjustments.saturation = 0.55
    Atmosphere.setStyle(e, os.getenv('SHOTGUN_STYLE') or 'psx')
    return e
end

-- The two looks of the game. 'psx': a low internal resolution scaled up with hard pixels, no
-- smoothing, thick close fog, no ambient occlusion and a dithered 5-bit colour pass (see the
-- screen shader). 'modern': full resolution, FXAA and soft occlusion. F5 switches between them.
local STYLES = {
    psx = {
        density = 1, -- the chunky pixels come from the screen shader (retro), not from a smaller render
        msaa = 0,
        fxaa = 'Disabled',
        ssao = false,
        fogDensity = 0.05,
        glow = 0.3,
        saturation = 0.5,
    },
    modern = {
        density = 1,
        msaa = 2,
        fxaa = 'FXAA',
        ssao = true,
        fogDensity = 0.03,
        glow = 0.4,
        saturation = 0.6,
    },
}

function Atmosphere.setStyle(e, name)
    local style = STYLES[name]
    e.render.renderDensity = (Settings and Settings.values.density) or style.density
    e.render.msaa = style.msaa
    e.render.screenSpaceAA = style.fxaa
    e.ssao.enabled = style.ssao
    e.fog.density = style.fogDensity
    e.glow.intensity = style.glow
    e.adjustments.saturation = style.saturation
end

return Atmosphere
