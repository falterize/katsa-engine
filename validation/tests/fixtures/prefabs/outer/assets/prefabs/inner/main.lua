local Prefab = {}

-- Runs once, when the scene is packed; what it creates is the prefab.
function Prefab.build(scene)
    local world = scene.root:find({ className = 'World3D' })
    local tile = world:create('Mesh3D', { name = 'Tile', size = { 1, 1, 1 } })
    -- '../scene://' is an asset of the scene that loaded this one (outer).
    world:create(
        'SurfaceAppearance3D',
        { name = 'Skin', colorMap = '../scene://textures/outer.png' },
        tile
    )
end

return Prefab
