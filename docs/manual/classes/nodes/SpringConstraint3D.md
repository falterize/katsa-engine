# SpringConstraint3D

*Node class*

A spring between two 3D bodies with stiffness and damping.

```lua
-- fragment
local a = world:create('Body3D', { position = { 0, 4, 0 } })
local b = world:create('Body3D', { position = { 2, 4, 0 }, bodyType = 'Static' })
world:create('SpringConstraint3D', { attachment0 = a, attachment1 = b })
```

<!-- generated:begin -->
Base chain: Constraint3D → Node

## Properties (19)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the joint is released and not simulated (status reads Disabled). |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| allowCollision | nil | — | — | — |  |  | Whether the two connected bodies may still collide with each other. |
| attachment0 | nil | — | — | — |  |  | First endpoint attachment. |
| attachment1 | nil | — | — | — |  |  | Second endpoint attachment. |
| breakForce | number | 0 | 0 | — |  |  | Force above which the constraint breaks. 0 never breaks. |
| breakTorque | number | 0 | 0 | — |  |  | Torque above which the constraint breaks. 0 never breaks. |
| damping | number | 2 | 0 | — |  | function | Velocity damping of the spring, in force per unit of speed. Higher settles faster. |
| dampingRatio | number | 0.7 | 0 | — |  |  | Damping of a soft constraint, 0 = undamped, 1 = critically damped. |
| frequency | number | 0 | 0 | — |  |  | Stiffness of a soft constraint in hertz. 0 makes it rigid. |
| length | number | 30 | 0 | — |  | function | Rest length of the spring, in world units. |
| lowerLimit | number | -45 | — | — |  |  | Lower limit of the constraint motion (degrees for rotation, units for translation). |
| motorForce | number | 0 | 0 | — |  |  | Maximum force or torque the motor may apply. |
| motorSpeed | number | 0 | — | — |  |  | Target speed of the motor. |
| status | string | 'Waiting for attachments' | — | — |  |  | Read-only text describing the current state of the node (for example why it is not working). |
| stiffness | number | 15 | 0 | — |  | function | Spring constant: force per world unit of stretch away from the rest length. |
| upperLimit | number | 45 | — | — |  |  | Upper limit of the constraint motion (degrees for rotation, units for translation). |

## Own methods

- `mount` — source/engine/nodes/physics/3d/constraintTypes/init.lua:25
<!-- generated:end -->
