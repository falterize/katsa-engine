-- lightInfluence is the one light-response number of every shaded node, through one component.
local Lighting = require('source.engine.components.illumination.lighting')
local Schema = require('source.engine.editor.inspectors.schema')
local World = require('source.engine.world.world')

local Module = {}

function Module.run(self)
    local defaulted = {}
    Lighting.normalize(defaulted, 1)
    self:check(defaulted.lightInfluence == 1, 'a missing lightInfluence takes the class default')
    local explicit = { lightInfluence = 0.5 }
    Lighting.normalize(explicit, 1)
    self:check(
        explicit.lightInfluence == 0.5,
        'an explicit lightInfluence wins over the class default'
    )
    self:check(
        Lighting.influence({ canvas = {}, lightInfluence = 1 }) == 0,
        'billboard canvases are never lit'
    )
    self:check(
        Lighting.influence({ lightInfluence = 1, _systemEffects = { lighting = false } }) == 0,
        'a system layer without lighting forces unlit'
    )
    self:check(Lighting.influence({}) == 1, 'a node without the field is fully lit')

    local resources = self.manager.resources:scope()
    local world = World.new(resources)
    local mesh = world:create('Mesh3D', { name = 'LitMesh', size = { 1, 1, 1 } })
    local flat =
        world:create('Mesh3D', { name = 'FlatMesh', size = { 1, 1, 1 }, lightInfluence = 0 })
    local decal = world:create('Decal3D', {}, mesh)
    local emitter = world:create('ParticleEmitter3D', {})
    local beam = world:create('Beam3D', {})
    self:check(mesh.lightInfluence == 1, 'meshes are lit by default')
    self:check(flat.lightInfluence == 0, 'an authored lightInfluence of 0 is kept')
    self:check(
        decal.lightInfluence == 0 and emitter.lightInfluence == 0 and beam.lightInfluence == 0,
        'decals, particles and ribbons are unlit by default'
    )
    -- Descriptions are editor text: the devTools plugin brings the engine's.
    require('source.engine.plugins').activate(world, { 'devTools' })
    local hint = Schema.hint(mesh, 'lightInfluence')
    self:check(
        hint ~= nil
            and hint == Schema.hint(emitter, 'lightInfluence')
            and hint == Schema.hint(beam, 'lightInfluence'),
        'every class shares one lightInfluence description'
    )
    self:check(
        Schema.descriptor(decal, 'lightInfluence').max == 1,
        'lightInfluence is limited to 0..1'
    )

    local light = world:create('PointLight3D', { name = 'Lamp' })
    self:check(
        mesh.castShadow == true and mesh.receiveShadow == true,
        'meshes store explicit shadow defaults'
    )
    self:check(light.castShadow == true, 'lights store an explicit castShadow default')
    local cast = Schema.hint(mesh, 'castShadow')
    self:check(
        cast ~= nil
            and cast == Schema.hint(light, 'castShadow')
            and cast == Schema.hint(emitter, 'castShadow'),
        'meshes, lights and particles share the castShadow description'
    )
    self:check(
        Schema.descriptor(mesh, 'shadowAlphaCutoff').hint == nil,
        'meshes do not list the procedural shadowAlphaCutoff'
    )
    world:release()
end

return Module
