# AnimationTrack

*Класс узла*

Один проигрываемый клип со скоростью, диапазоном времени, зацикливанием, затуханием и необязательной маской костей.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (20)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | nil | — | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| playing | boolean | false | — | — |  |  | Проигрывается ли он. |
| speed | number | 1 | 0 | — |  |  | Скорость. |
| looped | boolean | true | — | — |  |  | Перезапускать в конце. |
| timePosition | number | 0 | 0 | — |  |  | Позиция воспроизведения в секундах. |
| weight | number | 1 | 0 | 1 |  |  | Вес трека при смешивании. |
| order | number | 0 | — | — |  |  | Порядок трека; больший применяется позже. |
| fadeIn | number | 0 | 0 | — |  |  | Секунды нарастания трека. |
| fadeOut | number | 0 | 0 | — |  |  | Секунды затухания трека. |
| boneMask | table | {…} | — | — |  |  | Кости, на которые влияет трек. Пусто — все. |
| startTime | nil | — | 0 | — |  |  | Начало воспроизводимой части клипа, в секундах. |
| endTime | nil | — | 0 | — |  |  | Конец воспроизводимой части клипа, в секундах. |
| loopMode | nil | — | — | — | Linear, PingPong |  | Как трек зацикливается. |
| additive | nil | — | — | — |  |  | Добавляет трек поверх остальных треков. |
| subtract | nil | — | — | — |  |  | Вычитает опорную позу из трека. |
| additiveReference | nil | — | — | — | FirstFrame, Rest |  | Опорная поза для аддитивных треков. |
| clip | nil | — | — | — |  |  | Анимационный клип, который проигрывает дорожка (аниматор задаёт его, когда загружает клип). |

## Собственные методы

- `advance` — source/engine/nodes/animation/animationTrack.lua:141
- `fade` — source/engine/nodes/animation/animationTrack.lua:67
- `getMarkerSignal` — source/engine/nodes/animation/animationTrack.lua:45
- `initialize` — source/engine/nodes/animation/animationTrack.lua:28
- `pause` — source/engine/nodes/animation/animationTrack.lua:115
- `play` — source/engine/nodes/animation/animationTrack.lua:94
- `range` — source/engine/nodes/animation/animationTrack.lua:85
- `resume` — source/engine/nodes/animation/animationTrack.lua:122
- `setPlaying` — source/engine/nodes/animation/animationTrack.lua:58
- `stop` — source/engine/nodes/animation/animationTrack.lua:130
<!-- generated:end -->
