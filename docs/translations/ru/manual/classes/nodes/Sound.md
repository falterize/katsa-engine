# Sound

*Класс узла*

Проигрывает аудиофайл, при желании расположенный в 3D, с громкостью, скоростью, зацикливанием и потоковым чтением; также очередь для сгенерированного звука.

```lua
-- fragment
local sound = world:create('Sound', { source = 'shared://audio/effects/click.wav', spatial = true }, world)
sound.playing = true
```

<!-- generated:begin -->
Цепочка базовых классов: Node3D → Node

## Свойства (21)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: звук беззвучен (его усиление равно 0). |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Поворот в градусах. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| source | string | '' | — | — |  |  | Файл или объект, из которого читает узел. |
| playing | boolean | false | — | — |  |  | Проигрывается ли он. |
| looped | boolean | false | — | — |  |  | Перезапускать в конце. |
| volume | number | 1 | — | — |  |  | Громкость, 1 — уровень источника. |
| playbackSpeed | number | 1 | — | — |  |  | Множитель скорости воспроизведения, 1 — обычная. |
| time | number | 0 | — | — |  |  | Позиция воспроизведения в секундах. |
| duration | number | 0 | — | — |  |  | Длина в секундах, только чтение. |
| spatial | boolean | false | — | — |  |  | Позиционировать звук в 3D. |
| stream | boolean | false | — | — |  |  | Потоковое чтение с диска вместо полной загрузки. |
| minDistance | number | 20 | — | — |  |  | Расстояние, в пределах которого звук играет на полной громкости. |
| maxDistance | number | 300 | — | — |  |  | Дальше этого расстояния от камеры узел скрыт. 0 — без ограничения. |
| rolloff | string | 'LinearSquare' | — | — | Linear, LinearSquare, Inverse |  | Как быстро громкость падает с расстоянием. |
| stereoWidth | number | 4 | — | — |  |  | Стереоширина звука. |
| status | string | 'Stopped' | — | — |  |  | Текст только для чтения, описывающий текущее состояние узла (например, почему он не работает). |

## Собственные методы

- `clearQueue` — source/engine/nodes/audio/sound.lua:332
- `closeQueue` — source/engine/nodes/audio/sound.lua:303
- `feedHold` — source/engine/nodes/audio/sound.lua:348
- `feedStart` — source/engine/nodes/audio/sound.lua:340
- `getEnabled` — source/engine/nodes/audio/sound.lua:73
- `getQueueTime` — source/engine/nodes/audio/sound.lua:319
- `halt` — source/engine/nodes/audio/sound.lua:381
- `initialize` — source/engine/nodes/audio/sound.lua:94
- `isHeld` — source/engine/nodes/audio/sound.lua:326
- `isPlaying` — source/engine/nodes/audio/sound.lua:399
- `mount` — source/engine/nodes/audio/sound.lua:117
- `openQueue` — source/engine/nodes/audio/sound.lua:295
- `pause` — source/engine/nodes/audio/sound.lua:356
- `play` — source/engine/nodes/audio/sound.lua:240
- `queue` — source/engine/nodes/audio/sound.lua:313
- `seek` — source/engine/nodes/audio/sound.lua:404
- `setEnabled` — source/engine/nodes/audio/sound.lua:78
- `setPlaying` — source/engine/nodes/audio/sound.lua:86
- `start` — source/engine/nodes/audio/sound.lua:250
- `stop` — source/engine/nodes/audio/sound.lua:371
- `sync` — source/engine/nodes/audio/sound.lua:151
- `tell` — source/engine/nodes/audio/sound.lua:422
<!-- generated:end -->
