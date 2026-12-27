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
