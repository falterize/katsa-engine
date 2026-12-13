# Render quality

Renderer properties are editable in Workspace Lighting / Render. `renderDensity`
uses the device DPI scale by default (clamped to 1..3); `msaa` defaults to 2 on desktop, except Intel UHD (0); mobile also defaults to 0.
`vsync` (boolean, default: the window's current setting) switches vertical sync at runtime; the Environment setting overrides the window.
Intel UHD keeps the fastest native-resolution path to preserve frame rate.
MSAA smooths geometry edges at additional GPU cost. Set it to 0 for the fastest
native-resolution path or 4 for stronger edge smoothing.
`actualMSAA` reports the accepted value. Canvas capabilities and color/depth
binding are checked before replacing existing targets. Unsupported combinations
fall back to zero MSAA.

`maxRenderPixels` defaults to 8,294,400 on Windows/Linux/macOS and 4,194,304
elsewhere; `maxRenderBytes` defaults to 402,653,184. The latter
limits an estimate of color/depth and resolve storage, not total driver memory.
When a limit (or the GPU) forces a lower `renderDensity` or `msaa`, the log gets one line, `Render quality reduced: renderDensity A -> B, msaa C -> D`, per change of the request.
The planner reduces MSAA and then resolution to fit. Raising budgets can improve
quality at a real memory/render cost. Shadows and world-UI canvases have separate
limits. Resolution and MSAA improve geometry edges; they cannot fix a physically
tiny panel or inadequate source image resolution. BillboardUI `canvasSize` is in
logical UI pixels, and its adaptive canvas density is bounded.
Screen UI fonts use exact target density, including fractional DPI; text origins
are snapped to physical target pixels without changing layout/hit rectangles.

<!-- diagram:renderBudget -->
<p align="center"><picture>
<source media="(prefers-color-scheme: dark)" srcset="../../images/diagrams/renderBudget-dark.png">
<img alt="The render quality planner compares the requested renderDensity and msaa with the pixel and byte budgets, lowers msaa and then resolution to fit, and logs the change." src="../../images/diagrams/renderBudget-light.png" width="900">
</picture></p>
<!-- /diagram:renderBudget -->

See `katsa.graphics.newCanvas`, `Canvas:getMSAA` and `Texture:getDPIScale`. Actual accepted MSAA
can differ from the requested count. No phone frame-rate gain is claimed.


## Windows display scaling

Startup enables per-monitor-v2 DPI awareness before the first window is created.
An unaware katsa host can otherwise be bitmap-scaled by Windows at 125% or 150%,
softening the whole image and every font. Older Windows uses system awareness as
a fallback. This affects only the game process; it does not change desktop scaling
or modify the katsa installation. A fused custom executable should also declare DPI
awareness in its application manifest, as recommended by
[Microsoft](https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-setprocessdpiawarenesscontext).

Windows SDL may report a graphics DPI scale of 1 while returning native-pixel
window dimensions. Do not multiply render density by Windows' 125% setting again:
that would add supersampling on top of the native framebuffer.

UI layout applies the monitor-to-graphics-DPI ratio separately. At Windows 125%,
48 logical UI units become 60 native pixels, with fonts rasterized at that density.
The initial 1280x720 logical window is scaled to the system DPI and clamped to the
work area; at 125% it normally opens at 1600x900 native pixels. Monitor changes
refit screen UI. This preserves readable control sizes without bitmap stretching
or increasing the 3D render density. See [responsive UI](../ui/uiLayout.md).

UI font density may be below 1 when a reference layout is fitted to a smaller
window. Glyphs are rasterized at that actual target density instead of rendering
large and then shrinking. Retained plain-text lines snap their aligned origins to
physical pixels. UI post-effect canvases inherit their actual target DPI, including
world-UI targets, instead of using the screen DPI by accident.

Linear image variants generate mipmaps and use up to 8x supported anisotropy for
stable distant/oblique textures. Explicit pixel-art variants keep nearest filtering
and no mipmap filtering. Source asset resolution still limits visible detail.


UI text uses cached physical-pixel fonts through `ui:rasterFont`, with
logical measurements and one inverse draw scale. Translucent groups and viewport overlays use native
pixel targets to avoid a second resampling step. See [text rendering](../ui/textRendering.md)
for the shared implementation and its transform limits.

## Quality profiles

`Environment:applyQualityProfile('Low' | 'Medium' | 'High')` (also in the F4 debug menu, which
cycles them) changes only numeric settings; no feature is switched off:

| Profile | renderDensity | msaa | shadow resolution cap | shadow distance | shadow updateHz | filterSamples | maxUpdateFaces |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Low (weak or integrated GPU) | 0.75 | 0 | 512 | 120 | 20 | 1 | 3 |
| Medium | 1 | 0 | 1024 | 180 | 30 | 1 | 6 |
| High | 1 | 2 | 4096 | 240 | 60 | 4 | 12 |

The shadow resolution is capped, never raised, so a scene's authored map size is respected.
`renderDensity` is the render-resolution scale (0.5-3): 0.75 renders the 3D view at 75% of the
window size and stretches it. `require('source.engine.graphics.quality.profiles').recommended()`
returns `'Low'` on Intel UHD graphics and `'High'` elsewhere; nothing applies it automatically.

## Light response: lightInfluence

Every shaded node (Mesh3D, Decal3D, ParticleEmitter2D/3D, Beam3D, Trail3D) has one number,
`lightInfluence`, from 0 (unlit: flat colour, no lights, shadows, fog or tone mapping) to 1 (fully lit).
Meshes default to 1; decals, particles and ribbons default to 0.
Renderers must read the value only through `Lighting.influence(node)` (it also forces 0 for billboards and for
system layers without lighting). In the world program (`assets/shaders/engine/world.glsl`), `lightInfluence = 0` compiles the unlit variant, other values
use the `lightDetach` uniform (1 - influence) to blend toward the flat colour.

## Rendering cost

- **Wireframe** (debug view) uses a minimal vertex and edge shader. It skips material composition, light
  and shadow preparation, particle draws and post-processing, works with skinned meshes, and leaves UI filled.
- **Opaque batches** keep instancing. Each object gets a compact light palette that drops lights whose
  spheres cannot touch the object's conservative bounds (a custom shader of unknown bounds keeps all
  lights), which saves fragment work without lowering the number of lights you configured.
- Specular shading is a GGX/Schlick approximation; the renderer has no image-based lighting.
- Selected `Shader3D` nodes are collected once per render preparation, and transform validation repeats only
  when an authored value changes.
- A ViewportFrame restores its ancestors' stencil masks after switching canvases, so Pixel or CRT `Shader2D`
  effects clip correctly; a shader's `zIndex` orders its application.

<!-- book:nav -->
---
**Katsa book** · chapter 4, Rendering · page 1 of 10

[← UIStyler plugin](../ui/uiStyler.md) · [Contents](../../book/README.md) · [Camera3D projection →](camera3D.md)
<!-- /book:nav -->
