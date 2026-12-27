# ParticleEmitter3D

*Класс узла*

Испускает 3D-частицы с формами, силами, кривыми цвета и размера и режимами смешивания.

```lua
-- fragment
world:create('ParticleEmitter3D', { position = { 0, 1, 0 } })
```

<!-- generated:begin -->
Цепочка базовых классов: Node3D → Node

## Свойства (46)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выключено здесь или у любого предка: новых частиц нет; disabledBehavior решает, доживают ли живые частицы или очищаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| transparency | number | 0 | 0 | 1 |  |  | 0 — непрозрачно, 1 — невидимо. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Поворот в градусах. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Масштаб по каждой оси. |
| inheritScale | nil | — | — | — |  |  | Включить масштаб пространственного родителя в систему координат этого узла и локальный перенос. False отбрасывает масштаб родителя; потомки наследуют получившуюся систему по собственной настройке. У Attachment3D по умолчанию false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| pixelate | boolean | false | — | — |  |  | Рисовать с выборкой по ближайшему соседу вместо сглаживания. |
| adornee | nil | — | — | — |  |  | Независимая опора излучения. None использует пространственный Parent. Владение и очистка по-прежнему следуют за Parent. |
| supportStatus | string | 'Ready' | — | — |  |  | Текст только для чтения, сообщающий, может ли текущее оборудование это делать. |
| acceleration | table | {0, 0, 0} | — | — |  |  | Постоянное ускорение частиц. |
| angularSpeed | table | {-45, 45} | — | — |  |  | Минимальная и максимальная скорость вращения в градусах в секунду. |
| atlasEnabled | boolean | false | — | — |  |  | Проигрывает анимацию атласа. |
| attractionEnabled | boolean | false | — | — |  |  | Притягивает частицы к `attractionPoint`. |
| blendMode | string | 'Alpha' | — | — | Alpha, Add, Multiply |  | Как цвета частиц смешиваются со сценой. |
| brightness | number | 1 | 0 | — |  |  | Неотрицательный множитель RGB. 1 сохраняет яркость содержимого. Не меняет альфу, не излучает свет и не даёт блум. |
| castShadow | boolean | false | — | — |  |  | Записывает этот узел в карты теней как геометрию с альфа-тестом. |
| collisionEnabled | boolean | false | — | — |  |  | Необязательные физические лучи точка-отрезок с общим ограниченным бюджетом обновления. Без твёрдого тела на каждую частицу. |
| direction | userdata | Vector3(0, 1, 0) | — | — |  |  | Направление излучения. |
| disabledBehavior | string | 'Drain' | — | — | Drain, Clear |  | Drain: прекратить автоматические рождения и дать частицам дожить; Clear: сразу удалить существующие частицы. |
| drag | number | 0 | — | — |  |  | Посекундная релаксация скорости к ветру; 0 — без сопротивления ветра. |
| fitMode | string | 'Stretch' | — | — | Fit, Crop, Stretch | imageMode in Decal/Atlas/XML | Как изображение вписывается в узел (например, растянуть или замостить). |
| gravityScale | number | 0 | — | — |  |  | Безразмерный множитель вектора гравитации в мировом пространстве. 0 отключает гравитацию; отрицательные значения отталкивают вверх. |
| imageMode | string | 'Decal' | — | — | Decal, Texture, Tiles, Atlas, XML |  | Как интерпретируется изображение: одиночное изображение, ячейка атласа или XML-спрайт. |
| lifetime | table | {1, 2} | — | — |  |  | Секунды: случайные Min / Max при рождении. |
| lightInfluence | number | 0 | 0 | 1 |  |  | 0: без освещения, узел показывает свой цвет и игнорирует свет, тени, туман и тональную компрессию. 1: полностью освещён сценой. Промежуточные значения смешивают оба. |
| liveCount | number | 0 | — | — |  |  | Текущее число живых частиц. Только чтение во время работы. |
| maxDistance | number | 600 | 0 | — |  |  | Отсечение рендера на частицу в мировых единицах; 0 отключает. OffscreenBehavior управляет симуляцией вне вида камеры. |
| maxParticles | number | 512 | 0 | 16384 |  |  | Предел рождений, дополнительно ограниченный общим бюджетом MaxParticles. После его снижения существующие частицы доживают. |
| offscreenBehavior | string | 'Pause' | — | — | Pause, Simulate |  | Pause останавливает симуляцию, рождения и запросы столкновений вне вида камеры. Simulate сохраняет непрерывную физику вне экрана. Существующие мировые частицы тоже участвуют в видимости. |
| orientation | string | 'Camera' | — | — | Camera, Velocity, Axes |  | Как частицы обращены к камере. |
| rate | number | 30 | — | — |  |  | Рождений в секунду, напрямую управляется Rate. |
| receiveShadow | boolean | false | — | — |  |  | Тени от других объектов затемняют этот узел. Видно, только когда узел освещён (см. его настройки света). |
| seed | number | 1 | 0 | 2147483647 |  |  | Случайное зерно эмиттера. |
| shape | string | 'Point' | — | — | Point, Box, Sphere, Disc, Cylinder |  | Форма коллайдера или эмиттера. |
| simulationSpace | string | 'World' | — | — | World, Local |  | Local (LockedOnPart): существующие частицы следуют за положением, поворотом и масштабом эмиттера/крепления. World: существующие частицы остаются в мировом пространстве. Изменения влияют на новые рождения. |
| speed | table | {5, 15} | 0 | — |  |  | Локальные единицы в секунду: Min / Max при рождении. |
| spread | number | 25 | — | — |  |  | Половина угла конуса в градусах, от 0 до 180. |
| startRotation | table | {0, 360} | — | — |  |  | Минимальный и максимальный начальный поворот в градусах. |
| startSize | table | {4, 8} | — | — |  |  | Полная ширина/высота квада в мировых единицах при рождении, до привязки `size` времени жизни. |
| texture | string | 'assets/textures/engine/particles/soft.png' | — | — |  |  | Путь к текстуре частицы. |
| useWorldGravity | boolean | true | — | — |  |  | Использовать Physics.gravity, если есть; иначе вектор гравитации эмиттера. Отключите, чтобы задать независимое поле. |
| windInfluence | number | 1 | — | — |  |  | Насколько сильно ветер мира двигает частицы. |

## Собственные методы

- `clear` — source/engine/nodes/effects/particleEmitter3D.lua:213
- `emissionMatrix` — source/engine/nodes/effects/particleEmitter3D.lua:178
- `emit` — source/engine/nodes/effects/particleEmitter3D.lua:205
- `getRenderWorldMatrix` — source/engine/nodes/effects/particleEmitter3D.lua:200
- `getWorldMatrix` — source/engine/nodes/effects/particleEmitter3D.lua:195
- `initialize` — source/engine/nodes/effects/particleEmitter3D.lua:132
- `mount` — source/engine/nodes/effects/particleEmitter3D.lua:149
- `setAdornee` — source/engine/nodes/effects/particleEmitter3D.lua:172
- `setSeed` — source/engine/nodes/effects/particleEmitter3D.lua:222
<!-- generated:end -->
