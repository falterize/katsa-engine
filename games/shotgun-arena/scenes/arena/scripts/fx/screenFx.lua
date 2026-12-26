-- Screen-space juice. One full-screen shader whose uniforms are driven every frame: radial blur
-- when moving fast, chromatic aberration and a warm flash on shots, a vignette, and an optional PS1
-- look (F5). Also pushes the glow of the Environment up for a moment on each shot, so the muzzle
-- light blooms.
local ScreenFx = { className = 'ScreenFx' }
ScreenFx.__index = ScreenFx

function ScreenFx.new(state)
    local ui = state.world2D
    local self = setmetatable({
        state = state,
        speed = 0,
        aberration = 0,
        flash = 0,
        pulse = 0,
        retro = 1,
        retroOn = true, -- the PS1 look is the default; F5 switches to the modern one
        values = {},
    }, ScreenFx)
    self.node = ui:create('Shader2D', {
        name = 'ScreenFx',
        shaderPath = 'scene://shaders/screenFx.glsl',
        position = { 0, 0, 0, 0 },
        size = { 1, 0, 1, 0 },
        zIndex = -10,
        backgroundTransparency = 1,
        shaderTransparency = 1,
        shaderLayer = 'Screen',
        uniforms = self.values,
    }, ui.content)
    self.node.visible = os.getenv('SHOTGUN_NOFX') == nil
    state.events:on('shot', function()
        self.aberration = 1
        self.flash = 1
        self.pulse = 1
        self.speed = math.max(self.speed, 0.5)
    end)
    state.events:on('landed', function(speed)
        self.aberration = math.max(self.aberration, Mathx.clamp(speed / 14, 0, 1))
        self.speed = math.max(self.speed, Mathx.clamp(speed / 20, 0, 0.7))
    end)
    state.events:on('targetDestroyed', function()
        self.aberration = math.max(self.aberration, 0.5)
    end)
    return self
end

function ScreenFx:update(dt)
    local state = self.state
    local body = state.player
    if state.scene.input.map:justPressed('toggleRetro') then
        self.retroOn = not self.retroOn
        Atmosphere.setStyle(state.environment, self.retroOn and 'psx' or 'modern')
    end
    self.retro = self.retro + ((self.retroOn and 1 or 0) - self.retro) * Mathx.damp(10, dt)
    local moving = Mathx.clamp((body.horizontalSpeed - 7) / 6, 0, 1)
    local airborne = body.grounded and 0 or Mathx.clamp(math.abs(body.node.physics:getVelocity({})[2]) / 20, 0, 0.6)
    local target = math.max(moving * 0.45, airborne)
    self.speed = self.speed + (target - self.speed) * Mathx.damp(target > self.speed and 6 or 4, dt)
    self.aberration = math.max(0, self.aberration - dt * 4.5)
    self.flash = math.max(0, self.flash - dt * 10)
    self.pulse = math.max(0, self.pulse - dt * 6)
    local v = self.values
    v.speed, v.aberration, v.flash, v.pulse = self.speed, self.aberration, self.flash, self.pulse
    v.retro, v.vignette = self.retro, 0.3 + self.pulse * 0.2
    self.node.uniforms = v
    local glow = state.environment.glow
    glow.intensity = (self.retroOn and 0.4 or 0.55) + self.flash * 0.5
end

function ScreenFx:release()
    self.node:destroy()
end

return ScreenFx
