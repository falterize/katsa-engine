# Your first 2D game: the player

The player is a box that runs and jumps. There is no ready-made character controller in 2D: you set the velocity yourself, and a ray tells you whether the player stands on something.

**You will learn**

- how to move a `Body2D` by setting its velocity,
- how to find out if the player is on the ground with a ray,
- how a `Camera2D` follows a node.

## Moving a body

`body.physics` is the live physics body. `getLinearVelocity()` returns its speed as two numbers and `setLinearVelocity(x, y)` sets it. Each frame the player does two things:

1. Sets the horizontal speed from the input: `map:getAxis('moveLeft', 'moveRight')` is -1, 0 or 1 (or anything between, on a stick), and the speed is that times `SPEED`.
2. Keeps the vertical speed that gravity gave the body, unless the player jumps: then it is `JUMP_SPEED`.

## Standing on the ground

A jump is allowed only when something solid is just under the feet. The code throws a ray from the center of the player down to 3 units below its feet: `world.physics:raycast(start, finish, filter, hit)`. The `filter` function skips the player itself and triggers (the stars on a later page); the hit has a `normal` that says which way the surface faces, and `normal[2] > 0.4` means "a floor, not a wall". Also `vy <= 1`: a player that is still rising does not count as standing.

## The camera

A `Camera2D` with `followTarget = body` keeps the player in view. `offset = { 0, 120 }` shifts what the camera looks at 120 units upward, so the player sits in the lower half of the screen and there is room to see the platforms above.

## Replace player.lua

```lua title="game/scenes/start/scripts/player.lua"
-- The player: a box that runs left and right and jumps, and a camera that follows it.
local Player = {}
Player.__index = Player

local WIDTH, HEIGHT = 28, 40
local SPAWN = { 120, 40 } -- where the player starts and returns to after a fall
local SPEED = 220 -- horizontal speed, units per second
local JUMP_SPEED = 330 -- upward speed at the moment of the jump

function Player.create(scene, world)
    local body = world:create('Body2D', {
        name = 'Player',
        position = SPAWN,
        -- The player never tips over, and does not drag along walls or floors.
        fixedRotation = true,
        friction = 0,
        autoSleep = false,
    })
    local collider = world:create('Collider2D', {
        name = 'PlayerCollider',
        size = { WIDTH, HEIGHT },
    }, body)
    world:create('Frame', {
        name = 'PlayerVisual',
        size = { 1, 0, 1, 0 },
        backgroundColor = { 0.95, 0.35, 0.3 },
    }, collider)

    world:create('Camera2D', {
        name = 'Camera',
        followTarget = body,
        -- Look a little above the player, so there is more sky than ground on screen.
        offset = { 0, 120 },
    })

    local self = setmetatable({ scene = scene, world = world, body = body }, Player)
    -- A ray that points down from the player's center finds the floor under its feet.
    self.start, self.finish, self.hit = {}, {}, {}
    self.filter = function(other)
        return other.node ~= body and other.node.isTrigger ~= true
    end
    return self
end

-- True when a solid surface is just under the player's feet and the player is not rising.
function Player:onGround()
    local x, y = self.body.physics:getPosition()
    local vx, vy = self.body.physics:getLinearVelocity()
    self.start[1], self.start[2] = x, y
    self.finish[1], self.finish[2] = x, y - HEIGHT / 2 - 3
    local hit = self.world.physics:raycast(self.start, self.finish, self.filter, self.hit)
    return hit ~= nil and hit.normal[2] > 0.4 and vy <= 1
end

function Player:update()
    local map = self.scene.input.map
    local physics = self.body.physics
    local _, vy = physics:getLinearVelocity()
    if map:justPressed('jump') and self:onGround() then
        vy = JUMP_SPEED
    end
    local move = map:getAxis('moveLeft', 'moveRight')
    physics:setLinearVelocity(move * SPEED, vy)
    if self.body.position[2] < -300 then
        self:respawn()
    end
end

-- Puts the player back at the start, standing still.
function Player:respawn()
    self.body.physics:teleport(SPAWN, 0)
    self.body.physics:setLinearVelocity(0, 0)
end

return Player
```

## Update game.lua

`game.lua` now makes the player and calls `self.player:update()` each frame (before the physics step, so the new speed is used right away). The fixed `Camera2D` of the previous page moves into the player, so remove it from `game.lua`.

```lua title="game/scenes/start/scripts/game.lua"
-- The game: a 2D world with physics, a camera and a level. Everything below `create` runs
-- every frame.
local Game = {}
Game.__index = Game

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

    local self = setmetatable({ scene = scene, world = world }, Game)
    context:require('scripts.level').build(world)
    self.player = context:require('scripts.player').create(scene, world)
    return self
end

function Game:update(dt)
    local dt2D = self.scene.time:scaled(self.world)
    self.player:update()
    self.world.physics:update(dt2D)
    self.world:updateNodes(dt2D)
end

function Game:destroy() end

return Game
```

Run the game. The red box falls onto the ground; run with **A D** or the arrows, jump with **Space**, **W** or the Up arrow. The camera follows. Fall off the end of the ground, and the player returns to the start after it has fallen far enough (`y < -300`).

!!! tip
    Change `SPEED` and `JUMP_SPEED` and see how the game feels. The jump height is about `JUMP_SPEED² / (2 · 700)` units with the gravity of the previous page: 330 gives about 78 units, a bit less than the 80 between the platforms. The platforms are laid out so the jump just reaches the next one.

**Next:** [Stars](03-stars.md).
