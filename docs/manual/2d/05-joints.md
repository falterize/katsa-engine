# Joints

Constraints tie two bodies together: a door on a hinge, a rope, a spring, a wheel on a car.

**You will learn**

- how to connect two bodies with attachments,
- the kinds of 2D constraint,
- limits, motors and breaking.

## Attachments and a constraint

Each end of a constraint is an `Attachment2D`: a point on a body. Create one under each body, then a constraint that names both:

```lua
-- example
local anchor = ui:create('Body2D', { name = 'Anchor', bodyType = 'Static', position = { 0, 300 } })
local ball = ui:create('Body2D', { name = 'Ball', position = { 150, 300 } })
ui:create('Collider2D', { shape = 'Circle', size = { 30, 30 } }, ball)

local a = ui:create('Attachment2D', { position = { 0, 0 } }, anchor)
local b = ui:create('Attachment2D', { position = { 0, 0 } }, ball)
local rope = ui:create('RopeConstraint2D', {
    attachment0 = a,
    attachment1 = b,
    maxLength = 150,
    allowCollision = false,
}, ui)
print(rope.status)
```

Both bodies must be in the same world, and both attachments must be given: until then `status` says `Waiting for attachments`. A constraint is a node: destroy it and the joint is gone. `enabled = false` releases the joint and `true` rebuilds it.

## The kinds

| Node | What it does |
| --- | --- |
| `HingeConstraint2D` | rotates around a point; `limitsEnabled`, `lowerLimit`, `upperLimit` in degrees, `motorEnabled`, `motorSpeed`, `motorForce` (the largest torque) |
| `BallSocketConstraint2D` | a hinge with free rotation by default |
| `PrismaticConstraint2D` | slides along the X axis of `attachment0`, with linear limits and a motor |
| `WeldConstraint2D` | glues two bodies; `frequency` and `dampingRatio` soften the weld |
| `RopeConstraint2D` | a maximum distance (`maxLength`) |
| `DistanceConstraint2D` | a fixed distance (`length`) |
| `SpringConstraint2D` | a distance spring: `length`, `frequency` (stiffness in hertz), `dampingRatio` (0 to 1) |
| `WheelConstraint2D` | suspension along the X axis of `attachment0` and an optional motor |
| `PulleyConstraint2D` | two bodies on a rope over fixed `groundAnchor0` and `groundAnchor1`, with a `ratio` |
| `GearConstraint2D` | couples two hinges or prismatic joints (`joint0`, `joint1`) with a `ratio` |
| `MotorConstraint2D` | drives the relative motion with `maxForce` and `maxTorque` |
| `FrictionConstraint2D` | a top-down "friction" with `maxForce` and `maxTorque` |
| `MouseConstraint2D` | pulls `attachment1` to a world target: the way to drag a body with the mouse |

## A door and a drawbridge

```lua
-- fragment
local hinge = ui:create('HingeConstraint2D', {
    attachment0 = frameAttachment,
    attachment1 = doorAttachment,
    limitsEnabled = true,
    lowerLimit = -90,
    upperLimit = 0,
}, ui)
```

## Breaking

`breakForce` and `breakTorque` set a limit above which the constraint breaks (0 never breaks). `constraint.isBroken` tells it; `constraint:repair()` joins it again. Listen to the `broken` signal for the moment of breaking to play a sound or a particle burst.

!!! tip
    For a static anchor in the world, use a static body: attach the joint to it, and keep it where the mechanism should hang.

**Next:** [2D effects](06-2d-effects.md).
