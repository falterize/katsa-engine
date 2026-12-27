# FrictionConstraint2D

*Node class*

Adds top-down friction between a body and the ground, limiting its linear and angular speed.

```lua
-- fragment
local a = ui:create('Body2D', { position = { 0, 4 } }, ui)
local b = ui:create('Body2D', { position = { 2, 4 }, bodyType = 'Static' }, ui)
ui:create('FrictionConstraint2D', { attachment0 = a, attachment1 = b }, ui)
```

<!-- generated:begin -->
Base chain: Constraint2D → Node

## Properties (31)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the joint is not simulated. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| attachment0 | nil | — | — | — |  |  | First endpoint attachment. |
| attachment1 | nil | — | — | — |  |  | Second endpoint attachment. |
| status | string | 'Waiting for attachments' | — | — |  |  | Read-only text describing the current state of the node (for example why it is not working). |
| limitsEnabled | nil | — | — | — |  |  | Turns the lower/upper limits on. |
| lowerLimit | number | -45 | — | — |  |  | Lower limit of the constraint motion (degrees for rotation, units for translation). |
| upperLimit | number | 45 | — | — |  |  | Upper limit of the constraint motion (degrees for rotation, units for translation). |
| motorEnabled | nil | — | — | — |  |  | Turns the motor on. |
| motorSpeed | number | 0 | — | — |  |  | Target speed of the motor. |
| motorForce | number | 0 | 0 | — |  |  | Maximum force or torque the motor may apply. |
| length | nil | — | 0 | — |  |  | Rest length in world units. |
| maxLength | nil | — | 0 | — |  |  | Largest allowed length in world units. |
| frequency | number | 4 | 0 | — |  |  | Stiffness of a soft constraint in hertz. 0 makes it rigid. |
| dampingRatio | number | 0.7 | 0 | 1 |  |  | Damping of a soft constraint, 0 = undamped, 1 = critically damped. |
| allowCollision | nil | — | — | — |  |  | Whether the two connected bodies may still collide with each other. |
| breakForce | number | 0 | 0 | — |  |  | Force above which the constraint breaks. 0 never breaks. |
| breakTorque | number | 0 | 0 | — |  |  | Torque above which the constraint breaks. 0 never breaks. |
| maxForce | number | 10000 | 0 | — |  |  | Largest force the constraint applies. |
| maxTorque | number | 10000 | 0 | — |  |  | Largest torque the constraint applies. |
| ratio | number | 1 | — | — |  |  | Coupling ratio. |
| linearOffset | nil | — | — | — |  |  | Target linear offset between the bodies. |
| angularOffset | nil | — | — | — |  |  | Target angular offset between the bodies in degrees. |
| correctionFactor | nil | — | 0 | 1 |  |  | How quickly the position error is corrected, 0..1. |
| joint0 | nil | — | — | — |  |  | First joint of the coupling. |
| joint1 | nil | — | — | — |  |  | Second joint of the coupling. |
| groundAnchor0 | nil | — | — | — |  |  | Fixed anchor above the first body. |
| groundAnchor1 | nil | — | — | — |  |  | Fixed anchor above the second body. |
| target | nil | — | — | — |  |  | Mouse constraint: the world point {x, y} the body is dragged toward, in world units. |

## Own methods

- `mount` — source/engine/nodes/physics/2d/constraints2D.lua:52
<!-- generated:end -->
