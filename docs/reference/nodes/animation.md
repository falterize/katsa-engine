# Animation

Animator, tracks, graphs and the Ramp tween node.


Node index: [AnimationGraphNode](#animationgraphnode), [AnimationTrack](#animationtrack), [AnimationTransition](#animationtransition), [AnimationTree](#animationtree), [Animator](#animator), [Bone3D](#bone3d), [Ramp](#ramp)

### AnimationGraphNode

One node of an AnimationTree graph (clip, blend, state machine ...).

Example from the source:

```lua
local tree = world:create('AnimationTree', {}, modelRoot)
local mix = world:create('AnimationGraphNode', { type = 'Blend1D', param = 'speed' }, tree)
world:create('AnimationGraphNode', { type = 'Animation', clip = 'Idle', pointX = 0 }, mix)
world:create('AnimationGraphNode', { type = 'Animation', clip = 'Walk', pointX = 1 }, mix)
```

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `abort` | string | `''` | — | Trigger name that fades the shot out early. *Shown when `type` is one of `OneShot`.* |
| `blendMode` | string | `Interpolated` | `Interpolated`, `Discrete`, `Carry` | Interpolated mixes the neighbours, Discrete plays the nearest clip, Carry also keeps the phase. *Shown when `type` is one of `Blend1D`, `Blend2D`.* |
| `clip` | string | `''` | — | Animation clip of the model this tree drives. *Shown when `type` is one of `Animation`.* |
| `curve` | string | `Default` | `Default`, `Linear`, `Smooth`, `EaseIn`, `EaseOut` | Shape of the crossfade; Default is linear. *Shown when `type` is one of `Transition`, `StateMachine`.* |
| `endTime` | number | `0` | 0… | Seconds where the played part ends (0 = clip end). *Shown when `type` is one of `Animation`.* |
| `fade` | number | `0.2` | 0… | Crossfade seconds when the active input or state changes. *Shown when `type` is one of `Transition`, `StateMachine`.* |
| `fadeIn` | number | `0.1` | 0… | Seconds the shot takes to fade in. *Shown when `type` is one of `OneShot`.* |
| `fadeOut` | number | `0.1` | 0… | Seconds the shot takes to fade out. *Shown when `type` is one of `OneShot`.* |
| `filter` | string | `''` | — | Bone names (comma separated) this node affects; empty affects all bones. *Shown when `type` is one of `Blend`, `Add2`, `Add3`, `Sub2`, `OneShot`.* |
| `filterChildren` | boolean | `false` | — | Include the bones below the filtered ones. *Shown when `type` is one of `Blend`, `Add2`, `Add3`, `Sub2`, `OneShot`.* |
| `loopMode` | string | `Linear` | `None`, `Linear`, `PingPong` | None plays once, Linear loops, PingPong turns around at the ends. *Shown when `type` is one of `Animation`.* |
| `order` | number | `0` | — | Layer of the clip; higher layers play over lower ones. *Shown when `type` is one of `Animation`.* |
| `param` | string | `''` | — | Name of the tree parameter that drives this node (set with tree:set). Empty uses Value. *Shown when `type` is one of `Blend`, `Blend1D`, `Blend2D`, `Blend3`, `Add2`, `Add3`, `Sub2`, `TimeScale`, `TimeSeek`, `Transition`.* |
| `paramY` | string | `''` | — | Name of the parameter for the second axis. *Shown when `type` is one of `Blend2D`.* |
| `playMode` | string | `Forward` | `Forward`, `Backward` | Forward, or Backward from the end of the part. *Shown when `type` is one of `Animation`.* |
| `pointX` | number | `0` | — | Position of this input on the first axis of the blend space. *Shown when the node state allows it.* |
| `pointY` | number | `0` | — | Position of this input on the second axis of the blend space. *Shown when the node state allows it.* |
| `reference` | string | `FirstFrame` | `FirstFrame`, `Rest` | Pose the additive clips are measured against: their first frame, or the rest pose. *Shown when `type` is one of `Add2`, `Add3`, `Sub2`, `OneShot`.* |
| `request` | string | `''` | — | Trigger name that starts the shot (tree:trigger). *Shown when `type` is one of `OneShot`.* |
| `reset` | boolean | `true` | — | Restart the chosen input when it becomes active. *Shown when `type` is one of `Transition`.* |
| `restartOnRequest` | boolean | `false` | — | Restart the shot when it is requested while playing. *Shown when `type` is one of `OneShot`.* |
| `shotMode` | string | `Blend` | `Blend`, `Add` | Blend replaces the pose, Add adds the shot on top. *Shown when `type` is one of `OneShot`.* |
| `speed` | number | `1` | 0… | Playback speed of the clip. *Shown when `type` is one of `Animation`.* |
| `startState` | string | `''` | — | State the machine starts in (a child node name); empty uses the first by name. *Shown when `type` is one of `StateMachine`.* |
| `startTime` | number | `0` | 0… | Seconds where the played part starts (0 = clip start). *Shown when `type` is one of `Animation`.* |
| `stretch` | number | `1` | 0… | Extra speed factor of the played part of the clip. *Shown when `type` is one of `Animation`.* |
| `sync` | boolean | `false` | — | Keep the clips of this node in one shared phase. *Shown when `type` is one of `Blend`, `Blend1D`, `Blend2D`, `Blend3`, `Add2`, `Add3`, `Sub2`, `OneShot`, `Transition`.* |
| `type` | string | `Animation` | `Animation`, `Blend`, `Blend1D`, `Blend2D`, `Blend3`, `Add2`, `Add3`, `Sub2`, `OneShot`, `Transition`, `TimeScale`, `TimeSeek`, `StateMachine` | Kind of graph node. The children are its inputs, in order (Blend: a, b; Add2: base, add; OneShot: input, shot). |
| `value` | number | `0` | — | Fixed amount or scale, used when Param is empty. *Shown when `type` is one of `Blend`, `Blend3`, `Add2`, `Add3`, `Sub2`, `TimeScale`.* |

### AnimationTrack

One playing clip of an Animator: weight, speed, looping, fading and bone mask.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `additive` | boolean | — | — | Adds the track on top of other tracks. |
| `additiveReference` | string | — | `FirstFrame`, `Rest` | Reference pose used by additive tracks. |
| `boneMask` | table | `{}` | — | Bones the track affects. Empty means all. |
| `endTime` | number | — | 0… | End of the played part of the clip, in seconds. |
| `fadeIn` | number | `0` | 0… | Seconds to fade the track in. |
| `fadeOut` | number | `0` | 0… | Seconds to fade the track out. |
| `loopMode` | string | — | `Linear`, `PingPong` | How the track loops. |
| `looped` | boolean | `true` | — | Restart at the end. |
| `order` | number | `0` | — | Sort order of the track; larger is applied later. |
| `playing` | boolean | `false` | — | Whether it is playing. |
| `speed` | number | `1` | — | Speed. |
| `startTime` | number | — | 0… | Start of the played part of the clip, in seconds. |
| `subtract` | boolean | — | — | Subtracts the reference pose from the track. |
| `timePosition` | number | `0` | 0… | Playback position in seconds. |
| `weight` | number | `1` | 0…1 | Blend weight of the track. |

Methods:

- `AnimationTrack:advance(dt)`
- `AnimationTrack:fade(weight, duration)`
- `AnimationTrack:pause()`
- `AnimationTrack:play(fade, speed, weight)`
- `AnimationTrack:range()` — The part of the clip that plays: `startTime` .. `endTime` (the whole clip by default).
- `AnimationTrack:resume()`
- `AnimationTrack:setPlaying(value)`
- `AnimationTrack:stop(fade)`

### AnimationTransition

A transition between two states of a state-machine AnimationGraphNode.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `advance` | string | `Auto` | `Auto`, `Disabled` | Auto fires by itself; Disabled is only used by travel. |
| `curve` | string | `Default` | `Default`, `Linear`, `Smooth`, `EaseIn`, `EaseOut` | Shape of the crossfade; Default uses the state machine curve. |
| `expression` | string | `''` | — | Condition over the parameters, for example speed > 0.5 and not grounded. |
| `fade` | number | `-1` | -1… | Crossfade seconds; -1 uses the state machine fade. |
| `from` | string | `*` | `*`, `AnimationGraphNode43` | State the transition leaves; * is any state. |
| `onFinish` | boolean | `false` | — | Fire when the current state has finished playing. |
| `param` | string | `''` | — | Parameter or trigger name that must be set for the transition to fire. |
| `priority` | number | `0` | — | Lower numbers are tried first. |
| `reset` | boolean | `true` | — | Restart the target state when entering it. |
| `switch` | string | `Immediate` | `Immediate`, `Sync`, `AtEnd` | Immediate, Sync (new state continues at the same phase) or AtEnd (wait for the clip end). |
| `to` | string | `''` | `AnimationGraphNode43`, `End` | State the transition enters; End finishes the machine. |

### AnimationTree

Node that holds an AnimationGraphNode graph (blend trees and state machines) for the Animator of a model.

Example from the source:

```lua
world:create('AnimationTree', {
    animator = model.animator,            -- or place the node under the model instance
    definition = { type = 'Blend1D', param = 'speed', points = { { 0, 'Idle' }, { 1, 'Walk' } } },
}, modelRoot)
tree:set('speed', 0.5)                    -- parameters; tree:trigger('jump'); tree:travel('Air')
```

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `active` | boolean | `true` | — | Drives the Animator when on. Turn off to freeze the blend weights. |
| `animator` | node | — | — | The Animator of the model to drive. Empty uses the model this node sits under. |
| `definitionFile` | string | — | — | File that defines the graph. |
| `liveEdit` | boolean | `true` | — | When the graph is built from AnimationGraphNode children, rebuild it as soon as they are edited. |
| `state` | string | — | — | Active state of the first state machine in the graph. |

Methods:

- `AnimationTree:connect()` — Builds the tree as soon as an Animator is reachable (the model may appear after this node).
- `AnimationTree:get(name)`
- `AnimationTree:rebuild()` — Reads the graph again (after the nodes below were edited). Parameters keep their values.
- `AnimationTree:set(name, value)` — Parameter and travel calls work once the tree is connected (the first update after the model exists); before that they are remembered.
- `AnimationTree:travel(state, machine, fade)`
- `AnimationTree:trigger(name)`
- `AnimationTree:update(dt)`

### Animator

Plays animation clips on a model skeleton, blends them and runs skeleton modifiers (for example IK) after sampling.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `debugEnabled` | boolean | — | — | Draw debug information. |
| `poseRate` | number | — | 1…240 | Pose evaluations per second. |
| `rootMotionEnabled` | boolean | — | — | — |

Methods:

- `Animator:addController(controller)` — Controllers (see animation/tree) run before the tracks advance, so the weights and speeds they set apply to the same pose evaluation. A controller needs update(dt).
- `Animator:addModifier(modifier)` — Skeleton modifiers (see the `ik` plugin) run after animation sampling and before the pose matrices are rebuilt, ordered by `priority` (lower first), and edit the freshly sampled pose.
- `Animator:applyRootMotion(track)`
- `Animator:fitClip(clip, settings)` — A clip of this model plays as it is; a clip of another skeleton is retargeted onto this one by bone name (see animation/retarget.lua) and cached per clip and bone map.
- `Animator:load(identifier, settings)`
- `Animator:removeController(controller)`
- `Animator:removeModifier(modifier)`
- `Animator:transition(name, duration)`
- `Animator:update(dt)`

### Bone3D

A skeleton bone of an instantiated model, exposed as a node so it can be moved, parented to and inspected.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `transformPosition` | vector | — | — | Offset of the bone from its animated pose, in the bone frame (model units). It bends the skin. Zero together with the rotation costs nothing. |
| `transformRotation` | vector | — | — | Rotation offset of the bone from its animated pose, in degrees, in the bone frame. It bends the skin. |
| `restPosition` | vector | — | — | Rest-pose position. |
| `restRotation` | table | — | — | Rest-pose rotation. |
| `restScale` | vector | — | — | Rest-pose scale. |

### Ramp

Reusable sequence data. Static, it supplies a gradient or ramp sample (UI colour/alpha goals, emitter lifetime curves); Animated, it moves its target properties toward the goals over a playback time with interpolation, repeat and reverse.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `adornee` | node | — | — | Node whose properties the ramp changes. Empty uses the Parent. |
| `bindings` | table | `{}` | — | Properties the ramp drives. *Shown when the node state allows it.* |
| `goals` | table | `{}` | — | Property values to reach. |
| `interpolation` | string | `Linear` | — | Easing between start and goal. *Shown when the node state allows it.* |
| `layerGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). *Shown when the node state allows it.* |
| `mode` | string | `Static` | `Static`, `Animated` | Static: the ramp only supplies values (a gradient, a lifetime curve). Animated: it plays and moves its target properties. |
| `offset` | udim2 | `{0, 0, 0, 0}` | — | Spatial gradient only: shifts the gradient over its UI parent, as a UDim2 (share of the content area plus pixels). *Shown when the node state allows it.* |
| `playbackTime` | number | `1` | 0.0001… | Duration of one pass in seconds. *Shown when `mode` = `Animated`.* |
| `playing` | boolean | `false` | — | Whether it is playing. *Shown when `mode` = `Animated`.* |
| `points` | table | `{<table>, <table>}` | — | Progress keys over the pass: each point has a time (0..1) and a value; a colour ramp holds colours instead of numbers. |
| `repeatCount` | number | `0` | -1… | Number of repeats, 0 plays once. *Shown when `mode` = `Animated`.* |
| `repeatDelay` | number | `0` | 0… | Pause between repeats in seconds. *Shown when `mode` = `Animated`.* |
| `reverseDelay` | number | `0` | 0… | Pause before reversing in seconds. *Shown when `mode` = `Animated`.* |
| `reverses` | boolean | `false` | — | Plays backward after reaching the goal. *Shown when `mode` = `Animated`.* |
| `rotation` | number | `0` | — | Spatial gradient only: rotates the gradient, in degrees. *Shown when the node state allows it.* |
| `target` | string | `Background` | `Background`, `Text` | Colour ramp under a UI node: Background drives backgroundColor, Text drives textColor. *Shown when the node state allows it.* |
| `transparency` | number | `0` | — | Spatial gradient only: 0 is opaque, 1 is invisible. *Shown when the node state allows it.* |

Methods:

- `Ramp:addGoal(key, value)`
- `Ramp:apply(time)`
- `Ramp:applyLayout(parent)`
- `Ramp:evaluate(time, out)`
- `Ramp:exportData()`
- `Ramp:getEnabled()`
- `Ramp:getTarget()`
- `Ramp:gradientStops(key)`
- `Ramp:isLifetime()`
- `Ramp:isSpatialGradient()`
- `Ramp:pause()`
- `Ramp:play()`
- `Ramp:removeGoal(key)`
- `Ramp:resume()`
- `Ramp:setAdornee(target)`
- `Ramp:setEnabled(value)`
- `Ramp:setPlaying(value)`
- `Ramp:stop()`

<!-- book:nav -->
---
**Katsa book** · chapter 11, Node reference · page 7 of 13

[← Particles and ribbons](effects.md) · [Contents](../../book/README.md) · [Audio →](audio.md)
<!-- /book:nav -->
