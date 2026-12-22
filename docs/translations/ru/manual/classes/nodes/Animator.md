# Animator

*Класс узла*

Проигрывает клипы анимации на модели и применяет модификаторы вроде IK прямо перед перестроением скелета.

```lua
-- fragment
-- the model has an Animator; load a clip and play it through an AnimationTrack
local track = world:create('AnimationTrack', { looped = true }, model)
```

<!-- generated:begin -->
Цепочка базовых классов: Node

(could not be created without arguments)

## Собственные методы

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
