# AnimationGraphNode

*Класс узла*

Один узел графа дерева анимации: клип с режимом воспроизведения, скоростью и настройками цикла.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (13)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | nil | — | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| clip | string | '' | — | — |  | type in Animation | Анимационный клип модели, которой управляет это дерево. |
| endTime | number | 0 | 0 | — |  | type in Animation | Секунда, на которой воспроизводимая часть заканчивается (0 = конец клипа). |
| loopMode | string | 'Linear' | — | — | None, Linear, PingPong | type in Animation | None играет один раз, Linear зацикливает, PingPong разворачивается на концах. |
| order | number | 0 | — | — |  | type in Animation | Слой клипа; верхние слои играют поверх нижних. |
| playMode | string | 'Forward' | — | — | Forward, Backward | type in Animation | Forward или Backward — от конца части. |
| speed | number | 1 | 0 | — |  | type in Animation | Скорость воспроизведения клипа. |
| startTime | number | 0 | 0 | — |  | type in Animation | Секунда, с которой начинается воспроизводимая часть (0 = начало клипа). |
| stretch | number | 1 | 0 | — |  | type in Animation | Дополнительный множитель скорости воспроизводимой части клипа. |
| type | string | 'Animation' | — | — | Animation, Blend, Blend1D, Blend2D, Blend3, Add2, Add3, Sub2, OneShot, Transition, TimeScale, TimeSeek, StateMachine |  | Вид узла графа. Его дочерние узлы — входы по порядку (Blend: a, b; Add2: base, add; OneShot: input, shot). |

## Собственные методы

- `initialize` — source/engine/nodes/animation/animationGraphNode.lua:138
<!-- generated:end -->
