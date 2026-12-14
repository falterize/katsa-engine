-- Sphere, Capsule, Cylinder and Cone colliders are sized by `size` like a Mesh3D: a round size is
-- a native shape, any other size is a convex hull of the stretched shape.
local World = require('source.engine.world.world')

local Module = {}

local function newWorld(self)
    local world = World.new(self.manager.resources:scope())
    world.physics = require('source.engine.physics.3d').new({ unitsPerMeter = 1 })
    return world
end

-- Returns the resolved collider the physics body built for the first collider child.
local function build(world, properties)
    local body = world:create('Body3D', { name = 'Probe', gravityScale = 0 })
    body:addCollider(properties)
    world.physics:update(1 / 60)
    return body.physics.shapes[1].collider, body
end

local function extent(vertices)
    local low, high = { math.huge, math.huge, math.huge }, { -math.huge, -math.huge, -math.huge }
    for _, v in ipairs(vertices) do
        for axis = 1, 3 do
            low[axis] = math.min(low[axis], v[axis])
            high[axis] = math.max(high[axis], v[axis])
        end
    end
    return high[1] - low[1], high[2] - low[2], high[3] - low[3]
end

local function near(a, b)
    return math.abs(a - b) < 1e-3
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
    local cone = build(world, { shape = 'Cone', size = { 2, 3, 2 } })
    self:check(
        cone.shape == 'Cone' and near(cone.radius, 1) and near(cone.height, 3),
        'A round Cone size is a native cone'
    )

    local ellipsoid = build(world, { shape = 'Sphere', size = { 2, 4, 6 } })
    local x, y, z = extent(ellipsoid.vertices)
    self:check(
        ellipsoid.shape == 'Convex' and near(x, 2) and near(y, 4) and near(z, 6),
        'An unequal Sphere size is an ellipsoid that fills the size'
    )
    local cylinder = build(world, { shape = 'Cylinder', size = { 2, 3, 1 } })
    x, y, z = extent(cylinder.vertices)
    self:check(
        cylinder.shape == 'Convex' and near(x, 2) and near(y, 3) and near(z, 1),
        'An elliptic Cylinder size becomes a hull of the stretched cylinder'
    )
    local stretched = build(world, { shape = 'Capsule', size = { 1, 4, 2 } })
    x, y, z = extent(stretched.vertices)
    self:check(
        stretched.shape == 'Convex' and near(x, 1) and near(y, 4) and near(z, 2),
        'An elliptic Capsule size becomes a hull with the size as its total height'
    )
    self:check(
        not pcall(build, world, { shape = 'Sphere', size = { 0, 1, 1 } }),
        'A collider size must be positive'
    )

    -- The hull works in the solver: a flat ellipsoid 2 high rests on the ground with its centre 1 above
    -- the ground top (a tall one would tip over its pole).
    -- (A fresh world: the probes above overlap at the origin.)
    world:release()
    world = newWorld(self)
    local ground = world:create('Body3D', { name = 'Ground', bodyType = 'Static', size = { 20, 2, 20 } })
    ground:addCollider({ shape = 'Box', size = { 20, 2, 20 } })
    local ball = world:create('Body3D', { name = 'Ball', position = { 0, 6, 0 } })
    ball:addCollider({ shape = 'Sphere', size = { 4, 2, 4 } })
    for _ = 1, 240 do
        world.physics:update(1 / 60)
    end
    self:check(
        math.abs(ball.position[2] - 2) < 0.1,
        'An ellipsoid collider rests with its own height on the ground (' .. ball.position[2] .. ')'
    )
    world:release()
end

return Module
