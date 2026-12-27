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

## Свойства (23)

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
| volume | number | 1 | 0 | 1 |  |  | Громкость, 1 — уровень источника. |
| playbackSpeed | number | 1 | 0.01 | 8 |  |  | Множитель скорости воспроизведения, 1 — обычная. |
| time | number | 0 | — | — |  |  | Позиция воспроизведения в секундах. |
| duration | number | 0 | — | — |  |  | Длина в секундах, только чтение. |
| spatial | boolean | false | — | — |  |  | Позиционировать звук в 3D. |
| stream | boolean | false | — | — |  |  | Потоковое чтение с диска вместо полной загрузки. |
| minDistance | number | 20 | 0 | — |  |  | Расстояние, в пределах которого звук играет на полной громкости. |
| maxDistance | number | 300 | 0 | — |  |  | Дальше этого расстояния от камеры узел скрыт. 0 — без ограничения. |
| rolloff | string | 'LinearSquare' | — | — | Linear, LinearSquare, Inverse |  | Как быстро громкость падает с расстоянием. |
| stereoWidth | number | 4 | 0 | — |  |  | Стереоширина звука. |
| group | nil | — | — | — |  |  | SoundGroup, через которую играет звук, помимо SoundGroup среди его предков; применяются её громкость и эффекты. |
| timeScaled | boolean | true | — | — |  |  | Следовать масштабу времени игровых часов и мира: замедление понижает высоту тона, а масштаб 0 ставит звук на паузу. Выключите для звуков интерфейса и музыки. |
| status | string | 'Stopped' | — | — |  |  | Текст только для чтения, описывающий текущее состояние узла (например, почему он не работает). |

## Собственные методы

- `clearQueue` — source/engine/nodes/audio/sound.lua:358
- `closeQueue` — source/engine/nodes/audio/sound.lua:326
- `feedHold` — source/engine/nodes/audio/sound.lua:374
- `feedStart` — source/engine/nodes/audio/sound.lua:366
- `getEnabled` — source/engine/nodes/audio/sound.lua:90
- `getQueueTime` — source/engine/nodes/audio/sound.lua:345
- `halt` — source/engine/nodes/audio/sound.lua:407
- `initialize` — source/engine/nodes/audio/sound.lua:111
- `isHeld` — source/engine/nodes/audio/sound.lua:352
- `isPlaying` — source/engine/nodes/audio/sound.lua:425
- `mount` — source/engine/nodes/audio/sound.lua:134
- `openQueue` — source/engine/nodes/audio/sound.lua:316
- `pause` — source/engine/nodes/audio/sound.lua:382
- `play` — source/engine/nodes/audio/sound.lua:257
- `queue` — source/engine/nodes/audio/sound.lua:336
- `seek` — source/engine/nodes/audio/sound.lua:430
- `setEnabled` — source/engine/nodes/audio/sound.lua:95
- `setPlaying` — source/engine/nodes/audio/sound.lua:103
- `start` — source/engine/nodes/audio/sound.lua:267
- `stop` — source/engine/nodes/audio/sound.lua:397
- `sync` — source/engine/nodes/audio/sound.lua:168
- `tell` — source/engine/nodes/audio/sound.lua:450
<!-- generated:end -->
