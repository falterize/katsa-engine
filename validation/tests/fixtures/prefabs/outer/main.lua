local Prefab = {}

-- Runs once, when the scene is packed; what it creates is the prefab.
function Prefab.build(scene)
    -- A prefab inside a prefab: its path is relative to this scene's assets.
    scene.world.prefabs:instantiate('./scene://prefabs/inner', { name = 'Inner' })
end

return Prefab
