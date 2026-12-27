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

- `addController` — source/engine/nodes/animation/animator.lua:225
- `addModifier` — source/engine/nodes/animation/animator.lua:186
- `applyRootMotion` — source/engine/nodes/animation/animator.lua:494
- `fitClip` — source/engine/nodes/animation/animator.lua:60
- `initialize` — source/engine/nodes/animation/animator.lua:13
- `load` — source/engine/nodes/animation/animator.lua:98
- `mount` — source/engine/nodes/animation/animator.lua:38
- `of` — source/engine/nodes/animation/animator.lua:24
- `removeController` — source/engine/nodes/animation/animator.lua:244
- `removeModifier` — source/engine/nodes/animation/animator.lua:212
- `transition` — source/engine/nodes/animation/animator.lua:153
- `update` — source/engine/nodes/animation/animator.lua:306
<!-- generated:end -->
