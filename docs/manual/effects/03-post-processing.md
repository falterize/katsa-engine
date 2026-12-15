# Post-processing

Glow, ambient occlusion, depth of field, colour adjustments and anti-aliasing on the finished picture.

**You will learn**

- the effects and their switches,
- the order they run in,
- what they cost.

## Switch on

Each effect is a section of the 3D `Environment` with its own `enabled` switch. All are off by default, so a scene looks the same until it opts in.

```lua
-- example
local e = world.environment
e.glow.enabled = true
e.ssao.enabled, e.ssao.radius = true, 12            -- radius in world units
e.depthOfField.enabled, e.depthOfField.farDistance = true, 600
e.adjustments.enabled, e.adjustments.saturation = true, 1.2
e.fog.enabled, e.fog.volumetric = true, true        -- ray-marched fog with light shafts
e.render.screenSpaceAA = 'FXAA'
```

The chain order is: scene, SSAO, volumetric fog, depth of field, glow with adjustments, FXAA. The interface is drawn after the chain, so it is never blurred or darkened. Only enabled passes run.

## The effects

| Section | Main properties |
| --- | --- |
| `glow` | `intensity`, `strength`, `bloom`, `blendMode`, `hdrThreshold`, `levels` |
| `ssao` | `quality` (Low, Medium, High), `radius`, `intensity`, `power`: soft shadows in corners and creases |
| `depthOfField` | `farEnabled`, `farDistance`, `farTransition`, `nearEnabled`, `nearDistance`, `amount`, `quality` |
| `adjustments` | `brightness`, `contrast`, `saturation`, `colorCorrection` (a lookup-table strip), `colorCorrectionStrength` |
| `fog` | volumetric mode: `volumetricDistance`, `heightFalloff`, `anisotropy`, `lightEnergy`, `lightClearing`, `shadows`, `quality` |
| `render.screenSpaceAA` | `Disabled` or `FXAA` |

## Differences from the model they follow

- The scene is rendered in 8 bits and tone mapped inside the material shaders, so the glow threshold (`hdrThreshold`) is measured after tone mapping, between 0 and 1.
- Colour correction takes a strip of N slices, N × N wide and N tall (for example 256 × 16), not a 3D texture.
- SSAO and depth of field read the depth of the opaque scene; transparent surfaces are not part of it.
- There is no built-in temporal anti-aliasing and no vignette: put an `ImageRect` with a radial gradient over the screen. `Shader2D` can read the motion of the 3D render (`hint_velocity_texture`) and its own previous frame (`hint_history_texture`) to build more.

## Cost

Volumetric fog is a screen-space ray march lit by the sun, with cascaded shadows for light shafts, and by point and spot lights. Quality Low and Medium run at half resolution with 16 or 32 steps; High is 48 steps at full resolution. Changing any setting redraws the scene once, because depth and the post targets are rebuilt. `environment:applyQualityProfile` sets the SSAO, depth of field and glow quality together for the device and removes no effect ([Render quality](../3d/15-render-quality.md)).

!!! tip
    The effect that suits one scene does not suit another. Turn on one effect at a time and compare: SSAO for grounding, glow for bright lights, adjustments for mood.

You have finished the 3D, Physics, Audio and Effects sections. Networking and the tools come next.
