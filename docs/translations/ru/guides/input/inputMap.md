# InputMap: именованные действия

`scene.input.map` (`InputMap`, `source/engine/input/inputMap/`) позволяет игровому коду спрашивать
действие по имени, а не по устройству. Клавиши, кнопки мыши, колесо, кнопки геймпада и оси геймпада
питают одни и те же действия, а привязка — это обычный текст, поэтому её можно менять во время работы
и сохранять. Карта принадлежит менеджеру сцен: все сцены видят одну и ту же, поэтому переназначение,
сделанное в сцене настроек, остаётся и в игровой сцене.

```lua
local map = scene.input.map
map:addAction('jump', { 'key:space', 'pad:a' })
map:addAction('left', { 'key:a', 'axis:leftx.left' })
map:addAction('right', { 'key:d', 'axis:leftx.right' })
map:addAction('forward', { 'key:w', 'axis:lefty.up' })
map:addAction('back', { 'key:s', 'axis:lefty.down' })

-- in update:
if map:justPressed('jump') then character:jump() end
local move = map:getVector('left', 'right', 'forward', 'back')  -- Vector2, a stick or WASD
```

Код сцены читает действия, а не устройства: используйте `map:isDown` / `map:justPressed` вместо опроса
`katsa.keyboard.isDown`, чтобы любую клавишу можно было переназначить, сохранить и разрулить приоритетом.
Сцены примеров объявляют свои в `conf.lua` (движение `voxelWorld`, выход `appShowcase`, клавиши демо
`windowsLab`, модификатор стирания `tileMapLab`, рация `multiplayerCars`, отмена `levelEditor`).

## Привязки

У действия есть список привязок; срабатывает **любая одна** из них. Привязка — это одно событие или
сочетание событий, соединённых `+`, которые должны быть удержаны **все вместе**.

```lua
map:addAction('save', { 'key:ctrl+key:s', 'pad:start+pad:back' })   -- either of two chords
map:addAction('dodge', { 'key:a+axis:leftx.left+key:c' })           -- a key, a stick and a key
```

### События

| Событие | Значение |
| --- | --- |
| `key:space`, `key:a`, `key:lshift` | Клавиша клавиатуры (имена как в `katsa.keyboard`); голое `space` тоже означает клавишу |
| `mouse:1` | Номер кнопки мыши (1 левая, 2 правая, 3 средняя) |
| `wheel:up`, `wheel:down` | Один щелчок колеса (мгновенное нажатие) |
| `pad:a`, `pad:leftshoulder` | Кнопка геймпада (имена в руководстве по геймпадам) |
| `axis:leftx.left`, `axis:leftx.right`, `axis:lefty.up`, `axis:lefty.down` | Левый стик, отклонённый в эту сторону; `rightx` / `righty` — правый стик |
| `axis:triggerleft`, `axis:triggerright` | Курки (0..1): в SDL и Godot это оси; `leftshoulder` / `rightshoulder` — кнопки |
| `pad:a@2`, `axis:leftx.left@2` | То же событие только на втором геймпаде; без `@n` засчитывается любой геймпад |

`leftx`, `lefty`, `rightx`, `righty` называют стик и направление: `leftx` — горизонтальная ось левого стика,
`lefty` — его вертикальная ось. Стик выдаёт число, поэтому стик, чуть отклонённый
влево, даёт малую силу, а не 0 или 1. В сочетании каждой части нужен свой префикс
(`key:ctrl+key:s`, а не `ctrl+s`). Опечатки вызывают ошибку сразу при определении действия, а
старая форма со знаком `axis:leftx-` отклоняется с подсказкой. `InputMap.event.key('space')`,
`.mouse(1)`, `.wheel('up')`, `.pad('a', 2)` и `.axis('leftx', 'left')` строят те же строки
и проверяют их по мере написания.

### Мёртвая зона

`deadzone` (0..1, по умолчанию 0.2) — на сколько ось должна отклониться, чтобы засчитаться. Она принадлежит
действию, а привязка может переопределить её таблицей; простые строки и таблицы свободно смешиваются:

```lua
map:addAction('aim', { 'key:space', { 'axis:leftx.left', deadzone = 0.4 }, { 'axis:rightx.left', deadzone = 0.15 } })
map:addAction('walk', { 'axis:leftx.left' }, 0.3)    -- third argument: the action's deadzone
map:setDeadzone('walk', 0.25)
```

### Определение действий в `conf.lua`

Сцена может принести свои действия; они существуют до запуска скрипта сцены и уходят вместе со
сценой. Уже существующее действие (действие проекта или переназначенное игроком) никогда не
перезаписывается:

```lua
return {
    input = {
        jump = { 'key:space', 'pad:a' },
        aim = { events = { 'axis:triggerleft' }, deadzone = 0.4 },
    },
}
```

## Чтение

| Вызов | Результат |
| --- | --- |
| `map:isDown(name)` | Удерживается сейчас |
| `map:justPressed(name)` / `map:justReleased(name)` | True на одно обновление после фронта, даже для нажатия короче кадра |
| `map:getStrength(name)` | 0..1; клавиши дают 1, ось даёт ход за мёртвой зоной с перемасштабированием; сочетание даёт самую слабую часть |
| `map:getRawStrength(name)` | 0..1 до мёртвой зоны |
| `map:getAxis(negative, positive)` | `getStrength(positive) - getStrength(negative)` |
| `map:getVector(left, right, up, down, out)` | Vector2 (или заполняет `out = {}`): мёртвая зона режет вектор целиком (круглая, как в Godot), длина не больше 1; Y растёт вниз, как на экране |
| `map:getWorldVector(left, right, up, down, out)` | То же с Y вверх, как у осей миров Node2D и Node3D |
| `map:onPressed(name, fn)` / `map:onReleased(name, fn)` | Вызывает `fn(name)`; возвращает подключение с `:disconnect()`, как сигналы узлов |

```lua
character.speed = map:isDown('sprint') and 8 or 4
local connection = map:onPressed('jump', function(name) sound:play() end)
connection:disconnect()
```

Чтение действия, которое не было определено, — ошибка, поэтому опечатка в имени не читается молча
как «не нажато». Фронты публикуются один раз за кадр до запуска любого скрипта сцены.

## Правка привязок

```lua
map:addEvent('jump', 'key:w')           -- add a binding
map:removeEvent('jump', 'pad:a')        -- remove one
map:setEvents('jump', { 'key:j' })      -- replace all bindings (keeps the deadzone)
map:clearEvents('jump')                 -- keep the action, drop its bindings
map:removeAction('jump')
map:getEvents('jump')                   -- copy of the binding texts
map:hasAction('jump'); map:getActions() -- names in definition order
```

`addAction` с уже существующим именем — ошибка (используйте `setEvents`).

### Экран переназначения

`map:listenForEvent(callback)` ждёт следующее нажатое событие (клавишу, кнопку, колесо, ось) и
передаёт его в `callback(event)`; ни одно действие это событие не видит. Используйте после того, как игрок нажал «изменить»:

```lua
map:clearEvents('jump')
map:listenForEvent(function(event) map:addEvent('jump', event) end)   -- event = 'key:q', 'pad:leftstick' ...
```

### Приоритет и поглощение

Если несколько действий делят событие, *поглощающее* действие забирает его у всех действий ниже
рангом: побеждает больший `priority` (по умолчанию 0), а при равенстве — более длинный аккорд
(`ctrl+s` сильнее `s`). `consume` по умолчанию выключен, поэтому ничего не меняется, пока действие
само не попросит.

```lua
map:addAction('back', { 'key:s' })
map:addAction('save', { 'key:ctrl+key:s' }, { consume = true })   -- ctrl+s больше не вызывает 'back'
map:addAction('menu', { 'key:f1' }, { priority = 2000, consume = true })  -- сильнее горячей клавиши tool.console
map:setPriority('save', 10); map:getPriority('save')
map:setConsume('save', false); map:getConsume('save')
```

Параметры `addAction`: `{ deadzone, priority, consume }` (число — это мёртвая зона); те же ключи
работают в `conf.lua` и в сохранённых данных. Горячие клавиши инструментов движка (F1, F2, F3, F4,
F6, F10) — действия `tool.<id>` с приоритетом 1000 и `consume`; `map:getActions()` перечисляет их как
любые другие, поэтому экран переназначения их показывает.

### Сохранение

```lua
local data = map:toData()   -- { jump = { 'key:space', 'pad:a' }, aim = { events = {...}, deadzone = 0.4, priority = 10, consume = true } }
map:loadData(data)          -- defines or rebinds every action in data; others stay as they are
```

Сохраните `data` системой сохранений (`source/engine/persistence`) и загрузите при запуске игры.
Автономная карта тоже работает: `InputMap.new(data)`, с подачей через `map:setEventStrength(event, strength)`
и `map:update()`.

## Нажатие из кода (экранные кнопки, стики, тесты, скриптовый ввод)

Любым путём ввода можно управлять из кода, поэтому для сенсорной раскладки ничего особого не нужно.

| Цель | Вызов |
| --- | --- |
| Удерживать именованное действие | `map:pressAction(name, strength)` ... `map:releaseAction(name)` |
| Нажать и сразу отпустить | `map:triggerAction(name)` (также `input:trigger(name)`) |
| Отклонить стик вектором | `map:pressVector('left', 'right', 'forward', 'back', { -0.3, -0.5 })`, `map:releaseVector(...)` |
| Подделать событие устройства | `map:setEventStrength('key:space', 1)`, затем `0`; `map:tapEvent('wheel:up')` |
| Кликнуть по узлу интерфейса | `node:click()`; удержание через `node:press()` и `node:release()` |
| Коснуться точки экрана | `input:tap(x, y)`: настоящий путь, достигает интерфейса, интерфейса-билборда и мешей Button3D под ней и учитывает то, что их закрывает |
| Кликнуть по Button3D | `detector:click()`; удержание через `detector:press(id)`, `detector:release(id)`, `detector:cancel(id)` |

`pressVector` разделяет вектор на четыре действия так, как это делает стик (отрицательный x нажимает
`left`, положительный x — `right`, y аналогично), поэтому `getVector` и `getAxis` читают его обратно, а экранный
джойстик управляет тем же кодом, что и настоящий стик.

```lua
-- A touch button that holds "sprint" while it is pressed.
button:connect('press', function() scene.input.map:pressAction('sprint') end)
button:connect('release', function() scene.input.map:releaseAction('sprint') end)
```

Глаголы указателя принимают `id` указателя ('mouse', идентификатор касания или `'code'` по умолчанию), чтобы обработчики
различали пальцы. `UINode:click()` идёт прямо в этот узел, что бы его ни закрывало;
`input:tap(x, y)` ведёт себя как палец. Узлы интерфейса в экранном интерфейсе поддерживаются; пространственные (World2D)
узлы достигаются через `input:tap` по их положению на экране.

### Button3D

```lua
local car = world:create('Node3D', { name = 'Car' })          -- many meshes below
local detector = world:create('Button3D', { radius = 20, priority = 1 }, car)
detector:connect('press', function(id) print('pressed by', id) end)
detector:connect('release', function(id) print('released') end)
detector:connect('click', function(button, id, target) openDoor() end)
detector:connect('cancel', function(id) print('finger left') end)

detector:click()          -- from code: no distance or visibility check
detector:click('code', true)   -- checked: radius, visibility and the interaction source apply
```

Детектор на Node3D покрывает каждый меш под ним. Когда несколько детекторов покрывают нажатый
меш, срабатывают все, в порядке `priority` (больший первым, по умолчанию 0), а затем порядка создания;
обработчики выполняются один за другим (в Lua нет параллельных вызовов, и сбой одного обработчика не останавливает
остальные). Настоящее нажатие вызывает `press`, отпускание над тем же объектом вызывает `release`
и `click`, а отпускание в другом месте или перетаскивание камеры вызывает `cancel`.

## Связь с `input.actions`

Встроенные `Move`, `Look`, `Jump` и `Interact` по-прежнему живут в `input.actions`
(см. `actions.md`) и управляют персонажем и камерой по умолчанию. `InputMap` — API для игровых
действий; оба получают одни и те же события клавиатуры, геймпада и мыши.

Вибрация и датчики геймпада находятся в `katsa.gamepad` (см. `gamepad.md`). Не включено: редактор
карты в Workspace.
