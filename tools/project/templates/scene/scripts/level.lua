-- The level: a sun, the sky and a few static boxes to walk on.
local Level = {}

-- A box that does not move: a Body3D with a Collider3D (its shape) and a Mesh3D (what you see).
local function box(world, name, position, size, color)
    local body = world:create('Body3D', {
        name = name,
        bodyType = 'Static',
        position = position,
        size = size,
    })
    body:addCollider({ name = name .. 'Collider', shape = 'Box', size = size })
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
    world:create('DirectionalLight3D', {
        name = 'Sun',
        rotation = { 50, 35, 0 },
        brightness = 1.1,
    })
    local environment = world:find('Environment')
    environment.ambient = { 110, 120, 140 }
    environment.sky.enabled = true
    environment.shadows.enabled = true

    box(world, 'Ground', { 0, -1, 0 }, { 60, 2, 60 }, { 0.35, 0.6, 0.35 })
    box(world, 'Platform', { 6, 1.5, 4 }, { 6, 1, 6 }, { 0.8, 0.55, 0.3 })
    box(world, 'HighPlatform', { 13, 3.5, 4 }, { 5, 1, 5 }, { 0.5, 0.5, 0.85 })
end

return Level
