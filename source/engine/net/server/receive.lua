-- Server side of the wire: accepts hellos, decodes messages from players and handles disconnects.
-- Bytes come from the network, so every decode goes through Guard (see link/guard.lua).
local Codec = require('../wire.codec')
local Link = require('../link.link')
local P = require('../wire.protocol')
local Ping = require('../link.ping')
local Registry = require('../rpc.registry')
local Guard = require('../link.guard')
local Player = require('./player')
local send = require('./send')

local MAX_QUEUED_INPUTS = 12
local HELLO_TIMEOUT = 5 -- seconds a connected peer may stay silent before its hello
local MAX_PLAYER_ID = 65535 -- ids travel as u16; 0 means "no player"

local Receive = {}

local function removePlayer(self, player)
    self.players[player.id] = nil
    self.peerPlayers[player.peer.id] = nil
    for _, entity in pairs(self.entities) do
        if entity.authority == player then
            entity.authority = nil
            if entity.definition.despawnWithAuthority ~= false then
                self:despawn(entity.id)
            end
        end
    end
    local writer = Codec.writer()
    writer:u8(P.PLAYER_LEAVE)
    writer:u16(player.id)
    for _, other in pairs(self.players) do
        send(other, writer, P.RELIABLE)
    end
    self.playerRemoved:emit(player)
    self:refreshAdvertisement()
end

-- Ids count up so a recent id is not handed out again at once; past the u16 range they wrap to
-- the lowest free one.
function Receive.allocatePlayerId(self)
    local id = self.nextPlayerId
    if id > MAX_PLAYER_ID then
        id = 1
        while self.players[id] do
            id = id + 1
        end
    end
    self.nextPlayerId = id + 1
    return id
end

local function handleHello(self, peer, reader)
    local version = reader:u8()
    local name = reader:string()
    local link = Link.new(peer, self.conditions)
    local function reject(reason)
        local writer = Codec.writer()
        writer:u8(P.REJECT)
        writer:string(reason)
        link:send(writer:finish(), P.RELIABLE)
        link:update(1e9)
        peer:disconnect(1, 'later')
    end
    if version ~= P.VERSION then
        return reject('Protocol version mismatch')
    end
    if self:getPlayerCount() >= self.maxPlayers then
        return reject('Server is full')
    end
    -- Names are unique among connected players, ignoring case (options.uniqueNames = false to allow
    -- duplicates).
    if self.options.uniqueNames ~= false then
        local wanted = name:lower()
        for _, other in pairs(self.players) do
            if other.name:lower() == wanted then
                return reject('The name "' .. name .. '" is already taken')
            end
        end
    end
    local player = setmetatable({
        id = Receive.allocatePlayerId(self),
        name = name,
        peer = peer,
        link = link,
        server = self,
        inputs = {},
        lastInput = nil,
        lastReceivedSeq = 0,
        lastAppliedSeq = 0,
        ping = Ping.new(),
        known = {},
        sent = {},
        data = {},
        ready = false,
    }, Player)
    self.players[player.id] = player
    self.peerPlayers[peer.id] = player

    local writer = Codec.writer()
    writer:u8(P.WELCOME)
    writer:u16(player.id)
    writer:u8(self.tickRate)
    writer:u8(self.snapshotRate)
    writer:f64(self.time)
    writer:u32(self.tick)
    local others = {}
    for _, other in pairs(self.players) do
        if other ~= player then
            others[#others + 1] = other
        end
    end
    writer:u16(#others)
    for _, other in ipairs(others) do
        writer:u16(other.id)
        writer:string(other.name)
    end
    send(player, writer, P.RELIABLE)

    local join = Codec.writer()
    join:u8(P.PLAYER_JOIN)
    join:u16(player.id)
    join:string(player.name)
    for _, other in ipairs(others) do
        send(other, join, P.RELIABLE)
    end
    self.playerAdded:emit(player)
    local ids = {}
    for id in pairs(self.entities) do
        ids[#ids + 1] = id
    end
    table.sort(ids)
    for _, id in ipairs(ids) do
        self:sendSpawn(player, self.entities[id])
    end
    if self.replication then
        self.replication:sendAll(player)
    end
    player.ready = true
    self:refreshAdvertisement()
end

local function handleInput(player, reader)
    local count = reader:u8()
    for _ = 1, count do
        local seq = reader:u32()
        local input = reader:value()
        if seq > player.lastReceivedSeq then
            player.lastReceivedSeq = seq
            player.inputs[#player.inputs + 1] = { seq = seq, input = input }
            if #player.inputs > MAX_QUEUED_INPUTS then
                table.remove(player.inputs, 1)
            end
        end
    end
end

local function handleClientState(self, player, reader)
    for _ = 1, reader:u16() do
        local entity = self.entities[reader:u32()]
        if entity and entity.authority == player and entity.definition.clientAuthoritative then
            local definition = entity.definition
            local state = Registry.readState(definition, reader)
            local ok, reason = true, nil
            if definition.validate then
                -- Seconds since the last accepted state: the longest a legal move could take.
                local results, _, called = Guard.call(
                    definition.validate,
                    entity.object,
                    state,
                    self.time - (entity.lastStateTime or self.time),
                    player
                )
                -- A validator that fails cannot vouch for the state: reject it.
                ok, reason = results[1], results[2]
                if not called then
                    ok, reason = false, 'validator error'
                end
            end
            if ok == false then
                self.stateRejected:emit(player, entity.object, reason)
            else
                Registry.apply(definition, entity.object, state)
                entity.lastStateTime = self.time
            end
        elseif entity then
            Registry.readState(entity.definition, reader)
        else
            return
        end
    end
end

local function handleMessage(self, player, data)
    local reader = Codec.reader(data)
    local kind = reader:u8()
    if kind == P.INPUT then
        handleInput(player, reader)
    elseif kind == P.CLIENT_STATE then
        handleClientState(self, player, reader)
    elseif kind == P.PING then
        local writer = Codec.writer()
        writer:u8(P.PONG)
        writer:f64(reader:f64())
        send(player, writer, P.UNRELIABLE)
    elseif kind == P.PONG then
        player.ping:reply(reader:f64())
    elseif kind == P.REMOTE then
        local remote = self.remotes[reader:string()]
        local args, count = reader:values()
        if remote and remote.serverHandler then
            remote.serverHandler(player, unpack(args, 1, count))
        end
    elseif kind == P.REQUEST then
        local id = reader:u32()
        local remote = self.remotes[reader:string()]
        local args, count = reader:values()
        local results, resultCount = {}, 0
        if remote and remote.requestHandler then
            -- A failing handler still answers (with nothing) so the client is not left waiting.
            results, resultCount = Guard.call(remote.requestHandler, player, unpack(args, 1, count))
        end
        local writer = Codec.writer()
        writer:u8(P.RESPONSE)
        writer:u32(id)
        writer:values(results, math.min(resultCount, 255))
        send(player, writer, P.RELIABLE)
    end
end

-- Handles one message from a player. The bytes come from the network, so a message that fails to
-- decode must not take the server down (see guard.lua); a player that keeps sending them is
-- disconnected.
local function receiveMessage(self, player, data)
    local _, drop = Guard.receive(player, player.name, self.time, handleMessage, self, player, data)
    if drop and self.players[player.id] == player then
        self:kick(player, 'Too many invalid messages')
    end
end

function Receive.poll(self)
    for event in self.host:poll() do
        if event.type == 'connect' then
            self.greeting[event.peer.id] = { peer = event.peer, since = self.time }
        elseif event.type == 'receive' then
            local player = self.peerPlayers[event.peer.id]
            if event.channel == P.RELIABLE and event.data:byte(1) == P.HELLO then
                self.greeting[event.peer.id] = nil
                if not player then
                    local ok = Guard.receive(
                        {},
                        'a new peer',
                        self.time,
                        handleHello,
                        self,
                        event.peer,
                        Codec.reader(event.data:sub(2))
                    )
                    if not ok then
                        event.peer:disconnect(1, 'later')
                    end
                end
            elseif player then
                player.link:receive(event.data, event.channel, function(data)
                    if self.players[player.id] == player then
                        receiveMessage(self, player, data)
                    end
                end)
            end
        elseif event.type == 'disconnect' then
            self.greeting[event.peer.id] = nil
            local player = self.peerPlayers[event.peer.id]
            if player then
                removePlayer(self, player)
            end
        end
    end
end

-- Disconnects peers that connected but sent no hello in time: they would hold a slot forever.
function Receive.dropSilent(self)
    for id, waiting in pairs(self.greeting) do
        if self.time - waiting.since > HELLO_TIMEOUT then
            self.greeting[id] = nil
            waiting.peer:disconnect(1, 'now')
        end
    end
end

return Receive
