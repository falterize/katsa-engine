# Camera2D

A `Camera2D` decides which part of the 2D world you see. Spatial nodes (`Node2D`, `Body2D`, their pictures) move with it; screen widgets under `ui.content` do not.

**You will learn**

- how to create a camera and make it current,
- following a target and zooming,
- converting between the screen and the world.

## Create and follow

```lua
-- example
local player = ui:create('Body2D', { name = 'Player', position = { 100, 50 } })
local camera = ui:create('Camera2D', {
    followTarget = player,
    offset = { 0, 120 },     -- look 120 units above the player
    zoom = 1,
})
ui:setCurrentCamera(camera)
print(ui.currentCamera == camera)
```

The camera has no smoothing: it looks exactly where its target is, every frame, and it follows the target's **interpolated** pose, so a fast body does not jitter. Update it after the physics step; the scene's `update` does that when it calls `world2D:updateNodes(dt)` and the engine calls the camera update afterwards.

| Property | Meaning |
| --- | --- |
| `followTarget` | the node to look at; without one the camera looks at its own `position` |
| `offset` | added to the look point, in world units `{ x, y }` |
| `zoom` | 1 is no zoom, 2 shows half as much; at least 0.001 |
| `referenceHeight` | the height in pixels that corresponds to zoom 1 (default 720) |
| `fov` | field of view for the reference plane; changing it changes the visible area, not the UI |
| `drawDistance` | nothing farther than this from the camera is drawn |

## Units

World coordinates have **Y up** and the origin where you put it; one unit is one pixel at zoom 1 and `referenceHeight`. Screen widgets use **Y down**. The camera converts at the boundary, so you never flip Y by hand in your game, except when you read a widget position and a world position side by side.

## Screen and world

To find where a click lands in the world, use the camera:

```lua
-- fragment
local sx, sy = katsa.mouse.getPosition()
local point = camera:unproject(sx, sy)            -- { x, y } in the world
local screen = camera:project(point)              -- back to { x, y } screen pixels
local width, height = camera:getVisibleSize(1280, 720)   -- what the camera sees, in world units
```

`getVisibleSize(width, height)` takes the size of the view in pixels. It is how you place things at the edge of the screen: a spawner a little beyond `width / 2`, a death line below `-height / 2`. It needs a window, so ask for it while the game runs, not at the start of a test.

## Cuts and shakes

There is no built-in shake. Add a small random offset to `camera.offset` in `update` and decay it:

```lua
-- fragment
state.shake = math.max(state.shake - dt * 4, 0)
camera.offset = { (math.random() - 0.5) * 30 * state.shake, 120 + (math.random() - 0.5) * 30 * state.shake }
```

To switch between two cameras (a map and a close-up) create both and call `ui:setCurrentCamera(other)`.

**Next:** [Sprites and atlases](02-sprites-and-atlases.md).
