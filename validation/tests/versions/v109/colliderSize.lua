-- Sphere, Capsule, Cylinder and Cone colliders are sized by `size` like a Mesh3D but stay round:
-- an unequal size takes the largest value and reports it in the console.
local World = require('source.engine.world.world')

local Module = {}

local function newWorld(self)
    local world = World.new(self.manager.resources:scope())
    world.physics = require('source.engine.physics.3d').new({ unitsPerMeter = 1 })
    return world
end

-- Returns the resolved collider the physics body built for the collider and the collider node.
local function build(world, properties)
    local body =
        world:create('Body3D', { name = 'Probe', gravityScale = 0, position = { 0, 50, 0 } })
    local collider = world:create('Collider3D', properties, body)
    world.physics:update(1 / 60)
    return body.physics.shapes[1].collider, collider, body
end

local function near(a, b)
    return math.abs(a - b) < 1e-3
end

-- Runs `fn` and returns the warnings written to the console meanwhile.
local function warnings(fn)
    local list, warn = {}, katsa.log.warn
    katsa.log.warn = function(message, ...)
        list[#list + 1] = tostring(message)
    end
    local ok, err = pcall(fn)
    katsa.log.warn = warn
    assert(ok, err)
    return list
end

function Module.run(self)
    local world = newWorld(self)
    local sphere = build(world, { shape = 'Sphere', size = { 2, 2, 2 } })
    self:check(
        sphere.shape == 'Sphere' and near(sphere.radius, 1),
        'A round Sphere size is a native sphere with the size as its diameter'
    )
    local capsule = build(world, { shape = 'Capsule', size = { 1, 3, 1 } })
    self:check(
        capsule.shape == 'Capsule' and near(capsule.radius, 0.5) and near(capsule.height, 2),
        'A Capsule size is its diameters and its total height'
    )
    local round = build(world, { shape = 'Capsule', size = { 1, 1, 1 } })
    self:check(
        round.shape == 'Sphere' and near(round.radius, 0.5),
        'A Capsule no taller than it is wide is a sphere'
    )
    -- The capsule Mesh3D has the same size: its scaled vertices span the diameter and the height.
    local mesh = world:create('Mesh3D', { shape = 'Capsule', size = { 0.8, 1.8, 0.8 } })
    local top, side = -math.huge, -math.huge
    for _, vertex in ipairs(mesh.geometry.vertices) do
        top = math.max(top, vertex[2] * 1.8)
        side = math.max(side, vertex[1] * 0.8)
    end
    self:check(
        near(top, 0.9) and near(side, 0.4),
        'A Capsule mesh with size { 0.8, 1.8, 0.8 } is 1.8 high and 0.8 wide'
    )
    local tall = mesh.geometry
    mesh.size = { 0.8, 3, 0.8 }
    world:updateObject(mesh)
    self:check(
        mesh.geometry ~= tall,
        'Changing the size of a Capsule mesh picks the geometry of the new ratio'
    )
    local cone = build(world, { shape = 'Cone', size = { 2, 3, 2 } })
    self:check(
        cone.shape == 'Cone' and near(cone.radius, 1) and near(cone.height, 3),
        'A round Cone size is a native cone'
    )

    local stretched, node
    local list = warnings(function()
        stretched, node = build(world, { name = 'Egg', shape = 'Sphere', size = { 1, 2, 4 } })
    end)
    self:check(
        stretched.shape == 'Sphere' and near(stretched.radius, 2),
        'An unequal Sphere size takes the largest value'
    )
    self:check(
        #list == 1 and list[1]:find('Egg', 1, true) and list[1]:find('not round', 1, true),
        'The console names the collider that got a size that is not round: ' .. table.concat(list)
    )
    local pole = build(world, { shape = 'Capsule', size = { 2, 8, 5 } })
    self:check(
        pole.shape == 'Capsule' and near(pole.radius, 2.5) and near(pole.height, 3),
        'A Capsule takes the larger of X and Z and keeps its height'
    )
    local cylinder = build(world, { shape = 'Cylinder', size = { 4, 3, 2 } })
    self:check(
        cylinder.shape == 'Cylinder' and near(cylinder.radius, 2) and near(cylinder.height, 3),
        'A Cylinder takes the larger of X and Z and keeps its height'
    )

    -- A size changed during play is checked again, and the same bad value is reported once.
    list = warnings(function()
        node.size = { 3, 3, 3 }
        world:updateNodes(1 / 60)
        node.size = { 1, 6, 1 }
        world:updateNodes(1 / 60)
        world:updateNodes(1 / 60)
    end)
    self:check(
        #list == 1 and list[1]:find('{ 1, 6, 1 }', 1, true),
        'A bad size set during play is reported once: ' .. table.concat(list, ' | ')
    )
    self:check(
        not pcall(build, world, { shape = 'Sphere', size = { 0, 1, 1 } }),
        'A collider size must be positive'
    )
    world:release()
end

return Module
