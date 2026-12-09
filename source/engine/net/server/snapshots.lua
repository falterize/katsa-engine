-- Server side of state: runs the players' inputs each tick and sends state snapshots.
local Codec = require('../wire.codec')
local Channels = require('../wire.channels')
local P = require('../wire.protocol')
local Registry = require('../rpc.registry')
local send = require('./send')

local MAX_PACKET = 900

local Snapshots = {}

function Snapshots.simulatePlayers(self)
    for _, player in pairs(self.players) do
        local entry = table.remove(player.inputs, 1)
        if entry then
            player.lastInput = entry.input
            player.lastAppliedSeq = entry.seq
        end
        -- With no new input the previous one is held, as a client holding its keys would.
        if player.lastInput ~= nil then
            for _, entity in pairs(self.entities) do
                local definition = entity.definition
                if
                    entity.authority == player
                    and definition.simulate
                    and not definition.clientAuthoritative
                then
                    definition.simulate(entity.object, player.lastInput, self.tickDelta)
                end
            end
        end
    end
end

-- Entities with a `relevant` filter appear and disappear per player as the filter changes.
local function refreshRelevance(self, player)
    for _, entity in pairs(self.entities) do
        local relevant = entity.definition.relevant
        if relevant then
            local visible = relevant(player, entity.object)
            if visible and not player.known[entity.id] then
                self:sendSpawn(player, entity)
            elseif not visible and player.known[entity.id] then
                local writer = Codec.writer()
                writer:u8(P.DESPAWN)
                writer:u32(entity.id)
                send(player, writer, P.RELIABLE)
                player.known[entity.id], player.sent[entity.id] = nil, nil
            end
        end
    end
end

function Snapshots.sendSnapshots(self, keyframe)
    for _, player in pairs(self.players) do
        if player.ready then
            refreshRelevance(self, player)
            local writer, count, body = Codec.writer(), 0, nil
            local function begin()
                writer = Codec.writer()
                writer:u8(P.SNAPSHOT)
                writer:u32(self.tick)
                writer:f64(self.time)
                writer:u32(player.lastAppliedSeq)
                body, count = Codec.writer(), 0
            end
            local function flush()
                if count > 0 then
                    writer:u16(count)
                    local data = writer:finish() .. body:finish()
                    player.link:send(data, Channels.state())
                    self.snapshotsSent = (self.snapshotsSent or 0) + 1
                end
                begin()
            end
            begin()
            local ids = {}
            for id in pairs(self.entities) do
                ids[#ids + 1] = id
            end
            table.sort(ids)
            local size = 0
            for _, id in ipairs(ids) do
                local entity = self.entities[id]
                local definition = entity.definition
                local owned = entity.authority == player and definition.clientAuthoritative
                if player.known[id] and not owned then
                    local state = Registry.capture(definition, entity.object)
                    local previous = player.sent[id]
                    if
                        keyframe
                        or not previous
                        or not Registry.sameState(definition, state, previous)
                    then
                        player.sent[id] = state
                        body:u32(id)
                        Registry.writeState(definition, body, state)
                        count = count + 1
                        size = size + 24 + #definition.parsedFields * 8
                        if size > MAX_PACKET then
                            flush()
                            size = 0
                        end
                    end
                end
            end
            flush()
        end
    end
end

-- Once a second for the first seconds a player is connected: how many snapshot packets were sent,

return Snapshots
