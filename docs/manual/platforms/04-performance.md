# Performance

Finding and fixing slow frames.

**You will learn**

- the budget,
- what to look at first,
- the quality profiles.

## The budget

At 60 FPS a frame has 16.7 ms for everything. Set a ceiling with `frameRateLimit` in the project or scene `conf.lua` (0 is unlimited); `Environment.rendering.vsync` ties it to the display. Measure with the [profiler](../plugins-and-tools/06-profiler.md) on the target device, not in the sandbox.

## Where frames go

| Symptom | Check |
| --- | --- |
| Large "Main submission" | too many draw calls: share materials, use `MeshInstance` instancing and [LOD](../3d/09-lod-and-instancing.md), merge static meshes |
| Large "Shadow build" | shadows redrawn every frame: lower the shadow map size, fewer casters, a shorter distance |
| Large Lua update | allocations in hot loops: reuse tables, avoid string building per frame |
| Hitches, a good mean | garbage collection or loading in the frame: preload, pool objects |
| High at fast `timeScale` | simulation steps multiply: lower the scale or step count |

Keep allocations out of per-frame code and out of loops. `stepValue` samples per-step state at the physics interpolation alpha without extra work.

## Quality profiles

`Environment:applyQualityProfile('Low' | 'Medium' | 'High')` lowers cost without removing effects. `renderDensity` scales the render resolution. Offer both in the settings menu and default phones to Low.

LuaJIT has trace and machine-code limits: very large functions or too many hot traces can stop compiling. Split big functions and avoid code that changes types in hot loops.

!!! info "Real hardware"
    Software OpenGL timings are not GPU timings. Always confirm a performance change on the device.

**Next:** [Engine internals](../internals/01-architecture.md).
