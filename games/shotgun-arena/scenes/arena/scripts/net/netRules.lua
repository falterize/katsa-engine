-- The game rules on the server: who is in the room, their health, kills and deaths, and when a
-- dead player comes back. It owns a Net.Server and talks to the clients only through remotes, so
-- nothing about the arena itself is replicated: every machine simulates its own world and the
-- remotes carry what players do (their pose, their shots) and what the server decides (damage,
-- deaths, respawns). Clients report hits and the server checks them (a living victim, a plausible
-- amount, a rate limit); it does not simulate the pellets.
--
-- Remotes (server -> clients unless noted):
--   state   unreliable, client -> server -> others: id, x, y, z, yaw, pitch, flags
--   shot    client -> server -> others: id, ox, oy, oz, yaw, pitch, seed
--   hit     client -> server: victimId, damage
--   health  everyone: id, health
--   kill    everyone: killerId, victimId, killer eye x, y, z, yaw, pitch (the killcam's viewpoint)
--   respawn everyone: id, x, y, z, yaw
--   roster  everyone: a flat list of id, name, kills, deaths, ping
local Net = require('source.engine.net')

local NetRules = { className = 'NetRules' }
NetRules.__index = NetRules

local MAX_DAMAGE = 120 -- one shot cannot hurt more than this
local HIT_INTERVAL = 0.12 -- seconds between two hit reports of one shooter on one victim
local FLAG_ALIVE_LIMIT = 255

local function finite(value, limit)
    return type(value) == 'number' and value == value and math.abs(value) <= limit
end

-- options: port, name, maxPlayers, spawns (a list of { x, y, z, yaw }), health, respawnTime.
function NetRules.new(options)
    local self = setmetatable({
        options = options,
        spawns = options.spawns or { { 0, 2, 0, 0 } },
        maxHealth = options.health or 100,
        respawnTime = options.respawnTime or 3,
        records = {}, -- player id -> record
        time = 0,
        rosterTimer = 0,
        lastHit = {},
    }, NetRules)
    local server = Net.Server.new({}, {
        port = options.port,
        maxPlayers = options.maxPlayers or 8,
        simulate = options.simulate,
    })
    self.server = server
    self.remoteState = server:remote('state'):unreliable()
    self.remoteShot = server:remote('shot')
    self.remoteHit = server:remote('hit')
    self.remoteHealth = server:remote('health')
    self.remoteKill = server:remote('kill')
    self.remoteRespawn = server:remote('respawn')
    self.remoteRoster = server:remote('roster')

    server.playerAdded:connect(function(player)
        local record = {
            id = player.id,
            name = tostring(player.name or ('Player' .. player.id)):sub(1, 16),
            health = self.maxHealth,
            alive = true,
            kills = 0,
            deaths = 0,
            x = 0, y = 0, z = 0, yaw = 0, pitch = 0,
            player = player,
        }
        self.records[player.id] = record
        self:sendRoster()
    end)
    server.playerRemoved:connect(function(player)
        self.records[player.id] = nil
        self:sendRoster()
    end)

    self.remoteState:onServer(function(player, x, y, z, yaw, pitch, flags)
        local record = self.records[player.id]
        if not record or not (finite(x, 500) and finite(y, 500) and finite(z, 500) and finite(yaw, 100000) and finite(pitch, 100000)) then
            return
        end
        record.x, record.y, record.z, record.yaw, record.pitch = x, y, z, yaw, pitch
        self.remoteState:fireOthers(player, player.id, x, y, z, yaw, pitch, finite(flags, FLAG_ALIVE_LIMIT) and flags or 0)
    end)
    self.remoteShot:onServer(function(player, ox, oy, oz, yaw, pitch, seed)
        local record = self.records[player.id]
        if not record or not record.alive then
            return
        end
        if finite(ox, 500) and finite(oy, 500) and finite(oz, 500) and finite(yaw, 100000) and finite(pitch, 100000) and finite(seed, 2 ^ 31) then
            self.remoteShot:fireOthers(player, player.id, ox, oy, oz, yaw, pitch, seed)
        end
    end)
    self.remoteHit:onServer(function(player, victimId, damage)
        self:onHit(player.id, victimId, damage)
    end)
    return self
end

function NetRules:start()
    self.server:start()
    local ok, problem = pcall(self.server.advertise, self.server, {
        name = self.options.name or 'Shotgun Arena',
        game = 'shotgun-arena',
    })
    if not ok then
        katsa.log.write('warn', 'LAN advertisement unavailable: ' .. tostring(problem))
    end
    return self
end

function NetRules:stop()
    self.server:stop()
end

function NetRules:onHit(shooterId, victimId, damage)
    local shooter, victim = self.records[shooterId], self.records[victimId]
    if not (shooter and victim and shooter.alive and victim.alive) or shooterId == victimId then
        return
    end
    if not finite(damage, MAX_DAMAGE) or damage <= 0 then
        return
    end
    local key = shooterId * 4096 + victimId
    if (self.lastHit[key] or -1) + HIT_INTERVAL > self.time then
        return
    end
    self.lastHit[key] = self.time
    victim.health = math.max(0, victim.health - damage)
    self.remoteHealth:fireAll(victimId, victim.health)
    if victim.health <= 0 then
        self:kill(shooter, victim)
    end
end

function NetRules:kill(killer, victim)
    victim.alive = false
    victim.deaths = victim.deaths + 1
    killer.kills = killer.kills + 1
    victim.respawnAt = self.time + self.respawnTime
    self.remoteKill:fireAll(killer.id, victim.id, killer.x, killer.y, killer.z, killer.yaw, killer.pitch)
    self:sendRoster()
end

function NetRules:respawn(record)
    local spawn = self.spawns[math.random(#self.spawns)]
    record.health, record.alive, record.respawnAt = self.maxHealth, true, nil
    self.remoteRespawn:fireAll(record.id, spawn[1], spawn[2], spawn[3], spawn[4] or 0)
    self.remoteHealth:fireAll(record.id, record.health)
end

function NetRules:sendRoster()
    local list = {}
    local ids = {}
    for id in pairs(self.records) do
        ids[#ids + 1] = id
    end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local record = self.records[id]
        local ping = record.player.getPing and record.player:getPing() or 0
        list[#list + 1] = id
        list[#list + 1] = record.name
        list[#list + 1] = record.kills
        list[#list + 1] = record.deaths
        list[#list + 1] = math.floor((ping or 0) * (ping and ping < 5 and 1000 or 1))
    end
    self.remoteRoster:fireAll(list)
end

function NetRules:update(dt)
    self.time = self.time + dt
    self.server:update(dt)
    for _, record in pairs(self.records) do
        if not record.alive and record.respawnAt and self.time >= record.respawnAt then
            self:respawn(record)
        end
    end
    self.rosterTimer = self.rosterTimer - dt
    if self.rosterTimer <= 0 then
        self.rosterTimer = 2
        self:sendRoster() -- also refreshes the pings
    end
end

return NetRules
