# Collider2D

Base chain: Node2D → Node

## Properties (21)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| position | userdata | Vector2(0, 0) | — | — |  |  | NO HINT |
| rotation | number | 0 | — | — |  |  | NO HINT |
| scale | userdata | Vector2(1, 1) | — | — |  |  | NO HINT |
| size | userdata | Vector2(32, 32) | — | — |  |  | NO HINT |
| alphaThreshold | number | 0.5 | 0 | 1 |  |  | NO HINT |
| collisionLevel | string | 'Simple' | — | — | Simple, Convex, Detailed |  | NO HINT |
| density | nil | — | 0 | — |  |  | NO HINT |
| friction | nil | — | 0 | — |  |  | NO HINT |
| image | nil | — | — | — |  |  | NO HINT |
| imageResolution | number | 128 | 1 | 2048 |  |  | NO HINT |
| isTrigger | nil | — | — | — |  |  | NO HINT |
| loop | nil | — | — | — |  |  | NO HINT |
| maxFixtures | number | 1024 | 1 | 16384 |  |  | NO HINT |
| points | nil | — | — | — |  |  | NO HINT |
| radius | nil | — | 0.001 | — |  |  | UICorner: Vector2 Scale/Offset relative to the shorter side, clamped to half that side. Button3D: world-unit distance from interaction source to Mesh3D origin. |
| restitution | nil | — | 0 | — |  |  | Bounce coefficient (dimensionless, >=0). Usually 0..1; >1 adds energy. Example: 0.7 for a bouncing ball. Contact uses both materials. |
| shape | string | 'Box' | — | — | Box, Circle, Polygon, Image, Edge, Chain |  | NO HINT |
| vertices | nil | — | — | — |  |  | NO HINT |

## Own methods

- `descriptor` — source/engine/nodes/physics/2d/collider2D.lua:36
- `initialize` — source/engine/nodes/physics/2d/collider2D.lua:23
- `mount` — source/engine/nodes/physics/2d/collider2D.lua:31
- `setPoints` — source/engine/nodes/physics/2d/collider2D.lua:60
