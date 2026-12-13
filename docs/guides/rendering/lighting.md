# Lighting, shadows and the environment

Every world has exactly one `Environment` node. It holds the settings tables for ambient light, sky,
fog, shadows, the light selector, particles, debug drawing and render quality; reach it as
`world.environment`. Lights themselves are ordinary nodes: `DirectionalLight3D`, `PointLight3D` and
`SpotLight3D` (see the [node reference](../../reference/nodes/lighting.md)).

## Directional lights

There is no built-in sun. A directional light is a node, and a scene can have several, each with its
own `enabled`, `color`, `brightness`, `castShadow`, `shadowGroup` and `priority`.

```lua
-- example
local key = world:create('DirectionalLight3D', {
    name = 'KeyLight',
    rotation = { 65, 45, 0 },
    color = { 255, 238, 210 },
    brightness = 1.2,
})
local fill = world:create('DirectionalLight3D', {
    name = 'FillLight',
    rotation = { 50, -50, 0 },
    color = { 150, 180, 255 },
    brightness = 0.4,
})
world.environment.shadows.enabled = true
```

The light shines along its transformed **local +Z axis**: `rotation = { 90, 0, 0 }` points the rays
straight down world Y, and a parent's rotation applies. Position has no effect on lighting or on the
shadow projection. To remove directional light, disable or destroy every directional node. Ambient
light, `brightness`, tone mapping and `exposure` on the Environment work independently.

## How many lights are active

`environment.lightSettings.maxActiveLights` (default 12; the renderer supports up to 32) is shared by
all light types. **A selected directional light takes one slot.** Directionals are globally relevant, so
they are picked first; if they alone exceed the limit, higher `priority` wins and equal priorities fall
back to creation order. The remaining slots go to the nearest relevant point and spot lights, with
hysteresis so lights do not flicker in and out: `selectionHz`, `selectionBias` and
`selectionHoldSeconds` tune it, `nearDistance` with `nearUpdateHz` and `farUpdateHz` set how often near
and far lights are refreshed, and `cullInvisible` drops lights that cannot be seen. Rotation, colour and
brightness changes of a selected light reach the GPU at once; only the membership follows `selectionHz`.

Particle lighting is capped at eight selected lights, directional ones included.

## Shadows

Turn shadows on with `environment.shadows.enabled = true` and set `castShadow` on the lights that
should cast. All sources share one **shadow atlas**:

- a directional light uses three nested, texel-snapped cascades covering `distance / 8`, `distance / 3`
  and the full `distance`; a point light uses up to six faces and a spot light one;
- `resolution`, `bias`, `normalBias`, `strength`, `filterSamples`, `distance`, `fadeDistance`,
  `updateHz` and `maxUpdateFaces` apply to every source type;
- a directional light costs one lighting slot but up to three shadow passes.

Maps are cached. A static light, camera and casters reuse theirs; rotating a directional light
invalidates its cascades, translating it does not; moving the camera only updates the snapped
cascade projections; an edited caster compares its old and new bounds against each light's volume.
`updateHz` schedules the maintenance scans, and a changed caster or projection bypasses that deadline,
so the maps never show a stale pose. `maxUpdateFaces` bounds the ordinary queue, a cascade group is
atomic (a three-face light may exceed a small budget so it always makes progress), and recreating the
atlas rebuilds the needed maps in one frame and can spike.

Several directional lights add both pixel work and shadow passes: a slot is not a free light.
`environment:applyQualityProfile('Low' | 'Medium' | 'High')` lowers or raises these costs without
removing any feature ([Render quality](renderQuality.md)).

## Debug drawing

`environment.debug` holds `bones`, `wireframe`, `gizmos` and the `physics` group (`enabled`,
`wireframe`, `drawShapes`, `drawAabbs`, `drawBases`, `drawContacts`, `drawContactBases`, `drawPairs`,
`drawJoints`, `drawJointLimits`, `drawBvh`). Physics debug is drawn inside the world's own render
canvas, so it also shows through a ViewportFrame; enabling it does not start or pause the simulation.
Each World3D owns its settings. In the Workspace they appear under `World3D > Environment > debug`.

<!-- book:nav -->
---
**Katsa book** · chapter 4, Rendering · page 3 of 10

[← Camera3D projection](camera3D.md) · [Contents](../../book/README.md) · [Sky, fog and tone mapping →](environment.md)
<!-- /book:nav -->
