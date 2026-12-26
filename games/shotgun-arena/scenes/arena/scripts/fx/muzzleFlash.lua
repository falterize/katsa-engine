-- The flash of a shot: a hot sprite, a brief warm light that lights the arena, sparks and a puff of
-- smoke at the muzzle. The light is a child of the camera so it follows the view; the particles are
-- fired at the muzzle's world position every shot.
local MuzzleFlash = { className = 'MuzzleFlash' }
MuzzleFlash.__index = MuzzleFlash

function MuzzleFlash.new(state)
    local world = state.world
    local self = setmetatable({ state = state, light = 0 }, MuzzleFlash)
    self.lamp = world:create('PointLight3D', {
        name = 'MuzzleLight',
        position = { 0.15, -0.05, 1.3 },
        color = { 255, 170, 80 },
        brightness = 0,
        range = 22,
        radius = 2,
        castShadow = false,
    }, state.camera.node)
    self.flash = Burst.new(world, {
        name = 'FlashSprite',
        texture = 'shared://textures/flash.png',
        blendMode = 'Add',
        lifetime = { 0.05, 0.08 },
        speed = { 0, 0.5 },
        startSize = { 0.8, 1.3 },
        startRotation = { 0, 360 },
        angularSpeed = { 0, 0 },
        spread = 0,
        lifetimeBindings = {
            size = { { time = 0, value = 0.6 }, { time = 0.3, value = 1.2 }, { time = 1, value = 0.5 } },
            transparency = { { time = 0, value = 0 }, { time = 1, value = 1 } },
        },
        maxParticles = 16,
    })
    self.sparks = Burst.new(world, {
        name = 'MuzzleSparks',
        texture = 'shared://textures/spark.png',
        blendMode = 'Add',
        orientation = 'Velocity',
        lifetime = { 0.15, 0.4 },
        speed = { 8, 22 },
        startSize = { 0.05, 0.12 },
        spread = 24,
        gravityScale = 0.4,
        drag = 1.2,
        maxParticles = 200,
        lifetimeBindings = {
            color = {
                { time = 0, value = { 1, 0.9, 0.5 } },
                { time = 1, value = { 1, 0.35, 0.05 } },
            },
            transparency = { { time = 0, value = 0 }, { time = 0.7, value = 0.2 }, { time = 1, value = 1 } },
        },
    })
    self.smoke = Burst.new(world, {
        name = 'MuzzleSmoke',
        texture = 'shared://textures/smoke.png',
        lifetime = { 0.8, 1.6 },
        speed = { 1.5, 4 },
        startSize = { 0.25, 0.45 },
        spread = 20,
        drag = 2,
        acceleration = { 0, 0.5, 0 },
        maxParticles = 120,
        lifetimeBindings = {
            size = { { time = 0, value = 0.6 }, { time = 1, value = 3.2 } },
            transparency = { { time = 0, value = 0.55 }, { time = 1, value = 1 } },
            color = { { time = 0, value = { 0.95, 0.9, 0.8 } }, { time = 1, value = { 0.45, 0.45, 0.5 } } },
        },
    })
    state.events:on('shot', function()
        self:fire()
    end)
    return self
end

function MuzzleFlash:fire()
    local viewmodel = self.state.viewmodel
    local position = viewmodel:muzzlePosition()
    local forward = self.state.camera.node:vectorToWorldSpace({ 0, 0, 1 })
    self.flash:burst(position, forward, 2)
    self.sparks:burst(position, forward, 26)
    self.smoke:burst(position, forward, 7)
    self.light = 1
end

function MuzzleFlash:update(dt)
    -- The light decays very fast: a flash, not a lamp.
    self.light = math.max(0, self.light - dt * 14)
    self.lamp.brightness = self.light * self.light * 14
end

function MuzzleFlash:release()
    self.lamp:destroy()
    self.flash:destroy()
    self.sparks:destroy()
    self.smoke:destroy()
end

return MuzzleFlash
