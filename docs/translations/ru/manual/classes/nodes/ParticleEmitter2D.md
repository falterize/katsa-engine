# ParticleEmitter2D

*Класс узла*

Создаёт 2D-частицы: искры, дым, пыль. Испускает непрерывно с `rate` частиц в секунду или только по требованию через `emit`.

```lua
-- example
local sparks = ui:create('ParticleEmitter2D', {
    position = { 300, 200 },
    rate = 0,
    lifetime = { 0.3, 0.7 },
    speed = { 80, 220 },
    spread = 180,
    startSize = { 5, 10 },
    maxParticles = 120,
})
sparks:emit(24)
```

`lifetime`, `speed` и `startSize` принимают диапазон `{ min, max }`. `spread` — конус в градусах вокруг `direction`. `gravityScale` — насколько гравитация тянет частицы. `maxParticles` ограничивает число живых частиц, а значит и стоимость.

<!-- generated:begin -->
Цепочка базовых классов: Node2D → Node

## Свойства (41)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выключено здесь или у любого предка: новых частиц нет; disabledBehavior решает, доживают ли живые частицы или очищаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | Vector2(0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | number | 0 | — | — |  |  | Поворот в градусах. |
| size | userdata | Vector2(32, 32) | — | — |  |  | Размер узла. UI-узлы используют UDim2 (масштаб и пиксели). |
| scale | userdata | Vector2(1, 1) | 1e-06 | — |  |  | Масштаб по каждой оси. |
| transparency | number | 0 | 0 | 1 |  |  | 0 — непрозрачно, 1 — невидимо. |
| acceleration | table | {0, 0} | — | — |  |  | Постоянное ускорение частиц. |
| adornee | nil | — | — | — |  |  | Необязательная опора излучения в том же World2D; владение следует за Parent. |
| angularSpeed | table | {-45, 45} | — | — |  |  | Минимальная и максимальная скорость вращения в градусах в секунду. |
| atlasEnabled | boolean | false | — | — |  |  | Проигрывает анимацию атласа. |
| attractionEnabled | boolean | false | — | — |  |  | Притягивает частицы к `attractionPoint`. |
| blendMode | string | 'Alpha' | — | — | Alpha, Add, Multiply |  | Как цвета частиц смешиваются со сценой. |
| brightness | number | 1 | 0 | — |  |  | Неотрицательный множитель RGB. 1 сохраняет яркость содержимого. Не меняет альфу, не излучает свет и не даёт блум. |
| collisionEnabled | boolean | false | — | — |  |  | Частицы сталкиваются с миром. |
| direction | table | {0, 1} | — | — |  |  | Направление излучения. |
| disabledBehavior | string | 'Drain' | — | — | Drain, Clear |  | Что делают живые частицы, когда эмиттер отключён. |
| drag | number | 0 | — | — |  |  | Замедляет частицы со временем. |
| gravityScale | number | 0 | — | — |  |  | Множитель гравитации мира для этого тела. |
| imageMode | string | 'Decal' | — | — | Decal, Texture, Tiles, Atlas, XML |  | Как интерпретируется изображение: одиночное изображение, ячейка атласа или XML-спрайт. |
| lifetime | table | {1, 2} | — | — |  |  | Минимальное и максимальное время жизни частицы в секундах. |
| lightInfluence | number | 0 | 0 | 1 |  |  | Насколько освещение сцены влияет на результат. |
| liveCount | number | 0 | — | — |  |  | Число живых частиц, только чтение. |
| maxDistance | number | 0 | 0 | — |  |  | Дальше этого расстояния от камеры узел скрыт. 0 — без ограничения. |
| maxParticles | number | 512 | 0 | 16384 |  |  | Наибольшее число одновременно живых частиц. |
| offscreenBehavior | string | 'Pause' | — | — | Pause, Simulate |  | Что делает эмиттер, пока он вне экрана. |
| orientation | string | 'Camera' | — | — | Camera, Velocity, Axes |  | Как частицы обращены к камере. |
| rate | number | 30 | — | — |  |  | Частиц в секунду. |
| seed | number | 1 | 0 | 2147483647 |  |  | Случайное зерно эмиттера. |
| shape | string | 'Point' | — | — | Point, Box, Disc, Line |  | Форма коллайдера или эмиттера. |
| simulationSpace | string | 'World' | — | — | World, Local |  | Local (LockedOnPart): существующие частицы следуют за положением, поворотом и масштабом эмиттера/крепления. World: существующие частицы остаются в мировом пространстве. Изменения влияют на новые рождения. |
| speed | table | {40, 100} | 0 | — |  |  | Скорость. |
| spread | number | 25 | — | — |  |  | Угол конуса излучения в градусах. |
| startRotation | table | {0, 360} | — | — |  |  | Минимальный и максимальный начальный поворот в градусах. |
| startSize | table | {8, 16} | — | — |  |  | Минимальный и максимальный начальный размер. |
| texture | string | 'assets/textures/engine/particles/soft.png' | — | — |  |  | Путь к текстуре частицы. |
| useWorldGravity | boolean | true | — | — |  |  | Применять к частицам гравитацию мира. |
| windInfluence | number | 1 | — | — |  |  | Насколько сильно ветер мира двигает частицы. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |

## Собственные методы

- `clear` — source/engine/nodes/effects/particleEmitter3D.lua:213
- `emissionMatrix` — source/engine/nodes/effects/particleEmitter2D.lua:139
- `emit` — source/engine/nodes/effects/particleEmitter2D.lua:184
- `getEffectiveOpacity` — source/engine/nodes/effects/particleEmitter2D.lua:125
- `getRenderWorldMatrix` — source/engine/nodes/effects/particleEmitter2D.lua:179
- `getWorldMatrix` — source/engine/nodes/effects/particleEmitter2D.lua:174
- `initialize` — source/engine/nodes/effects/particleEmitter2D.lua:96
- `mount` — source/engine/nodes/effects/particleEmitter2D.lua:108
- `setSeed` — source/engine/nodes/effects/particleEmitter3D.lua:222
<!-- generated:end -->
