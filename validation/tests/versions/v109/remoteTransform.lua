-- RemoteTransform3D: copies its pose onto a target that stays elsewhere in the hierarchy.
local World = require('source.engine.world.world')
local Module = {}

local function near(a, b)
    return math.abs(a[1] - b[1]) < 1e-4
        and math.abs(a[2] - b[2]) < 1e-4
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

    -- A source elsewhere in the tree: the node itself no longer matters.
    local other = world:create('Node3D', { position = { 0, 0, 40 } })
    local free = world:create('RemoteTransform3D', {
        source = other,
        target = follower,
        updateRotation = false,
        updateScale = false,
    })
    world:updateNodes(1 / 60)
    self:check(
        near(follower:getWorldPosition(), { 0, 0, 40 }),
        'A source node replaces the pose of the RemoteTransform3D itself'
    )

    -- The late pass: a processed node created later still moves before the copy is made.
    local mover = world:create('Node3D', { position = { 0, 0, 0 } })
    local late = world:create('RemoteTransform3D', { source = mover, target = other })
    mover.update = function(node)
        node.position = { 7, 8, 9 }
    end
    mover:setProcess(true)
    free.enabled, remote.enabled = false, false
    world:updateNodes(1 / 60)
    self:check(
        near(other:getWorldPosition(), { 7, 8, 9 }),
        'The copy runs after the other processed nodes, so it is not a frame late'
    )
    late:destroy()

    remote.enabled = true
    remote.target = arm
    self:check(remote:apply() == false, 'An ancestor is refused as a target')
    remote.target = remote
    self:check(remote:apply() == false, 'The node itself is refused as a target')

    -- A Camera3D keeps its rotation as a look direction; the copy must still give it the
    -- source's orientation (it was mirrored).
    local camera = world:create('Camera3D', {})
    local head = world:create('Node3D', { position = { 3, 4, 5 }, rotation = { 20, 30, 0 } })
    world:create('RemoteTransform3D', { source = head, target = camera, updateScale = false })
    remote.enabled = false
    world:updateNodes(1 / 60)
    local a, b = head:getWorldMatrix(), camera:getWorldMatrix()
    local same = true
    for _, i in ipairs({ 1, 2, 3, 5, 6, 7, 9, 10, 11 }) do
        same = same and math.abs(a[i] - b[i]) < 1e-4
    end
    self:check(same, 'A Camera3D target gets the orientation of the source')
end

return Module
