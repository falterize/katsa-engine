-- Client side of the wire: decodes what the server sends (welcome, spawns, snapshots, remotes).
-- Bytes come from the network, so every decode goes through Guard (see link/guard.lua).
local Codec = require('../wire.codec')
local P = require('../wire.protocol')
local Registry = require('../rpc.registry')
local Guard = require('../link.guard')
local State = require('./state')
local send = require('./send')

local noteServerTime, removeEntity = State.noteServerTime, State.removeEntity

local Receive = {}

local function handleWelcome(self, reader)
    self.playerId = reader:u16()
    self.tickRate = reader:u8()
    self.snapshotRate = reader:u8()
    local serverTime = reader:f64()
    reader:u32()
    self.tickDelta = 1 / self.tickRate
    self.snapshotEvery = math.max(1, math.floor(self.tickRate / self.snapshotRate + 0.5))
    noteServerTime(self, serverTime + self:getPing() / 2000)
    for _ = 1, reader:u16() do
        local id = reader:u16()
        self.players[id] = { id = id, name = reader:string() }
    end
    self.localPlayer = { id = self.playerId, name = self.options.name or 'Player', isLocal = true }
    self.players[self.playerId] = self.localPlayer
    self.state = 'connected'
    self.connected:emit(self.localPlayer)
end

local function handleSpawn(self, reader)
    local netId = reader:u32()
    local kind = reader:string()
    local authorityId = reader:u16()
    local args = reader:value()
    local definition = self.registry:get(kind)
    local state = Registry.readState(definition, reader)
    if self.entities[netId] then
        removeEntity(self, netId)
    end
    local object = definition.create(self.context, args, netId)
    Registry.apply(definition, object, state)
    local entity = {
        id = netId,
        kind = kind,
        definition = definition,
        object = object,
        authorityId = authorityId,
        buffer = { { time = self:getServerTime(), state = state } },
        local_ = authorityId == self.playerId,
    }
    self.entities[netId] = entity
    self.entitySpawned:emit(object, kind, netId, entity.local_)
end

local function replay(self, entity, ack)
    local definition = entity.definition
    for seq = ack + 1, self.inputSeq do
        local input = self.pending[seq]
        if input ~= nil and definition.simulate then
            definition.simulate(entity.object, input, self.tickDelta)
        end
    end
end

local function handleSnapshot(self, reader)
    local tick = reader:u32()
    local serverTime = reader:f64()
    local ack = reader:u32()
    noteServerTime(self, serverTime)
    -- Diagnostics for choppy remote motion: the wall time between snapshots and how far the server
    -- clock jumped in that time. A gap far above the snapshot period means the data arrived late.
    local now = katsa.timer.getTime()
    local last = self.lastSnapshotAt
    self.lastSnapshotAt = now
    if last then
        -- Smoothed deviation of the arrival spacing from the snapshot period.
        local period = 1 / (self.snapshotRate or 20)
        self.jitter = self.jitter + (math.abs(now - last - period) - self.jitter) * 0.1
    end
    if last and now - last > State.SLOW_SNAPSHOT_GAP then
        katsa.log.warn(
            ('Snapshot gap: %.0f ms since the previous one (server tick +%d, %.0f ms of server time)'):format(
                (now - last) * 1000,
                tick - (self.lastSnapshotTick or tick),
                (serverTime - (self.lastSnapshotTime or serverTime)) * 1000
            ),
            'Net',
            false
        )
    end
    self.lastSnapshotTick, self.lastSnapshotTime = tick, serverTime
    self.snapshotsReceived = (self.snapshotsReceived or 0) + 1
    for _ = 1, reader:u16() do
        local entity = self.entities[reader:u32()]
        if not entity then
            -- Spawn not received yet (reliable arrives later than a snapshot): skip the rest.
            return
        end
        local state = Registry.readState(entity.definition, reader)
        local definition = entity.definition
        if entity.local_ and definition.simulate and not definition.clientAuthoritative then
            -- Server state at input `ack`, then everything the server has not processed yet.
            Registry.apply(definition, entity.object, state)
            replay(self, entity, ack)
        elseif not (entity.local_ and definition.clientAuthoritative) then
            local buffer = entity.buffer
            buffer[#buffer + 1] = { time = serverTime, state = state }
            while #buffer > 2 and buffer[2].time < serverTime - State.BUFFER_SECONDS do
                table.remove(buffer, 1)
            end
        end
    end
    for seq in pairs(self.pending) do
        if seq <= ack then
            self.pending[seq] = nil
        end
    end
end

local function handleMessage(self, data)
    local reader = Codec.reader(data)
    local kind = reader:u8()
    if kind == P.WELCOME then
        handleWelcome(self, reader)
    elseif kind == P.REJECT then
        self.rejection = reader:string()
    elseif kind == P.SPAWN then
        handleSpawn(self, reader)
    elseif kind == P.DESPAWN then
        removeEntity(self, reader:u32())
    elseif kind == P.AUTHORITY then
        local entity = self.entities[reader:u32()]
        local id = reader:u16()
        if entity then
            entity.authorityId = id
            entity.local_ = id == self.playerId
            -- Restart interpolation from what is on screen so nothing jumps.
            entity.buffer = {
                {
                    time = self:getServerTime(),
                    state = Registry.capture(entity.definition, entity.object),
                },
            }
            self.authorityChanged:emit(entity.object, id, entity.local_)
        end
    elseif kind == P.SNAPSHOT then
        handleSnapshot(self, reader)
    elseif kind == P.PING then
        local writer = Codec.writer()
        writer:u8(P.PONG)
        writer:f64(reader:f64())
        send(self, writer, P.UNRELIABLE)
    elseif kind == P.PONG then
        self.ping:reply(reader:f64())
    elseif kind == P.PLAYER_JOIN then
        local player = { id = reader:u16(), name = reader:string() }
        self.players[player.id] = player
        self.playerJoined:emit(player)
    elseif kind == P.PLAYER_LEAVE then
        local player = self.players[reader:u16()]
        if player then
            self.players[player.id] = nil
            self.playerLeft:emit(player)
        end
    elseif kind == P.NODES then
        if self.replication then
            self.replication:apply(reader:value())
        end
    elseif kind == P.REMOTE then
        local remote = self.remotes[reader:string()]
        local args, count = reader:values()
        if remote and remote.clientHandler then
            remote.clientHandler(unpack(args, 1, count))
        end
    elseif kind == P.RESPONSE then
        local id = reader:u32()
        local callback = self.requests[id]
        self.requests[id] = nil -- one answer per request
        if callback then
            local args, count = reader:values()
            callback(unpack(args, 1, count))
        end
    end
end

-- Handles one message from the server. A message that cannot be decoded is dropped (see
-- guard.lua); a server that keeps sending them is left.
function Receive.receiveMessage(self, data)
    local _, drop = Guard.receive(self, 'the server', self.clock, handleMessage, self, data)
    if drop and self.host then
        self.rejection = 'Too many invalid messages from the server'
        self:disconnect()
    end
end

return Receive
