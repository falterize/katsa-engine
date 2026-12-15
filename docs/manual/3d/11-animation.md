# Animation

Playing the clips of a skinned model.

**You will learn**

- the `Animator` and its tracks,
- playing, blending and looping,
- masks, markers and root motion.

## Play a clip

A skinned model comes with an `Animator` (`model.animator`). A clip is an `AnimationTrack`:

```lua
-- fragment
local root, model = world:loadModel('scene://models/hero.glb', { name = 'Hero' })
local walk = model.animator:load('Walk')     -- the clip must exist in the file
walk.looped = true
walk:play(0.2)                               -- fade in over 0.2 seconds
```

`load(name)` returns the track and `play(fade)` starts it. Playing a second track blends it with the first: tracks are mixed by weight, so a short fade between `Idle` and `Walk` needs no code more than `walk:play(0.2)` and `idle:stop(0.2)`. Rigid animations (a door that swings) keep an internal controller: `(model.animator or model.controller):load(...)`.

## Per track

| Property | Meaning |
| --- | --- |
| `looped`, `loopMode` | repeat; `loopMode` is `None`, `Linear` or `PingPong` |
| `speed`, `weight` | playback rate and blend weight |
| `startTime`, `endTime` | play only part of the clip, in seconds |
| `order` | layer order when tracks overlap |
| `mask` | bones that this track is allowed to move |
| `playMode` | `Forward` or `Backward` |

A **mask** lets one clip drive the legs and another the arms: load `Run` for the whole body and `Aim` with a mask of the upper-body bones, both playing together. **Markers** call your code at a point of a clip (a footstep, the moment a sword hits).

## Root motion

A clip may move the character's root. `animator:applyRootMotion(...)` turns that into movement of a node, so a walk cycle with a measured stride keeps the feet on the ground without sliding. When physics moves the character instead, leave root motion off and set the clip's `speed` to match the walk speed.

## Cost control

`Animator.poseRate` limits how often the pose is evaluated, per model. Far characters can sample 10 times a second instead of 60: an `LODGroup` can set it for each level ([LOD](09-lod-and-instancing.md)). The skeleton limits (`maxBoneInfluences`, `bonePaletteLimit`) on `Mesh3D` bound the bones per vertex and per draw; a mesh over the limits is split into several draws and still looks the same.

## Without a skeleton

For a property you change over time (a door opening, a light flickering) use a tween or a `Ramp` node: [Core concepts: time](../core-concepts/13-time-and-pausing.md).

**Next:** [Animation trees](12-animation-trees.md).
