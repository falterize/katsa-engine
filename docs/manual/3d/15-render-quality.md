# Render quality

Making a 3D game fit the device: resolution, anti-aliasing, profiles and where the time goes.

**You will learn**

- the quality profiles,
- the render settings,
- how to find what is slow.

## Profiles

`world.environment:applyQualityProfile('Low' | 'Medium' | 'High')` changes many costs together without removing any feature: shadow resolution and distance, SSAO and depth-of-field quality, glow levels, ribbon segments, the LOD bias. Apply it once at the start from a menu choice or the device type.

```lua
-- example
world.environment:applyQualityProfile('Medium')
```

## Render settings

The settings live in the `render` table of the environment (also in the editor under Lighting / Render and in F4):

| Setting | Meaning |
| --- | --- |
| `renderDensity` | scale of the render resolution; by default the display scale (1 to 3). 0.75 on a weak phone renders fewer pixels and scales up |
| `msaa` | multisampling: 0, 2 or 4; 2 by default on desktop, 0 on mobile. `actualMSAA` reports what the GPU accepted |
| `screenSpaceAA` | `Disabled` or `FXAA`, works together with MSAA |
| `vsync` | vertical sync; overrides the window's setting |
| `maxRenderPixels`, `maxRenderBytes` | budgets; when the request does not fit, MSAA and then resolution are lowered and one log line says so |

Resolution and MSAA improve edges; they cannot fix a texture that is too small or a panel that is physically tiny.

## Finding the cost

Do not guess. Open the tools while the game runs:

1. **F3, Stats**: frame time, draw calls, triangles, memory.
2. **The profiler** stages tell where a frame goes: scene update, node and gameplay update, physics, shadow build, main submission, screen UI.
3. **F4, Shadow view** and **Normal view** for lighting problems.

Typical causes and fixes:

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| high "Main submission" | many draw calls | share materials so meshes instance; merge static scenery; LOD |
| high "Shadow build" | moving casters redraw the atlas | lower shadow `resolution`, fewer casting lights, `castShadow = false` on small props |
| GPU bound on a phone | resolution and post effects | lower `renderDensity`, turn off SSAO and volumetric fog, MSAA 0 |
| hitch when something appears | first draw loads a shader or texture | create it hidden earlier; keep the same material |

!!! info "Real hardware"
    All numbers measured in the sandbox come from software OpenGL (no GPU). They show where the work is, not how long it takes on your device. Time on the real device with the Stats panel.

**Next:** [Physics: bodies and colliders](../physics/01-bodies-and-colliders.md).
