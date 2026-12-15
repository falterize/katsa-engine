# Your first 2D game: sparks

A small burst of sparks makes a pickup feel good. In Katsa a burst is a *particle emitter*.

**You will learn**

- how a `ParticleEmitter2D` is set up,
- how to emit a burst on demand.

## An emitter that waits

`ParticleEmitter2D` makes particles. With `rate = 0` it makes none by itself, and `emitter:emit(count)` makes a burst of `count` at its position. The other settings shape the burst: `lifetime` (seconds, a range), `speed` (units per second, a range), `spread = 180` (particles fly in every direction), `startSize`, `gravityScale` (how much gravity pulls them) and `maxParticles` (an upper limit that keeps the cost known).

```lua title="game/scenes/start/scripts/effects.lua"
-- A short burst of sparks where a star was picked up.
local Effects = {}
Effects.__index = Effects

function Effects.create(world)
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

The star's callback already gets the star's `position` as a second argument. `game.lua` makes the effects and uses them in that callback.

```lua title="game/scenes/start/scripts/game.lua"
-- The game: builds the world, counts the time, decides when a run is won and saves the best time.
local Game = {}
Game.__index = Game

-- Where the stars float (world units; the ground's top edge is at y = 0).
local STARS = {
    { 260, 60 },
    { 420, 125 },
    { 640, 205 },
    { 880, 285 },
    { 1120, 205 },
}

function Game.create(scene, context)
    -- The 2D world of the scene. `Fit` scales the whole picture to the window.
    local world = scene.root:find('World3D/World2D')
    world.layoutMode = 'Fit'
    -- Gravity is in 2D units per second squared; `{ 0, -1 }` points down (Y is up).
    scene:createPhysics2D({
        unitsPerMeter = 64,
        gravity = 700,
        gravityDirection = { 0, -1 },
        fixedDelta = 1 / 60,
        interpolate = true,
    })

    local self = setmetatable({ scene = scene, world = world, time = 0, won = false }, Game)
    -- A scope is a named folder in the save directory of the game.
    self.save = scene.data:scope('starhop')
    context:require('scripts.level').build(world)
    self.player = context:require('scripts.player').create(scene, world)
    self.hud = context:require('scripts.hud').create(world)
    self.effects = context:require('scripts.effects').create(world)
    self.stars = context:require('scripts.stars').create(world, STARS, function(count, position)
        self.effects:burstAt(position)
        self:onCollect(count)
    end)
    self.hud:setStars(0, #STARS)
    return self
end

function Game:onCollect(count)
    self.hud:setStars(count, #STARS)
    if count == #STARS then
        self:win()
    end
end

function Game:win()
    self.won = true
    -- `read` returns the content, or nothing when the file does not exist yet.
    local text = self.save:read('best.txt')
    local best = tonumber(text)
    if not best or self.time < best then
        best = self.time
        self.save:write('best.txt', tostring(best))
    end
    self.hud:showMessage(('You win!  %.1f s  (best %.1f s)\nPress R to play again'):format(self.time, best))
end

function Game:restart()
    self.time, self.won = 0, false
    self.player:respawn()
    self.stars:reset()
    self.hud:setStars(0, #STARS)
    self.hud:hideMessage()
end

function Game:update(dt)
    local dt2D = self.scene.time:scaled(self.world)
    if self.scene.input.map:justPressed('restart') then
        self:restart()
    end
    if not self.won then
        self.time = self.time + dt2D
    end
    self.player:update()
    self.world.physics:update(dt2D)
    self.world:updateNodes(dt2D)
    self.stars:update()
end

function Game:destroy() end

return Game
```

Run the game: each star sends a puff of sparks. The sparks are small and pale on the blue sky on purpose; see the class page [ParticleEmitter2D](../../classes/nodes/ParticleEmitter2D.md) and the [2D particles guide](../../../guides/physics/particles2D.md) for colors over lifetime and shapes.

!!! info "Real hardware"
    How the sparks look on the screen is for you to judge; the burst was started in a test with the pickups scripted, and a screenshot of the first frames after a pickup shows the particles.

**Next:** [Share your game](06-share-your-game.md).
