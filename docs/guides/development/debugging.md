# Debug settings and error reports

Every World2D and World3D automatically owns exactly one required Environment.
It cannot be independently deleted, duplicated or moved to another world.
Workspace groups settings beneath it:

- World2D -> Environment -> Debug -> Physics2D: enabled, shapes, joints,
  centers, velocities and contacts; Debug itself contains the 2D orientation axes.
- World2D -> Environment -> Particles2D: wind, particle/query budgets and fixed steps.
- World3D -> Environment -> Debug -> Physics3D / Gizmos: visualizer controls;
  Debug itself contains wireframe, bones and 3D orientation axes.
- World3D -> Environment -> Particles3D, Lighting, Shadows, Sky, Fog and Rendering.
  Ambient light, exposure and tone mapping are on Environment itself; brightness lives in `Adjustments`.
  World2D Environment exposes ambient for lit particles and its own `Adjustments` (brightness, contrast, saturation) for the whole plane.

These are categorized Settings rows, backed by the same tables used at runtime.
There is no separate Physics2D Solver Settings row. Solver configuration remains
in scene physics settings and the runtime API; F4 groups pause/step commands
for both dimensions. Gravity, gravityDirection, timeScale and currentCamera stay
on their owning world because they control the simulation and active view.

```lua
local environment = scene.root:find('World3D/World2D').environment
-- Settings exist even before physics or particle emitters are created.
environment.debug.physics.enabled = true
environment.particles.maxParticles = 2048
environment.particles.wind = { 20, 0 }
scene.root:find('World3D/World2D').currentCamera = scene.root:find('World3D/World2D'):create('Camera2D', { fov = 60 })
```

Debug/F4 has separate tabs for 2D Physics, 3D Physics, Rendering, Directions and
Diagnostics. The 2D physics tab controls the scene's primary World2D; use Workspace
for another World2D. Each tab has its own compact list and visible active state.

Lua errors keep their window open; close it explicitly to exit. Ctrl+C copies the
traceback and the wheel scrolls it. Reports are saved in the save directory,
crashes/crash-01.log through crash-10.log, newest first, each with the last 50 console lines;
`last-error.log` is a copy of the newest report. See the [console and logs guide](console.md). Automated test/smoke modes still exit
on failure. A native driver/process fault cannot be kept alive by Lua's handler.


## Error reports

Every error carries the stack of the place that raised it, even when the scene manager caught and rethrew it (`engine/core/util/traceback.lua`: catch with `xpcall(fn, Traceback.handler)`). The red crash screen shows that stack once, with the message above it, and saves it to `crashes/crash-01.log` (last ten kept).

- A scene that fails to load or run ends on the crash screen, like any other error.
- A duplicate object name names both objects: `Object name must be unique per World3D: "Ball" is already used by Mesh3D "Ball" (parent: ...); refused: ...`.
- A `Body3D` created under a `Mesh3D` warns and says to build `Body3D > Mesh3D + Collider3D`. A `Collider3D` outside a `Body3D` names its actual parent.
- `require('scene/scripts/x')` fails with a hint to write `require('scene.scripts.x')`: module names use dots.

<!-- book:nav -->
---
**Katsa book** · chapter 10, Tools and workflow · page 6 of 13

[← Console, logs and crash reports](console.md) · [Contents](../../book/README.md) · [Hot reload →](hotReload.md)
<!-- /book:nav -->
