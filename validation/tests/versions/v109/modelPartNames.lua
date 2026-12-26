-- A mesh of an imported model is named like its glTF node, as the other model nodes are: no
-- prefix with the instance name, so `root:find('Pump', true)` finds the part of any instance.
local Module = {}

function Module.run(self)
    local Resources = require('source.engine.core.resources')
    local World3D = require('source.engine.world.world')
    local Models = require('source.engine.import.models')
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local world =
        World3D.new(resources, require('source.engine.graphics.lighting.defaults').create())
    local asset = Models.load('validation/tests/fixtures/models/autoCollision.glb', resources)
    local _, root = Models.instantiate(world, asset, { name = 'Props' })
    local crate = root:find('crate', true)
    self:check(crate and crate:isA('Mesh3D'), 'A model mesh is found by its glTF node name')
    self:check(
        root:find('Props.crate', true) == nil,
        'A model mesh is not prefixed with the instance name'
    )
    world:release()
end

return Module
