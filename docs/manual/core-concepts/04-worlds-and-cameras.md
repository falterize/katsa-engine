# Worlds and cameras

A world is a node that owns a space. A scene has one `World3D` and, inside it, one `World2D`.

**You will learn**

- what each world is for,
- the `Environment` node,
- how a world picks its camera.

## The two worlds

- `World3D` is the 3D space: meshes, bodies, lights, the sky, a `Camera3D`.
- `World2D` is a 2D space, and it is also the **screen**: its `content` holds the widgets of the HUD. It sits inside the `World3D` and is drawn over it. A pure 2D game uses only the `World2D` (see the 2D tutorial); a 3D game uses it only for the HUD; a mixed game uses both.

```lua
-- example
print(world.className, ui.className)
print(ui.parent == world, ui.currentCamera == nil)
```

Both have the properties `timeScale` (0 to 100, an independent clock for the world), `gravity` and `gravityDirection`, `currentCamera` and `transparency`.

## The Environment

Every world owns one `Environment` node: ambient light, sky, fog, shadows, tone mapping, the quality profile and the debug settings of the world.

```lua
-- fragment
local environment = world:find('Environment')
environment.ambient = { 110, 120, 140 }
environment.sky.enabled = true
environment.shadows.enabled = true
environment.fog.enabled = true
environment:applyQualityProfile('Medium')
```

In the Workspace (F2) the same settings are under `World3D > Environment`.

## The current camera

A world draws through its `currentCamera`. The engine makes none: you create a `Camera3D` (or `Camera2D`) and assign it. A `World2D` without a camera draws with the identity view.

```lua
-- example
local camera = world:create('Camera3D', { position = { 0, 6, -14 }, rotation = { 20, 0, 0 }, fov = 70 })
world.currentCamera = camera
print(world.currentCamera == camera)
local view = ui:create('Camera2D', { position = { 640, 300 }, zoom = 1 })
ui:setCurrentCamera(view)
```

A camera follows a node with `followTarget` and `offset`. 3D camera cuts can blend with `world:setCurrentCamera(camera, seconds)`.

## More than one world

A `ViewportFrame` widget can show a second `World3D` inside the screen (a rotating item in a menu, a minimap). Each world has its own clock, physics and environment.

**Next:** [Transforms](05-transforms.md).
