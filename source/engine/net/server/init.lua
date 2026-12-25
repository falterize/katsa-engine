-- Authoritative game server. Owns the entities, simulates player input at a fixed tick and sends
-- state snapshots to every client.
--
--   local server = Net.Server.new(context, { port = 7777 })
--   server:define('Avatar', { create = ..., fields = { 'position:vec2' }, simulate = ... })
--   server.playerAdded:connect(function(player) server:spawn('Avatar', {}, player) end)
--   server:start()
--   -- every frame: server:update(dt)
local Codec = require('../wire.codec')
local Conditions = require('../link.conditions')
local P = require('../wire.protocol')
local Registry = require('../rpc.registry')
local Remote = require('../rpc.remote')
local Replication = require('../replication')
local Signal = require('../../core.signal')
local Entities = require('./entities')
local Receive = require('./receive')
local Snapshots = require('./snapshots')
local send = require('./send')

local Server = {}
Server.__index = Server

Entities.install(Server)

function Server.new(context, options)
    options = options or {}
    -- Both rates travel as one byte in the welcome message.
    for _, key in ipairs({ 'tickRate', 'snapshotRate' }) do
        local rate = options[key]
        assert(
            rate == nil or rate % 1 == 0 and rate >= 1 and rate <= 255,
            key .. ' must be a whole number from 1 to 255'
        )
    end
    local self = setmetatable({
        context = context,
        options = options,
        registry = Registry.new(),
        tickRate = options.tickRate or 60,
        snapshotRate = options.snapshotRate or 20,
        maxPlayers = options.maxPlayers or 16,
        players = {},
        peerPlayers = {},
        greeting = {}, -- transport peers waiting for their hello (peer id -> peer, since)
        entities = {},
        remotes = {},
        pendingRequests = 0,
        nextPlayerId = 1,
        nextNetId = 1,
        tick = 0,
        time = 0,
        accumulator = 0,
        -- Simulated network conditions shared by every player's link (see conditions.lua).
        conditions = Conditions.new(options.simulate),
        playerAdded = Signal.new(),
        playerRemoved = Signal.new(),
        ticked = Signal.new(),
        -- (player, object, reason): a client-reported state failed the definition's validate.
        stateRejected = Signal.new(),
    }, Server)
    self.tickDelta = 1 / self.tickRate
    self.snapshotEvery = math.max(1, math.floor(self.tickRate / self.snapshotRate + 0.5))
    self.keyframeEvery = self.tickRate -- one full refresh per second repairs lost snapshots
    return self
end

function Server:define(kind, definition)
    return self.registry:define(kind, definition)
end

-- The simulated network conditions of every connection (Conditions: latency, jitter, loss).
-- Turns on node replication for `world` (the World3D node or its runtime world; see
-- replication/init.lua). Call before start().
function Server:replicate(world, options)
    world = world._world or world
    self.replication = Replication.Server.new(self, world, options)
    return self.replication
end

function Server:getConditions()
    return self.conditions
end

function Server:remote(name)
    local remote = self.remotes[name]
    if not remote then
        remote = Remote.new(self, name)
        self.remotes[name] = remote
    end
    return remote
end

function Server:start()
    local net = katsa.net
    self.host = net.listen({ port = self.options.port or 0, maxPeers = self.maxPlayers + 4 })
    self.port = self.options.port
    if self.options.advertise then
        self:advertise(self.options.advertise)
    end
    return self
end

-- Announces this server on the local network. info: { name = 'Room', game = 'Cars', ... }.
function Server:advertise(info)
    self.advertiseInfo = info
    self.announcer = self.announcer or katsa.net.lan.announce({ port = self.options.discoveryPort })
    self:refreshAdvertisement()
end

function Server:refreshAdvertisement()
    if self.announcer then
        local info = self.advertiseInfo
        local fields = {
            info.name or 'Katsa server',
            tostring(self.port),
            tostring(self:getPlayerCount()),
            tostring(self.maxPlayers),
            info.game or '',
        }
        self.announcer:setInfo(table.concat(fields, '|'))
    end
end

function Server:getPlayerCount()
    local count = 0
    for _ in pairs(self.players) do
        count = count + 1
    end
    return count
end

function Server:getPlayers()
    local list = {}
    for _, player in pairs(self.players) do
        list[#list + 1] = player
    end
    table.sort(list, function(a, b)
        return a.id < b.id
    end)
    return list
end

-- Disconnects a player. `reason` (text) is shown to them: the client's `disconnected` signal
-- fires with it. They may join again afterwards.
function Server:kick(player, reason)
    if type(reason) == 'string' then
        local writer = Codec.writer()
        writer:u8(P.REJECT)
        writer:string(reason)
        send(player, writer, P.RELIABLE)
        player.link:update(1e9)
    end
    player.peer:disconnect(type(reason) == 'number' and reason or 1, 'later')
end

function Server:poll()
    Receive.poll(self)
end

function Server:logRate(dt)
    if next(self.players) == nil then
        self.rateTimer, self.rateAge = 0, 0
        return
    end
    self.rateTimer = (self.rateTimer or 0) + dt
    self.rateAge = (self.rateAge or 0) + dt
    if self.rateTimer < 1 then
        return
    end
    local seconds, count = self.rateTimer, self.snapshotsSent or 0
    self.rateTimer, self.snapshotsSent = 0, 0
    if self.rateAge < 12 then
        katsa.log.log(
            ('Server sent %d snapshot packets in %.1f s (rate %d Hz)'):format(
                count,
                seconds,
                self.snapshotRate
            ),
            'Net'
        )
    end
end

-- Advances the server by `dt` seconds of wall time: network, fixed ticks, snapshots.
function Server:update(dt)
    self:poll()
    Receive.dropSilent(self)
    self:logRate(dt)
    self.accumulator = math.min(self.accumulator + dt, self.tickDelta * 5)
    while self.accumulator >= self.tickDelta do
        self.accumulator = self.accumulator - self.tickDelta
        self.tick = self.tick + 1
        self.time = self.time + self.tickDelta
        Snapshots.simulatePlayers(self)
        self.ticked:emit(self.tickDelta)
        if self.tick % self.snapshotEvery == 0 then
            Snapshots.sendSnapshots(self, self.tick % self.keyframeEvery == 0)
            if self.replication then
                self.replication:step()
            end
        end
    end
    for _, player in pairs(self.players) do
        if player.ready and player.ping:isDue(dt) then
            local writer = Codec.writer()
            writer:u8(P.PING)
            writer:f64(player.ping:stamp())
            send(player, writer, P.UNRELIABLE)
        end
        player.link:update(dt)
    end
    if self.announcer then
        self.announcer:update()
    end
    self.host:flush()
end

function Server:stop()
    if self.announcer then
        self.announcer:close()
        self.announcer = nil
    end
    if self.host then
        self.host:close()
        self.host = nil
    end
    for _, entity in pairs(self.entities) do
        if entity.definition.destroy then
            entity.definition.destroy(entity.object)
        end
    end
    self.entities, self.players, self.peerPlayers, self.greeting = {}, {}, {}, {}
end

return Server
