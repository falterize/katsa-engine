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
| mode | string | 'Static' | — | — | Static, Animated |  | Static: Ramp только поставляет значения (градиент, кривая времени жизни). Animated: он проигрывается и двигает свойства цели. |
| points | table | {{…}, {…}} | — | — |  |  | Ключи прогресса прохода: у каждой точки есть время (0..1) и значение; цветовой Ramp хранит цвета вместо чисел. |
| goals | table | {…} | — | — |  |  | Значения свойств, которых нужно достичь. |
| adornee | nil | — | — | — |  |  | Узел, свойства которого меняет Ramp. Пусто — Parent. |

## Собственные методы

- `addGoal` — source/engine/animation/ramp/rampLayout.lua:55
- `apply` — source/engine/nodes/animation/ramp.lua:220
- `applyLayout` — source/engine/animation/ramp/rampLayout.lua:70
- `evaluate` — source/engine/nodes/animation/ramp.lua:214
- `exportData` — source/engine/nodes/animation/ramp.lua:259
- `getEnabled` — source/engine/nodes/animation/ramp.lua:81
- `getTarget` — source/engine/animation/ramp/rampLayout.lua:17
- `gradientStops` — source/engine/animation/ramp/rampLayout.lua:113
- `initialize` — source/engine/nodes/animation/ramp.lua:106
- `isLifetime` — source/engine/animation/ramp/rampLayout.lua:23
- `isSpatialGradient` — source/engine/animation/ramp/rampLayout.lua:31
- `mount` — source/engine/nodes/animation/ramp.lua:153
- `pause` — source/engine/nodes/animation/ramp.lua:332
- `play` — source/engine/nodes/animation/ramp.lua:284
- `removeGoal` — source/engine/animation/ramp/rampLayout.lua:60
- `resume` — source/engine/nodes/animation/ramp.lua:332
- `setAdornee` — source/engine/nodes/animation/ramp.lua:199
- `setEnabled` — source/engine/nodes/animation/ramp.lua:87
- `setPlaying` — source/engine/nodes/animation/ramp.lua:98
- `stop` — source/engine/nodes/animation/ramp.lua:332
<!-- generated:end -->
