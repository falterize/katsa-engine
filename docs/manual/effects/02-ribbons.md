# Ribbons

`Beam3D` and `Trail3D`: a strip between two nodes, and a strip that follows a moving one.

**You will learn**

- a beam between two points,
- a trail behind a moving object,
- the shared look settings.

## Beam3D

A textured ribbon between two nodes whose centre line is a cubic Bézier: a laser, a rope bridge, lightning.

```lua
-- example
local a = world:create('Attachment3D', { name = 'A', position = { 0, 2, 0 } })
local b = world:create('Attachment3D', { name = 'B', position = { 10, 2, 4 } })
local beam = world:create('Beam3D', {
    attachment0 = a,
    attachment1 = b,
    width0 = 0.4,
    width1 = 0.1,
    curveSize0 = 2,        -- the control point distance along each node's X axis
    curveSize1 = -2,
    segments = 24,
})
```

`attachment0` and `attachment1` accept **any `Node3D`**: a bone or a mesh works as well as an `Attachment3D`. Nothing is drawn while one is missing. `curveSize` 0 on both gives a straight beam. `segments` (1 to 128) is the smoothness; the Low and Medium profiles reduce it.

## Trail3D

A ribbon that remembers where a node has been.

```lua
-- example
local ball = world:create('Mesh3D', { name = 'Ball', shape = 'Sphere', size = { 1, 1, 1 }, position = { 0, 3, 0 } })
local trail = world:create('Trail3D', {
    lifetime = 0.8,
    width = 0.5,
    minLength = 0.1,
    maxPoints = 128,
}, ball)
```

`trailMode = 'Single'` uses one node and keeps the width turned to the camera. `'Dual'` uses `attachment0` and `attachment1` as the top and bottom edges of the strip (a sword blade); their distance is the width. A jump longer than `breakDistance` clears the trail (a teleport). `lifetime` is how long a point lives; `minLength` how far the node must move before a point is stored; `maxLength` cuts the path behind the head; `maxPoints` is a hard cap. `trail:clear()` removes the points. Points age with the world's simulation clock, so pause and `timeScale` apply.

## Shared look

- `texture`, `imageMode`, `pixelate`: as on every image node. `textureMode` is `Stretch` (once over the strip), `Wrap` (repeat every `textureLength`) or `Static`; `textureSpeed` scrolls the pattern.
- A child `RibbonRamp` holds `color`, `transparency` and `width` curves along the strip (a beam from end 0 to end 1, a trail from head to tail), so a trail can fade and thin out.
- `lightEmission` from 0 to 1 blends from normal alpha to additive glow, `lightInfluence` from unlit to lit, `brightness` scales the result.
- `castShadow`, `receiveShadow` and `shadowAlphaCutoff` work as for particles.

The `ribbonLab` example scene shows a beam, a single and a dual trail.

**Next:** [Post-processing](03-post-processing.md).
