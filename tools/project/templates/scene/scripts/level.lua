-- The level: a sun, the sky and the platforms to walk on.
local Level = { className = 'Level' }

-- Every platform is { name, position, size, color }: meters, Y up, colors from 0 to 1. Add a line
-- to add a platform.
local PLATFORMS = {
    { 'Ground', { 0, -1, 0 }, { 60, 2, 60 }, { 0.35, 0.6, 0.35 } },
    { 'StepOne', { 6, 1.5, 4 }, { 6, 1, 6 }, { 0.8, 0.55, 0.3 } },
    { 'StepTwo', { 13, 3.5, 4 }, { 5, 1, 5 }, { 0.5, 0.5, 0.85 } },
}

-- A box that does not move: a Body3D (the physical object) with a Collider3D (its shape) and a
-- Mesh3D (what you see). The collider and the mesh are children of the body, so they follow it.
local function box(world, name, position, size, color)
    local body = world:create('Body3D', { name = name, bodyType = 'Static', position = position })
    world:create('Collider3D', { name = name .. 'Collider', shape = 'Box', size = size }, body)
    world:create('Mesh3D', {
        name = name .. 'Mesh',
        shape = 'Box',
        size = size,
        color = color,
        castShadow = true,
        receiveShadow = true,
    }, body)
    return body
end

function Level.build(world)
    world:create('DirectionalLight3D', { name = 'Sun', rotation = { 50, 35, 0 }, brightness = 1.1 })
    local environment = world:find('Environment')
    environment.ambient = { 110, 120, 140 }
    environment.sky.enabled = true
    environment.shadows.enabled = true
    for _, platform in ipairs(PLATFORMS) do
        box(world, platform[1], platform[2], platform[3], platform[4])
    end
end

return Level
