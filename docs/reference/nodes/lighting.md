# Lighting and environment

Lights and the per-world Environment.


Node index: [DirectionalLight3D](#directionallight3d), [Environment](#environment), [PointLight3D](#pointlight3d), [SpotLight3D](#spotlight3d)

### DirectionalLight3D

Sun-like light: one direction, no position, with cascaded shadows.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `color` | color | `{255, 245, 220}` | — | Colour of the node. |
| `brightness` | number | `1` | — | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| `castShadow` | boolean | `true` | — | Writes this node into the shadow maps as alpha tested geometry. |
| `shadowGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Layer group that decides which lights this node casts into and receives from. *Shown when the node state allows it.* |
| `priority` | number | `0` | — | Ranking when nodes compete for one role (the main sun among directional lights, the detectors answering one click): higher goes first, equal priorities fall back to the usual order. |

### Environment

The one required settings node of a world: sky, ambient light, fog, shadows, particles, debug and render quality.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `ambient` | table | `{255, 255, 255}` | — | Ambient light colour. |
| `toneMapping` | string | `Default3D` | — | Tone-mapping operator. |
| `exposure` | number | — | — | Exposure of tone mapping. |
| `systemLayers` | table | — | — | Engine layers drawn by this environment. |

Methods:

- `Environment:applyQualityProfile(name)` — Applies 'Low' | 'Medium' | 'High' (see graphics/quality/profiles.lua). Only numeric render and shadow settings change; no feature is disabled.
- `Environment:destroy()`

### PointLight3D

Light radiating from a point within a range.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `color` | color | `{255, 255, 255}` | — | Colour of the node. |
| `brightness` | number | `3` | — | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| `range` | number | `100` | — | Distance at which the light fades out. |
| `radius` | number | `5` | — | UICorner: Vector2 Scale/Offset relative to the shorter side, clamped to half that side. Button3D: world-unit distance from interaction source to Mesh3D origin. |
| `castShadow` | boolean | `true` | — | Writes this node into the shadow maps as alpha tested geometry. |
| `shadowGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Layer group that decides which lights this node casts into and receives from. *Shown when the node state allows it.* |
| `rainbow` | boolean | — | — | Cycles the light colour over time. |
| `fogClearing` | number | `0.5` | — | How much of the scene's volumetric fog this light burns away where it shines, like a fog lamp (0..1). Needs Fog > volumetric and lightClearing. |

### SpotLight3D

Cone-shaped light with a range and an inner/outer angle.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `color` | color | `{255, 255, 255}` | — | Colour of the node. |
| `brightness` | number | `3` | — | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| `range` | number | `100` | — | Distance at which the light fades out. |
| `radius` | number | `5` | — | UICorner: Vector2 Scale/Offset relative to the shorter side, clamped to half that side. Button3D: world-unit distance from interaction source to Mesh3D origin. |
| `castShadow` | boolean | `true` | — | Writes this node into the shadow maps as alpha tested geometry. |
| `shadowGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Layer group that decides which lights this node casts into and receives from. *Shown when the node state allows it.* |
| `rainbow` | boolean | — | — | Cycles the light colour over time. |
| `fogClearing` | number | `0.5` | — | How much of the scene's volumetric fog this light burns away where it shines, like a fog lamp (0..1). Needs Fog > volumetric and lightClearing. |

<!-- book:nav -->
---
**Katsa book** · chapter 11, Node reference · page 5 of 13

[← Rendering nodes](rendering.md) · [Contents](../../book/README.md) · [Particles and ribbons →](effects.md)
<!-- /book:nav -->
