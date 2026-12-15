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

## Кто получает клик

Порядок такой: экранный интерфейс, затем экранный стик, затем интерфейс в мире (`BillboardUI`, `SurfaceUI`), затем 3D-мир, затем поворот камеры. `ui:blocksWorldClick(x, y)` сообщает вашему игровому коду, находится ли курсор над интерфейсом, чтобы выстрел не проходил сквозь меню.

Те же действия есть для кода: `node:tap()`, `node:pointerDown(id)`, `node:pointerUp(id)`, `node:pointerCancel(id)`. `input:tap(x, y)` — настоящий путь пальца в точке экрана.

**Дальше:** [Ввод текста](04-text-input.md).
