# Webcam

*Класс узла*

Передаёт кадры с камеры. Требует плагин `mediaDevices`.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (13)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| active | boolean | false | — | — |  |  | Capture while this is on. |
| actualSize | table | {0, 0} | — | — |  |  | The size the camera really delivers. |
| device | string | 'Default' | — | — | Default |  | Webcam to use. Default is the first one the system lists. |
| fps | number | 30 | 1 | 120 |  |  | Requested frames per second. |
| height | number | 480 | 16 | 4096 |  |  | Requested picture height. |
| measuredFps | number | 0 | — | — |  |  | Frames per second received over the last second. |
| mirror | boolean | false | — | — |  |  | Flip the picture left to right (a selfie view). |
| status | string | 'stopped' | — | — |  |  | ready, stopped, or why the webcam cannot be used. |
| width | number | 640 | 16 | 4096 |  |  | Requested picture width in pixels. |

## Собственные методы

- `getImage` — source/plugins/media/mediaDevices/nodes/webcam.lua:86
- `getWebcam` — source/plugins/media/mediaDevices/nodes/webcam.lua:81
- `initialize` — source/engine/nodes/core/specialNode.lua:50
- `scriptUpdate` — source/plugins/media/mediaDevices/nodes/webcam.lua:101
- `update` — source/plugins/media/mediaDevices/nodes/webcam.lua:101
<!-- generated:end -->
