# Constraints

Joints between 3D bodies: hinges, ropes, springs, ragdoll joints.

**You will learn**

- how a constraint names its two ends,
- the ten kinds,
- limits, motors and removing a joint.

## Two attachments and a constraint

Each end is an `Attachment3D` (a point with an orientation) under a body or any of its descendants, including a `Bone3D`. A constraint node names the two attachments; their positions and orientations are the joint frames.

```lua
-- example
local anchor = world:create('Body3D', { name = 'Anchor', bodyType = 'Static', position = { 0, 10, 0 } })
local weight = world:create('Body3D', { name = 'Weight', position = { 4, 10, 0 } })
world:create('Collider3D', { shape = 'Sphere', size = { 1, 1, 1 } }, weight)
local a = world:create('Attachment3D', { position = { 0, 0, 0 } }, anchor)
local b = world:create('Attachment3D', { position = { 0, 0, 0 } }, weight)
local rope = world:create('RopeConstraint3D', { attachment0 = a, attachment1 = b })
print(rope.status)
```

Both bodies must be in the same world. A constraint is a node: disable or destroy it and the joint disappears; change an attachment and it is rebuilt. `allowCollision = false` makes the two bodies ignore each other.

## The kinds

| Node | Does |
| --- | --- |
| `BallSocketConstraint3D` | pins two points, free rotation |
| `HingeConstraint3D` | rotation around one axis, with limits and a motor |
| `SliderConstraint3D` | movement along one axis |
| `CylindricalConstraint3D` | slides and rotates around one axis |
| `UniversalConstraint3D` | two rotation axes (a joint of a car's shaft) |
| `RagdollConstraint3D` | a swing and twist cone for limbs |
| `WeldConstraint3D` | glues two bodies |
| `GenericConstraint3D` | limits per translation and rotation axis |
| `RopeConstraint3D` | a maximum distance |
| `SpringConstraint3D` | a distance spring with stiffness and damping |

The inspector offers reference pickers and shows only the limits, motors and spring settings that apply to the chosen kind. Reference the same bodies in several constraints to build chains and rigs: a bridge of planks is `HingeConstraint3D` between neighbours.

!!! tip
    A bone-driven rope and an animated physical rig are in the "Animation and Physics Laboratory" example; it uses all ten kinds.

**Next:** [Queries and contacts](04-queries-and-contacts.md).
