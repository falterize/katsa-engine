# Animator

*Node class*

Plays animation clips on a model and applies modifiers such as IK just before the skeleton is rebuilt.

```lua
-- fragment
-- the model has an Animator; load a clip and play it through an AnimationTrack
local track = world:create('AnimationTrack', { looped = true }, model)
```

<!-- generated:begin -->
Base chain: Node

(could not be created without arguments)

## Own methods

- `addController` — source/engine/nodes/animation/animator.lua:230
- `addModifier` — source/engine/nodes/animation/animator.lua:191
- `applyRootMotion` — source/engine/nodes/animation/animator.lua:499
- `fitClip` — source/engine/nodes/animation/animator.lua:65
- `initialize` — source/engine/nodes/animation/animator.lua:18
- `load` — source/engine/nodes/animation/animator.lua:103
- `mount` — source/engine/nodes/animation/animator.lua:43
- `of` — source/engine/nodes/animation/animator.lua:29
- `removeController` — source/engine/nodes/animation/animator.lua:249
- `removeModifier` — source/engine/nodes/animation/animator.lua:217
- `transition` — source/engine/nodes/animation/animator.lua:158
- `update` — source/engine/nodes/animation/animator.lua:311
<!-- generated:end -->
