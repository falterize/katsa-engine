# Characters

A capsule that walks, jumps and slides along walls and slopes.

**You will learn**

- the character controller,
- how to feed it input,
- tuning feel: coyote time and jump buffering.

## The controller

A character is an ordinary `Body3D` with a capsule collider, wrapped by the controller. Do not push the body yourself: the controller accelerates it, stops it on steep slopes, finds the ground with short rays and handles jumping.

```lua
-- fragment
local Character = require('source.engine.physics.3d.character')

local body = world:create('Body3D', { name = 'Player', position = { 0, 2, 0 } })
world:create('Collider3D', { shape = 'Capsule', size = { 0.8, 1.8, 0.8 } }, body)
world:create('Mesh3D', { shape = 'Capsule', size = { 0.8, 1.8, 0.8 } }, body)

local character = Character.new(body, camera, { speed = 4, jumpSpeed = 6 })

-- every physics step:
character:setMove(move[1], move[2])     -- wanted direction, -1 to 1 on each axis
if map:justPressed('jump') then
    character:jump()
end
character:step()
```

Moves are relative to the **look direction of the camera** you pass; without a camera (an AI character) they are in world axes. Hook `character:step()` into the physics step (`scene.physics3D.beforeStep`) so it runs the same number of times at any frame rate. The first tutorial shows it in a full scene.

## Settings

The defaults are meters (a 1.6 m person walking at 3.25 m/s); they are converted to world units by the world's units.

| Setting | Meaning |
| --- | --- |
| `speed`, `jumpSpeed` | walking speed and jump velocity |
| `acceleration`, `airAcceleration` | how fast the speed changes on the ground and in the air (less air control) |
| `radius`, `height` | the capsule used for ground probes |
| `maxSlopeAngle` | steepest walkable slope, 50 degrees by default |
| `coyoteTime` | seconds after leaving a ledge in which a jump still works (0.1) |
| `jumpBuffer` | seconds a jump press is remembered before landing (0.12) |
| `groundTolerance` | how far below the feet still counts as ground |
| `friction` | friction of the body |

Coyote time and the jump buffer make a platformer forgiving: the player jumps a moment after running off an edge and lands the jump even when pressed a moment too early.

## Facing and animation

The controller moves the body; turning the model, and choosing walk or run clips, is your code: set the model's yaw toward the movement direction and give the [animation tree](../3d/12-animation-trees.md) `speed` and `grounded`. For a smooth look at the interpolated pose use the render position of the body for the camera, not the raw solver one.

**Next:** [Vehicles](06-vehicles.md).
