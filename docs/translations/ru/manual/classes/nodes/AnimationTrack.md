# AnimationTrack

*Класс узла*

Один проигрываемый клип со скоростью, диапазоном времени, зацикливанием, затуханием и необязательной маской костей.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (19)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | nil | — | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| additive | nil | — | — | — |  |  | Добавляет трек поверх остальных треков. |
| additiveReference | nil | — | — | — | FirstFrame, Rest |  | Опорная поза для аддитивных треков. |
| boneMask | table | {…} | — | — |  |  | Кости, на которые влияет трек. Пусто — все. |
| endTime | nil | — | 0 | — |  |  | Конец воспроизводимой части клипа, в секундах. |
| fadeIn | number | 0 | 0 | — |  |  | Секунды нарастания трека. |
| fadeOut | number | 0 | 0 | — |  |  | Секунды затухания трека. |
| loopMode | nil | — | — | — | Linear, PingPong |  | Как трек зацикливается. |
| looped | boolean | true | — | — |  |  | Перезапускать в конце. |
| order | number | 0 | — | — |  |  | Порядок трека; больший применяется позже. |
| playing | boolean | false | — | — |  |  | Проигрывается ли он. |
| speed | number | 1 | — | — |  |  | Скорость. |
| startTime | nil | — | 0 | — |  |  | Начало воспроизводимой части клипа, в секундах. |
| subtract | nil | — | — | — |  |  | Вычитает опорную позу из трека. |
| timePosition | number | 0 | 0 | — |  |  | Позиция воспроизведения в секундах. |
| weight | number | 1 | 0 | 1 |  |  | Вес трека при смешивании. |

## Собственные методы

- `advance` — source/engine/nodes/animation/animationTrack.lua:121
- `fade` — source/engine/nodes/animation/animationTrack.lua:57
- `getMarkerSignal` — source/engine/nodes/animation/animationTrack.lua:42
- `initialize` — source/engine/nodes/animation/animationTrack.lua:25
- `pause` — source/engine/nodes/animation/animationTrack.lua:95
- `play` — source/engine/nodes/animation/animationTrack.lua:76
- `range` — source/engine/nodes/animation/animationTrack.lua:67
- `resume` — source/engine/nodes/animation/animationTrack.lua:102
- `setPlaying` — source/engine/nodes/animation/animationTrack.lua:48
- `stop` — source/engine/nodes/animation/animationTrack.lua:110
<!-- generated:end -->
