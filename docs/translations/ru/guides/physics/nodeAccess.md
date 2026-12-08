# Доступ к физике узла

Узел `Body3D` / `Body2D` — это то, что вы размещаете в сцене. Его **физический объект** — то, что
симулирует решатель. Физический объект вы сами не создаёте: он появляется как `node.physics`, как только
создан узел, и все физические методы живут там.

```lua
local ball = world:create('Body3D', { position = { 0, 20, 0 }, size = { 2, 2, 2 } })

ball.physics:applyImpulse({ 0, 40, 0 })   -- every physics method is on node.physics
ball.velocity = { 5, 0, 0 }               -- the common state is also a node property
```

## Четыре имени

| Вы пишете | Что это | Типичное применение |
| --- | --- | --- |
| `node.physics` | Физический объект одного узла (класс движка `Body3D` / `Body2D`). | `teleport`, `applyImpulse`, `setVelocity`, `getContacts`, ... |
| `node.physics.node` | Узел, которому принадлежит этот физический объект. | От попадания луча, контакта или обратного вызова обратно к объекту сцены. |
| `node.physics.space` | Физический мир, в котором живёт это тело (3D: `world.physics`, 2D: `ui.physics2D`). | `raycast`, гравитация, группы столкновений, интерполяция, шаги. |
| `node.physics.raw` | Нативное тело бэкенда (Oimo / Jolt в 3D, Box2D в 2D). | Редко, зависит от бэкенда. **Не переносимо.** |

Читая как цепочку: у `node` есть `physics`; этот `physics` живёт в `space` и оборачивает `raw`-тело;
он указывает обратно на свой `node`.

```lua
local p = ball.physics
p.node == ball                 -- true
p.space == world.physics       -- true  (the whole simulation: queries, groups, gravity)
p.raw                          -- the native Oimo / Jolt / Box2D body
```

`node.physics` равно `nil` у узлов без тела (`Folder`, `Mesh3D`, которому никто не добавил тело).
`World3D` / `World2D` хранят собственное *пространство* в `.physics` / `.physics2D`; это физическое
**пространство**, а не тело, и у него нет `.node`.

## Где доступен `.node`

Запросы и события отдают вам **узлы**, одинаково в 2D и 3D; к физическому объекту обращайтесь через
`.physics`. Физический объект тоже знает свой узел (`.node`), так что можно ходить туда и обратно:

```lua
local hit = world:raycast({ 0, 50, 0 }, { 0, -50, 0 })
if hit then
    print(hit.node.name)                        -- the node that was hit
    hit.node.physics:applyImpulse({ 0, 10, 0 })  -- and, when you need it, its physics object
end

ball:connect('contactBegin', function(other)   -- `other` is a node
    print(other.name)
    other.physics:applyImpulse({ 0, 5, 0 })
end)
```

Нативное `raw`-тело бэкенда отображается обратно через пространство:

```lua
local physics = space:physicsOf(raw)   -- the physics object, or nil
local node = space:nodeOf(raw)         -- the node, or nil
```

## Методы `node.physics`

Одинаковые имена в 3D и 2D, если не указано иное. Векторы — обычные таблицы (`{ x, y, z }` / `{ x, y }`),
единицы — мировые единицы в секунду; `getVelocity(out)` заполняет `out` и возвращает его, поэтому горячие
циклы ничего не выделяют.

| Группа | Методы |
| --- | --- |
| Поза | `teleport(position, rotation)`, `teleportLocal(position, rotation)`, `sync()` |
| Скорость | `setVelocity(v)`, `getVelocity(out)`, `setAngularVelocity(v)`, `getAngularVelocity(out)`, `getPointVelocity(position, out)` (3D) |
| Силы | `applyForce`, `applyImpulse`, `applyTorque`, `applyAngularImpulse`, `applyForceAt(value, position)`, `applyImpulseAt(value, position)` |
| Масса | `setMass(value)`, `getMass()` |
| Коллайдер | `setCollider(descriptor)`, `addCollider(descriptor)` (3D), `refreshFilters()` |
| Сон | `isSleeping()`, `wake()`, `sleep()` |
| Настройки | `set({ friction = ..., restitution = ..., ... })` |
| Контакты | `getContacts()` |
| Время жизни | `destroy()` (выполняется также при уничтожении узла) |

Угловая скорость — в **радианах в секунду в 3D** и **градусах в секунду в 2D** (та же единица, что и у
`rotation` узла).

Все они безопасны для вызова из обратных вызовов контактов и во время работы решателя: изменения ставятся
в очередь и применяются сразу после шага.

## Свойства узла

Настройки, которые вы задаёте, остаются свойствами узла: `mass`, `density`, `friction`, `restitution`,
`gravityScale`, `linearDamping`, `angularDamping`, `bodyType`, `isTrigger`, `canCollide`, `canQuery`,
`collisionGroup`, `autoSleep`. Кроме того, у узла есть живое состояние решателя:

| Свойство | Доступ | Значение |
| --- | --- | --- |
| `velocity` | чтение / запись | Линейная скорость. Запись вызывает `physics:setVelocity`. |
| `angularVelocity` | чтение / запись | Угловая скорость (единицы выше). |
| `isSleeping` | только чтение | Истина, пока решатель держит тело спящим. |

`velocity` и `angularVelocity` возвращают **новую таблицу при каждом чтении**. В покадровом цикле
предпочитайте `node.physics:getVelocity(scratch)` с одной сохранённой таблицей. Инспектор Workspace
показывает эти три свойства только для чтения.

```lua
ball.velocity = { 0, 12, 0 }          -- set once, readable code
local v = ball.velocity               -- fresh table, fine for occasional use

local scratch = {}
function update(dt)
    ball.physics:getVelocity(scratch)  -- no allocation
    if scratch[2] < -30 then ... end
end
```

## Запросы

`world:raycast(from, to, filter, out)` (3D `World3D`, 2D `World2D`) возвращает ближайшее попадание или `nil`:

| Поле | Значение |
| --- | --- |
| `hit.node` | Узел, в который попал луч (`hit.node.physics` — его физический объект). |
| `hit.position`, `hit.normal` | Мировая позиция и нормаль поверхности. |
| `hit.fraction` | Расстояние вдоль отрезка, 0..1. |
| `hit.collider` | Только 2D: дескриптор коллайдера, в который попали. |

`filter(physics, collider)` получает физический объект (`physics.node` — узел) и возвращает `false`, чтобы
его пропустить. Передайте таблицу `out`, чтобы переиспользовать её между кадрами. Тот же вызов есть у
пространства (`node.physics.space:raycast(...)`); у 2D также есть `raycastAll`. Сигналы контактов 2D
(`collisionEnter`, `collisionExit`, `collisionHit`, `triggerEnter`, `triggerExit`) и 3D (`contactBegin`,
`contactEnd`, `triggerEnter`, `triggerExit`) передают другой **узел**; у таблицы `event` в 2D есть
`node0` / `node1`.

## Сырое тело

`node.physics.raw` — объект физической библиотеки за движком (Oimo или Jolt в 3D, Box2D в 2D). Используйте
его только для того, чего API движка не предлагает. Движок не обещает, что у этих объектов одинаковые
методы, единицы или поведение между бэкендами: код, обращающийся к `raw`, работает только с одним
бэкендом, а изменения через него обходят отложенные обновления движка, преобразование единиц и
интерполяцию. Предпочитайте `node.physics`.

## Миграция с `node.body`

`node.body` и `body.object` / `body.physics` больше не существуют.

| Раньше | Теперь |
| --- | --- |
| `node.body` | `node.physics` |
| `node.body.object` | `node.physics.node` |
| `node.body.physics` (физический мир) | `node.physics.space` |
| `node.body.raw` | `node.physics.raw` |
| `hit.body` | `hit.node` (и `hit.node.physics`) |
| событие 2D `body0` / `body1` | `node0` / `node1` |
| 3D `contactBegin(other)` / `triggerEnter(other)` с физическим объектом | `other` — узел: `other.physics` |
