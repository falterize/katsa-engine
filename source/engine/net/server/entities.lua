-- Server entities: spawning, despawning, authority and remote calls to one player.
local Codec = require('../wire.codec')
local P = require('../wire.protocol')
local Registry = require('../rpc.registry')
local send = require('./send')

local Entities = {}

function Entities.install(Server)
    function Server:sendRemote(player, name, count, args)
        local writer = Codec.writer()
        writer:u8(P.REMOTE)
        writer:string(name)
        writer:values(args, count)
        local remote = self.remotes[name]
        send(player, writer, remote and remote.channel or P.RELIABLE)
    end

    -- Spawns an entity of a defined kind and replicates it. `args` reaches create() on every
    -- machine (must be serializable). `authority` is the Player whose input drives it, or nil.
    function Server:spawn(kind, args, authority)
        local definition = self.registry:get(kind)
        local netId = self.nextNetId
        self.nextNetId = netId + 1
        local object = definition.create(self.context, args or {}, netId)
        local entity = {
            id = netId,
            kind = kind,
            definition = definition,
            object = object,
            args = args or {},
            authority = authority,
            sent = {},
        }
        self.entities[netId] = entity
        for _, player in pairs(self.players) do
            if player.ready then
                self:sendSpawn(player, entity)
            end
        end
        return object, netId
    end

    function Server:sendSpawn(player, entity)
        local definition = entity.definition
        if definition.relevant and not definition.relevant(player, entity.object) then
            return
        end
        local writer = Codec.writer()
        writer:u8(P.SPAWN)
        writer:u32(entity.id)
        writer:string(entity.kind)
        writer:u16(entity.authority and entity.authority.id or 0)
        writer:value(entity.args)
        Registry.writeState(definition, writer, Registry.capture(definition, entity.object))
        send(player, writer, P.RELIABLE)
        player.known[entity.id] = true
    end

    function Server:findEntity(objectOrId)
        if type(objectOrId) == 'number' then
            return self.entities[objectOrId]
        end
        for _, entity in pairs(self.entities) do
            if entity.object == objectOrId then
                return entity
            end
        end
    end

    function Server:getNetId(object)
        local entity = self:findEntity(object)
        return entity and entity.id
    end

    function Server:despawn(objectOrId)
        local entity = self:findEntity(objectOrId)
        if not entity then
            return
        end
        self.entities[entity.id] = nil
        local writer = Codec.writer()
        writer:u8(P.DESPAWN)
        writer:u32(entity.id)
        for _, player in pairs(self.players) do
            if player.known[entity.id] then
                player.known[entity.id] = nil
                player.sent[entity.id] = nil
                send(player, writer, P.RELIABLE)
            end
        end
        if entity.definition.destroy then
            entity.definition.destroy(entity.object)
        end
    end

    -- Hands an entity to another player (or nil for the server). The new authority's input drives
    -- `simulate` from then on; every client that knows the entity is told, so a car's driver can
    -- change while it keeps its state.
    function Server:setAuthority(objectOrId, player)
        local entity = self:findEntity(objectOrId)
        if not entity or entity.authority == player then
            return entity ~= nil
        end
        entity.authority = player
        local writer = Codec.writer()
        writer:u8(P.AUTHORITY)
        writer:u32(entity.id)
        writer:u16(player and player.id or 0)
        for _, other in pairs(self.players) do
            if other.known[entity.id] then
                other.sent[entity.id] = nil -- resend the full state to everyone
                send(other, writer, P.RELIABLE)
            end
        end
        return true
    end

    function Server:getAuthority(objectOrId)
        local entity = self:findEntity(objectOrId)
        return entity and entity.authority
    end
end

return Entities
