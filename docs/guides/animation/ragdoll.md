# Ragdoll

The `ragdoll` plugin turns a skinned humanoid model into physical bodies. Enable it in the
scene settings (`plugins = { ragdoll = true }`) and add a `Ragdoll3D` node under the model root:

```lua
local ragdoll = world:create('Ragdoll3D', {
    name = 'PlayerRagdoll',
    source = playerBody, -- optional Body3D whose velocity the ragdoll inherits
}, model.root)
ragdoll.active = true
ragdoll:update()
```

While `active` is on, the node builds one capsule `Body3D` per segment (hips, chest, head, upper
arm, forearm, hand, thigh, shin, foot on both sides; a rig without hand or foot bones just ends its
limbs at the wrist and ankle). Each body carries a regular `Collider3D` child (shown in the Explorer
like any other collider) and the segments are joined by `RagdollConstraint3D`, and an Animator
modifier writes the bodies' poses back to the bones. Switching it off removes the bodies and the
animation takes over again. Bones are found by name (`Hips`, `Spine`, `UpperArm.L`, ...); a model
without a recognised skeleton reports the reason in the read-only `status` property.

| Property | Meaning |
| --- | --- |
| `active` | builds / removes the physical rig |
| `rig` | how the bones are grouped into segments (`Humanoid`, the only rig) |
| `source` | `Body3D` that supplies the initial velocity |
| `density`, `friction`, `damping` | body material |
| `thickness` | capsule radius relative to the segment length |
| `jointLimit` | maximum joint swing, degrees |
| `priority` | modifier order among other Animator modifiers (default 100, lower runs first) |
| `status` | read-only: why the ragdoll could not start, empty when it can |

`ragdoll:getBody('Hips')` returns the `Body3D` of a segment (nil while off). Segment names are `Hips`, `Chest`, `Head`, `UpperArmL`, `ForearmL`, `HandL`, `ThighL`, `ShinL`, `FootL` and the `R` twins (for example `ShinR`). The stareShooter
scene shows it: press R or the Ragdoll button; the walking capsule is paused and follows the
pelvis, and switching back stands the character up above where it lay.

<!-- book:nav -->
---
**Katsa book** · chapter 5, Models and animation · page 10 of 10

[← Inverse kinematics (`ik` plugin)](ik.md) · [Contents](../../book/README.md) · [2D physics and Camera2D →](../physics/physics2D.md)
<!-- /book:nav -->
