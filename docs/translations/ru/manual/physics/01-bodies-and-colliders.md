# Тела и коллайдеры

Основа 3D-физики: тело, которое двигается, и коллайдеры, задающие его форму.

**Вы узнаете**

- про типы `Body3D` и формы `Collider3D`,
- про гравитацию, силы и скорость,
- про триггеры.

## Тело с коллайдером

```lua
-- example
local floor = world:create('Body3D', { name = 'Floor', bodyType = 'Static', position = { 0, -0.5, 0 } })
world:create('Collider3D', { shape = 'Box', size = { 40, 1, 40 } }, floor)
world:create('Mesh3D', { shape = 'Box', size = { 40, 1, 40 } }, floor)       -- картинка едет вместе с телом

local ball = world:create('Body3D', { name = 'Ball', position = { 0, 10, 0 }, restitution = 0.5 })
world:create('Collider3D', { shape = 'Sphere', size = { 2, 2, 2 } }, ball)
world:create('Mesh3D', { shape = 'Sphere', size = { 2, 2, 2 } }, ball)
```

**Тело** хранит физическое состояние, **коллайдер** — форму, **меш** — картинку. Коллайдер и меш — дети тела, поэтому двигаются вместе. Тело без коллайдера — бокс своего `size`, и в лог пишется предупреждение.

| `bodyType` | Поведение |
| --- | --- |
| `Static` | не двигается никогда: полы, стены |
| `Dynamic` | двигается силами, гравитацией и контактами |
| `Kinematic` | двигается только вами; толкает динамические тела |

## Коллайдеры

`shape` — `Box`, `Sphere`, `Capsule`, `Cylinder`, `Cone`, `Geometry` или `Points`. Первые пять задаются `size` в мировых единицах так же, как `Mesh3D` этой формы: бокс — рёбрами, сфера — диаметром, капсула или цилиндр — диаметром по X и Z и **полной** высотой по Y.

| Настройка | У | Значение |
| --- | --- | --- |
| `friction`, `restitution` | тела | сцепление и упругость |
| `density`, `mass` | тела | масса берётся из объёма форм на плотность, если не задан `mass` |
| `linearDamping`, `angularDamping` | тела | замедление как сопротивление воздуха |
| `gravityScale` | тела | множитель гравитации мира (0 — парит) |
| `autoSleep` | тела | покоящиеся тела перестают стоить времени |
| `bullet` | тела | проводит быстрое тело вдоль всего пути, чтобы оно не проваливалось в тонкий пол и не пролетало сквозь него (только Jolt; Oimo его игнорирует и пишет предупреждение) |
| `canCollide`, `canQuery`, `isTrigger`, `collisionGroup` | коллайдера | сталкивается ли, видят ли его запросы, только ли зона, и имя группы |

`gravity` мира (по умолчанию 9,81, единиц в секунду в квадрате) и `gravityDirection` (по умолчанию вниз) — свойства `World3D`. Нулевое направление выключает гравитацию.

## Движение тела

```lua
-- fragment
ball.velocity = { 3, 0, 0 }                  -- живое состояние — свойство
ball.physics:applyImpulse({ 0, 40, 0 })      -- все методы лежат в node.physics
ball.physics:teleport({ 0, 20, 0 })          -- двигает тело решателя и его картинку вместе
local scratch = {}
ball.physics:getVelocity(scratch)            -- без новой таблицы; используйте в цикле
```

`node.physics` — физический объект, который симулирует решатель; у него есть `teleport`, `setVelocity`, `applyForce`, `applyImpulse`, `applyTorque`, `applyForceAt(value, point)`, `setMass`, `wake`, `sleep` и `getContacts`. Вызывать их внутри обработчика контакта безопасно: изменения применяются сразу после шага. Угловая скорость в 3D — в радианах в секунду.

!!! warning
    Не задавайте `position` динамического тела каждый кадр, чтобы его двигать: вы боретесь с решателем. Используйте `velocity`, силы или тело `Kinematic`.

## Триггеры

Коллайдер с `isTrigger = true` ничего не блокирует и сообщает, кто внутри:

```lua
-- example
local zone = world:create('Body3D', { name = 'Zone', bodyType = 'Static', position = { 0, 1, 0 } })
world:create('Collider3D', { shape = 'Box', size = { 6, 2, 6 }, isTrigger = true }, zone)
zone.triggerEnter:connect(function(other) print('entered', other.name) end)
zone.triggerExit:connect(function(other) print('left', other.name) end)
```

Добавление и удаление тел внутри обработчика контакта откладывается до конца шага.

## Шаг

Физика идёт фиксированными шагами (60 в секунду), картинка интерполируется между двумя шагами, поэтому тело плавное при любой частоте кадров. У мира есть `timeScale` (0 — пауза, 1 — норма). Сцена сама шагает своими мирами один раз за кадр в своём `update` (`scene.physics3D:update(dt)`, см. [Кадр](../core-concepts/03-the-frame.md)); сам себя шагает только мир без сцены внутри `ViewportFrame`.

**Дальше:** [Формы столкновения](02-collision-shapes.md).
