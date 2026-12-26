-- The player's side of a room: the connection, the other players as plain capsules, health, kills,
-- the killcam and the roster. The arena is never replicated: every machine runs its own copy, and
-- the remotes carry what players do. Other players' shots are launched here as ordinary pellets
-- (so bullet holes, dust and blood appear for everyone); only the shooter's machine reports the
-- damage, and the server decides.
local Net = require('source.engine.net')

local NetClient = { className = 'NetClient' }
NetClient.__index = NetClient

local SEND_INTERVAL = 1 / 20
local FLAG_FLASHLIGHT = 1
local KILLCAM_DISTANCE = 4.2

local function lerpAngle(a, b, t)
    local delta = (b - a + 180) % 360 - 180
    return a + delta * t
end

-- state: the game state (content). options: address, port, name.
function NetClient.new(state, options)
    local self = setmetatable({
        state = state,
        events = state.events,
        world = state.world,
        peers = {}, -- player id -> peer
        roster = {}, -- list of { id, name, kills, deaths, ping }
        names = {},
        health = Config.player.maxHealth or 100,
        alive = true,
        killcam = nil,
        sendTimer = 0,
        feed = {}, -- recent kills for the killfeed
        status = 'connecting',
        connections = {}, -- game event listeners, removed again on release
    }, NetClient)
    local client = Net.Client.new({}, { address = options.address, port = options.port, name = options.name })
    self.client = client
    self.remoteState = client:remote('state'):unreliable()
    self.remoteShot = client:remote('shot')
    self.remoteHit = client:remote('hit')
    client.connected:connect(function()
        self.status = 'connected'
        self.id = client.playerId
        self.events:emit('netConnected')
    end)
    client.disconnected:connect(function(reason)
        self.status = 'disconnected'
        self.reason = reason
        self.events:emit('netDisconnected', reason)
    end)

    self.remoteState:onClient(function(id, x, y, z, yaw, pitch, flags)
        local peer = self:peer(id)
        peer.target = { x, y, z }
        peer.yawTarget, peer.pitch = yaw, pitch
        peer.flashlight = (flags or 0) % 2 == FLAG_FLASHLIGHT
        if not peer.pos then
            peer.pos, peer.yaw = { x, y, z }, yaw
        end
    end)
    client:remote('shot'):onClient(function(id, ox, oy, oz, yaw, pitch, seed)
        local cfg = Config.shotgun
        local shot = {
            source = 'remote',
            shooter = id,
            origin = { ox, oy, oz },
            yaw = yaw,
            pitch = pitch,
            seed = seed,
            directions = Ballistics.pellets(yaw, pitch, cfg.spread, cfg.pellets, seed),
        }
        state.combat:launch(shot)
        self.events:emit('remoteShot', shot, id)
    end)
    client:remote('health'):onClient(function(id, health)
        local peer = self.peers[id]
        if peer then
            peer.health = health
        end
        if id == self.id then
            local lost = self.health - health
            self.health = health
            if lost > 0 then
                self.events:emit('damaged', lost, health)
            end
            self.events:emit('healthChanged', health)
        end
    end)
    client:remote('kill'):onClient(function(killer, victim, x, y, z, yaw, pitch)
        self:onKill(killer, victim, { x, y, z }, yaw, pitch)
    end)
    client:remote('respawn'):onClient(function(id, x, y, z, yaw)
        self:onRespawn(id, { x, y, z }, yaw)
    end)
    client:remote('roster'):onClient(function(list)
        self:onRoster(list)
    end)

    -- Damage is summed per victim over one shot and reported when the last pellet has landed.
    self.hitHandler = function(hit)
        local shot = hit.shot
        if shot.source ~= 'local' then
            return
        end
        local id = self:ownerOf(hit.node)
        if id then
            shot.victims = shot.victims or {}
            shot.victims[id] = (shot.victims[id] or 0) + hit.damage
            self.events:emit('playerHit', id, hit)
        end
    end
    local function listen(name, callback)
        self.connections[#self.connections + 1] = self.events:on(name, callback)
    end
    listen('pelletHit', self.hitHandler)
    listen('shotResolved', function(shot)
        if shot.source == 'local' and shot.victims and self.alive then
            for id, damage in pairs(shot.victims) do
                self.remoteHit:fireServer(id, math.min(120, math.floor(damage + 0.5)))
            end
        end
    end)
    listen('shot', function(shot)
        if shot.source == 'local' and self.alive and client:isConnected() then
            self.remoteShot:fireServer(shot.origin[1], shot.origin[2], shot.origin[3], shot.yaw, shot.pitch, shot.seed)
        end
    end)
    client:connect()
    return self
end

-- The player id of a hit node: a capsule named Remote<id>, or one of its children.
function NetClient:ownerOf(node)
    local current = node
    while current do
        local name = current.name
        if name and name:sub(1, 6) == 'Remote' then
            return tonumber(name:sub(7))
        end
        current = current.parent
    end
end

function NetClient:peer(id)
    local peer = self.peers[id]
    if peer then
        return peer
    end
    local world, size = self.world, Config.player
    local body = world:create('Body3D', {
        name = 'Remote' .. id,
        bodyType = 'Kinematic',
        position = { 0, -100, 0 },
    })
    body:setAttribute('Surface', 'flesh')
    world:create('Collider3D', { name = 'Shape', shape = 'Capsule', size = { size.radius * 2, size.height, size.radius * 2 } }, body)
    local visual = world:create('Node3D', { name = 'Visual' }, body)
    world:create('Mesh3D', {
        name = 'Body',
        shape = 'Capsule',
        size = { size.radius * 2, size.height, size.radius * 2 },
        color = { 0.55, 0.16, 0.12 },
        lightInfluence = 1,
    }, visual)
    -- A pale "face" block so the facing direction reads, and the torch other players can see.
    world:create('Mesh3D', {
        name = 'Face',
        shape = 'Box',
        size = { 0.34, 0.14, 0.12 },
        position = { 0, size.height / 2 - size.eyeHeight + 0.3 + 0.1, size.radius },
        color = { 0.85, 0.8, 0.65 },
        lightInfluence = 0.7,
    }, visual)
    local eye = size.eyeHeight - size.height / 2
    peer = {
        id = id,
        body = body,
        visual = visual,
        torch = world:create('SpotLight3D', {
            name = 'Torch',
            position = { 0.15, eye - 0.1, 0.2 },
            color = { 255, 240, 210 },
            brightness = 8,
            range = 36,
            radius = 11,
            castShadow = false,
            enabled = false,
        }, visual),
        health = 100,
        eye = eye,
    }
    self.peers[id] = peer
    return peer
end

function NetClient:dropPeer(id)
    local peer = self.peers[id]
    if peer then
        peer.body:destroy()
        self.peers[id] = nil
    end
end

function NetClient:onRoster(list)
    local roster, seen = {}, {}
    for i = 1, #list, 5 do
        local id = list[i]
        roster[#roster + 1] = { id = id, name = list[i + 1], kills = list[i + 2], deaths = list[i + 3], ping = list[i + 4] }
        self.names[id] = list[i + 1]
        seen[id] = true
    end
    self.roster = roster
    for id in pairs(self.peers) do
        if not seen[id] then
            self:dropPeer(id)
        end
    end
    self.events:emit('netRoster', roster)
end

function NetClient:nameOf(id)
    return self.names[id] or ('Player ' .. tostring(id))
end

function NetClient:onKill(killerId, victimId, position, yaw, pitch)
    local entry = { killer = self:nameOf(killerId), victim = self:nameOf(victimId), mine = killerId == self.id, died = victimId == self.id, age = 0 }
    self.feed[#self.feed + 1] = entry
    if #self.feed > 5 then
        table.remove(self.feed, 1)
    end
    self.events:emit('netKill', entry)
    local peer = self.peers[victimId]
    if peer then
        peer.dead = true
        peer.visual.visible = false
        peer.body.physics:teleport({ 0, -100, 0 })
        peer.torch.enabled = false
    end
    if victimId == self.id then
        self.alive = false
        self.state.controls.blocked = true
        self.killcam = { killer = killerId, name = self:nameOf(killerId), position = position, yaw = yaw, pitch = pitch, time = 0 }
        self.events:emit('died', killerId)
    end
end

function NetClient:onRespawn(id, position, yaw)
    if id == self.id then
        local state = self.state
        self.alive, self.killcam, self.health = true, nil, Config.player.maxHealth or 100
        state.player.node.physics:teleport(position)
        state.player.node.physics:setVelocity({ 0, 0, 0 })
        state.look.yaw, state.look.pitch = yaw, 0
        state.weapon.ammo, state.weapon.state = Config.shotgun.capacity, 'ready'
        state.controls.blocked = state.tutorial and state.tutorial.open or false
        self.events:emit('ammoChanged', state.weapon.ammo)
        self.events:emit('healthChanged', self.health)
        self.events:emit('respawned')
    else
        local peer = self:peer(id)
        peer.dead = false
        peer.visual.visible = true
        peer.pos, peer.target = { position[1], position[2], position[3] }, { position[1], position[2], position[3] }
        peer.yaw, peer.yawTarget = yaw, yaw
    end
end

function NetClient:isConnected()
    return self.client:isConnected()
end

-- Receives, and sends the player's pose 20 times a second.
function NetClient:update(dt)
    local client = self.client
    if client.host then
        client:update(dt)
    end
    if not client:isConnected() then
        return
    end
    self.sendTimer = self.sendTimer - dt
    if self.sendTimer <= 0 then
        self.sendTimer = SEND_INTERVAL
        local state = self.state
        local p = state.player.node.position
        local flags = state.flashlight.on and FLAG_FLASHLIGHT or 0
        self.remoteState:fireServer(p[1], p[2], p[3], state.camera:aimYaw(), state.camera:aimPitch(), flags)
    end
end

-- After the camera: moves the capsules smoothly and runs the killcam.
function NetClient:lateUpdate(dt)
    local blend = 1 - math.exp(-16 * dt)
    for _, peer in pairs(self.peers) do
        if peer.pos and not peer.dead then
            for i = 1, 3 do
                peer.pos[i] = peer.pos[i] + (peer.target[i] - peer.pos[i]) * blend
            end
            peer.yaw = lerpAngle(peer.yaw, peer.yawTarget, blend)
            peer.body.physics:teleport({ peer.pos[1], peer.pos[2], peer.pos[3] })
            peer.visual.rotation = { 0, peer.yaw, 0 }
            peer.torch.rotation = { peer.pitch or 0, 0, 0 }
            peer.torch.enabled = peer.flashlight == true
        end
    end
    for _, entry in ipairs(self.feed) do
        entry.age = entry.age + dt
    end
    while self.feed[1] and self.feed[1].age > 6 do
        table.remove(self.feed, 1)
    end
    local cam = self.killcam
    if cam then
        cam.time = cam.time + dt
        -- Look at whoever shot you from the front, a few meters away, while you wait to respawn.
        local peer = self.peers[cam.killer]
        local eye = peer and peer.pos and { peer.pos[1], peer.pos[2] + peer.eye, peer.pos[3] } or cam.position
        local yaw = peer and peer.yaw or cam.yaw
        local r = math.rad(yaw)
        local node = self.state.camera.node
        node.position = { eye[1] + math.sin(r) * KILLCAM_DISTANCE, eye[2] + 0.3, eye[3] + math.cos(r) * KILLCAM_DISTANCE }
        node.rotation = { -3, yaw + 180, 0 }
        node.fov = 70
        self.state.camera.rig.position = node.position
        self.state.camera.rig.rotation = node.rotation
    end
    self.state.viewmodel.pivot.visible = self.alive
end

function NetClient:release()
    for id in pairs(self.peers) do
        self:dropPeer(id)
    end
    for _, connection in ipairs(self.connections) do
        connection:disconnect()
    end
    self.state.viewmodel.pivot.visible = true
    self.state.controls.blocked = false
    pcall(self.client.disconnect, self.client)
end

return NetClient
