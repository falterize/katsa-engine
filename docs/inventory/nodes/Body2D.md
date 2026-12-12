# Body2D

Base chain: Node2D → Node

## Properties (27)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| position | userdata | Vector2(0, 0) | — | — |  |  | NO HINT |
| rotation | number | 0 | — | — |  |  | NO HINT |
| scale | userdata | Vector2(1, 1) | — | — |  |  | NO HINT |
| size | userdata | Vector2(32, 32) | — | — |  |  | NO HINT |
| transparency | number | 0 | 0 | 1 |  |  | NO HINT |
| angularDamping | number | 0.05 | 0 | — |  |  | Angular velocity decay in 1/second (>=0). 0 preserves spin; 2 makes rotation settle quickly. Independent of friction. |
| angularVelocity | number | 0 | — | — |  |  | NO HINT |
| autoSleep | boolean | true | — | — |  |  | NO HINT |
| bodyType | string | 'Dynamic' | — | — | Static, Dynamic, Kinematic |  | NO HINT |
| bullet | nil | — | — | — |  |  | NO HINT |
| canCollide | boolean | true | — | — |  |  | NO HINT |
| canQuery | boolean | true | — | — |  |  | NO HINT |
| collisionGroup | string | 'Default' | — | — | Default |  | NO HINT |
| density | number | 1 | 0 | — |  |  | NO HINT |
| fixedRotation | nil | — | — | — |  |  | NO HINT |
| friction | number | 0.5 | 0 | — |  |  | NO HINT |
| gravityScale | number | 1 | — | — |  |  | NO HINT |
| isSleeping | boolean | false | — | — |  |  | NO HINT |
| isTrigger | boolean | false | — | — |  |  | NO HINT |
| linearDamping | number | 0.05 | 0 | — |  |  | Linear velocity decay in 1/second (>=0). 0 has no drag; 1 slows free movement to about 37% in one second. Gravity still applies. |
| mass | nil | — | 0.001 | — |  |  | NO HINT |
| restitution | number | 0 | 0 | — |  |  | Bounce coefficient (dimensionless, >=0). Usually 0..1; >1 adds energy. Example: 0.7 for a bouncing ball. Contact uses both materials. |
| velocity | table | {0, 0} | — | — |  |  | NO HINT |

## Own methods

- `initialize` — source/engine/nodes/physics/2d/body2D.lua:62
- `mount` — source/engine/nodes/physics/2d/body2D.lua:78
