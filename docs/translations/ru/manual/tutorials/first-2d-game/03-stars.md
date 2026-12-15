# Ваша первая 2D-игра: звёзды

Звёзды — та же идея, что и монеты 3D-игры: статичные тела с коллайдером-*триггером*. Меняются лишь детали 2D.

**Вы узнаете**

- 2D-триггер: `isTrigger = true` у тела,
- круглый коллайдер `shape = 'Circle'`,
- скруглённый `Frame` через `UICorner`.

## Триггеры в 2D

`Body2D` с `isTrigger = true` сообщает о пересечениях и никогда не блокирует. Сигнал тот же, что и в 3D: `body.triggerEnter:connect(function(other) ... end)`. `other` — вошедшее тело.

!!! warning
    Как и в 3D, никогда не уничтожайте тело внутри колбэка контакта. Колбэк лишь помечает звезду (`body.collected = true`), а `Stars:update`, идущий после шага физики, её убирает.

## Модуль звёзд

`Collider2D` с `shape = 'Circle'` круглый; `Frame` внутри него — квадрат, а дочерний `UICorner` с `radius = { 0.5, 0 }` скругляет углы до половины размера: получается диск. Модуль устроен как `coins.lua` 3D-игры: `create`, `reset`, `update` и колбэк подбора.

```lua title="game/scenes/start/scripts/stars.lua"
-- The stars: round gold triggers that count when the player touches them.
local Stars = {}
Stars.__index = Stars

-- `onCollect(count, position)` is called every time the player picks one up.
function Stars.create(world, positions, onCollect)
    local self = setmetatable({ world = world, positions = positions, onCollect = onCollect }, Stars)
    self.total = #positions
    self:reset()
    return self
end

-- Puts every star back and sets the count to zero.
function Stars:reset()
    for _, item in ipairs(self.items or {}) do
        item.body:destroy()
    end
    self.items, self.count = {}, 0
    for index, position in ipairs(self.positions) do
        local body = self.world:create('Body2D', {
            name = 'Star' .. index,
            position = position,
            bodyType = 'Static',
            -- A trigger reports overlaps but never blocks the player.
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
        body.triggerEnter:connect(function(other)
            if other.name == 'Player' and not body.collected then
                body.collected = true
                self.count = self.count + 1
                self.onCollect(self.count, position)
            end
        end)
        self.items[#self.items + 1] = { body = body }
    end
end

-- Removes the stars that were picked up since the last frame.
function Stars:update()
    for index = #self.items, 1, -1 do
        local item = self.items[index]
        if item.body.collected then
            -- Removed here, not inside the contact callback that reported the pickup.
            item.body:destroy()
            table.remove(self.items, index)
        end
    end
end

return Stars
```

## Подключите звёзды к игре

Позиции перечислены в `game.lua`; каждая звезда висит над платформой. Пока подбор печатает счёт.

```lua title="game/scenes/start/scripts/game.lua"
-- The game: a 2D world with physics, a camera, a level, the player and the stars.
local Game = {}
Game.__index = Game

-- Where the stars float (world units; the ground's top edge is at y = 0).
local STARS = {
    { 260, 60 },
    { 420, 125 },
    { 640, 205 },
    { 880, 285 },
    { 1120, 205 },
}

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
    self.player = context:require('scripts.player').create(scene, world)
    self.stars = context:require('scripts.stars').create(world, STARS, function(count)
        print('stars collected: ' .. count)
    end)
    return self
end

function Game:update(dt)
    local dt2D = self.scene.time:scaled(self.world)
    self.player:update()
    self.world.physics:update(dt2D)
    self.world:updateNodes(dt2D)
    self.stars:update()
end

function Game:destroy() end

return Game
```

Запустите игру и соберите звёзды. Каждый подбор печатает `stars collected: N` в терминале, и звезда исчезает.

**Дальше:** [Счётчик, победа и сохранение](04-counter-win-save.md).
