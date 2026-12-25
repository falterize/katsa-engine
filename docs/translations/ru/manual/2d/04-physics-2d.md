# 2D-физика

Тела и коллайдеры в `World2D`, как их использует 2D-урок.

**Вы узнаете**

- как включить физику и шагать ею,
- про тела, коллайдеры и триггеры,
- как двигать тело, пускать лучи и про единицы.

## Включение и шаг

```lua
-- fragment
local physics = scene:createPhysics2D({
    unitsPerMeter = 64,           -- сколько единиц мира в метре
    gravity = 700,                -- величина, единиц в секунду в квадрате
    gravityDirection = { 0, -1 }, -- вниз — это -Y
    fixedDelta = 1 / 60,
    interpolate = true,
})

-- в update2D(dt2D), где dt2D = scene.time:scaled(world2D)
world2D.physics:update(dt2D)
world2D:updateNodes(dt2D)
```

Шагайте каждым миром **ровно один раз** за кадр, причём физикой — до `updateNodes` и до того, как камера последует за целью. Физика идёт фиксированными шагами (см. [Кадр](../core-concepts/03-the-frame.md)); `interpolate` рисует между двумя шагами.

## Тела и коллайдеры

```lua
-- example
local floor = ui:create('Body2D', { name = 'Floor', bodyType = 'Static', position = { 0, 0 } })
ui:create('Collider2D', { shape = 'Box', size = { 2000, 40 }, position = { 0, -20 } }, floor)

local crate = ui:create('Body2D', { name = 'Crate', position = { 100, 200 }, friction = 0.6, density = 1 })
local box = ui:create('Collider2D', { shape = 'Box', size = { 40, 40 } }, crate)
ui:create('Frame', { size = { 1, 0, 1, 0 }, backgroundColor = { 0.8, 0.5, 0.2 }, backgroundTransparency = 0 }, box)
```

- `bodyType`: `Static` не двигается никогда (полы, стены), `Dynamic` двигают силы, `Kinematic` двигается только когда вы его двигаете и толкает динамические тела.
- У `Collider2D` `shape` — `Box`, `Circle`, `Polygon` (с `points`) или `Image` (вырезается по прозрачным пикселям картинки). Несколько коллайдеров под одним телом дают составную форму.
- `friction`, `restitution` (упругость), `density`, `linearDamping`, `angularDamping`, `fixedRotation` (персонаж, который никогда не опрокидывается), `bullet` (непрерывное обнаружение для быстрых тел), `gravityScale`.
- Фильтрация столкновений: `collisionGroup` называет группу; `canCollide` и `canQuery` отключают тело для столкновений или для запросов.

## Триггеры

Тело с `isTrigger = true` ничего не блокирует, а сообщает, кто внутри:

```lua
-- example
local zone = ui:create('Body2D', { name = 'Zone', bodyType = 'Static', isTrigger = true, position = { 300, 0 } })
ui:create('Collider2D', { size = { 80, 80 } }, zone)
zone.triggerEnter:connect(function(other) print(other.name .. ' entered') end)
zone.triggerExit:connect(function(other) print(other.name .. ' left') end)
```

Не уничтожайте тело внутри обработчика контакта или триггера: пометьте его и уничтожьте после шага.

## Движение тела

Где можно, пусть двигает физика (силы, гравитация). Персонажем управляют через скорость:

```lua
-- fragment
local body = player.physics                  -- физический объект узла Body2D
body:setVelocity({ speed, vy })          -- сохранить вертикальную часть, задать горизонтальную
body:applyImpulse({ 0, 400 })
body:teleport({ 0, 100 }, 0)                 -- прыжок в место: позиция и угол
local v = body:getVelocity()                 -- { x, y }, как у 3D-тела
local carry = platform.physics:getPointVelocity(player.position)   -- что платформа передаёт седоку
```

`node.physics` — физический объект узла-тела (у узлов-миров свой `.physics`, сервис, поэтому общий код использует `source.engine.physics.bodyOf(node)`). `node.velocity` и `node.angularVelocity` — живые свойства.

## Запросы

```lua
-- fragment
local hit = world2D.physics:raycast({ x, y }, { x, y - 30 })   -- node, collider, fraction, position, normal
local hits = world2D.physics:raycastAll({ 0, 100 }, { 1000, 100 })
local inside = world2D.physics:overlapBox({ 400, 100 }, { 100, 80 })
local near = world2D.physics:overlapCircle({ 400, 100 }, 50)
```

Короткий луч вниз от ног — обычная проверка «стою ли я на земле?». Запросы возвращают **узлы**.

## Единицы

Единица мира — не метр. `unitsPerMeter` (по умолчанию 64) переводит: гравитация 9,81 м/с² при 64 единицах на метр — 628 единиц/с². Никогда не меняйте глобальный масштаб `katsa.physics` ради одного мира; переводите через физику этого мира. Размеры коллайдеров в тех же единицах, что и позиции, так что бокс шириной 40 — это 40 единиц, а картинка такого же размера.

!!! warning
    Тела не должны быть крошечными или огромными по сравнению с метром: решатель настроен на объекты примерно от 0,1 до 10 метров. При 64 единицах на метр это от 6 до 640 единиц.

**Дальше:** [Соединения](05-joints.md).
