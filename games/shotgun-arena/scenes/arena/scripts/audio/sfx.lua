-- Sound effects, all driven by game events. Short sounds come from small pools of `Sound` nodes so
-- quick repeats overlap; each play gets a little random pitch so repeats never sound identical.
-- Spatial sounds (impacts, breaks, casings) sit at the place they happen.
local Sfx = { className = 'Sfx' }
Sfx.__index = Sfx

local FILES = {
    shot = { file = 'shot', volume = 1.0, pool = 4 },
    pump = { file = 'pump', volume = 0.8, pool = 2 },
    shell = { file = 'shell', volume = 0.7, pool = 3 },
    empty = { file = 'empty', volume = 0.8, pool = 2 },
    hit = { file = 'hit', volume = 0.7, pool = 6, spatial = true },
    hitmarker = { file = 'hitmarker', volume = 0.5, pool = 3 },
    crash = { file = 'crash', volume = 1.0, pool = 4, spatial = true },
    step = { file = 'step', volume = 0.4, pool = 3 },
    land = { file = 'land', volume = 0.8, pool = 2 },
    jump = { file = 'jump', volume = 0.5, pool = 2 },
    ricochet = { file = 'ricochet', volume = 0.5, pool = 4, spatial = true },
    pickup = { file = 'pickup', volume = 0.6, pool = 2, spatial = true },
}

function Sfx.new(state)
    local world = state.world
    local self = setmetatable({ state = state, pools = {}, music = nil, hitCooldown = 0 }, Sfx)
    self.group = world:create('SoundGroup', { name = 'Effects', volume = 1 })
    self.musicGroup = world:create('SoundGroup', { name = 'Music', volume = 0.35 })
    for name, def in pairs(FILES) do
        local pool = { index = 1 }
        for i = 1, def.pool do
            pool[i] = world:create('Sound', {
                name = 'Sfx_' .. name,
                source = 'shared://audio/' .. def.file .. '.wav',
                volume = def.volume,
                spatial = def.spatial or false,
                minDistance = 8,
                maxDistance = 120,
                group = self.group,
            })
        end
        self.pools[name] = pool
    end
    self.music = world:create('Sound', {
        name = 'Music',
        source = 'shared://audio/music.wav',
        looped = true,
        volume = 0.6,
        group = self.musicGroup,
    })
    self.music:play()

    local events = state.events
    events:on('shot', function()
        self:play('shot', nil, 0.95, 1.05)
    end)
    events:on('flashlight', function()
        self:play('empty', nil, 1.6, 1.8)
    end)
    events:on('remoteShot', function(shot)
        self:play('shot', shot.origin, 0.9, 1.1)
    end)
    events:on('pump', function()
        self:play('pump')
    end)
    events:on('shellLoaded', function()
        self:play('shell', nil, 0.92, 1.12)
    end)
    events:on('dryFire', function()
        self:play('empty')
    end)
    events:on('landed', function(speed)
        if speed > 3 then
            self:play('land', nil, 0.9, 1.1)
        end
    end)
    events:on('jumped', function()
        self:play('jump')
    end)
    events:on('footstep', function(sprinting)
        self:play('step', nil, sprinting and 1.1 or 0.9, sprinting and 1.3 or 1.1)
    end)
    events:on('pelletHit', function(hit)
        if hit.target then
            if self.hitCooldown <= 0 then
                self:play('hit', hit.position, 0.9, 1.2)
                self:play('hitmarker', nil, 0.95, 1.1)
                self.hitCooldown = 0.04
            end
        end
    end)
    events:on('ricochet', function(position)
        self:play('ricochet', position, 0.8, 1.4)
    end)
    events:on('targetDestroyed', function(target, center)
        self:play('crash', center, 0.85, 1.1)
        self:play('pickup', center, 1, 1.2)
    end)
    events:on('casingLanded', function(position)
        self:play('shell', position, 1.2, 1.6)
    end)
    return self
end

function Sfx:play(name, position, low, high)
    local pool = self.pools[name]
    local sound = pool[pool.index]
    pool.index = pool.index % #pool + 1
    if position then
        sound.position = position
    end
    sound.playbackSpeed = (low or 1) + math.random() * ((high or 1) - (low or 1))
    sound:stop()
    sound:play()
end

function Sfx:update(dt)
    self.hitCooldown = math.max(0, self.hitCooldown - dt)
end

function Sfx:release() end

return Sfx
