# Запросы и контакты

Вопросы к физическому миру и сведения о том, что с чем соприкоснулось.

**Вы узнаете**

- про лучи,
- что лежит в коробке, сфере или в точке,
- про сигналы контактов и триггеров,
- как найти узел по попаданию.

## Луч

`world.physics:raycast(from, to, filter, out)` возвращает ближайшее попадание или `nil`:

```lua
-- example
local floor = world:create('Body3D', { name = 'Floor', bodyType = 'Static', position = { 0, -0.5, 0 } })
world:create('Collider3D', { shape = 'Box', size = { 40, 1, 40 } }, floor)
local hit = world.physics:raycast({ 0, 10, 0 }, { 0, -10, 0 })
if hit then
    print(hit.node.name, hit.position[2], hit.fraction)    -- Floor 0 0.5
end
```

| Поле | Значение |
| --- | --- |
| `hit.node` | узел, в который попали |
| `hit.position`, `hit.normal` | точка и направление поверхности в мире |
| `hit.fraction` | расстояние вдоль отрезка, от 0 до 1 |

`filter(physics, collider)` получает физический объект (его `.node` — узел) и возвращает `false`, чтобы пропустить его: игнорируйте собственное тело стрелка. Передайте таблицу `out`, чтобы переиспользовать её каждый кадр. `world.physics` и `node.physics.space` — один и тот же физический мир.

## Всё на луче, в фигуре, в точке

```lua
-- example
local floor = world:create('Body3D', { name = 'Floor', bodyType = 'Static', position = { 0, -0.5, 0 } })
world:create('Collider3D', { shape = 'Box', size = { 40, 1, 40 } }, floor)
world:updateNodes(1 / 60)                                   -- сцена делает это каждый кадр
local hits = world.physics:raycastAll({ 0, 10, 0 }, { 0, -10, 0 })   -- все пересечённые тела, ближние первыми
local near = world.physics:overlapSphere({ 0, 0.5, 0 }, 1)    -- узлы, задевающие сферу
local inside = world.physics:overlapBox({ 0, 0, 0 }, { 2, 2, 2 })   -- узлы, задевающие коробку вдоль осей
local under = world.physics:overlapPoint({ 0, -0.2, 0 })     -- узлы, чьи коллайдеры содержат точку
print(#hits, #near, #inside, under[1] and under[1].name)       -- 1 1 1 Floor
```

Это те же вызовы, что у 2D-мира (там `overlapCircle`, здесь `overlapSphere`), с тем же `filter` и списком `out` для переиспользования. Фигуры проверяются точно, а не по ограничивающим коробкам, и каждое тело попадает в список один раз.

## Контакты

Тела посылают сигналы с **другим узлом**:

```lua
-- example
local ball = world:create('Body3D', { name = 'Ball', position = { 0, 5, 0 } })
world:create('Collider3D', { shape = 'Sphere', size = { 1, 1, 1 } }, ball)
ball.contactBegin:connect(function(other) print('hit', other.name) end)
ball.contactEnd:connect(function(other) print('left', other.name) end)
```

`contactBegin` и `contactEnd` сообщают о касании; `triggerEnter` и `triggerExit` — о коллайдере-триггере ([Тела и коллайдеры](01-bodies-and-colliders.md)). Обработчики вызываются после разблокировки решателя, поэтому могут менять тела; добавление и удаление тел откладывается до конца шага. `node.physics:getContacts()` перечисляет текущие контакты тела.

## Узел и физический объект

Запросы и события дают узлы. `node.physics` — физический объект; `node.physics.node` возвращает узел; `node.physics.space` — физический мир с запросами. `node.body` не существует. `node.physics.raw` — родное тело библиотеки: используйте его, только если в API движка чего-то не хватает, и учтите, что оно работает с одним бэкендом.

## Выбор мышью

Превратите клик в луч через камеру и пустите его:

```lua
-- fragment
local origin, direction = camera:screenRay(x, y)
local hit = world.physics:raycast(origin, { origin[1] + direction[1] * 100, origin[2] + direction[2] * 100, origin[3] + direction[3] * 100 })
```

Для кликов по объектам можно также использовать `Button3D` ([Указатели и выбор](../input/03-pointers-and-picking.md)), который делает это за вас.

**Дальше:** [Персонажи](05-characters.md).
