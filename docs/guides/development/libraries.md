# Public libraries

source.engine exports node, world, ui, physics, audio, camera, renderer, input, models, resources, sceneManager, time, material, cframe, vector2, vector3, udim2 and math3d. Libraries also support direct require paths.

CFrame represents a rigid transform without scale. It supports translation, Euler angles, axis-angle, basis construction, lookAt, composition, inverse, local/world point and direction conversion, basis vectors, matrix export and spherical rotation interpolation. Vector3 supports scalar arithmetic, dot, cross, magnitude, unit and lerp. Arrays are compatible with the existing engine math. Engine forward is +Z; CFrame angles are radians, node.rotation uses degrees. Node3D:setCFrame writes its local pose and getWorldCFrame returns a rigid world frame; Node3D.size remains independent.

Resources owns images, fonts, shaders and canvases. Release scopes explicitly. Material supports world vertex/pixel injection, UI shaders and uniforms; shadow vertex code follows world vertex deformation. Time scales simulation while UI uses real time.

Audio scopes return Voice instances, support master/music/effects/ui groups, streams, pause/resume, looping and spatial mono/stereo emitters with min/max distance. Attaching a voice to a moving object updates its emitter position. Music/world sounds follow time scale; UI can remain unscaled.

Vector2 and UDim2 are array-compatible values with named components and arithmetic.
UDim2 has four Scale/Offset components. Scalar UI lengths use Vector2 Scale/Offset;
AnchorPoint uses Vector2 X/Y. UI.udim2 forwards to the same UDim2.new constructor.
See [UI layout](../ui/uiLayout.md) for units, assignment and inspector editing.

## Globals

Projects, scenes and prefabs use the value classes, `Signal`, `Cleanup` and `Geometry` without a `require`: `CFrame`, `Color`,
`UDim2`, `Vector2`, `Vector3`, `Signal`, `Cleanup` (runs every shutdown action, then raises the first
error) and `Geometry` (`Geometry.mesh(vertices)` builds a mesh for `Mesh3D.geometry`). The list is one table in `source/engine/core/globals.lua`.
A global a project defines itself is never replaced. Engine modules still `require` what they use,
so they load on their own (tools, tests, worker threads, which have no globals).

## Class names

A module of `scripts/` can name itself as a global. It returns a table with a `className` field and
every other script uses the name without a `require`:

```lua
-- scripts/inventory.lua
local Inventory = {
    className = 'Inventory',
}

function Inventory.new()
    return { items = {} }
end

return Inventory
```

```lua
-- any script of the project or the scene
local bag = Inventory.new()
```

The field sits on its own line one indent deep, or in a one-line `local module = { className = 'Inventory' }` / `return { className = ... }`; both quote kinds work, comments are ignored.

How it works:

- The engine reads the text of `scripts/` once (the project's `scripts/` and each scene's own
  `scripts/`, subfolders included) and never runs a file for that. A module loads when its global is
  first read, so unused classes cost nothing.
- Scope: a class of the project's `scripts/` is a global everywhere; a class of a scene's `scripts/`
  is visible only to that scene's modules and is gone with the scene. A scene cannot reuse a name of
  the project.
- The name is PascalCase (letters and digits), must not be an engine global (`Signal`, `CFrame`, `Color`,
  `UDim2`, `Vector2`, `Vector3`) and must be unique in its scope. A mistake is an error with the file
  paths. The loaded module must return a table with the same `className`.
- A module without `className` is an ordinary module (`require`). Custom nodes in `nodes/` keep
  their own rule: the file name is the node type.
- Classes load lazily, so an error inside one shows up on first use. `--smoke-test` loads all of them,
  and `package:loadClasses()` does the same in tests.
- Two classes can use each other as globals inside functions; a cycle at load time (a file reading the
  other class while it loads) is reported as a circular dependency.
- Editor support: `python tools/project/writeLuarc.py <project folder>` writes `.luarc.json` with these names as
  known globals for LuaLS.

Use classes for types and helpers. State shared between nodes belongs in signals and attributes;
a single long-lived object with its own frame loop is a [service](services.md).

## Signal

`Signal.new()` makes a list of callbacks. Nodes use the same class for their signals.

```lua
local died = Signal.new()
local connection = died:connect(function(killer) print('killed by', killer) end)
died:once(function() print('first death only') end)
died:emit('lava')            -- callbacks run in connection order
connection:disconnect()      -- or died:disconnect(fn)
print(died:isConnected(fn), died:hasConnections())
died:clear()                 -- disconnect everything
```

A callback connected during an emission first runs on the next one; a disconnect is at once; a
callback may emit the same signal again. An error in a callback does not stop the others: the first
error is raised after all ran, with the stack of the callback.

## Examples

```lua
local a, b = Vector3.new(1, 0, 0), Vector3.new(0, 1, 0)
print(a:dot(b), a:cross(b), (a + b):unit(), a:lerp(b, 0.5))

local frame = CFrame.lookAt(Vector3.new(0, 5, 10), Vector3.new(0, 0, 0))
print(frame:pointToObjectSpace(Vector3.new(0, 0, 0)))   -- the origin as the camera sees it
local half = CFrame.new(0, 0, 0):lerp(frame, 0.5)

scene.audio:play('assets/audio/effects/click.wav', { group = 'ui', volume = 0.6 })
scene.audio:play('assets/audio/effects/hit.wav', { position = { 4, 0, 2 }, maxDistance = 60 })
```

<!-- book:nav -->
---
**Katsa book** · chapter 13, Notes and limits · page 3 of 7

[← Windows: transparency and extra OS windows](../katsa/windows.md) · [Contents](../../book/README.md) · [Services →](services.md)
<!-- /book:nav -->
