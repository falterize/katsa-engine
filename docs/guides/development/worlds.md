# Worlds and cameras

A **world** is the root of everything that is simulated and drawn together. There are two kinds:

| | `World3D` | `World2D` |
| --- | --- | --- |
| Holds | `Node3D` tree, 3D physics, lights, audio | `UINode`/`Node2D` tree, optional Box2D physics |
| Camera | `Camera3D` | `Camera2D` (needed only for spatial 2D content) |
| Settings | one required `Environment` (sky, fog, shadows, quality) | one required `Environment` (debug, particles, adjustments) |
| Create things with | `world:create('Mesh3D', props, parent)` | `ui:create('Frame', props, parent)` |

A scene normally has one `World3D` and, under it, one `World2D` that carries the screen UI and the HUD.
Find them once in `create` and keep the references: `scene.root:find('World3D')` and
`world3D:find('World2D')`. Without a parent argument a new node goes to the root of that world.
A world can also be nested inside another one (a `ViewportFrame` shows a world inside a UI node,
[ViewportFrame](../ui/viewportFrame.md)); a nested world has its own camera, clock and environment.

## Cameras

A world draws through its **current camera**. The engine creates none: a scene that shows 3D makes one
like any node and chooses it.

```lua
-- example
local camera = world:create('Camera3D', {
    position = { 0, 6, -14 },
    rotation = { 20, 0, 0 },
    fov = 70,
})
world.currentCamera = camera

local view = ui:create('Camera2D', { position = { 640, 360 }, zoom = 2 })
ui:setCurrentCamera(view)
```

`world:setCurrentCamera(camera, seconds)` on a `World3D` blends from the previous camera over `seconds` when
the camera has a controller. Use `currentCamera` and `setCurrentCamera` for both dimensions.

**Camera3D** has `projectionMode` (`'Perspective'` with `fov`, `near` and `far`, or `'Orthographic'` with
`orthoSize`, `zoom` and `orthoNear`), `drawDistance`, and a follow style (`followMode`, `followTarget`,
`followDistance`, `followSmooth`). Project, pick and cull only through `camera:project`, `camera:screenRay`,
`camera:viewToScreen` and `camera:pixelsPerUnitAt`, and read `camera.nearClip` for the effective near plane
([Camera3D projection](../rendering/camera3D.md)).

**Camera2D** has immediate transforms and no smoothing: `position`, `zoom`, `fov`, `offset` and
`followTarget`. `referenceHeight` is the height in pixels that corresponds to `zoom = 1`. It follows the
interpolated pose of its target, never the raw physics pose. `camera:screenToWorld(x, y, w, h)` and
`camera:project(point)` convert between screen and world, and `ui:screenToWorld2D(x, y)` does it through the
current camera. Spatial 2D uses **Y up**; the screen UI layout is Y down, and the conversion happens at this
boundary. The screen UI itself does not depend on any camera.

## Clocks and gravity

Each world has its own `timeScale` (0 to 100; 0 pauses it) and its own gravity (`gravity` as a magnitude,
`gravityDirection` as a direction: `{ 0, -1, 0 }` is down in 3D and `{ 0, -1 }` in 2D). A world's clock is
applied once; never multiply a parent's and a child's scale. How the scene steps the worlds is the subject
of [The frame loop](frameLoop.md).

## Worlds that nobody steps

A world inside a billboard, a window or an interface scene has no scene to step it. Call `world:advance(dt)`
to run its wall-time update and then its physics, nodes and cameras by its own `timeScale`. A scene's own
worlds are stepped by the scene (`world3D:updateNodes(dt)`, `ui:update(realDt, dt)`), never by the engine.

## Resizing

When the window changes size call `ui:fit(width, height)` on the screen `World2D`: it applies the safe area and
the layout mode and marks the layout dirty. The 3D view follows the render density and quality of the
Environment ([Render quality](../rendering/renderQuality.md)).

<!-- book:nav -->
---
**Katsa book** · chapter 2, Scenes and nodes · page 6 of 14

[← Nodes, hierarchy and lifecycle](nodeLifecycle.md) · [Contents](../../book/README.md) · [Node classes and naming →](classSystem.md)
<!-- /book:nav -->
