# Microphone

*Класс узла*

Захватывает звук с микрофона и сообщает его уровень. Требует плагин `mediaDevices`.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (10)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| active | boolean | false | — | — |  |  | Record while this is on. |
| device | string | 'Default' | — | — | Default, ALSA Default |  | Microphone to record from. Default is the one the system uses. |
| gain | number | 1 | 0 | 8 |  |  | Volume applied to what read() returns. |
| level | number | 0 | — | — |  |  | Loudness of the last frame, 0 to 1. |
| sampleRate | number | 12000 | 8000 | 48000 |  |  | Samples per second (mono, 16 bit). 12000 is enough for speech. |
| status | string | 'stopped' | — | — |  |  | ready, stopped, or why the microphone cannot be used. |

## Собственные методы

- `getMicrophone` — source/plugins/media/mediaDevices/nodes/microphone.lua:71
- `initialize` — source/engine/nodes/core/specialNode.lua:56
- `read` — source/plugins/media/mediaDevices/nodes/microphone.lua:95
- `scriptUpdate` — source/plugins/media/mediaDevices/nodes/microphone.lua:111
- `update` — source/plugins/media/mediaDevices/nodes/microphone.lua:111
<!-- generated:end -->
