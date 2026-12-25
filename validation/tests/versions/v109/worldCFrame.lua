-- Pose properties of Node3D: `cframe` (local) and `worldCFrame`, plus keep-world reparenting.
local Node = require('source.engine.nodes')
local CFrame = require('source.engine.math.cframe')
local Module = {}

local function near(a, b)
    return math.abs(a[1] - b[1]) < 1e-4
        and math.abs(a[2] - b[2]) < 1e-4
        and math.abs(a[3] - b[3]) < 1e-4
end

function Module.run(self)
    local world = Node.new('World3D', {})
    local arm = Node.new('Node3D', { position = { 10, 0, 0 }, rotation = { 0, 90, 0 } }, world)
    local part = Node.new('Node3D', { scale = { 2, 2, 2 } }, arm)
    part.worldCFrame = CFrame.new(5, 6, 7)
    self:check(
        near(part:getWorldPosition(), { 5, 6, 7 }) and near(part.scale, { 2, 2, 2 }),
        'The worldCFrame property moves the node in world space and keeps its scale'
    )
    local pose = part.cframe
    part.cframe = pose
    self:check(
        near(part:getWorldPosition(), { 5, 6, 7 }),
        'The cframe property round-trips the local pose'
    )
    part:setParent(world, { keepWorldTransform = true })
    self:check(
        near(part:getWorldPosition(), { 5, 6, 7 }) and part.parent == world,
        'Detaching with keepWorldTransform leaves the node where it was'
    )
    part:setParent(arm)
    self:check(
        not near(part:getWorldPosition(), { 5, 6, 7 }),
        'A plain setParent keeps the local pose, so the node moves with the new parent'
    )
end

return Module
