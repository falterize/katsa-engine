-- Game client. Mirrors the server's entities, predicts the local player's input and
-- interpolates everything else.
--
--   local client = Net.Client.new(context, { address = '127.0.0.1', port = 7777, name = 'Ann' })
--   client:define('Avatar', sameDefinitionAsServer)
--   client.inputProvider = function() return { moveX = 1 } end
--   client:connect()
--   -- every frame: client:update(dt)
--
local Codec = require('../wire.codec')
local Link = require('../link.link')
local Conditions = require('../link.conditions')
local P = require('../wire.protocol')
local Ping = require('../link.ping')
local Registry = require('../rpc.registry')
local Remote = require('../rpc.remote')
local Replication = require('../replication')
local Signal = require('../../core.signal')
local Input = require('./input')
local Interpolate = require('./interpolate')
local Receive = require('./receive')
local State = require('./state')
local send = require('./send')

local Client = {}
Client.__index = Client

function Client.new(context, options)
    options = options or {}
    return setmetatable({
        context = context,
        options = options,
        registry = Registry.new(),
        state = 'idle',
        players = {},
        entities = {},
        remotes = {},
        requests = {},
        nextRequest = 1,
        pending = {},
        inputSeq = 0,
        accumulator = 0,
        clock = 0,
        timeOffset = nil,
        -- The delay is the buffer between the newest snapshot and the drawn moment. It adapts
        -- between a floor of about one snapshot period and `maxInterpolationDelay` from the
        -- measured arrival jitter (option adaptiveDelay = false keeps it fixed).
        interpolationDelay = options.interpolationDelay or 0.1,
        maxInterpolationDelay = options.interpolationDelay or 0.1,
        adaptiveDelay = options.adaptiveDelay ~= false,
        -- How far past the newest snapshot an entity may be extrapolated before it holds still.
        maxExtrapolation = options.maxExtrapolation or 0.06,
        jitter = 0,
        netStats = {},
        ping = Ping.new(),
        conditions = Conditions.new(options.simulate),
        inputProvider = function()
            return {}
        end,
        connected = Signal.new(),
        disconnected = Signal.new(),
        playerJoined = Signal.new(),
        playerLeft = Signal.new(),
        entitySpawned = Signal.new(),
        authorityChanged = Signal.new(),
        entityRemoved = Signal.new(),
        -- (node): a replicated node was created on this client.
        nodeCreated = Signal.new(),
    }, Client)
end

function Client:define(kind, definition)
    return self.registry:define(kind, definition)
end

-- Turns on node replication for `world` (the World3D node or its runtime world; see
-- replication/init.lua). Call before connect().
function Client:replicate(world)
    world = world._world or world
    self.replication = Replication.Client.new(self, world)
    return self.replication
end

function Client:remote(name)
    local remote = self.remotes[name]
    if not remote then
        remote = Remote.new(self, name)
        self.remotes[name] = remote
    end
    return remote
end

function Client:connect()
    assert(self.state == 'idle', 'Client is already connecting')
    self.host = katsa.net.connect({
        address = self.options.address,
        port = self.options.port,
        timeout = self.options.timeout,
    })
    self.link = Link.new(self.host.server, self.conditions)
    self.state = 'connecting'
    return self
end

-- The simulated network conditions of this connection (Conditions: latency, jitter, loss).
function Client:getConditions()
    return self.conditions
end

function Client:isConnected()
    return self.state == 'connected'
end

-- Round trip time in milliseconds, measured through the game link (simulated conditions count).
function Client:getPing()
    return self.ping:get() or (self.host and self.host.server:getPing() or 0)
end

-- Estimated current server time (seconds), smoothed from snapshot timestamps.
function Client:getServerTime()
    return self.timeOffset and self.clock + self.timeOffset or 0
end

function Client:getObject(netId)
    local entity = self.entities[netId]
    return entity and entity.object
end

function Client:sendRemote(_, name, count, args)
    local writer = Codec.writer()
    writer:u8(P.REMOTE)
    writer:string(name)
    writer:values(args, count)
    local remote = self.remotes[name]
    send(self, writer, remote and remote.channel or P.RELIABLE)
end

function Client:sendRequest(name, callback, count, args)
    local id = self.nextRequest
    self.nextRequest = id + 1
    self.requests[id] = callback
    local writer = Codec.writer()
    writer:u8(P.REQUEST)
    writer:u32(id)
    writer:string(name)
    writer:values(args, count)
    send(self, writer, P.RELIABLE)
end

local function sendHello(self)
    local writer = Codec.writer()
    writer:u8(P.HELLO)
    writer:u8(P.VERSION)
    writer:string(self.options.name or 'Player')
    self.link:send(writer:finish(), P.RELIABLE)
end

local function finish(self, reason)
    if self.state == 'disconnected' then
        return
    end
    self.state = 'disconnected'
    for netId in pairs(self.entities) do
        State.removeEntity(self, netId)
    end
    self.disconnected:emit(self.rejection or reason)
end

-- Exposed so tests can drive them without a socket.
Client.interpolateEntities = Interpolate.interpolate
Client.adaptInterpolationDelay = Interpolate.adaptDelay

function Client:getStats()
    local stats, peer = self.netStats, self.host and self.host.server
    stats.ping = peer and peer:getPing() or 0
    stats.loss = peer and peer:getLoss() * 100 or 0
    stats.snapshotsPerSecond = self.measuredRate or 0
    stats.snapshotAge = self.lastSnapshotAt and (katsa.timer.getTime() - self.lastSnapshotAt) * 1000
        or 0
    stats.jitter = self.jitter * 1000
    stats.interpolationDelay = self.interpolationDelay * 1000
    stats.extrapolated = self.extrapolated or 0
    return stats
end

-- Once a second: how many snapshot packets arrived. Logged as info for the first seconds after the
-- connection (to compare with the server's own count) and as a warning whenever it drops far below
-- the snapshot rate, together with ENet's loss estimate and ping.
function Client:logRate(dt)
    if self.state ~= 'connected' then
        return
    end
    self.rateTimer = (self.rateTimer or 0) + dt
    self.rateAge = (self.rateAge or 0) + dt
    if self.rateTimer < 1 then
        return
    end
    local seconds, count = self.rateTimer, self.snapshotsReceived or 0
    self.measuredRate = count / seconds
    self.rateTimer, self.snapshotsReceived = 0, 0
    local expected = (self.snapshotRate or 20) * seconds
    local low = count < expected * 0.75
    if low or self.rateAge < 12 then
        local peer = self.host and self.host.server
        local text = ('Client received %d snapshot packets in %.1f s (expected %.0f), ENet loss %.0f%%, ping %d ms'):format(
            count,
            seconds,
            expected,
            peer and peer:getLoss() * 100 or 0,
            peer and peer:getPing() or 0
        )
        if low then
            katsa.log.warn(text, 'Net', false)
        else
            katsa.log.log(text, 'Net')
        end
    end
end

function Client:update(dt)
    if not self.host then
        return
    end
    self.clock = self.clock + dt
    self.frameDelta = dt
    self:logRate(dt)
    local host = self.host
    for event in host:poll() do
        if event.type == 'connect' then
            sendHello(self)
        elseif event.type == 'receive' then
            self.link:receive(event.data, event.channel, function(data)
                if self.host == host then
                    Receive.receiveMessage(self, data)
                end
            end)
        elseif event.type == 'disconnect' then
            finish(self, event.reason)
        end
        if self.host ~= host then
            -- A handler (the scene leaving after the host went away) already closed the client.
            return
        end
    end
    if self.state == 'connected' then
        self.accumulator = math.min(self.accumulator + dt, self.tickDelta * 5)
        self.tickCount = self.tickCount or 0
        while self.accumulator >= self.tickDelta do
            self.accumulator = self.accumulator - self.tickDelta
            self.tickCount = self.tickCount + 1
            Input.inputTick(self)
            if self.tickCount % self.snapshotEvery == 0 then
                Input.sendOwnedState(self)
            end
        end
        Interpolate.adaptDelay(self, dt)
        Interpolate.interpolate(self)
    end
    if self.state == 'connected' and self.ping:isDue(dt) then
        local writer = Codec.writer()
        writer:u8(P.PING)
        writer:f64(self.ping:stamp())
        send(self, writer, P.UNRELIABLE)
    end
    self.link:update(dt)
    if self.host then
        self.host:flush()
    end
end

function Client:disconnect()
    if self.host then
        self.host.server:disconnect(0, 'now')
        self.host:flush()
        self.host:close()
        self.host = nil
        finish(self, 0)
    end
end

return Client
