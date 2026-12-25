# Преобразования

Где находится узел, как повёрнут и какого он размера, и как ребёнок следует за родителем.

**Вы узнаете**

- систему координат и единицы,
- локальное и мировое пространство,
- как перенести узел к другому родителю, чтобы он не прыгнул.

## Основы

У каждого пространственного узла есть `position`, `rotation` и `scale` относительно родителя. В 3D: +X вправо, +Y вверх, +Z вперёд; углы в **градусах**; `scale` умножает всю ветку. В 2D: Y вверх, `rotation` — одно число в градусах (против часовой), позиция — центр.

```lua
-- example
local arm = world:create('Node3D', { name = 'Arm', position = { 2, 0, 0 }, rotation = { 0, 90, 0 } })
local hand = world:create('Node3D', { name = 'Hand', position = { 0, 0, 1 } }, arm)
local p = hand:getWorldTransform().position
print(p[1], p[2], p[3])
```

`getWorldTransform()` возвращает новую таблицу с `position`, `rotation` и `scale` в мировом пространстве; `setWorldTransform(pose)` ставит узел в мире независимо от родителей.

## Локальное и мировое

`position` узла *локальная*: она измеряется в пространстве родителя. Когда родитель двигается, ребёнок едет за ним, а его `position` не меняется. Переводить точки между пространствами:

```lua
-- example
local box = world:create('Node3D', { position = { 10, 0, 0 }, rotation = { 0, 90, 0 } })
local world_point = box:pointToWorldSpace({ 0, 0, 5 })
local local_point = box:pointToLocalSpace(world_point)
print(local_point[1], local_point[2], local_point[3]) -- 0  0  5
```

`pointToWorldSpace` учитывает перенос; `vectorToWorldSpace` — для направлений, без переноса. У `Node2D` те же четыре вызова с таблицами `{ x, y }`.

## Точная и отрисовываемая поза

Физика двигает тела фиксированными шагами, а с `interpolate = true` картинка рисуется между двумя последними шагами. Поэтому у тела в кадре две позы:

| Точная (последний шаг физики) | Отрисовываемая (этот кадр) |
| --- | --- |
| `getWorldPosition()`, `getWorldCFrame()`, `getWorldMatrix()` | `getRenderWorldPosition()`, `getRenderWorldCFrame()`, `getRenderWorldMatrix()` |
| 2D: `getWorldPose()` (x, y, угол) | 2D: `getRenderWorldPose()` |

Точная поза — для игровой логики: лучей, расстояний, появления объектов. Отрисовываемая — для того, что должно держаться за картинку: камеры, которая следует за телом, или метки над ним; если они следуют за точной позой, то дрожат относительно тела. У узла, который физика не двигает, поза одна, и оба вызова возвращают её.

## Перенос к другому родителю

Присваивание `node.parent` сохраняет **локальную** позу: узел прыгнет, если новый родитель в другом месте. Чтобы узел остался на месте в мире:

```lua
-- example
local a = world:create('Node3D', { name = 'A', position = { 5, 0, 0 } })
local b = world:create('Node3D', { name = 'B', position = { -5, 0, 0 } })
local item = world:create('Node3D', { name = 'Item', position = { 1, 0, 0 } }, a)
item:setParent(b, { keepWorldTransform = true })
print(item:getWorldTransform().position[1], item.position[1]) -- 6  11
```

## CFrame

`CFrame` — жёсткая поза (позиция и поворот, без масштаба). `node.cframe` — локальная, `node.worldCFrame` — в мире; запись сохраняет масштаб узла.

```lua
-- example
local marker = world:create('Node3D', { name = 'Marker' })
marker.worldCFrame = CFrame.new(0, 5, 0)
print(marker.position[2]) -- 5
```

!!! note
    Нулевой и отрицательный масштаб не поддерживаются. `Mesh3D.size` — размер геометрии, дети его не наследуют; `scale` наследуют.

**Дальше:** [Сигналы](06-signals.md).
