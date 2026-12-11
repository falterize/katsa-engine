-- RemoteTransform3D: copies its pose onto a target that stays elsewhere in the hierarchy.
local World = require('source.engine.world.world')
local Module = {}

local function near(a, b)
    return math.abs(a[1] - b[1]) < 1e-4 and math.abs(a[2] - b[2]) < 1e-4
        and math.abs(a[3] - b[3]) < 1e-4
end

function Module.run(self)
    local world = World.new(self.manager.resources:scope())
    local arm = world:create('Node3D', { position = { 10, 0, 0 }, rotation = { 0, 90, 0 } })
    local hand = world:create('Node3D', { position = { 0, 5, 0 } }, arm)
    local follower = world:create('Node3D', { position = { 1, 2, 3 }, scale = { 2, 2, 2 } })
    local remote = world:create('RemoteTransform3D', {
        target = follower,
        updateScale = false,
    }, hand)

    world:updateNodes(1 / 60)
    self:check(
        near(follower:getWorldPosition(), hand:getWorldPosition()) and follower.parent ~= hand,
        'The target follows the world position without becoming a child'
    )
    self:check(
        near(follower.scale, { 2, 2, 2 }),
        'A component that is not selected keeps its value'
    )

    arm.position = { 20, 0, 0 }
    world:updateNodes(1 / 60)
    self:check(
        near(follower:getWorldPosition(), hand:getWorldPosition()),
        'The target keeps following when the source moves'
    )

    remote.enabled = false
    arm.position = { 30, 0, 0 }
    world:updateNodes(1 / 60)
    self:check(
        not near(follower:getWorldPosition(), hand:getWorldPosition()),
        'A disabled node leaves the target alone'
    )

    local p = follower.position
    local before = { p[1], p[2], p[3] }
    remote.enabled, remote.useGlobal, remote.updatePosition = true, false, false
    remote.rotation = { 0, 45, 0 }
    world:updateNodes(1 / 60)
    self:check(
        near(follower.rotation, { 0, 45, 0 }) and near(follower.position, before),
        'Local mode copies the selected local components only'
    )

    remote.target = arm
    self:check(remote:apply() == false, 'An ancestor is refused as a target')
    remote.target = remote
    self:check(remote:apply() == false, 'The node itself is refused as a target')
end

return Module
