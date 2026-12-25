# Как устроен проект

Прежде чем что-то менять, посмотрите, что создал `createProject.py`. На странице названы все файлы, которых вы коснётесь.

**Вы узнаете**

- что делает `conf.lua`,
- что такое сцена: её жизненный цикл, содержимое и системы,
- как связаны скрипты стартового проекта.

## Папки

```text
coin-run/
  conf.lua                      название, идентификатор сохранений, первая сцена
  assets/                       файлы всех сцен (shared://...)
  scenes/start/                 пока единственная сцена
    conf.lua                    настройки сцены: действия ввода, которые она читает
    main.lua                    жизненный цикл: create, update, destroy
    scripts/content.lua         из чего состоит сцена
    scripts/level.lua           платформы, солнце и небо
    scripts/player/             игрок, его камера и управление
    scripts/ui/                 экран и сенсорное управление
    systems/simulation.lua      что выполняется каждый кадр и в каком порядке
```

Самого движка в проекте нет. Его открывает копия движка, а при выпуске упаковщик кладёт движок и проект в один файл.

## conf.lua проекта

```lua
return {
    title = 'Coin Run',
    identity = 'katsa-coin-run',
    startScene = 'scenes/start',
}
```

`title` — заголовок окна. `identity` называет папку сохранений; **не меняйте его после того, как поделились игрой**, иначе сохранения не найдутся. `startScene` — сцена, которая запускается первой. В настоящем файле есть ещё таблица `app` с названием компании, версией и значком программы, которую вы выпускаете.

## Сцена — это папка

В `main.lua` сцены только жизненный цикл. Движок вызывает у него три функции:

```lua
local Scene = {}

local SYSTEMS = {
    simulation = { order = 10 },
}

function Scene.create(scene, context)
    local state = require('scene.scripts.content').create(scene)
    scene.systems:discover(context, state, SYSTEMS)
    return state
end

function Scene.update(state, dt)
    local scene = state.scene
    scene.systems:update(dt)
    if scene.focused then
        scene.systems:update3D(scene.time:scaled(state.world))
        scene.systems:update2D(scene.time:scaled(state.world2D))
    end
end

function Scene.destroy(state)
    state.scene.systems:release()
end

return Scene
```

- `create(scene, context)` выполняется один раз. `scene` — работающая сцена: её дерево узлов (`scene.root`), ввод, время и сервисы. Функция возвращает **состояние** — таблицу со всем, что есть в этой сцене.
- `update(state, dt)` выполняется каждый кадр со временем в секундах с прошлого кадра.
- `destroy(state)` выполняется при закрытии сцены.

`require('scene.scripts.content')` загружает `scripts/content.lua` *этой* сцены: префикс `scene.` всегда означает папку работающей сцены.

## Содержимое

`scripts/content.lua` собирает сцену и возвращает её состояние: миры, физику и по объекту на каждую часть.

```lua
-- fragment
Level.build(world)
self.player = Player.new(world, self.physics)
self.camera = PlayerCamera.new(world, self.physics, self.player.body)
self.controls = PlayerControls.new(scene, self.camera)
self.interface = Interface.new(self)
```

`Level`, `Player` и остальные нигде не подключаются через `require`: каждый скрипт сцены объявляет в первых строках имя класса (`local Player = { className = 'Player' }`), и скрипты сцены обращаются к нему по этому имени. Класс загружается при первом обращении.

## Системы

Каждый файл в `systems/` — **система**: таблица с `update3D` (и при желании `update2D`, `update`, `release`), которую сцена вызывает каждый кадр. `scene.systems:discover` находит их; `SYSTEMS` в `main.lua` задаёт порядок. В стартовом проекте система одна:

```lua
-- fragment
function Simulation:update3D(dt)
    local state = self.state
    state.controls:update(dt)                                  -- read the devices
    state.player:update(dt, state.controls, state.camera.yaw)  -- what the player wants
    state.physics:update(dt)                                   -- fixed physics steps
    state.world:updateNodes(dt)                                -- scripts, animations, particles
    state.camera:update(dt)                                    -- follow the player
end
```

Этот порядок и есть кадр: прочитать ввод, сделать шаги физики, затем поставить камеру туда, где оказался игрок. `update3D` получает время 3D-мира и выполняется только пока у окна есть фокус; `TimeScale` мира может замедлить его или поставить на паузу.

## conf.lua сцены

В `conf.lua` сцены перечислены **действия ввода**: имена, которые читает код, и клавиши, кнопки и стики, которые их нажимают.

```lua
-- fragment
input = {
    moveForward = { 'key:w', 'key:up', 'axis:lefty.up' },
    jump = { 'key:space', 'pad:a' },
    sprint = { 'key:lshift', 'key:rshift', 'pad:leftstick' },
}
```

Код никогда не спрашивает про Пробел, только про `jump`. Чтобы добавить клавишу, допишите её в список. Сенсорное управление нажимает те же действия. Все источники — в [Действиях ввода](../../input/01-actions.md).

**Дальше:** [Строим уровень](03-build-the-level.md).
