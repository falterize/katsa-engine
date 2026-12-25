# Указатели и выбор

Как сделать что-то кликабельным: виджет интерфейса, 2D-объект или 3D-модель.

**Вы узнаете**

- сигналы указателя, которые есть у каждого узла интерфейса,
- `Button2D` и `Button3D`,
- как решается, кто получает клик.

## Узлы интерфейса

У каждого узла интерфейса есть такие сигналы с `(node, x, y, pointerId)`:

| Сигнал | Когда |
| --- | --- |
| `enter`, `leave` | указатель заходит на узел или уходит с него |
| `hover` | указатель остаётся над ним |
| `press`, `release` | указатель нажат или отпущен на нём |
| `move` | нажатый указатель двигается |
| `click` | отпущен над тем же узлом, на котором был нажат |
| `cancel` | нажатие закончилось в другом месте |

```lua
-- example
local panel = ui:create('Frame', { size = { 0, 200, 0, 60 }, backgroundColor = { 0.2, 0.3, 0.5 }, backgroundTransparency = 0 }, ui.content)
panel.enter:connect(function() panel.backgroundColor = { 0.3, 0.5, 0.8 } end)
panel.leave:connect(function() panel.backgroundColor = { 0.2, 0.3, 0.5 } end)
panel.click:connect(function(node, x, y, id) print('clicked by', id) end)
panel:tap()   -- запустить press, release и click из кода (тест или геймпад)
```

Узел с подключением к `press` или `click` участвует в проверке попадания, поэтому обычный `Frame` с обработчиком — это кнопка. У мыши и у каждого пальца свой id указателя (`'mouse'` у мыши), так что два пальца могут держать два виджета. Узлы с `interactable = false` и всё под ними игнорируют указатель: так декоративная панель становится прозрачной для кликов.

Для текстовой кнопки используйте `ui:labelButton({ text = 'Play' }, parent)`: это `Label` с видом кнопки и `Button2D` внутри.

## Button2D

`Button2D` — невидимый компонент: положите его под любой узел `World2D` (виджет, `Node2D`, `Body2D`), и этот узел станет кликабельным. С `includeDescendants` (включено по умолчанию) считается всё, что находится ниже цели, поэтому одна кнопка на физическом теле покрывает все его части.

```lua
-- example
local star = ui:create('Node2D', { name = 'Star', position = { 200, 100 }, size = { 40, 40 } })
ui:create('Frame', { size = { 1, 0, 1, 0 }, backgroundColor = { 1, 0.9, 0.2 }, backgroundTransparency = 0 }, star)
local button = ui:create('Button2D', {}, star)
button.click:connect(function(b, pointerId, target) print('picked', target.name) end)
print(button:tap())   -- true
```

Сигналы: `press`, `release`, `click` и `cancel`, у каждого `(button, pointerId, target)`. Отпускание над целью даёт `release`, затем `click`; отпускание в другом месте — `cancel`. Кнопка отвечает, только пока `enabled` и цель видима. `priority` упорядочивает кнопки под одним кликом: больший первым, но отвечают все.

## Button3D

`Button3D` делает кликабельными `Node3D` и все меши под ним, если игрок достаточно близко:

```lua
-- example
local door = world:create('Node3D', { name = 'Door' })
world:create('Mesh3D', { shape = 'Box', size = { 1, 2, 0.1 } }, door)
local button = world:create('Button3D', { radius = 4 }, door)
button.click:connect(function(b, pointerId, target) print('open', target.name) end)
print(button:tap())   -- из кода: без проверки расстояния и видимости
```

`radius` (по умолчанию 32 единицы) измеряется от цели кнопки до `positionSource` или до источника взаимодействия мира: `world:setInteractionSource(player)`. Запасного варианта в виде камеры нет: без источника `Button3D` по указателю не срабатывает никогда. `button:canActivate()` говорит, может ли она. Отпускание далеко от нажатия или перетаскивание камеры отменяет нажатие, а не кликает.

## Где указатель?

Есть три способа, от самого удобного.

**1. Хуки указателя в сцене.** Состояние, которое возвращает ваш `create`, может определить `pointerpressed`, `pointermoved` и `pointerreleased`. Они получают `(id, x, y)` для мыши (`'mouse'`, только левая кнопка) и для каждого пальца, в пикселях экрана с Y вниз, до того как событие увидит интерфейс. Это самый простой способ узнать, куда попал клик или касание:

```lua
-- fragment
function Scene.create(scene, context)
    local state = {}

    function state:pointerpressed(id, x, y)
        local world2D = scene.root:find('World3D/World2D')
        local point = world2D.currentCamera:unproject(x, y)     -- { x, y } в 2D-мире
        print(id, 'screen', x, y, 'world', point[1], point[2])
    end

    function state:pointermoved(id, x, y, dx, dy)
        -- вызывается, пока двигается мышь или палец
    end

    function state:pointerreleased(id, x, y) end

    return state
end
```

`id` отличает пальцы (число на палец) и мышь (`'mouse'`). Держите таблицу `down[id] = { x, y }`, чтобы следить за несколькими пальцами сразу.

**2. Собственные сигналы виджета.** Положите прозрачный `Frame` на весь экран как «зону касания». Его сигналы тоже дают `(node, x, y, pointerId)`, и виджет участвует в порядке «кому достаётся клик», поэтому меню поверх него всё равно выигрывает:

```lua
-- example
local area = ui:create('Frame', { size = { 1, 0, 1, 0 }, backgroundTransparency = 1 }, ui.content)
local seen = {}
area.press:connect(function(node, x, y, id) seen[#seen + 1] = { x, y, id } end)
area.move:connect(function(node, x, y, id) seen[#seen] = { x, y, id } end)
area:pointerDown('finger1')
area:pointerUp('finger1')
print(#seen, seen[1] and seen[1][3])
```

**3. Опрос.** `katsa.mouse.getPosition()` даёт мышь прямо сейчас (логические пиксели). Опроса для пальцев нет: используйте хуки или сигналы выше.

### От экрана к миру

Числа выше — пиксели экрана. Чтобы получить точку в мире:

```lua
-- example
local camera = ui:create('Camera2D', { position = { 100, 50 }, zoom = 1 })
ui:setCurrentCamera(camera)
local point = camera:unproject(0, 0)         -- точка экрана в { x, y } 2D-мира
local x, y = camera:project(point)           -- и обратно в пиксели окна: x, y
print(point[1], point[2], x, y)
```

`project` и `unproject` работают в пикселях окна, поэтому совпадают с указателями, даже когда 2D-мир вписан с полосами (`layoutMode = 'Fit'`). Чтобы поставить виджет под указатель, переведите пиксель в единицы раскладки экранных виджетов через `ui:screenToLayout(x, y)`.

В 3D точка экрана — это **луч**, а не точка; спросите, во что он попадает:

```lua
-- fragment
local origin, direction = camera3D:screenRay(x, y)          -- луч через этот пиксель
local t = -origin[2] / direction[2]                          -- расстояние до плоскости земли y = 0
if t > 0 then
    local hit = { origin[1] + direction[1] * t, 0, origin[3] + direction[3] * t }
end
```

Чтобы найти тело, пустите тот же луч в физическом мире; чтобы найти меш, используйте `Button3D`. Если нужно лишь знать, над меню ли курсор, спросите `ui:blocksWorldClick(x, y)` до действий в мире.

!!! note
    Касания на реальном устройстве, несколько пальцев и уход мыши за окно проверяются только на железе; песочница шлёт синтетические события.

## Кто получает клик

Порядок такой: экранный интерфейс, затем экранный стик, затем интерфейс в мире (`BillboardUI`, `SurfaceUI`), затем 3D-мир, затем поворот камеры. `ui:blocksWorldClick(x, y)` сообщает вашему игровому коду, находится ли курсор над интерфейсом, чтобы выстрел не проходил сквозь меню.

Те же действия есть для кода: `node:tap()`, `node:pointerDown(id)`, `node:pointerUp(id)`, `node:pointerCancel(id)`. `input:tap(x, y)` — настоящий путь пальца в точке экрана.

**Дальше:** [Ввод текста](04-text-input.md).
