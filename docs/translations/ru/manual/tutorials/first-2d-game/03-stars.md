# Звёзды

Звёзды — та же идея, что монеты 3D-игры: статичные тела-*триггеры*. Меняются только детали 2D.

**Вы узнаете**

- 2D-триггер: `isTrigger = true` у тела,
- круглый коллайдер с `shape = 'Circle'`,
- круглый `Frame` с `UICorner`.

## Триггеры в 2D

`Body2D` с `isTrigger = true` сообщает о пересечениях и никогда не блокирует. У него тот же сигнал, что в 3D: `body.triggerEnter:connect(function(other) ... end)`. `other` — вошедшее тело.

!!! warning
    Как и в 3D, никогда не уничтожайте тело внутри колбэка контакта. Колбэк только помечает звезду, а убирает её `Stars:update`, который выполняется после шага физики.

## Скрипт звёзд

`Collider2D` с `shape = 'Circle'` круглый; `Frame` внутри него — квадрат, а дочерний `UICorner` с `radius = { 0.5, 0 }` (половина меньшей стороны, без лишних пикселей) скругляет углы на половину размера: получается круг. Скрипт устроен как `coins.lua` 3D-игры: `new`, `reset`, `update` и колбэк подбора, который получает ещё и позицию звезды (её использует страница 5).

```lua title="scenes/start/scripts/stars.lua"
-- The stars: round gold triggers that count when the player touches them.
local Stars = { className = 'Stars' }
Stars.__index = Stars

-- Where the stars float (world units; the ground's top edge is at y = 0).
local POSITIONS = {
    { 260, 60 },
    { 420, 125 },
    { 640, 205 },
    { 880, 285 },
    { 1120, 205 },
}

-- `onCollect(count, position)` is called every time the player picks a star up.
function Stars.new(world, player, onCollect)
    local self = setmetatable({
        world = world,
        player = player,
        onCollect = onCollect,
        total = #POSITIONS,
        items = {},
        count = 0,
    }, Stars)
    self:reset()
    return self
end

-- One star: a Body2D that is a trigger (it reports a touch but never blocks), round and gold.
function Stars:add(index, position)
    local body = self.world:create('Body2D', {
        name = 'Star' .. index,
        position = position,
        bodyType = 'Static',
        isTrigger = true,
    })
    local collider = self.world:create('Collider2D', {
        name = 'StarCollider',
        shape = 'Circle',
        size = { 26, 26 },
    }, body)
    local visual = self.world:create('Frame', {
        name = 'StarVisual',
        size = { 1, 0, 1, 0 },
        backgroundColor = { 1, 0.85, 0.2 },
    }, collider)
    self.world:create('UICorner', { radius = { 0.5, 0 } }, visual)
    local item = { body = body }
    body.triggerEnter:connect(function(other)
        if other == self.player.body and not item.collected then
            item.collected = true
            self.count = self.count + 1
            self.onCollect(self.count, position)
        end
    end)
    self.items[#self.items + 1] = item
end

-- Puts every star back and sets the count to zero.
function Stars:reset()
    for _, item in ipairs(self.items) do
        item.body:destroy()
    end
    self.items, self.count = {}, 0
    for index, position in ipairs(POSITIONS) do
        self:add(index, position)
    end
end

-- Removes the stars that were picked up, after the physics step (not inside the touch callback).
function Stars:update()
    for index = #self.items, 1, -1 do
        if self.items[index].collected then
            self.items[index].body:destroy()
            table.remove(self.items, index)
        end
    end
end

return Stars
```

## Добавьте звёзды в сцену

Пока подбор печатает счёт:

```lua title="scenes/start/scripts/content.lua"
-- What the scene is made of: a 2D world with physics, the level, the player and the
-- stars. `create` returns the scene state that main.lua hands to the systems.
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
    self.player = Player.new(scene, world2D, self.physics)
    self.stars = Stars.new(world2D, self.player, function(count)
        self:collected(count)
    end)
    return self
end

function Content:collected(count)
    print(('stars: %d / %d'):format(count, self.stars.total))
end

return Content
```

Симуляция убирает подобранные звёзды после шага физики:

```lua title="scenes/start/systems/simulation.lua"
-- Runs the 2D world every focused frame, in a fixed order: the player reads the input and sets its
-- speed, the physics steps, the nodes update (the camera follows the player, particles move) and
-- the picked-up stars are removed. `dt` is the 2D world's time (see main.lua).
local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

function Simulation:update2D(dt)
    local state = self.state
    state.player:update()
    state.physics:update(dt)
    state.world2D:updateNodes(dt)
    state.stars:update()
end

return Simulation
```

Запустите игру и соберите звёзды: над каждой платформой висит по одной. Каждый подбор печатает в терминале `stars: N / 5`, а звезда исчезает.

**Дальше:** [Счётчик, победа и сохранение](04-counter-win-save.md).
