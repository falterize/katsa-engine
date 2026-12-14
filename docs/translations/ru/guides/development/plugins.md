# Плагины

Плагин — необязательное дополнение, живущее в `source/plugins/<группа>/<name>/` (группы — просто папки: `tools`, `media`, `animation`, `world`, `ui`, `services`). Ядро движка никогда не
подключает плагин, поэтому сборка или игра, которая его не использует, ничего не платит и может не включать
папку. Pathfinding и ads — поставляемые плагины; остальные дополнения следуют той же раскладке.

```text
source/plugins/world/pathfinding/
  plugin.lua    manifest (see below)
  init.lua      entry; returns the plugin API
  nodes/        node types the plugin adds (one module per node)
  extensions/   settings and methods the plugin adds to existing node classes
  debug.lua     optional debug drawing
  ...           implementation modules, one concern per file
```

```lua
local Plugins = require('source.engine.plugins')
local pathfinding = Plugins.require('pathfinding')   -- loads once, dependencies first
Plugins.names()                                      -- folders present in this build
Plugins.manifest('pathfinding')                      -- manifest table, or nil
```

`name` манифеста должно совпадать с именем папки. Плагины — обычные пакеты Lua внутри
проекта: они упаковываются в архивы `.katsa` и слитые исполняемые файлы вместе со всем остальным.

## Поставляемые плагины

| Плагин | Что добавляет |
| --- | --- |
| `pathfinding` | A* на сетках, графах и многоэтажных картах, запечённый NavMesh с препятствиями и толпами, узлы `NavMap3D`, `NavAgent3D` и `NavObstacle3D`, отладочный вид |
| `uiStyler` | Таблицы стилей UI и файлы `assets/styles`, темы, переключаемые во время выполнения (`docs/guides/ui/uiStyler.md`) |
| `ragdoll` | Узел `Ragdoll3D`: физические капсульные тела и суставы для модели гуманоида (`docs/guides/animation/ragdoll.md`) |
| `lod` | Узел `LODGroup` (уровень детализации по расстоянию или размеру на экране, плавный переход, уровень-билборд), группировка узлов модели `-lodN`, смещение по профилю качества (`docs/guides/rendering/lod.md`) |
| `ik` | Узел `InverseKinematics3D` с типами TwoBone, CCD, FABRIK, Jacobian, Spline, LookAt и FK (`docs/guides/animation/ik.md`) |
| `ffmpeg` | Видеоформаты помимо Ogg Theora для `VideoFrame` (WebM, MKV, MP4 ...), **в Windows поставляется; для Linux и macOS нужен системный FFmpeg; для Android нет**: добавляет запись в точку расширения `videoDecoder`; `katsa_video.dll` для Windows лежит в плагине (`docs/guides/ui/video.md`) |
| `devTools` | Панель инструментов сцены (Console F1, Debug F4, Explorer, Properties), окна ImGui за ней и встроенное меню Debug для машин без ImGui. Поставщик инструментов: узлов нет; его модули сцены ставятся там, где в списке модулей рантайма стоит `'@plugins'` |
| `profiler` | CPU-профайлер: этапы кадра, перцентили, фазы загрузки, записи сессий (JSON/CSV) и выборка статистики рендерера. Плагин-сервис: заменяет пустой профайлер менеджера (`docs/guides/performance/profiling.md`) |
| `imgui` | Dear ImGui через LuaJIT FFI: узел `ImGuiLayer` и окна движка Stats, Debug, Profiler, Console, Explorer и Properties; шаблон для привязки нативных библиотек (`docs/guides/development/imgui.md`) |

## Папки и группы плагинов

Папка с `plugin.lua` — это плагин, его имя — имя папки. Папка без него — группа: загрузчик ищет в
ней плагины (до четырёх уровней), поэтому `source/plugins/` можно раскладывать на любое число папок
по категориям, а каждый плагин всё равно находится по простому имени. Два плагина с одним именем в
любом месте дерева запрещены.

```text
source/plugins/tools/devTools/plugin.lua    -- плагин 'devTools'; `tools` — только группа
```

## Сервисы (`services`)

Некоторые части движка вызываются всегда, но осмысленны только с плагином: менеджер сцен стартует
с пустым `profiler` (все методы есть и ничего не делают). Плагин его заменяет:

```lua
services = { profiler = './profiler' },   -- модуль с new(manager), возвращающий сервис
```

Слот должен существовать у менеджера (опечатка — ошибка). Сервисы ставятся один раз на менеджер из
включённых плагинов проекта. Плагин с `requires` приводит с собой и требуемые: включение `devTools`
включает `imgui` и `profiler`.

## Модули сцены (`sceneModules`)

Плагин, который работает на самом хосте сцены (панели, оверлеи), перечисляет модули в манифесте:

```lua
sceneModules = { './editor', './debugMenu' },   -- каждый возвращает { install = function(scene) ... end }
```

Рантайм ставит их там, где в его списке модулей (`game/runtime/modules.lua` в примерах) есть запись
`'@plugins'`; в списке без неё модулей плагинов нет. Берутся модули плагинов, с которыми запущена
сцена (`plugins` проекта плюс свои), поэтому `plugins = { devTools = false }` в conf сцены убирает
панель инструментов. Стандартный хост использует `{ '@plugins' }`, если проект не задал список.

Горячие клавиши инструментов (F1 Console, F2 Editor, F3 Stats, F4 Debug, F6 экспорт Stats, F10 меню
ImGui) — действия InputMap `tool.<id>` (`source/engine/debug/toolKey.lua`): игрок может их
переназначить, у них приоритет 1000 и `consume`, поэтому игровое действие на той же клавише не
срабатывает вместе с ними (чтобы выиграть клавишу, поставьте ему приоритет выше). Инструмент
привязывает клавишу через `ToolKey.bind(scene, id, key, handler)`; встроенная панель передаёт
`fallback = true` и уступает окну ImGui. Они уступают вводу текста и клавише меню сцены. Кнопки панели берутся из
`host:addToolbarItem({ id, label, order, tool | onClick, active })`; проект добавляет свои (в примерах
Menu и Pause добавляет модуль паузы).

## Включение плагина в сцене

Перечислите плагин в `conf.lua` сцены:

```lua
return {
    id = 'myScene',
    plugins = { pathfinding = true },   -- activates the plugin's contributions for this scene
}
```

`Plugins.activate(world, names)` выполняется при загрузке сцены (хост сцены и игровой рантайм
вызывают её сразу после регистрации `nodes`). Сцена, не перечислившая плагин, не видит ни одного
из его типов узлов, отладочных разделов и записей редактора. Один лишь `Plugins.require` загружает только API Lua.

## Настройки

Conf может передать плагину настройки: `plugins = { pathfinding = { cellSize = 2 } }` (таблица сцены
накладывается на таблицу проекта). Манифест объявляет их, `options = { cellSize = 1 }` (имя и значение по
умолчанию; неверный тип или неизвестное имя — ошибка), а плагин читает их через `Plugins.options(world, name)`.

## Что может вносить манифест

```lua
return {
    name = 'pathfinding', title = 'Pathfinding', version = '1.2.0',
    description = '...', requires = {},

    -- 1. New node types, registered like world:registerNodeType (module returns the definition).
    nodes = { NavMap3D = './nodes.navMap3D' },

    -- 2. Settings and methods added to EXISTING node classes.
    extend = { Body3D = './extensions.body3D' },

    -- 3. Importers: run after every model instantiation; the result becomes `model.<key>`.
    importers = { lodGroups = './autoLod' },    -- module with apply(world, model, objects, settings)

    -- 4. Extra Environment.render values per quality profile (Low / Medium / High).
    quality = { Low = { lodBias = 1.5 }, High = { lodBias = 1 } },

    -- 5. Debug sections: Environment.debug.<key>, drawn after the 3D scene when enabled.
    --    One table (its defaults are the section's properties), or a list of tables.
    debug = { key = 'pathfinding', title = 'Pathfinding',
              defaults = { enabled = false, drawCells = true, drawLinks = true,
                           drawPaths = true, drawDistance = 40 },
              draw = './debug' },
}
```

### Типы узлов (`nodes`)

Модуль возвращает ту же таблицу определения, которую принимает `world:registerNodeType(name, definition)`:
`base`, `properties` (дескрипторы с `default`, `min`, `max`, `hint`), `signals` (простой список, например
`{ 'arrived', 'pathFailed' }`; каждое имя становится полем-сигналом узла, например `agent.arrived:connect(fn)`),
`initialize`, `update` и любые методы. Свойства появляются в инспекторе редактора со своими подсказками.
Форма-таблица `signals = { arrived = { 'agent' } }` тоже принимается (списки служат лишь заметками), но сам
движок использует простой список.

### Расширение существующих узлов (`extend`)

Модуль возвращает спецификацию расширения; она применяется через
`source/engine/nodes/core/extensions.lua`:

```lua
-- source/plugins/world/pathfinding/extensions/body3D.lua
return {
    properties = {                        -- new settings, shown in the inspector with defaults
        navWalkable = { default = true, hint = 'NavMap3D baking takes this collider into account.' },
        navFloor = { default = 0, min = 0, hint = 'The NavMap3D floor this collider is the ground of.' },
    },
    methods = {                           -- optional: functions added to the class
        navCost = function(self) return self.navFloor == 0 and 1 or 2 end,
    },
    initialize = function(node) end,      -- optional: runs for every node created afterwards
}
```

Скрипты затем используют настройки как встроенные: `world:create('Body3D', { navFloor = 2, ... })`,
`body.navWalkable = false`. Классы узлов глобальны, поэтому расширение применяется к узлам, созданным
после того, как первая сцена активировала плагин в этом процессе. Имена свойств или методов, которые
уже существуют, — ошибка, поэтому два плагина не могут молча конфликтовать.

### Точки расширения (`extensions`)

`extensions = { <kind> = { <name> = spec } }` добавляет записи в точку расширения, которую объявляет какая-то часть
движка. Загрузчик не знает видов: он хранит каждую запись (строки, начинающиеся с `./`, становятся
абсолютными именами модулей относительно плагина) в `source/engine/plugins/extensions.lua`, а
подсистема читает их через `Extensions.list(kind)`. Поэтому новая библиотека плагинов работает без
изменений в ядре, а новой точке расширения нужны лишь имя и читатель.

Видеоплеер объявляет `videoDecoder`:

```lua
extensions = { videoDecoder = { ffmpeg = {
    module = './decoder',                    -- open(path, options), the decoder interface
    preload = { './binding.libav', './decoder' },    -- every module the decoder thread needs
    library = './binding.library',            -- main-thread module: locate() -> config | nil, reason
} } }
```

`locate()` возвращает простые данные о бинарных файлах; плеер передаёт их потоку как
`options.library`. Записи глобальны и появляются при первой активации плагина.

Чтобы объявить собственную точку: выберите имя вида, задокументируйте поля спецификации и перебирайте
`Extensions.list('myKind')` там, где нужно.

### Отладочные разделы (`debug`)

Таблица `defaults` становится `Environment.debug.<key>`; она перечисляется в *Environment → Debug*
редактора и как переключатель в отладочном меню (`<title> debug`). Когда `enabled` истинно,
рендерер каждый кадр вызывает `draw(world, camera, settings)` модуля после 3D-сцены и
отладки физики. Отрисовка использует `camera:project({x, y, z})` и линии `katsa.graphics`.

```lua
-- minimal debug module
return {
    draw = function(world, camera, settings)
        local x, y = camera:project({ 0, 1, 0 })
        if x then katsa.graphics.circle('fill', x, y, 6) end
    end,
}
```

Добавьте новый плагин, создав только папку и манифест; правки движка не нужны.

# Плагин Pathfinding

A* с универсальным ядром поиска (`astar.lua`: соседи, стоимость и эвристика берутся из карты),
открытым множеством на двоичной куче и двумя картами.

```lua
local pathfinding = require('source.engine.plugins').require('pathfinding')

-- Grid (2D or top-down 3D): cells are 1-based; paths pass through cell centers.
local grid = pathfinding.Grid.new(64, 64, { cellSize = 32, origin = { 0, 0 } })
grid:fill(10, 1, 10, 40, true)                 -- block a rectangle
grid:setWeight(5, 5, 3)                        -- slow terrain (>= 1)
grid:bake(function(x, y) return solidAt(x, y) end) -- or sample the world
local path = grid:findPath(x, y, targetX, targetY, { smooth = true, limit = 5000 })

-- Steering: call every frame; radius is how close counts as "reached".
local dx, dy = path:direction(agent.x, agent.y, nil, 8)

-- Waypoint graph (3D levels, roads)
local graph = pathfinding.Graph.new()
graph:addNode('a', 0, 0, 0); graph:addNode('b', 10, 0, 0)
graph:connect('a', 'b')
local route = graph:findPathBetween(x, y, z, tx, ty, tz)
```

Диагональные ходы разрешены по умолчанию и не могут срезать углы (`cornerCutting = true`
включает это). `limit` ограничивает число раскрытых узлов. Неудачные поиски возвращают `nil, reason`
(`'no path'`, `'search limit reached'`, `'start or goal is blocked'`). Эвристики
допустимы, поэтому маршруты оптимальны; тесты сравнивают стоимости с Дейкстрой на случайных картах.

## Многоэтажные карты (`Layered`)

`pathfinding.Layered.new(width, height, { levels = 2, cellSize = 2, origin = { x, z } })` складывает
сетки (этажи), соединённые порталами (пандусами). `bake(blocked(level, x, z), heightAt(level, x, z))`
заполняет их, `link(levelA, ax, az, levelB, bx, bz)` добавляет портал, `levelAt(x, y, z)` сообщает, на каком
этаже точка, а `findPath(x0, y0, z0, x1, y1, z1)` возвращает `Path` из точек `{x, y, z}`
с `path.levels[i]`.

## Узел NavMap3D

`NavMap3D` (включите плагин в сцене) запекает карту `Layered` из физического мира, так что
навигация видит ровно то, с чем сталкиваются тела:

```lua
local map = world:create('NavMap3D', {
    position = { 0, 0, 0 },        -- region centre
    areaSize = { 120, 120 },       -- width (X) and depth (Z)
    cellSize = 2,
    floors = 2,                    -- storeys; colliders pick theirs with Body3D.navFloor
    castTop = 20, castBottom = -2, -- ray range relative to the node
    agentRadius = 1.5, agentHeight = 1.5, maxSlope = 35, maxStep = 0.6,
})
map:bake()                                     -- returns the number of walkable cells
local path = map:findPath({ x, y, z }, { tx, ty, tz })   -- Path, or nil, reason
local floor = map:levelAt(x, y, z)
local layered = map:getMap()                   -- the Layered map, for custom queries
```

Запекание пускает по одному лучу на ячейку и этаж прямо вниз. Ячейка проходима, когда поверхность
положе `maxSlope`, над ней есть `agentHeight` свободного места, а рядом нет
перепада высоты больше `maxStep`; заблокированные ячейки растут на целые ячейки `agentRadius`. Этаж 1 видит
коллайдеры с `navFloor` 0 или 1, этаж *n* видит коллайдеры с `navFloor = n`; каждый коллайдер
блокирует пространство над головой. Коллайдер с `navWalkable = false` полностью игнорируется. Этажи соединяются
там, где их свободные ячейки встречаются на похожей высоте (подножие пандуса). Делайте плиты не тоньше
`agentHeight` или помечайте их, чтобы лучи с верхнего этажа не начинались внутри них.

### NavMesh, препятствия и толпы

Каждый `bake()` также строит **NavMesh**: проходимые ячейки, слитые в выпуклые полигоны (тайлы по
`meshTile` ячеек, полигоны остаются площе `meshFlatness`), один слой на этаж, соединённые на пандусах.

```lua
local path = map:findSmoothPath({ x, y, z }, { tx, ty, tz })   -- corners only, funnel-straightened
local obstacle = map:addObstacle({ kind = 'circle', x = 10, z = 4, radius = 2 })
map:moveObstacle(obstacle, 12, 4)
map:removeObstacle(obstacle)
```

Препятствия закрывают ячейки (увеличенные на `agentRadius`) и помечают свои тайлы грязными; следующий запрос перестраивает
только эти тайлы, так что двери и ящики стоят недорого. `findPath` по-прежнему использует сетку ячеек.

Узлы (сцене нужен плагин; оба ищут первую запечённую NavMap3D, когда `navMap` пуст):

- `NavObstacle3D`: `shape` Circle/Box, `radius`, `size`, `height`, `blocking`. Следует преобразованию узла.
- `NavAgent3D` (в стиле Godot): технический узел (база `Node`, без преобразования, размера и прозрачности), который планирует маршруты
  и даёт советы; он никогда ничего не двигает. Создайте его потомком тела и задайте `feetOffset` (расстояние от
  начала координат тела вниз до ступней) или используйте `agent:setPosition({ x, y, z })`. Двигайте тело сами на каждом шаге: `getNextPathPosition()` (угол, к которому идти), `getVelocity()` (желаемая скорость
  с обходом соседей), `getNextAction()` / `getActionTarget()` (действие по связи впереди и где оно заканчивается),
  `isNavigationFinished()`, `isTargetReached()`, `getDistanceToTarget()`, `getPath()`. Свойства: `speed`,
  `radius`, `height`, `pathDesiredDistance`, `targetDesiredDistance`, `pathMaxDistance`, `avoidance`, `targetNode`,
  `areaCosts`, `actionCosts`; методы `setTarget({x, y, z})`, `clearTarget()`; сигналы `Arrived`, `PathFailed`,
  `LinkReached`. Маршрут обновляется при изменении сетки, смещении цели или отходе тела дальше
  `pathMaxDistance` (но не пока тело в воздухе во время действия).
  Агенты одной карты образуют толпу: избегание по выборке скоростей, не более четырёх перепланирований за кадр.
- Размер: размер агента **не** измеряется. Карта запекается под одно тело (`NavMap3D.agentRadius`, `agentHeight`,
  `maxStep`, `maxSlope`); `NavAgent3D.radius`/`height` лишь описывают агента, чтобы `fits` /
  `fitProblem` только для чтения могли сказать, когда запечённый зазор слишком тесен (`NavMap3D:getClearance()`).

Тесты: `v108_7/navMesh.lua` (ядро) и `v108_7/navNodes.lua` (настоящее запекание, препятствие, агент).

### Области, связи-действия и веса на агента

<details><summary>Области, связи-действия и веса на агента</summary><br>

Веса живут в **агенте**, никогда не в карте или связи, так что одна NavMap3D обслуживает агентов, которые
выбирают по-разному. Всё незаданное использует значение по умолчанию (каждая область стоит 1, `jump` 2, другие действия 1).

- `NavArea3D`: прямоугольный по осям бокс (`size`), называющий проходимые ячейки внутри себя (`area = 'water'`,
  `active`, необязательный `navMap`). Полигоны никогда не смешивают области. У области нет собственной стоимости.
- `NavLink3D`: соединяет два места, между которыми сетка пройти не может, и называет действие (`action = 'jump'`, `'climb'`,
  `'door'` или любое слово). Конец — `endNode` или положение узла плюс `endOffset`; `bidirectional`, `active`
  (включение и выключение двери или моста), `arcHeight` и `duration` — подсказки, хранимые для вашего скрипта. Код тоже может добавлять
  связи: `map:addLink({ from = {x,y,z}, to = {x,y,z}, action = 'jump' })`, `map:removeLink(link)`,
  `map:setLinkEnabled(link, false)`; более низкоуровневый `mesh:addLink` принимает точные до ячейки точки.
- `NavAgent3D.areaCosts` / `actionCosts`: текст вроде `water = 50, mud = 3` и `jump = 3, climb = off`. Число
  умножает стоимость ходьбы по области или пересечения связи этого действия; `off` (или `false` в коде, через
  `agent:setAreaCost('water', false)` / `setActionCost`) запрещает её. Большое число — крайняя мера: агент
  бредёт по воде, только когда другого пути нет. Маршруты используют `mesh:findPath(from, to, { areaCosts = ..., actionCosts = ... })`.

**Плагин не выполняет действия.** Пока агент идёт к началу связи, `getNextAction()` возвращает
действие ('jump', 'climb', 'door' ...), `getNextPathPosition()` — начало связи, а `getActionTarget()` — дальний
конец. Ваш скрипт выполняет действие как хочет (Character, нажимающий прыжок, твин, анимация); агент
идёт дальше, как только тело стоит возле дальнего конца (тогда испускается `LinkReached`). Промах в прыжке просто
уводит с маршрута, и планируется новый. `navMeshLab` показывает физическую версию
(`behaviors/physicalWalker.lua`): ходоки используют модель персонажа StareShooter, анимации и контроллер
(`game/characters`) на теле-капсуле. Они следуют советуемой
скорости; на связи прыжка нажимают прыжок близко к началу, так что тело отрывается с силой прыжка контроллера и своей скоростью бега, а в воздухе рулят к месту приземления, как игрок (меньше ввода, когда приземление
близко); связь лазания ведёт тело вверх по лестнице с выключенной гравитацией. Сами связи прыжка находит
`behaviors/jumpLinks.lua`. Держите `maxStep` на уровне того, что тело может преодолеть, а `agentHeight` — на высоте тела.

Отладочный вид рисует связи-действия под `drawLinks` (оранжевые дуги для `jump`, пурпурные для `climb`, голубые для других
действий, серые, пока отключены; созданные вручную связи показывают название своего действия) и маршруты агентов под `drawPaths`.

Тесты: `v108_7/navLinks.lua` и проверки лаборатории в `v108_7/labScenes.lua`.

</details>

### Отладочный вид Pathfinding

<details><summary>Параметры отладочного вида</summary><br>

Включите *Pathfinding debug* в отладочном меню или `world.environment.debug.pathfinding.enabled = true`.
Он рисует проходимые ячейки каждой запечённой NavMap3D (один цвет на этаж), белые линии для связей
между этажами и самые недавние маршруты (жёлтые линии с точкой на каждую путевую точку). `drawDistance` ограничивает
ячейки, рисуемые вокруг камеры; `drawCells`, `drawLinks`, `drawPaths` переключают части.

Пример скрипта сцены:

```lua
-- conf.lua: plugins = { pathfinding = true }
local map = world3D:create('NavMap3D', { areaSize = { 100, 100 }, cellSize = 2 })
map:bake()
world3D.environment.debug.pathfinding.enabled = true
local path = map:findPath({ -30, 0, -30 }, { 30, 0, 30 })
-- steer an agent: local tx, ty, tz = path:target(agent.x, agent.y, agent.z, 3)
```


Каждое свойство запекания со значениями, используемыми сценой `navMeshLab`:

```lua
world:updateNodes(1 / 60)  -- let physics learn about the bodies before baking
local map = world:create('NavMap3D', {
    name = 'ArenaNav',
    areaSize = { 40, 40 },  -- X and Z size of the baked region, centred on the node
    cellSize = 0.5,         -- edge of one cell in world units: smaller = more exact, slower bake
    agentHeight = 2,        -- free height a cell needs above its surface (low ceilings block it)
    agentRadius = 0.5,      -- blocked cells grow by floor(radius / cellSize) cells around walls
    castTop = 10,           -- baking rays start this high above the node (must clear the tallest roof)
    castBottom = -2,        -- and stop this far below it (must reach the lowest floor)
    maxStep = 0.3,          -- biggest height jump between neighbours that is still walkable
    -- Not set here, defaults: maxSlope = 35 (steepest walkable surface, degrees),
    -- floors = 1 (storeys), meshTile = 16 and meshFlatness = 0.3 (NavMesh polygon building).
})
local walkable = map:bake()  -- one ray per cell; returns the number of walkable cells
```

</details>

### Выбор `cellSize`, `agentRadius` и узких проходов

<details><summary>Настройка размера ячейки, радиуса агента и узких проходов</summary><br>

Все размеры NavMap3D — в единицах мира (они не зависят от `physics.unitsPerMeter`; масштабируйте их
сами в сценах, построенных в другом масштабе). `cellSize` принимает 0,05 и выше; время запекания и память
растут примерно как `1 / cellSize^2` (область 40 x 40 — это 6 400 ячеек при 0,5, 25 600 при 0,25 и 160 000
при 0,1). Заблокированные ячейки растут на `floor(agentRadius / cellSize)` целых ячеек, а центр ходока
остаётся на расстоянии `(rings + 0.5) * cellSize` от стены, так что запас кратен ячейке. Для
прохода 1,2 м и капсулы 0,4 м используйте `cellSize = 0.25`, `agentRadius = 0.4` (одно кольцо, запас 0,375 м). Держите `agentRadius` близко к реальному радиусу тела: большее значение закрывает узкие проходы,
меньшее позволяет телу царапать стены.

</details>

# Плагин Ads

Нейтральная к провайдерам вознаграждаемая видеореклама (`source/plugins/services/ads`):

```lua
local Ads = Plugins.require('ads')
Ads.configure({ provider = 'admob', rewardedUnit = 'ca-app-pub-xxxx/yyyy' })   -- your own ids
Ads.load()
if Ads.isRewardedReady() then
    Ads.showRewarded(function(result) if result.rewarded then grantReward() end end)
end
-- call Ads.update(dt) every frame
```

Провайдеры: `mock` (разработка; проигрывает поддельную рекламу `mockDuration` секунд, `mockSkip = true`
имитирует досрочное закрытие), `admob` (самая распространённая сеть; доступна через мост хоста
`katsa.platform.ads` на Android/iOS) и `unity` (`katsa.platform.unityAds`). Другой SDK
добавляется через `Ads.registerProvider(name, { load, isReady, show, update })`. Без моста провайдер сообщает `unavailable`, а не падает, так что одна и та же игра работает на десктопе.

Заявление клиента не доказывает, что реклама была просмотрена. Сервер multiplayerCars выдаёт награду
через `options.verifyReward(player, token)` (подключите серверную проверку сети)
и ограничивает пополнения кулдауном на игрока. Храните свои id в
`scenes/multiplayerCars/scripts/game/adsConfig.lua`; файл поставляется с публичным тестовым блоком Google.
