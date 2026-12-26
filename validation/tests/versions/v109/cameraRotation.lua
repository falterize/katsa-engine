-- A Camera3D reads `rotation` like every Node3D: the same numbers give the same orientation, so a
-- node parented to the camera (a weapon, a flashlight) points where the camera looks, and a camera
-- parented to a turning node follows it. Positive pitch looks down, positive yaw turns left.
local Module = {}

local function near(a, b, tolerance)
    return math.abs(a - b) <= (tolerance or 1e-4)
end

local function newWorld()
    local Resources = require('source.engine.core.resources')
    local World3D = require('source.engine.world.world')
    return World3D.new(
        Resources.new(require('validation.tests.fixtures.manifest')),
        require('source.engine.graphics.lighting.defaults').create()
    )
end

local function sameDirection(a, b)
    return near(a[1], b[1]) and near(a[2], b[2]) and near(a[3], b[3])
end

function Module.run(self)
    local world = newWorld()
    local rotation = { 20, 35, 0 }
    local camera = world:create('Camera3D', { position = { 1, 2, 3 }, rotation = rotation })
    local node = world:create('Node3D', { position = { 1, 2, 3 }, rotation = rotation })
    camera:update(640, 360)
    local look = node:getWorldCFrame():lookVector()
    self:check(
        sameDirection(camera.forward, look),
        'A Camera3D and a Node3D with the same rotation look the same way'
    )
    self:check(
        camera.forward[2] < 0 and camera.forward[1] < 0,
        'Positive pitch looks down and positive yaw turns left, for a camera too'
    )

    -- A node in front of the camera, parented to it, is drawn in the middle of the screen.
    local held = world:create('Node3D', { name = 'Held', position = { 0, 0, 10 } }, camera)
    local x, y = camera:project(held:getWorldPosition())
    self:check(
        near(x, 320, 0.01) and near(y, 180, 0.01),
        ('A child 10 m in front of the camera is at the screen centre (%.2f, %.2f)'):format(x, y)
    )

    -- A camera on a turning rig looks along the rig.
    local rig =
        world:create('Node3D', { name = 'Rig', position = { 0, 1, 0 }, rotation = rotation })
    local onRig = world:create('Camera3D', { name = 'OnRig' }, rig)
    onRig:update(640, 360)
    self:check(
        sameDirection(onRig.forward, rig:getWorldCFrame():lookVector()),
        'A camera under a rotated node looks where the node looks'
    )

    -- getLookRotation gives numbers that can be written back.
    local copy = world:create('Camera3D', { rotation = camera:getLookRotation() })
    copy:update(640, 360)
    self:check(
        sameDirection(copy.forward, camera.forward),
        'getLookRotation written back to rotation keeps the view'
    )

    -- look and move use screen directions.
    local free = world:create('Camera3D', { position = { 0, 0, 0 } })
    free:update(640, 360)
    free:look(30, 0, 1)
    free:update(640, 360)
    self:check(free.forward[1] > 0.4, 'look with a positive dx turns right (toward +X)')
    free:look(0, 20, 1)
    free:update(640, 360)
    self:check(free.forward[2] < -0.3, 'look with a positive dy looks down')
    free.rotation = { 0, 40, 0 }
    free:update(640, 360)
    local before = free:getWorldPosition()
    free:move(0, 1, 0, 1, 2)
    local after = free:getWorldPosition()
    local dx, dz = after[1] - before[1], after[3] - before[3]
    self:check(
        near(dx, free.forward[1] * 2, 1e-3) and near(dz, free.forward[3] * 2, 1e-3),
        'move forward goes along the direction the camera looks'
    )
    world:release()
end

return Module
