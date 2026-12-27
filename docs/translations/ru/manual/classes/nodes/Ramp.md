# Ramp

*Класс узла*

Кривая значений с целями и градиентными остановками для управления свойствами в диапазоне.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (8)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| adornee | nil | — | — | — |  |  | Узел, свойства которого меняет Ramp. Пусто — Parent. |
| goals | table | {…} | — | — |  |  | Значения свойств, которых нужно достичь. |
| mode | string | 'Static' | — | — | Static, Animated |  | Static: Ramp только поставляет значения (градиент, кривая времени жизни). Animated: он проигрывается и двигает свойства цели. |
| points | table | {{…}, {…}} | — | — |  |  | Ключи прогресса прохода: у каждой точки есть время (0..1) и значение; цветовой Ramp хранит цвета вместо чисел. |

## Собственные методы

- `addGoal` — source/engine/animation/ramp/rampLayout.lua:55
- `apply` — source/engine/nodes/animation/ramp.lua:190
- `applyLayout` — source/engine/animation/ramp/rampLayout.lua:70
- `evaluate` — source/engine/nodes/animation/ramp.lua:184
- `exportData` — source/engine/nodes/animation/ramp.lua:229
- `getEnabled` — source/engine/nodes/animation/ramp.lua:51
- `getTarget` — source/engine/animation/ramp/rampLayout.lua:17
- `gradientStops` — source/engine/animation/ramp/rampLayout.lua:113
- `initialize` — source/engine/nodes/animation/ramp.lua:76
- `isLifetime` — source/engine/animation/ramp/rampLayout.lua:23
- `isSpatialGradient` — source/engine/animation/ramp/rampLayout.lua:31
- `mount` — source/engine/nodes/animation/ramp.lua:123
- `pause` — source/engine/nodes/animation/ramp.lua:302
- `play` — source/engine/nodes/animation/ramp.lua:254
- `removeGoal` — source/engine/animation/ramp/rampLayout.lua:60
- `resume` — source/engine/nodes/animation/ramp.lua:302
- `setAdornee` — source/engine/nodes/animation/ramp.lua:169
- `setEnabled` — source/engine/nodes/animation/ramp.lua:57
- `setPlaying` — source/engine/nodes/animation/ramp.lua:68
- `stop` — source/engine/nodes/animation/ramp.lua:302
<!-- generated:end -->
