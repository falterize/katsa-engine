-- The shotgun's rules as a small state machine: ammo, the pump cycle after each shot, loading shells
-- one by one. It only reads the PlayerCommand and announces what happens through events; it knows
-- nothing about models, sound or particles (the viewmodel, effects and sound listen), which is why
-- the same class can run on a server.
--
-- States:  ready -> pumping -> ready             (a shot starts the pump cycle)
--          ready -> reloadStart -> loading* -> reloadEnd -> ready
-- Events:  shot, pump, dryFire, reloadStart, shellLoaded, reloadEnd, ammoChanged
local Shotgun = { className = 'Shotgun' }
Shotgun.__index = Shotgun

function Shotgun.new(events)
    local cfg = Config.shotgun
    return setmetatable({
        events = events,
        ammo = cfg.capacity,
        reserve = math.huge,
        state = 'ready',
        timer = 0, -- seconds left in the current state
        shots = 0, -- counts shots so each gets its own seed
        seed = os.time() % 100000,
        buffered = 0, -- a trigger pull that came during the pump, remembered briefly
    }, Shotgun)
end

function Shotgun:isBusy()
    return self.state ~= 'ready'
end

function Shotgun:canReload()
    return self.state == 'ready' and self.ammo < Config.shotgun.capacity
end

-- Fires one shot from `origin` along the given look angles. `source` names the shooter (a player id
-- in multiplayer) so listeners can tell shots apart.
function Shotgun:fire(origin, yaw, pitch, source)
    local cfg = Config.shotgun
    self.ammo = self.ammo - 1
    self.shots = self.shots + 1
    self.seed = (self.seed * 1103515245 + 12345 + self.shots) % 2147483647
    local shot = {
        source = source or 'local',
        origin = { origin[1], origin[2], origin[3] },
        yaw = yaw,
        pitch = pitch,
        seed = self.seed,
        directions = Ballistics.pellets(yaw, pitch, cfg.spread * (self.spreadScale or 1), cfg.pellets, self.seed),
    }
    self.state, self.timer = 'pumping', cfg.pumpTime
    self.events:emit('ammoChanged', self.ammo)
    self.events:emit('shot', shot)
    return shot
end

function Shotgun:startReload()
    local cfg = Config.shotgun
    self.state, self.timer = 'reloadStart', cfg.reloadStartTime
    self.events:emit('reloadStart')
end

-- Advances the weapon by `dt` with this frame's command. `aim` is a function that returns the eye
-- position, yaw and pitch of the shot (the camera supplies recoil-adjusted angles).
function Shotgun:update(dt, command, aim)
    local cfg = Config.shotgun
    self.buffered = math.max(0, self.buffered - dt)
    if command.firePressed then
        self.buffered = 0.18
    end
    local wantsFire = command.fire or self.buffered > 0

    if self.state == 'ready' then
        if wantsFire then
            if self.ammo > 0 then
                self.buffered = 0
                self:fire(aim())
            elseif command.firePressed then
                self.events:emit('dryFire')
                self:startReload()
            end
        elseif command.reload and self:canReload() then
            self:startReload()
        elseif self.ammo == 0 then
            self:startReload()
        end
        return
    end

    self.timer = self.timer - dt
    if self.state == 'pumping' then
        if self.timer <= 0 then
            self.state = 'ready'
            self.events:emit('pumpDone')
        elseif not self.pumpAnnounced and self.timer < cfg.pumpTime * 0.55 then
            self.pumpAnnounced = true
            self.events:emit('pump')
        end
        if self.timer <= 0 then
            self.pumpAnnounced = false
        end
    elseif self.state == 'reloadStart' then
        if self.timer <= 0 then
            self.state, self.timer = 'loading', cfg.shellTime
        end
    elseif self.state == 'loading' then
        -- Pulling the trigger interrupts loading when there is at least one shell.
        if wantsFire and self.ammo > 0 then
            self.state, self.timer = 'reloadEnd', 0.12
            self.events:emit('reloadEnd', true)
            return
        end
        if self.timer <= 0 then
            self.ammo = self.ammo + 1
            self.events:emit('shellLoaded', self.ammo)
            self.events:emit('ammoChanged', self.ammo)
            if self.ammo >= cfg.capacity then
                self.state, self.timer = 'reloadEnd', cfg.reloadEndTime
                self.events:emit('reloadEnd', false)
            else
                self.timer = cfg.shellTime
            end
        end
    elseif self.state == 'reloadEnd' then
        if self.timer <= 0 then
            self.state = 'ready'
        end
    end
end

return Shotgun
