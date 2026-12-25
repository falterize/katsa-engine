# Inverse kinematics

Making a hand reach a ball, a foot stand on a slope, a head look at the player.

**You will learn**

- the `InverseKinematics3D` node,
- the solver types and their settings,
- common problems.

## Set it up

1. Enable the plugin: `plugins = { ik = true }` in the scene settings.
2. Load a model that has an `Animator` (every animated glTF does).
3. Create the node **anywhere under the model's root**. It finds the model on its own.
4. Choose a `type`, the bones and the target.

```lua
-- fragment
local ik = world:create('InverseKinematics3D', {
    type = 'TwoBone',
    rootBone = 'mixamorig:RightArm',
    tipBone = 'mixamorig:RightHand',     -- the middle bone is the tip's parent
    target = ball,
    pole = elbowHint,                    -- the elbow bends toward this node
}, modelRoot)
```

In the editor the bone fields are dropdowns filled from the model, and `debug = true` draws the chain. IK runs **after** the animation: the animator evaluates the pose, then the solvers adjust it, so any pose or clip is the starting point.

## Types

| `type` | Use | Needs |
| --- | --- | --- |
| `TwoBone` | arms, legs | `tipBone`, `target`, optional `pole`, `softness` |
| `LookAt` | head, eyes, turret | bones, `target`, `forward`, `maxAngle`, `smoothing` |
| `FABRIK` | long chains | `rootBone`, `tipBone`, `target`, `iterations`, `tolerance` |
| `CCD` | chains with limits | the same plus `maxStep`, `jointLimit` |
| `Jacobian` | smooth long chains (tentacles, cranes) | the same plus `damping` |
| `Spline` | tails, spines, ropes | bones, and the curve goes through the node's `Node3D` children |
| `FK` | a pose by angles, no target | `rotation`, `falloff` |

Every type has `influence` (0 keeps the animation, 1 is the full solve; blend it to fade IK in), `priority` (the order among modifiers: lower runs first and later ones see the result), `enabled` and `debug`.

## A foot on the ground

```lua
-- fragment
-- every frame: find the ground under the foot with a ray, move the target there
local hit = world.physics:raycast({ foot.x, foot.y + 0.5, foot.z }, { foot.x, foot.y - 0.5, foot.z })
if hit then
    footTarget.position = hit.position
end
```

The target is an ordinary `Node3D`: move it by code, parent it to something that moves, or animate it.

## Common problems

| Problem | Fix |
| --- | --- |
| error `InverseKinematics3D needs tipBone` | choose `tipBone` |
| the elbow bends the wrong way | add a `pole` in front of or behind the elbow |
| the limb snaps straight at full reach | raise `softness` |
| the head turns too far | set `maxAngle`, add `smoothing` |
| a chain jitters | lower `maxStep`, raise `damping` or `iterations` |
| the dropdowns are empty | the node is not under a model yet |

The `ikLab` example scene has both hands following a ball with bent elbows and a switch between solvers.

**Next:** [Skeletons and blend shapes](14-skeletons-and-blend-shapes.md).
