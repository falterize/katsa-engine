# Actor

*Класс узла*

Скрипт, работающий в рабочем потоке и общающийся с главным потоком сообщениями, чтобы тяжёлая работа не тормозила кадр.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (8)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | nil | — | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| script | string | '' | — | — |  |  | Lua-файл, который выполняют рабочие потоки. Он регистрирует обработчики через Actor.on(topic, fn). |
| workers | number | 1 | 1 | 64 |  |  | Рабочие потоки, выполняющие скрипт. Запросы уходят наименее занятому. |
| autoStart | boolean | true | — | — |  |  | Запустить рабочие потоки при создании узла. |
| messagesPerFrame | number | 64 | 1 | 4096 |  |  | Наибольшее число результатов, доставляемых на один рабочий поток за кадр. |

## Собственные методы

- `broadcast` — source/engine/nodes/core/actor.lua:160
- `getFallbackReason` — source/engine/nodes/core/actor.lua:137
- `getStats` — source/engine/nodes/core/actor.lua:170
- `initialize` — source/engine/nodes/core/actor.lua:44
- `isRunning` — source/engine/nodes/core/actor.lua:127
- `isThreaded` — source/engine/nodes/core/actor.lua:132
- `mount` — source/engine/nodes/core/actor.lua:52
- `on` — source/engine/nodes/core/actor.lua:146
- `request` — source/engine/nodes/core/actor.lua:165
- `send` — source/engine/nodes/core/actor.lua:155
- `start` — source/engine/nodes/core/actor.lua:72
- `stop` — source/engine/nodes/core/actor.lua:119
- `update` — source/engine/nodes/core/actor.lua:175
<!-- generated:end -->
