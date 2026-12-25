# Sparks

A small burst of sparks makes a pickup feel good. In Katsa a burst is a *particle emitter*.

**You will learn**

- how a `ParticleEmitter2D` is set up,
- how to emit a burst on demand.

## An emitter that waits

`ParticleEmitter2D` makes particles. With `rate = 0` it makes none by itself, and `emitter:emit(count)` makes a burst of `count` at its position. The other settings shape the burst: `lifetime` (seconds, a range), `speed` (units per second, a range), `spread = 180` (particles fly in every direction), `startSize`, `gravityScale` (how much gravity pulls them) and `maxParticles` (an upper limit that keeps the cost known).

```lua title="scenes/start/scripts/effects.lua"
-- A short burst of sparks where a star was picked up.
local Effects = { className = 'Effects' }
Effects.__index = Effects

function Effects.new(world)
    local self = setmetatable({}, Effects)
    -- rate = 0: the emitter makes particles only when `emit` is called.
    self.burst = world:create('ParticleEmitter2D', {
        name = 'StarBurst',
        rate = 0,
        maxParticles = 120,
        lifetime = { 0.3, 0.7 },
        speed = { 80, 220 },
        spread = 180,
        startSize = { 5, 10 },
        gravityScale = 0.2,
    })
    return self
end

function Effects:burstAt(position)
    self.burst.position = { position[1], position[2] }
    self.burst:emit(24)
end

return Effects
```

## Fire it on a pickup

The stars' callback already gets the star's `position` as a second argument. The content makes the effects and uses them in that callback.

```lua title="scenes/start/scripts/content.lua"
-- What the scene is made of: a 2D world with physics, the level, the player, the stars, the sparks
-- and the screen. `create` returns the scene state; it also decides when a run is won.
local Content = {}
Content.__index = Content

function Content.create(scene)
    local world = scene.root:find('World3D')
    -- The 2D world of the scene. `Fit` scales the whole picture to the window.
    local world2D = world:find('World2D')
    world2D.layoutMode = 'Fit'
    local self = setmetatable({
        scene = scene,
        world = world,
        world2D = world2D,
        -- Gravity is in 2D units per second squared; `{ 0, -1 }` points down (Y is up).
        physics = scene:createPhysics2D({
            unitsPerMeter = 64,
            gravity = 700,
            gravityDirection = { 0, -1 },
            interpolate = true,
        }),
        -- A scope is a named folder in the game's save directory.
        save = scene.data:scope('starHop'),
        time = 0,
        won = false,
    }, Content)
    Level.build(world2D)
    self.player = Player.new(scene, world2D, self.physics)
    self.effects = Effects.new(world2D)
    self.interface = Interface.new(self)
    self.stars = Stars.new(world2D, self.player, function(count, position)
        self.effects:burstAt(position)
        self:collected(count)
    end)
    self.interface:setStars(0, self.stars.total)
    return self
end

function Content:collected(count)
    self.interface:setStars(count, self.stars.total)
    if count == self.stars.total then
        self:win()
    end
end

-- Every star is picked up: stop the clock, keep the best time and say so.
function Content:win()
    self.won = true
    -- `read` returns nil (and the reason) while the file does not exist yet.
    local text = self.save:read('best.txt')
    local best = tonumber(text)
    if not best or self.time < best then
        best = self.time
        self.save:write('best.txt', tostring(best))
    end
    self.interface:showMessage(('You win!  %.1f s  (best %.1f s)'):format(self.time, best))
end

-- Back to the start: the player, every star and the clock.
function Content:restart()
    self.time, self.won = 0, false
    self.player:respawn()
    self.stars:reset()
    self.interface:setStars(0, self.stars.total)
    self.interface:hideMessage()
end

return Content
```

Run the game: each star sends a puff of sparks. The particles move with `world2D:updateNodes`, which the simulation already calls. See the class page [ParticleEmitter2D](../../classes/nodes/ParticleEmitter2D.md) and the [2D effects guide](../../2d/06-2d-effects.md) for colors over lifetime and shapes.

!!! info "Real hardware"
    How the sparks look on the screen is for you to judge; the burst was started in a test with the pickups scripted.

**Next:** [Share your game](06-share-your-game.md).
