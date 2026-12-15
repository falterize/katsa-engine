-- Error reports: a caught-and-rethrown error keeps the stack of its origin, and a duplicate object
-- name says which objects clash.
local Traceback = require('source.engine.core.util.traceback')
local Module = {}

local function deep()
    error('probe failure', 0)
end

local function middle()
    deep()
end

function Module.run(self)
    local Physics = require('source.engine.physics.3d')
    local metres = Physics.new({ unitsPerMeter = 1 })
    local standard = Physics.new({ unitsPerMeter = 20 })
    self:check(
        math.abs(metres.gravity[2] + 9.81) < 1e-6
            and math.abs(standard.gravity[2] + 196.2) < 1e-6
            and math.abs(Physics.new({}).gravity[2] + 9.81) < 1e-6,
        'The default 3D gravity follows unitsPerMeter'
    )
    metres:release()
    standard:release()

    local ok, err = xpcall(middle, Traceback.handler)
    self:check(
        not ok and err:find('probe failure', 1, true) and err:find('deep', 1, true),
        'A handled error keeps the stack of the place that raised it'
    )
    local twice = Traceback.handler(err)
    self:check(twice == err, 'The stack is added once, however many handlers see the error')
    local report = Traceback.report(err .. '\nstack traceback:\n\trethrow site')
    self:check(
        not report:find('rethrow site', 1, true),
        'The report cuts the second stack of a rethrow'
    )

    local Resources = require('source.engine.core.resources')
    local World3D = require('source.engine.world.world')
    local world =
        World3D.new(
            Resources.new(require('validation.tests.fixtures.manifest')),
            require('source.engine.graphics.lighting.defaults').create()
        )
    local first = world:create('Mesh3D', { name = 'Ball', shape = 'Sphere' })
    local second = world:create('Mesh3D', { name = 'Ball' })
    self:check(
        world.byName.Ball == first and first ~= second,
        'Names may repeat; byName holds the first object with the name'
    )
    first:destroy()
    self:check(world.byName.Ball == second, 'byName moves to the next object when the first goes')
    second:destroy()
    self:check(world.byName.Ball == nil, 'byName forgets the last destroyed object')

    local capsule = world:create('Mesh3D', { name = 'Pill', shape = 'Capsule' })
    self:check(
        capsule.shape == 'Capsule' and capsule.geometry == world.geometry.Capsule64,
        'Mesh3D.shape picks the built-in geometry'
    )
    local old, hint = pcall(world.create, world, 'Mesh3D', { name = 'Old', kind = 'cube' })
    self:check(
        not old and hint:find('shape = "Box"', 1, true),
        'The removed Mesh3D.kind fails with the new name'
    )

    world.physics = require('source.engine.physics.3d').new()
    world.resources.store = world.resources.store or {}
    world.resources.store.journal = world.resources.store.journal
        or require('source.engine.debug.log.journal').new()
    local mesh = world:create('Mesh3D', { name = 'Holder', shape = 'Box' })
    world:create('Body3D', { name = 'Misplaced' }, mesh)
    local logged = katsa.log.tail(5)
    local text = logged[#logged] and logged[#logged].message or ''
    self:check(
        text:find('child of Mesh3D "Holder"', 1, true),
        'A Body3D under a Mesh3D warns where the Mesh3D belongs'
    )
    local made, why = pcall(world.create, world, 'Collider3D', { shape = 'Box' }, mesh)
    self:check(
        not made and why:find('its parent is Mesh3D "Holder"', 1, true),
        'A Collider3D outside a Body3D names its parent'
    )
    local found, searched = pcall(require, 'scene/scripts/none')
    self:check(
        not found and searched:find("no file 'scene/scripts/none.lua'", 1, true),
        'A missing module written with slashes names the file it looked for'
    )
end

return Module
