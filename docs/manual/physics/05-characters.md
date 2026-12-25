# Characters

A capsule that walks, runs, jumps and slides along walls, built in your project from a body, a collider and ray casts.

**You will learn**

- how to set up a character body,
- how to find the ground with rays and move through the velocity,
- tuning feel: coyote time and jump buffering.

The engine has no character class: a character is your code, and every game tunes it differently. The project that `createProject.py` makes has a complete one in `scenes/start/scripts/player/player.lua`; this page walks through how it works.

## The body

A character is an ordinary `Body3D` with a capsule collider. Three settings make it behave like a person instead of a rolling pill:

```lua
-- fragment
local body = world:create('Body3D', {
    name = 'Player',
    position = { 0, 2, 0 },
    rotationFactor = { 0, 0, 0 },   -- never tips over
    friction = 0,                   -- slides along walls instead of sticking to them
    autoSleep = false,              -- keeps reading input while it stands still
})
world:create('Collider3D', { shape = 'Capsule', size = { 0.8, 1.8, 0.8 } }, body)
local look = world:create('Mesh3D', { shape = 'Capsule', size = { 0.8, 1.8, 0.8 } }, body)
```

The body never turns; the model (`look`) is a child that you turn toward the walking direction.

## One physics step

Move the character once per fixed physics step, so it plays the same at any frame rate. `beforeStep` of the physics is called before every step:

```lua
-- fragment
physics.beforeStep = function(_, stepTime)
    player:step(stepTime)
end
```

A step finds the ground, changes the speed toward the wanted one and jumps:

```lua
-- fragment
function Player:step(dt)
    local p, v = self.body.position, self.body.physics:getVelocity(self.velocity)
    -- Rising fast means a jump has just started: no ground then.
    self.grounded = v[2] < RISE_SPEED and self:groundBelow(p)
    self.sinceGrounded = self.grounded and 0 or self.sinceGrounded + dt
    local change = (self.grounded and ACCELERATION or AIR_ACCELERATION) * dt
    v[1] = approach(v[1], self.moveX * self.speed, change)
    v[3] = approach(v[3], self.moveZ * self.speed, change)
    if self.jumpTime > 0 and self.sinceGrounded <= COYOTE_TIME then
        v[2], self.jumpTime, self.sinceGrounded = JUMP_SPEED, 0, math.huge
    end
    self.jumpTime = math.max(0, self.jumpTime - dt)
    self.body.physics:setVelocity(v)
end
```

`approach` moves a number toward a target by at most a given amount. The vertical speed is left to gravity except when jumping. A lower acceleration in the air gives less control there.

## Finding the ground

Short rays straight down from the feet tell whether the character stands. A ray from the middle alone misses the ground at a ledge, so the starter casts five: the middle and four points around it. A hit counts only when its surface is not too steep:

```lua
-- fragment
local MIN_GROUND_NORMAL = math.cos(math.rad(50))   -- the steepest walkable slope

local solid = function(other)                    -- every solid body but the player's own
    return other ~= body.physics and other.canCollide
end

local hit = physics:raycast(from, to, solid)      -- from the feet to a little below them
local standing = hit ~= nil and hit.normal[2] >= MIN_GROUND_NORMAL
```

## Moving where the camera looks

Input gives a direction on the screen: x to the right, y forward. Turn it by the camera's yaw to get a direction in the world:

```lua
-- fragment
local cos, sin = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
moveX, moveZ = x * cos + y * sin, y * cos - x * sin
```

An AI character skips this and moves in world axes. The starter's camera (`playerCamera.lua`) orbits the player, follows its **render** position (`getRenderWorldPosition`: the interpolated pose that is drawn, so the camera does not shake) and moves in front of walls with a ray of its own.

## Feel

| Value in the starter | Meaning |
| --- | --- |
| `WALK_SPEED`, `RUN_SPEED`, `JUMP_SPEED` | meters per second |
| `ACCELERATION`, `AIR_ACCELERATION` | how fast the speed changes on the ground and in the air |
| `MAX_SLOPE` | the steepest walkable slope (50 degrees) |
| `GROUND_TOLERANCE` | how far below the feet still counts as ground |
| `COYOTE_TIME` | seconds after leaving a ledge in which a jump still works (0.1) |
| `JUMP_BUFFER` | seconds a jump press is remembered before landing (0.12) |

Coyote time and the jump buffer make a platformer forgiving: the player jumps a moment after running off an edge and lands the jump even when pressed a moment too early.

## Standing on moving things

On a moving platform, add the platform's velocity under the feet to the wanted one: the ground ray's hit names the body it met (`hit.node`), and `hit.node.physics:getPointVelocity(hit.position)` returns the velocity of that point, of a turning body too.

## Facing and animation

Turn the model toward the velocity (`look.rotation = { 0, yaw, 0 }`, with `yaw = atan2(vx, vz)` in degrees) and give the [animation tree](../3d/12-animation-trees.md) `speed` and `grounded` to choose walk, run or jump clips.

**Next:** [Vehicles](06-vehicles.md).
