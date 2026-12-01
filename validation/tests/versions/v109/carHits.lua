-- multiplayerCars: car-to-car hits in the 'server' and 'owner' collision modes, through a real
-- client hosted in this process (the server and the client simulate in two worlds).
local Module = {}

-- Hosts with `collisions`, sits the player in a car and drives it at full throttle towards a
-- parked server car 14 m ahead. Returns the session, the server car's id and a `frame` function.
local function setup(self, collisions, port)
    local scene = require('source.runtime.application').new(self.manager, 'multiplayerCars')
    scene:load()
    local session = scene.demo
    session:host('Tester', port, { separate = false, collisions = collisions })
    session.server.game.bot.sightRadius = 0
    local function frame()
        scene:update(1 / 60, 1 / 60)
        scene:draw()
    end
    for _ = 1, 150 do
        frame()
    end
    session:changeCar()
    for _ = 1, 30 do
        frame()
    end
    local _, car = session.client:getCar()
    local heading = math.rad(car.heading)
    local model, id = session.server.game:spawnCar({
        x = car.x + math.sin(heading) * 14,
        z = car.z + math.cos(heading) * 14,
        heading = car.heading,
    })
    model.getDriver = function()
        return nil
    end
    return session, id, frame, car
end

function Module.run(self)
    -- 'server': the struck car gets the equal-mass share of the hit, not the pusher's speed.
    local session, id, frame = setup(self, 'server', 47300 + os.time() % 200)
    session.client.input = function()
        return { throttle = 1 }
    end
    local dummy = session.server.game.bodies[id]
    local peak = 0
    for _ = 1, 60 * 4 do
        frame()
        local v = dummy.node.physics:getVelocity({})
        peak = math.max(peak, math.sqrt(v[1] ^ 2 + v[3] ^ 2))
    end
    self:check(peak > 3 and peak < 14, 'A car struck by a client-driven car leaves at the equal-mass speed (peak ' .. string.format('%.1f', peak) .. ' m/s)')
    self:check(#session.server.game.cars[id].dents.dents > 0, 'The struck car shows a dent')

    -- 'owner': the server car is lent to the client of a player driving close to it ...
    session, id, frame = setup(self, 'owner', 47500 + os.time() % 200)
    local game = session.server.game
    for _ = 1, 30 do
        frame()
    end
    local player = game.server:getAuthority(game.playerCars[session.client.client.playerId])
    self:check(game.loans[id] ~= nil and game.server:getAuthority(id) == player, 'A server car near a driving player is lent to that player')
    self:check(session.client.bodies[id] and session.client.bodies[id].mode == 'dynamic', 'The lent car is simulated by the driver client')
    -- Driving into it is a solver contact in the driver's world (both cars are dynamic bodies
    -- there): the lent car is pushed along but never flung faster than the car that hits it.
    session.client.input = function()
        return { throttle = 1 }
    end
    local lent, peakLent, peakPlayer = session.client.bodies[id], 0, 0
    for _ = 1, 60 * 4 do
        frame()
        local v = lent.node.physics:getVelocity({})
        peakLent = math.max(peakLent, math.sqrt(v[1] ^ 2 + v[3] ^ 2))
        peakPlayer = math.max(peakPlayer, select(2, session.client:getCar()).speed)
    end
    self:check(peakLent > 3 and peakLent < peakPlayer + 3, ('A lent car is pushed in the driver world (%.1f m/s from a car at %.1f m/s)'):format(peakLent, peakPlayer))
    session.client.input = function()
        return {}
    end
    -- ... and comes back when the driver leaves.
    session:changeCar()
    for _ = 1, 150 do
        frame()
    end
    self:check(game.loans[id] == nil and game.server:getAuthority(id) == nil, 'The lent car goes back to the server')
    self:check(game.bodies[id].mode == 'dynamic', 'The returned car is simulated by the server again')
end

return Module
