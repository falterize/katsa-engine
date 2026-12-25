# 2D-мир

В этом уроке вы соберёте **Star Hop** — небольшой 2D-платформер: вы бегаете и прыгаете по платформам, собираете пять звёзд на время, видите искры, а игра хранит ваш лучший результат. Шаги те же, что в [Первой 3D-игре](../first-3d-game/01-create-the-project.md), и устройство проекта то же, поэтому по возможности сначала пройдите её; здесь объясняется только то, что отличается в 2D.

**Вы узнаете**

- как устроена 2D-сцена: `World2D`, его физика и камера,
- как 2D-уровень собирается из `Body2D`, `Collider2D` и `Frame`,
- как работают 2D-координаты.

## Создайте проект

Начните с того же стартового проекта:

```text
python tools/project/createProject.py ../star-hop --name star-hop
```

Стартовый проект — 3D-сцена. 2D-игра сохраняет его устройство (`main.lua`, `scripts/content.lua`, `systems/simulation.lua`) и заменяет содержимое. Удалите 3D-скрипты, которые не понадобятся: `scripts/player/playerCamera.lua`, `scripts/player/playerControls.lua` и `scripts/ui/touchControls.lua`. Остальные файлы заменяются страница за страницей.

## 2D-координаты

![Уровень Star Hop: пять платформ над зелёной землёй на голубом небе](../../../images/manual/first-2d-game/level.png)

- В 2D-мире ось **Y направлена вверх**, как в 3D: чем больше `y`, тем выше. Гравитация направлена вниз: `gravityDirection = { 0, -1 }`.
- Позиция 2D-объекта — его **центр**. У платформы на `y = -20` высотой 40 единиц верхний край на `y = 0`.
- *Экранные* виджеты (надписи, кнопки) размещаются наоборот: `position = { 0, 24, 0, 16 }` — 24 единицы от левого края и 16 от верхнего, а Y растёт **вниз**. Это объясняет страница 4.

## Настройки сцены

Замените `conf.lua` сцены действиями, которые читает игра. `moveLeft` и `moveRight` работают и со стиком геймпада; у `jump` три клавиши, поэтому можно прыгать на W или стрелку вверх.

```lua title="scenes/start/conf.lua"
-- The scene's settings: the input actions it reads (docs/manual/input/01-actions.md).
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

`content.lua` находит 2D-мир, создаёт его физику и строит уровень. 2D-мир лежит внутри 3D-мира сцены, как и экран; здесь он и есть вся игра.

```lua title="scenes/start/scripts/content.lua"
-- What the scene is made of: a 2D world with physics and the level. `create` returns the scene
-- state that main.lua hands to the systems.
local Content = {}
Content.__index = Content

function Content.create(scene)
    local world = scene.root:find('World3D')
    -- The 2D world of the scene. `Fit` scales the whole picture to the window.
    local world2D = world:find('World2D')
    world2D.layoutMode = 'Fit'
    local self = setmetatable({
        scene = scene,
        world = world,
        world2D = world2D,
        -- Gravity is in 2D units per second squared; `{ 0, -1 }` points down (Y is up).
        physics = scene:createPhysics2D({
            unitsPerMeter = 64,
            gravity = 700,
            gravityDirection = { 0, -1 },
            interpolate = true,
        }),
    }, Content)
    Level.build(world2D)
    -- A camera that stands still over the start; the next page lets it follow the player.
    world2D:create('Camera2D', { name = 'Camera', position = { 640, 300 } })
    return self
end

return Content
```

- `layoutMode = 'Fit'` масштабирует всю 2D-картинку под окно, поэтому игра выглядит одинаково при любом размере окна.
- `unitsPerMeter = 64` говорит, сколько 2D-единиц в физическом метре: от этого зависит ощущение гравитации и скоростей. Пока учитесь, не меняйте.
- `interpolate = true` рисует движущиеся тела между шагами физики, поэтому движение плавное, хотя физика идёт фиксированными шагами.

Симуляция шагает 2D-мир. Это `update2D`: сцена вызывает его со временем 2D-мира.

```lua title="scenes/start/systems/simulation.lua"
-- Runs the 2D world every focused frame: the physics steps, then the nodes update (scripts,
-- animations, particles). `dt` is the 2D world's time (see main.lua).
local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

function Simulation:update2D(dt)
    local state = self.state
    state.physics:update(dt)
    state.world2D:updateNodes(dt)
end

return Simulation
```

`level.lua` строит платформы по таблице. Каждая платформа — `Body2D` (статичное: никогда не двигается), дочерний `Collider2D` (форма) и дочерний для коллайдера `Frame` (цветной прямоугольник). Небо — один огромный `Frame` на `Node2D`, который стоит в мире позади всего.

```lua title="scenes/start/scripts/level.lua"
-- The level: a sky-blue backdrop and platforms.
local Level = { className = 'Level' }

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

Запустите игру (`luajit tools/dev/katsa.lua ../star-hop`). Вы увидите неподвижную картинку: зелёную землю, четыре платформы и голубое небо. `Camera2D` стоит в `{ 640, 300 }`, поэтому земля оказывается у нижнего края вида 1280 на 720.

!!! note
    `Frame`, дочерний для `Collider2D`, принимает размер коллайдера через `size = { 1, 0, 1, 0 }` (100% родителя). Так картинка повторяет форму своего тела.

**Дальше:** [Игрок](02-the-player.md).
