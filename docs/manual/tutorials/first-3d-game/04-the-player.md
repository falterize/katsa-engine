# The player and the camera

The starter's player is ordinary project code: a body, a collider and two meshes, moved by a few lines of Lua. This page reads it, so you know what to change when the game should feel different.

**You will learn**

- how the player body is set up,
- how it moves once per physics step and finds the ground with rays,
- how the camera follows it and stays out of walls,
- how the controls turn every device into the same few values.

## Three scripts

| Script | Job |
| --- | --- |
| `scripts/player/playerControls.lua` | reads the devices: `move` (x to the right, y forward), `jump`, `sprint`; turns the camera with the mouse and the right stick |
| `scripts/player/player.lua` | the body: walks, runs and jumps where the controls point |
| `scripts/player/playerCamera.lua` | orbits the player and follows it |

Each frame the simulation calls them in that order (page 2): controls, player, physics, camera.

## The body

```lua
-- fragment
local body = world:create('Body3D', {
    name = 'Player',
    position = SPAWN,
    rotationFactor = { 0, 0, 0 },   -- never tips over
    friction = 0,                   -- slides along walls instead of sticking
    autoSleep = false,              -- keeps reading input while standing still
})
world:create('Collider3D', { name = 'PlayerCollider', shape = 'Capsule', size = size }, body)
local look = world:create('Mesh3D', { name = 'PlayerLook', shape = 'Capsule', size = size }, body)
```

The body never turns. The capsule you see (`PlayerLook`, with a dark visor in front) is a child mesh that turns toward the walking direction.

## Moving in physics steps

Physics runs in fixed steps (60 per second), however fast the screen draws. The player moves inside each step, so it jumps equally high at 30 and at 144 frames per second:

```lua
-- fragment
physics.beforeStep = function(_, stepTime)
    self:step(stepTime)
end
```

A step does three things:

1. **Find the ground.** Five short rays go straight down from the feet (the middle and four points around it, so standing on an edge counts). A hit counts as ground when the surface is not steeper than `MAX_SLOPE`.
2. **Change the speed.** The horizontal speed moves toward the wanted one by at most `ACCELERATION` per second, less in the air (`AIR_ACCELERATION`).
3. **Jump.** A jump press is remembered for `JUMP_BUFFER` seconds, and a jump still works `COYOTE_TIME` seconds after running off an edge.

`Player:update`, which runs every frame, turns the controls' direction by the camera's yaw, so forward is always away from the camera. [Characters](../../physics/05-characters.md) explains each part in detail.

## The camera

`PlayerCamera` keeps a `yaw` (turned around the player), a `pitch` (looking down) and a `distance`. Each frame it moves smoothly toward the player's **render position** (`body:getRenderWorldPosition()`, the pose that is drawn between physics steps, so it does not shake) and casts a ray back from the player: when a wall is in the way, the camera moves in front of it.

## Make it yours

The numbers at the top of each script are the feel of the game. Change one, run again:

| Script | Value | Try |
| --- | --- | --- |
| `player.lua` | `JUMP_SPEED = 8` | `11` for a high jump |
| `player.lua` | `WALK_SPEED, RUN_SPEED = 6, 10` | `4, 14` for a slow walk and a fast run |
| `player.lua` | `AIR_ACCELERATION = 20` | `60` for full control in the air |
| `playerCamera.lua` | `distance = 7` | `12` for a wide view |
| `playerControls.lua` | `MOUSE_TURN = 0.15` | your mouse speed |

Nothing in the rest of this tutorial depends on these values, but keep the jump high enough for the level.

**Next:** [Coins](05-coins.md).
