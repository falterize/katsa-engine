-- The 2D and 3D sides offer the same calls: render poses next to exact ones, Camera2D projects to
-- window pixels like Camera3D, Node2D converts points and directions like Node3D, and a 2D body
-- has the velocity calls of a 3D one (getVelocity, setVelocity, getPointVelocity) and no second
-- names for them.
local Module = {}

local function near(a, b, tolerance)
    return math.abs(a - b) <= (tolerance or 1e-4)
end

local function newWorld()
    local Resources = require('source.engine.core.resources')
    local World3D = require('source.engine.world.world')
    local world = World3D.new(
        Resources.new(require('validation.tests.fixtures.manifest')),
        require('source.engine.graphics.lighting.defaults').create()
    )
    return world
end

local function renderPoses(self)
    local world = newWorld()
    local physics = world:createPhysics({ unitsPerMeter = 1, interpolate = true })
    local body = world:create('Body3D', { name = 'Falling', position = { 0, 10, 0 } })
    world:create('Collider3D', { shape = 'Box', size = { 1, 1, 1 } }, body)
    physics:update(1 / 60)
    physics:update(1 / 60 + 0.5 / 60)
    local exact, drawn = body:getWorldCFrame():position(), body:getRenderWorldCFrame():position()
    local at = body:getRenderWorldPosition()
    self:check(
        drawn[2] ~= exact[2] and near(drawn[2], at[2]) and near(drawn[1], at[1]),
        'getRenderWorldCFrame is the drawn pose between two physics steps, like getRenderWorldPosition'
    )
    local still = world:create('Node3D', { position = { 1, 2, 3 }, rotation = { 0, 30, 0 } })
    local a, b = still:getWorldCFrame(), still:getRenderWorldCFrame()
    self:check(
        near(a:position()[3], b:position()[3]) and near(a:lookVector()[1], b:lookVector()[1]),
        'Without physics the render CFrame is the world CFrame'
    )
    world:release()
end

local function plane(self)
    local world = newWorld()
    local ui = world:create('World2D', { name = 'Game' })
    ui:createPhysics({ unitsPerMeter = 64, gravity = 0, interpolate = true })
    -- A 640 x 480 layout fitted into the window: scaled, with bars where the shapes differ.
    ui.layoutMode, ui.width, ui.height = 'Fit', 640, 480
    ui:fit(1280, 720)
    local _, _, w, h = katsa.window.getSafeArea()
    w, h = (w and w > 0) and w or 1280, (h and h > 0) and h or 720
    self:check(
        near(ui.scale, math.min(w / 640, h / 480)) and ui.scale ~= 1,
        'The test plane is scaled to the window'
    )
    local camera = ui:create('Camera2D', { position = { 100, 50 }, rotation = 20, zoom = 1.3 })
    ui:setCurrentCamera(camera)
    local x, y = camera:project({ 130, 70 })
    local sx, sy = ui:worldToScreen2D(130, 70)
    local back = camera:unproject(x, y)
    self:check(
        near(x, sx) and near(y, sy) and near(back[1], 130) and near(back[2], 70),
        'Camera2D:project and unproject use window pixels, through the layout scale'
    )

    local parent = ui:create('Node2D', { position = { 40, 20 }, rotation = 30, scale = { 2, 0.5 } })
    local child = ui:create('Node2D', { position = { 10, -4 }, rotation = 15 }, parent)
    local point = child:pointToWorldSpace({ 3, 7 })
    local local_ = child:pointToLocalSpace(point)
    local cx, cy = child:getWorldPose()
    local origin = child:pointToWorldSpace({ 0, 0 })
    local direction = child:vectorToWorldSpace({ 1, 0 })
    local again = child:vectorToLocalSpace(direction)
    self:check(
        near(local_[1], 3) and near(local_[2], 7) and near(origin[1], cx) and near(origin[2], cy),
        'Node2D converts points between its space and the world'
    )
    self:check(
        near(again[1], 1) and near(again[2], 0) and not near(direction[1], 1),
        'Node2D converts directions: turned and scaled, not moved'
    )

    local body = ui:create('Body2D', { name = 'Spinner', position = { 0, 0 } })
    ui:create('Collider2D', { size = { 20, 20 } }, body)
    ui.physics:update(1 / 60)
    local found = ui.physics:overlapPoint({ 0, 9 })
    self:check(
        #found == 1 and found[1] == body,
        'A Collider2D shapes its body at once, and 2D overlaps return nodes'
    )
    body.physics:setVelocity({ 30, 0 })
    body.physics:setAngularVelocity(90)
    local v = body.physics:getVelocity({})
    local edge = body.physics:getPointVelocity({ 0, 10 })
    self:check(
        near(v[1], 30) and near(v[2], 0),
        'A 2D body sets and reads its velocity as { x, y }'
    )
    self:check(
        near(edge[1], 30 - math.rad(90) * 10, 1e-3) and near(edge[2], 0, 1e-3),
        'getPointVelocity adds the turn of a 2D body, as for a 3D one'
    )
    self:check(
        body.physics.getLinearVelocity == nil
            and body.physics.setLinearVelocity == nil
            and body.physics.getPosition == nil,
        'A 2D body has one name for each call (no getLinearVelocity, setLinearVelocity, getPosition)'
    )
    body.physics:setVelocity({ 0, 0 })
    body.physics:setAngularVelocity(0)
    body.physics:teleport({ 50, 60 }, 45)
    ui.physics:update(1 / 60)
    local bx, by, angle = body:getWorldPose()
    local rx, ry, rangle = body:getRenderWorldPose()
    self:check(
        near(bx, 50, 0.01) and near(by, 60, 0.01) and near(angle, 45, 0.01),
        'teleport takes a position table and a rotation, as in 3D'
    )
    self:check(
        near(rx, bx, 0.01) and near(ry, by, 0.01) and near(rangle, angle, 0.01),
        'getRenderWorldPose matches the world pose of a body that was just placed'
    )
    world:release()
end

local function queries3D(self, backend)
    local world = newWorld()
    local physics = world:createPhysics({ unitsPerMeter = 1, gravity = 0, backend = backend })
    local box =
        world:create('Body3D', { name = 'Crate', bodyType = 'Static', position = { 0, 0, 0 } })
    world:create('Collider3D', { shape = 'Box', size = { 2, 2, 2 } }, box)
    local ball =
        world:create('Body3D', { name = 'Ball', bodyType = 'Static', position = { 6, 0, 0 } })
    world:create('Collider3D', { shape = 'Sphere', size = { 2, 2, 2 } }, ball)
    physics:update(1 / 60)
    local label = ' (' .. physics.backendName .. ')'
    self:check(
        #box.physics.shapes == 1
            and near(box.physics.shapes[1].raw:getGeometry():getHalfExtents().x, 1),
        'A Collider3D shapes its body when it is created, before any node update' .. label
    )
    local inside, outside = physics:overlapPoint({ 0.9, 0, 0 }), physics:overlapPoint({ 1.2, 0, 0 })
    self:check(
        #inside == 1 and inside[1] == box and #outside == 0,
        'overlapPoint returns the node whose collider holds the point' .. label
    )
    -- Distance 2 to both surfaces; the corner case has overlapping bounds but no contact.
    local near_ = physics:overlapSphere({ 3, 0, 0 }, 2.05)
    local far = physics:overlapSphere({ 3, 0, 0 }, 1.95)
    local corner = physics:overlapSphere({ 1.8, 1.8, 0 }, 1)
    self:check(
        #near_ == 2 and #far == 0 and #corner == 0,
        'overlapSphere is exact, not by bounding boxes' .. label
    )
    local both = physics:overlapBox({ 3, 0, 0 }, { 8, 1, 1 })
    local only = physics:overlapBox({ 3, 0, 0 }, { 8, 1, 1 }, function(body)
        return body.node == ball
    end)
    self:check(
        #both == 2 and #only == 1 and only[1] == ball,
        'overlapBox finds every body once and passes bodies to the filter' .. label
    )
    local hits = physics:raycastAll({ -5, 0, 0 }, { 10, 0, 0 })
    self:check(
        #hits == 2
            and hits[1].node == box
            and hits[2].node == ball
            and hits[1].fraction < hits[2].fraction
            and near(hits[2].position[1], 5, 0.01),
        'raycastAll returns every crossed body, nearest first' .. label
    )
    world:release()
end

function Module.run(self)
    renderPoses(self)
    queries3D(self, 'oimo')
    queries3D(self, 'jolt')
    plane(self)
end

return Module
