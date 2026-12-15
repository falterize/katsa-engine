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

- `addController` — source/engine/nodes/animation/animator.lua:202
- `addModifier` — source/engine/nodes/animation/animator.lua:171
- `applyRootMotion` — source/engine/nodes/animation/animator.lua:448
- `fitClip` — source/engine/nodes/animation/animator.lua:59
- `initialize` — source/engine/nodes/animation/animator.lua:12
- `load` — source/engine/nodes/animation/animator.lua:89
- `mount` — source/engine/nodes/animation/animator.lua:37
- `of` — source/engine/nodes/animation/animator.lua:23
- `removeController` — source/engine/nodes/animation/animator.lua:213
- `removeModifier` — source/engine/nodes/animation/animator.lua:189
- `transition` — source/engine/nodes/animation/animator.lua:138
- `update` — source/engine/nodes/animation/animator.lua:273
<!-- generated:end -->
