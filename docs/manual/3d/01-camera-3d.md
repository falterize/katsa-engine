# Camera3D

The eye of a 3D world: where you look from and with which lens.

**You will learn**

- how to create a camera and make it current,
- perspective and orthographic lenses,
- turning a screen point into a ray and back.

## Create and use

```lua
-- example
local camera = world:create('Camera3D', {
    name = 'Main',
    position = { 0, 6, -10 },
    rotation = { 25, 0, 0 },     -- pitch, yaw, roll in degrees
    fov = 70,
    near = 0.5,
    far = 800,
})
print(camera.fov)
```

```lua
-- fragment
world:setCurrentCamera(camera)       -- on the World3D node of your scene
```

The world draws through its current camera. A camera looks along its local **+Z axis** (the gameplay forward of the engine). A camera reads `rotation` like every Node3D: `{ 25, 0, 0 }` tips it down by 25 degrees, a positive yaw turns it left, and a node parented to the camera (a weapon, a flashlight) points where the camera looks; a camera parented to a node turns with it. `world:setCurrentCamera(camera, seconds)` blends to another camera over some seconds: a cut with a fade.

| Property | Meaning |
| --- | --- |
| `projectionMode` | `Perspective` (default) or `Orthographic` |
| `fov` | vertical field of view in degrees, 1 to 179 (perspective only) |
| `near`, `far` | clip distances; `0 < near < far` |
| `drawDistance` | nothing farther than this is drawn |
| `orthoSize`, `zoom`, `orthoNear` | the orthographic lens (see below) |
| `followMode` | `Free` (no following), `FirstPerson` or `ThirdPerson`: the built-in follow rig (see below) |

## Following a target

The built-in follow rig is set with properties: `followTarget` (the name of the node to follow), `followMode` (`FirstPerson` sits at the target, `ThirdPerson` stays `followDistance` behind it; `Free` turns following off), `followSmooth` (how fast the camera catches up) and `followSensitivity` (mouse look). A target that is spawned later or respawned under the same name is found again.

```lua
-- example
local camera = world:create('Camera3D', { followTarget = 'Player', followMode = 'ThirdPerson', followDistance = 8 })
```

For full control, place the camera yourself. The simplest follow is an assignment after the nodes update; read the target's **render** position so the camera does not shake against an interpolated body (see [Transforms](../core-concepts/05-transforms.md)):

```lua
-- fragment
local target = player:getRenderWorldPosition()
camera.position = { target[1], target[2] + 4, target[3] - 8 }
```

The starter project (`createProject.py`) does exactly this in `scripts/player/playerCamera.lua`: an orbit camera with its own yaw and pitch, a ray that keeps it in front of walls, and mouse, stick and touch look. Read it when you build your own.

For a look direction you do not compute angles by hand: `camera:look(dx, dy, sensitivity)` turns the camera by mouse deltas (clamped when `pitchLimit` is set; with a follow rig it turns the rig around the target), `camera:move(x, z, y, dt, speed)` flies it along its heading, and `camera:getLookRotation()` returns pitch and yaw in degrees, numbers you can write back to `rotation`. `look` takes screen directions: a positive `dx` turns right, a positive `dy` looks down.

## Orthographic

An orthographic camera shows everything at one scale: a top-down map, an isometric game, a 2.5D side view.

```lua
-- example
local top = world:create('Camera3D', { projectionMode = 'Orthographic', position = { 0, 40, 0 }, rotation = { 90, 0, 0 } })
top.orthoSize = 12        -- 12 units from the middle to the top edge at zoom 1
top.zoom = 2              -- magnify: now 6 units
top:zoomBy(1)             -- one wheel step in: zoom * 1.1
print(top:isOrthographic(), top.zoom)
```

The visible half-height is `orthoSize / zoom`; the width follows the window. To zoom, change `zoom` or `orthoSize`, never move the camera along its view direction: that does not change the scale. An orthographic camera has no eye, so geometry "behind" its position is visible: clipping starts at `-far` by default (`orthoNear` sets a hard near plane). `camera.nearClip` is the clip distance in effect for either lens.

## Screen and world

```lua
-- fragment
local origin, direction = camera:screenRay(x, y)     -- a ray through a screen pixel
local sx, sy, depth = camera:project({ 4, 1, 10 })   -- a world point to a screen pixel
local pixels = camera:pixelsPerUnitAt(10)            -- screen pixels per world unit at that depth
if camera:canSee({ 4, 1, 10 }, 2) then end          -- may a sphere (position, radius) be seen?
```

Always project, pick and cull through these methods and never divide by `camera.focal`: they are right for both lenses. `screenRay` fills and returns two tables; pass your own `origin, direction` tables to avoid garbage in a loop.

!!! note
    The sky is always drawn with the camera's `fov`, also in orthographic mode, because it is infinitely far away.

**Next:** [Meshes and shapes](02-meshes-and-shapes.md).
