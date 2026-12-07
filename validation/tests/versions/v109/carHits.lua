-- multiplayerCars: car-to-car hits in the 'soft' and 'owner' collision modes, through a real
-- client hosted in this process (the server and the client simulate in two worlds).
local Module = {}

-- Hosts with `collisions`, sits the player in a car and drives it at full throttle towards a
-- parked server car 14 m ahead. Returns the session, the server car's id and a `frame` function.
local function setup(self, collisions, port, distance)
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
        x = car.x + math.sin(heading) * (distance or 14),
        z = car.z + math.cos(heading) * (distance or 14),
        heading = car.heading,
    })
    model.getDriver = function()
        return nil
    end
    session.testScene = scene
    return session, id, frame, car
end

-- Ends a hosted session: a server and a client left running would share the machine with the
-- next test and change its timing.
local function finish(session)
    session:leave()
    session.testScene:release()
end

function Module.run(self)
    -- 'soft': the struck car gets the equal-mass share of the hit, not the pusher's speed.
    local session, id, frame = setup(self, 'soft', 47300 + os.time() % 200)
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
    self:check(
        peak > 3 and peak < 14,
        'A car struck by a client-driven car leaves at the equal-mass speed (peak '
            .. string.format('%.1f', peak)
            .. ' m/s)'
    )
    self:check(#session.server.game.cars[id].dents.dents > 0, 'The struck car shows a dent')
    finish(session)

    -- 'owner': the server car is lent to the client of a player driving close to it ...
    session, id, frame = setup(self, 'owner', 47500 + os.time() % 200)
    local game = session.server.game
    for _ = 1, 30 do
        frame()
    end
    local player = game.server:getAuthority(game.playerCars[session.client.client.playerId])
    self:check(
        game.loans[id] ~= nil and game.server:getAuthority(id) == player,
        'A server car near a driving player is lent to that player'
    )
    self:check(
        session.client.bodies[id] and session.client.bodies[id].mode == 'dynamic',
        'The lent car is simulated by the driver client'
    )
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
    self:check(
        peakLent > 3 and peakLent < peakPlayer + 3,
        ('A lent car is pushed in the driver world (%.1f m/s from a car at %.1f m/s)'):format(
            peakLent,
            peakPlayer
        )
    )
    session.client.input = function()
        return {}
    end
    -- ... and comes back when the driver leaves.
    session:changeCar()
    for _ = 1, 150 do
        frame()
    end
    self:check(
        game.loans[id] == nil and game.server:getAuthority(id) == nil,
        'The lent car goes back to the server'
    )
    self:check(
        game.bodies[id].mode == 'dynamic',
        'The returned car is simulated by the server again'
    )
    finish(session)
end

-- A ram at 40 m/s: the struck car gets the equal-mass share and a dent in both modes, and the
-- car that hit it keeps going instead of stopping against the stand-in.
function Module.fast(self)
    for index, mode in ipairs({ 'soft', 'owner' }) do
        local session, id, frame = setup(self, mode, 47700 + index * 10 + os.time() % 200, 30)
        session.client.input = function()
            return { throttle = 1 }
        end
        local game = session.server.game
        local carId, car = session.client:getCar()
        local heading = math.rad(car.heading)
        session.client.bodies[carId].node.physics:setVelocity({
            math.sin(heading) * 40,
            0,
            math.cos(heading) * 40,
        })
        local peak, hitFrame, kept = 0, nil, 0
        for n = 1, 60 * 4 do
            frame()
            local speed = 0
            for _, bodies in ipairs({ game.bodies, session.client.bodies }) do
                local v = bodies[id].node.physics:getVelocity({})
                speed = math.max(speed, math.sqrt(v[1] ^ 2 + v[3] ^ 2))
            end
            peak = math.max(peak, speed)
            if not hitFrame and speed > 1 then
                hitFrame = n
            end
            -- The hitter's best speed over the ten frames after the hit. A stand-in wall leaves it
            -- near zero; the equal-mass result is about half the ram speed, and how much of it is
            -- left depends on when the server's snapshots arrive between two frames.
            if hitFrame and n <= hitFrame + 10 then
                kept = math.max(kept, select(2, session.client:getCar()).speed)
            end
        end
        local label = mode .. ' (target peak %.1f, hitter %.1f m/s)'
        self:check(
            peak > 12 and peak < 30,
            'A 40 m/s ram sends the struck car off at the equal-mass speed in '
                .. label:format(peak, kept)
        )
        self:check(#game.cars[id].dents.dents > 0, 'A 40 m/s ram dents the struck car in ' .. mode)
        self:check(kept > 5, 'The car that rams keeps going in ' .. mode)
        finish(session)
    end
end

return Module
