-- Builds the arena from ArenaLayout: lights, sky and every static block (a Body3D with a
-- Collider3D and a textured Mesh3D). Knows nothing about the player or targets.
local ArenaBuilder = { className = 'ArenaBuilder' }

function ArenaBuilder.buildBlock(world, block)
    local body = world:create('Body3D', {
        name = block.name,
        bodyType = 'Static',
        position = block.position,
        rotation = block.rotation,
        friction = 0.6,
    })
    body:setAttribute('Surface', block.surface)
    world:create('Collider3D', { name = block.name .. 'Collider', shape = 'Box', size = block.size }, body)
    BoxMesh.createMesh(world, { name = block.name .. 'Mesh', size = block.size, surface = block.surface }, body)
    return body
end

function ArenaBuilder.build(world)
    local bodies = {}
    for _, block in ipairs(ArenaLayout.blocks) do
        bodies[#bodies + 1] = ArenaBuilder.buildBlock(world, block)
    end
    return bodies
end

return ArenaBuilder
