# Collider2D

*Node class*

The shape of a `Body2D`, as a child of it. Without a collider a body has no shape.

```lua
-- example
local body = ui:create('Body2D', { position = { 200, 100 } })
ui:create('Collider2D', { shape = 'Circle', size = { 30, 30 } }, body)
ui:create('Collider2D', {
    shape = 'Polygon',
    size = { 60, 60 },
    points = { { -30, -30 }, { 30, -30 }, { 0, 30 } },
}, body)
```

`shape` is `'Box'` (default), `'Circle'`, `'Polygon'` (with `points`) or `'Image'` (a shape cut from the transparent pixels of `image`, see `collisionLevel` and `imageResolution`). `size` is the width and height in world units. A body may have several colliders; its mass comes from them and `density`.

<!-- generated:begin -->
Base chain: Node2D → Node

## Properties (21)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Off: the body ignores this collider (no collision, query or trigger). |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector2(0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | number | 0 | — | — |  |  | Rotation in degrees. |
| size | userdata | Vector2(32, 32) | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| scale | userdata | Vector2(1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| image | nil | — | — | — |  |  | Path of the image. |
| collisionLevel | string | 'Simple' | — | — | Simple, Convex, Detailed |  | Image shape quality. Simple: one outline of the opaque area; Convex: convex pieces; Detailed: keeps transparent holes, within maxFixtures. |
| imageResolution | number | 128 | 1 | 2048 |  |  | Image shape: the image is sampled on a grid of at most this many pixels along its longest side before the outline is built. |
| alphaThreshold | number | 0.5 | 0 | 1 |  |  | Image shape: pixels with alpha above this value count as solid (0..1). |
| maxFixtures | number | 1024 | 1 | 16384 |  |  | Upper bound of Box2D fixtures one image or polygon shape may create. |
| points | nil | — | — | — |  |  | Polygon points in local coordinates. |
| vertices | nil | — | — | — |  |  | Polygon, Edge and Chain shapes: local points {x, y} in world units, counterclockwise for a polygon. |
| shape | string | 'Box' | — | — | Box, Circle, Polygon, Image, Edge, Chain |  | Shape of the collider or emitter. |
| radius | nil | — | 0.001 | — |  |  | Radius of the Circle shape, in world units. |
| loop | nil | — | — | — |  |  | Chain shape: join the last vertex to the first so the chain is closed. |
| density | nil | — | 0 | — |  |  | Mass per area (2D) or volume (3D). |
| friction | nil | — | 0 | — |  |  | Friction coefficient. |
| restitution | nil | — | 0 | — |  |  | Bounce coefficient (dimensionless, >=0). Usually 0..1; >1 adds energy. Example: 0.7 for a bouncing ball. Contact uses both materials. |
| isTrigger | nil | — | — | — |  |  | Reports overlaps but does not collide. |

## Own methods

- `descriptor` — source/engine/nodes/physics/2d/collider2D.lua:49
- `initialize` — source/engine/nodes/physics/2d/collider2D.lua:32
- `mount` — source/engine/nodes/physics/2d/collider2D.lua:40
- `setPoints` — source/engine/nodes/physics/2d/collider2D.lua:74
<!-- generated:end -->
