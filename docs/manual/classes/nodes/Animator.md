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

- `addController` — source/engine/nodes/animation/animator.lua:207
- `addModifier` — source/engine/nodes/animation/animator.lua:175
- `applyRootMotion` — source/engine/nodes/animation/animator.lua:458
- `fitClip` — source/engine/nodes/animation/animator.lua:59
- `initialize` — source/engine/nodes/animation/animator.lua:12
- `load` — source/engine/nodes/animation/animator.lua:91
- `mount` — source/engine/nodes/animation/animator.lua:37
- `of` — source/engine/nodes/animation/animator.lua:23
- `removeController` — source/engine/nodes/animation/animator.lua:219
- `removeModifier` — source/engine/nodes/animation/animator.lua:194
- `transition` — source/engine/nodes/animation/animator.lua:142
- `update` — source/engine/nodes/animation/animator.lua:281
<!-- generated:end -->
