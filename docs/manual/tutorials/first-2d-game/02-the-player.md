# The player

The player is a box that runs and jumps. The engine has no character class: you set the velocity yourself, and a ray tells you whether the player stands on something.

**You will learn**

- how to move a `Body2D` by setting its velocity,
- how to find out if the player is on the ground with a ray,
- how a `Camera2D` follows a node.

## Moving a body

`body.physics` is the live physics body. `getVelocity(out)` fills `out` with its speed `{ x, y }` and `setVelocity(v)` sets it, the same calls as for a 3D body. Each frame the player does two things:

1. Sets the horizontal speed from the input: `map:getAxis('moveLeft', 'moveRight')` is -1, 0 or 1 (or anything between, on a stick), and the speed is that times `SPEED`.
2. Keeps the vertical speed that gravity gave the body, unless the player jumps: then it is `JUMP_SPEED`.

## Standing on the ground

A jump is allowed only when something solid is just under the feet. The code casts a ray from the center of the player down to 3 units below its feet: `physics:raycast(from, to, filter, hit)`. The `filter` function skips the player itself and triggers (the stars on the next page); the hit has a `normal` that says which way the surface faces, and `normal[2] > 0.4` means "a floor, not a wall". Also `v[2] <= 1`: a player that is still rising does not count as standing.

## The camera

A `Camera2D` with `followTarget = body` keeps the player in view; it follows the drawn (interpolated) pose, so it does not shake. `offset = { 0, 120 }` shifts what the camera looks at 120 units upward, so the player sits in the lower half of the screen and there is room to see the platforms above.

## Replace player.lua

Replace `scripts/player/player.lua` with the 2D player. It keeps the class name `Player`.

```lua title="scenes/start/scripts/player/player.lua"
-- The player: a box that runs left and right and jumps, and a camera that follows it.
local Player = { className = 'Player' }
Player.__index = Player

local WIDTH, HEIGHT = 28, 40
local SPAWN = { 120, 40 } -- where the player starts and returns to after a fall
local SPEED = 220 -- horizontal speed, units per second
local JUMP_SPEED = 330 -- upward speed at the moment of the jump
local FALL_LIMIT = -300 -- below this height the player falls back to SPAWN

function Player.new(scene, world, physics)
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
    local self = setmetatable({
        map = scene.input.map,
        physics = physics,
        body = body,
        velocity = {},
        rayStart = {},
        rayEnd = {},
        hit = {},
    }, Player)
    -- The ray sees every solid body but the player's own.
    self.solid = function(other)
        return other.node ~= body and other.node.isTrigger ~= true
    end
    return self
end

-- True when a solid surface is just under the player's feet and the player is not rising.
function Player:onGround()
    local p, v = self.body.position, self.body.physics:getVelocity(self.velocity)
    self.rayStart[1], self.rayStart[2] = p[1], p[2]
    self.rayEnd[1], self.rayEnd[2] = p[1], p[2] - HEIGHT / 2 - 3
    local hit = self.physics:raycast(self.rayStart, self.rayEnd, self.solid, self.hit)
    return hit ~= nil and hit.normal[2] > 0.4 and v[2] <= 1
end

function Player:update()
    local v = self.body.physics:getVelocity(self.velocity)
    if self.map:justPressed('jump') and self:onGround() then
        v[2] = JUMP_SPEED
    end
    v[1] = self.map:getAxis('moveLeft', 'moveRight') * SPEED
    self.body.physics:setVelocity(v)
    if self.body.position[2] < FALL_LIMIT then
        self:respawn()
    end
end

-- Puts the player back at the start, standing still.
function Player:respawn()
    self.body.physics:teleport(SPAWN, 0)
    self.body.physics:setVelocity({ 0, 0 })
end

return Player
```

## Put it into the scene

The content makes the player (the still camera of page 1 is gone: the player brings its own), and the simulation calls `player:update()` before the physics step, so the new speed is used right away.

```lua title="scenes/start/scripts/content.lua"
-- What the scene is made of: a 2D world with physics, the level and the player. `create` returns the scene
-- state that main.lua hands to the systems.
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
    }, Content)
    Level.build(world2D)
    self.player = Player.new(scene, world2D, self.physics)
    return self
end

return Content
```

```lua title="scenes/start/systems/simulation.lua"
-- Runs the 2D world every focused frame, in a fixed order: the player reads the input and sets its
-- speed, the physics steps and the nodes update (the camera follows the player). `dt` is the 2D
-- world's time (see main.lua).
local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

function Simulation:update2D(dt)
    local state = self.state
    state.player:update()
    state.physics:update(dt)
    state.world2D:updateNodes(dt)
end

return Simulation
```

Run the game. The red box falls onto the ground; run with **A D** or the arrows, jump with **Space**, **W** or the Up arrow. The camera follows. Fall off the end of the ground, and the player returns to the start after it has fallen far enough (`FALL_LIMIT`).

!!! tip
    Change `SPEED` and `JUMP_SPEED` and see how the game feels. The jump height is about `JUMP_SPEED² / (2 · 700)` units with the gravity of the previous page: 330 gives about 78 units, a bit less than the 80 between the platforms. The platforms are laid out so the jump just reaches the next one.

**Next:** [Stars](03-stars.md).
