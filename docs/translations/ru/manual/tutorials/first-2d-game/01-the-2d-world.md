# Ваша первая 2D-игра: 2D-мир

В этом уроке вы сделаете **Star Hop** — небольшой 2D-платформер: вы бегаете и прыгаете по платформам, собираете пять звёзд, видите счётчик, итоговое время и искры, а игра хранит лучшее время. Шаги те же, что в [Вашей первой 3D-игре](../first-3d-game/01-create-the-project.md), поэтому лучше пройти сначала её; здесь объясняется только то, что отличается в 2D.

**Вы узнаете**

- как настраивается 2D-сцена: `World2D`, её физика и камера,
- как 2D-уровень строится из `Body2D`, `Collider2D` и `Frame`,
- как работают 2D-координаты.

## Создайте проект

Начните с того же стартового проекта. Это 3D-сцена, и в уроке вы замените три её скрипта на 2D-версии, поэтому от 3D ничего не останется:

```text
python tools/project/createProject.py ../star-hop --name star-hop
luajit tools/dev/katsa.lua ../star-hop
```

Вы увидите 3D-капсулу. Закройте окно; дальше на каждой странице вы получаете целые файлы, которые вставляете в `game/scenes/start/`.

## 2D-координаты

![Уровень Star Hop: пять платформ над зелёной землёй на голубом небе](../../../images/manual/first-2d-game/level.png)

- 2D-мир — **Y вверх**, как и 3D: чем больше `y`, тем выше. Гравитация направлена вниз: `gravityDirection = { 0, -1 }`.
- Позиция 2D-объекта — его **центр**. Платформа на `y = -20` высотой 40 имеет верхний край на `y = 0`.
- *Экранные* виджеты (лейблы, кнопки) раскладываются наоборот: `position = { 0, 20, 0, 16 }` — это 20 пикселей от левого края и 16 от верхнего, а Y растёт **вниз**. На странице про HUD это разобрано.

## Настройки сцены

Замените `conf.lua` сцены (`game/scenes/start/conf.lua`) действиями, которые читает игра. `moveLeft` и `moveRight` работают и со стиком геймпада; у `jump` три клавиши, поэтому можно W или стрелка вверх.

```lua title="game/scenes/start/conf.lua"
-- Scene settings: the input actions this scene reads.
return {
    input = {
        moveLeft = { 'key:a', 'key:left', 'axis:leftx.left' },
        moveRight = { 'key:d', 'key:right', 'axis:leftx.right' },
        jump = { 'key:space', 'key:w', 'key:up', 'pad:a' },
        restart = { 'key:r', 'pad:y' },
    },
}
```

## Мир и уровень

`game.lua` находит 2D-мир, включает для него физику и вызывает построитель уровня. `Game:update` каждый кадр двигает физику и узлы. У 2D-мира своя физика — `world.physics`.

```lua title="game/scenes/start/scripts/game.lua"
-- The game: a 2D world with physics, a camera and a level. Everything below `create` runs
-- every frame.
local Game = {}
Game.__index = Game

function Game.create(scene, context)
    -- The 2D world of the scene. `Fit` scales the whole picture to the window.
    local world = scene.root:find('World3D/World2D')
    world.layoutMode = 'Fit'
    -- Gravity is in 2D units per second squared; `{ 0, -1 }` points down (Y is up).
    scene:createPhysics2D({
        unitsPerMeter = 64,
        gravity = 700,
        gravityDirection = { 0, -1 },
        fixedDelta = 1 / 60,
        interpolate = true,
    })

    local self = setmetatable({ scene = scene, world = world }, Game)
    context:require('scripts.level').build(world)
    world:create('Camera2D', { name = 'Camera', position = { 640, 300 } })
    return self
end

function Game:update(dt)
    local dt2D = self.scene.time:scaled(self.world)
    self.world.physics:update(dt2D)
    self.world:updateNodes(dt2D)
end

function Game:destroy() end

return Game
```

- `layoutMode = 'Fit'` вписывает всю 2D-картинку в окно, поэтому игра выглядит одинаково при любом размере окна.
- `unitsPerMeter = 64` задаёт, сколько 2D-единиц в физическом метре: от этого зависят гравитация и скорости. Пока учитесь, не трогайте.
- `interpolate = true` рисует движущиеся тела между шагами физики, поэтому движение плавное, хотя физика идёт фиксированными шагами.

`level.lua` строит платформы из таблицы. Каждая платформа — `Body2D` (статичное: не двигается), дочерний `Collider2D` (форма) и `Frame` — потомок коллайдера (цветной прямоугольник). Небо — один огромный `Frame` на `Node2D`, который лежит в мире позади всего.

```lua title="game/scenes/start/scripts/level.lua"
-- The level: a sky-blue backdrop and platforms.
local Level = {}

-- Every platform is { name, x, y, width, height, color }. The position is the CENTER of the
-- platform; Y grows upward and the ground's top edge is at y = 0.
local PLATFORMS = {
    { 'Ground', 640, -20, 3000, 40, { 0.3, 0.6, 0.35 } },
    { 'StepOne', 420, 70, 160, 24, { 0.8, 0.55, 0.3 } },
    { 'StepTwo', 640, 150, 160, 24, { 0.5, 0.5, 0.85 } },
    { 'StepThree', 880, 230, 160, 24, { 0.85, 0.45, 0.55 } },
    { 'High', 1120, 150, 160, 24, { 0.9, 0.8, 0.4 } },
}

-- A static box: a Body2D (physics), a Collider2D (its shape) and a Frame (what you see).
local function platform(world, name, x, y, width, height, color)
    local body = world:create('Body2D', {
        name = name,
        position = { x, y },
        bodyType = 'Static',
    })
    local collider = world:create('Collider2D', {
        name = name .. 'Collider',
        size = { width, height },
    }, body)
    world:create('Frame', {
        name = name .. 'Visual',
        size = { 1, 0, 1, 0 },
        backgroundColor = color,
    }, collider)
    return body
end

function Level.build(world)
    -- A huge sky-blue rectangle behind everything. It is a spatial node (a Node2D), so it
    -- sits in the world and the camera moves over it.
    local backdrop = world:create('Node2D', {
        name = 'Backdrop',
        position = { 640, 300 },
        size = { 30000, 2000 },
    })
    world:create('Frame', {
        name = 'Sky',
        size = { 1, 0, 1, 0 },
        backgroundColor = { 0.5, 0.75, 0.95 },
    }, backdrop)
    for _, item in ipairs(PLATFORMS) do
        platform(world, item[1], item[2], item[3], item[4], item[5], item[6])
    end
end

return Level
```

Запустите игру. Вы увидите неподвижную картинку: зелёная земля, четыре платформы и голубое небо. Камера закреплена в `{ 640, 300 }`: это центр вида 1280 на 720, сдвинутый вверх, чтобы земля была у нижнего края.

!!! note
    `Frame`, дочерний для `Collider2D`, принимает размер коллайдера при `size = { 1, 0, 1, 0 }` (100% родителя). Так визуал повторяет форму своего тела.

**Дальше:** [Игрок](02-the-player.md).
