-- A car steers with its front wheels and is driven by its rear wheels (needs the real scene).
local Previous = require('validation.tests.versions.v107.physics2D')
local Tests = setmetatable({}, { __index = Previous })
Tests.__index = Tests

function Tests.new(manager)
    return setmetatable(Previous.new(manager), Tests)
end

function Tests:update() end

-- Drives a fresh car 4 s with full throttle and the given steering; returns heading change and
-- distance travelled.
function Tests:drive(detached, steer, netId)
    local Session = getmetatable(self.host.demo).__index
    local PhysicsCar = Session.PhysicsCar
    local spawn = { -12, -40, 0 }
    local model = self.host.package
        :require('scripts.game.carEntity')
        .create(nil, { x = spawn[1], z = spawn[2], heading = spawn[3], detached = detached })
    local body = PhysicsCar.new(self.host.world, model, netId)
    local dt = 1 / 60
    body:setInput({ throttle = 1, steer = steer })
    local startX, startZ, heading = model.x, model.z, model.heading
    local turned = 0
    local last = heading
    for _ = 1, 240 do
        body:step(dt)
        self.host.physics3D:update(dt)
        body:readState()
        local delta = (model.heading - last + 540) % 360 - 180
        turned, last = turned + delta, model.heading
    end
    local distance = math.sqrt((model.x - startX) ^ 2 + (model.z - startZ) ^ 2)
    body:destroy()
    return math.abs(turned), distance
end

function Tests:draw()
    if self.done then
        return
    end
    self.done = true
    self.host = require('source.runtime.application').new(self.manager, 'multiplayerCars')
    self.host:load()
    local whole, wholeDistance = self:drive(0, 1, 90)
    local noFront, noFrontDistance = self:drive(3, 1, 91)
    local noRear, noRearDistance = self:drive(12, 0, 92)
    print(
        ('turn whole %.1f  noFront %.1f  distance %.1f / %.1f / %.1f'):format(
            whole,
            noFront,
            wholeDistance,
            noFrontDistance,
            noRearDistance
        )
    )
    self:check(whole > 20, 'A car with all wheels turns when steered')
    self:check(noFront < whole * 0.25, 'A car without front wheels cannot turn')
    self:check(noRearDistance < wholeDistance * 0.5, 'A car without rear wheels is not driven')
    -- The hull is a few Collider3D pieces under the Body (visible in the Explorer); a front hit
    -- pulls the nose of the front piece in while an untouched piece keeps its points.
    local Session = getmetatable(self.host.demo).__index
    local model = self.host.package
        :require('scripts.game.carEntity')
        .create(nil, { x = -12, z = -40, heading = 0 })
    local body = Session.PhysicsCar.new(self.host.world, model, 93)
    body:step(1 / 60)
    local function frontZ()
        local z = -math.huge
        for _, collider in ipairs(body.colliders) do
            for _, p in ipairs(collider.points) do
                z = math.max(z, p[3])
            end
        end
        return z
    end
    local before, pieces = frontZ(), #body.colliders
    model.dents:addImpact({ x = 0, y = 0.6, z = 2.5, nx = 0, ny = 0, nz = -1, speed = 14 })
    body:step(1 / 60)
    self:check(
        pieces >= 2 and #body.colliders[1].parent.children >= pieces,
        'The hull is several Collider3D nodes under the Body'
    )
    self:check(frontZ() < before - 0.05, 'The nose of the hull is shorter after a front hit')
    self:check(body.colliders[1].status == 'Ready', 'Every hull piece builds a valid collider')
    body:destroy()
    -- One Explorer entry per car: the body and the drawn model are children of the same node.
    local CarView = self.host.package:require('scripts.view.carView')
    local hullModel = self.host.package
        :require('scripts.game.carEntity')
        .create(nil, { x = -12, z = -40, heading = 0 })
    local together = Session.PhysicsCar.new(self.host.world, hullModel, 94)
    local view = CarView.new(self.host, 94, hullModel)
    local container = view.root.parent
    self:check(
        container.name == 'Car94'
            and together.node.parent == container
            and view.root.name == 'Model',
        'A car keeps its Body and Model under one Car node'
    )
    -- Scaling the Car node in the Explorer must not break the body or the view.
    container.scale = { 1.5, 1, 2 }
    local scaled, why = pcall(function()
        together:step(1 / 60)
        self.host.physics3D:update(1 / 60)
        together:readState()
        view:update(1 / 60)
        self.host.world:updateNodes(1 / 60)
    end)
    self:check(
        scaled,
        'Scaling the Car node keeps the body and the view working: ' .. tostring(why)
    )
    -- The scaled model stays on the car instead of being carried away by the scaled parent.
    view:update(1 / 60)
    local at = view.root:pointToWorldSpace({ 0, 0, 0 })
    local dx, dz = at[1] - (hullModel.rx or hullModel.x), at[3] - (hullModel.rz or hullModel.z)
    self:check(
        dx * dx + dz * dz < 1,
        'A scaled Car node keeps the model on the car (offset '
            .. ('%.2f'):format(math.sqrt(dx * dx + dz * dz))
            .. ' m)'
    )
    self:check(
        math.abs(view.root.scale[1] - 1.5) < 1e-6 and math.abs(view.root.scale[3] - 2) < 1e-6,
        'The model takes the Car node scale'
    )
    container.scale = { 1, 1, 1 }
    view:update(1 / 60)
    self:check(
        view.root.scale[1] == 1 and view.root.scale[3] == 1,
        'Resetting the Car node scale resets the model'
    )
    view:destroy()
    self:check(not container.destroyed, 'The car node stays while the body still lives')
    together:destroy()
    self:check(container.destroyed == true, 'The car node goes with its last child')

    -- A passenger boards a car whose root has a non-uniform scale (the owner scaled it in the
    -- Explorer): no shear error, and the walker ends up on the car.
    local world = self.host.world
    local Rider = self.host.package:require('scripts.view.rider')
    local carRoot = world:create(
        'Node3D',
        { name = 'ScaledCar', scale = { 1, 2, 1.5 }, rotation = { 0, 40, 0 } }
    )
    local walker = world:create('Node3D', { name = 'ScaledWalker', position = { 1, 0, 1 } })
    local pivot = world:create('Node3D', { name = 'ScaledPivot' }, walker)
    local rider = Rider.new(world, walker, pivot)
    local ok = pcall(function()
        rider:board(carRoot, 1)
        world._node:getDescendants()
        walker:getWorldMatrix()
    end)
    self:check(ok and walker.parent == carRoot, 'A walker can board a car with a non-uniform scale')
    rider:release(true)
    carRoot:destroy()
    walker:destroy()
    print('PASSED ' .. self.count .. ' v108.7 wheel steering checks')
    katsa.event.quit()
end

return Tests
