# Ваша первая 3D-игра: монеты

Монеты — объекты, которых игрок касается, но не упирается в них. Вы сделаете их *триггером* и отреагируете на касание сигналом.

**Вы узнаете**

- что такое триггер-коллайдер,
- как подключиться к сигналу узла,
- почему узел не уничтожают внутри колбэка столкновения,
- как придать собственному коду вид класса.

## Триггеры и сигналы

`Collider3D` с `isTrigger = true` сообщает о пересечениях и никогда не блокирует. У тела-владельца есть сигнал `triggerEnter`, который срабатывает, когда входит другое тело:

```lua
-- fragment
coin.triggerEnter:connect(function(other)
    print(other.name .. ' touched the coin')
end)
```

**Сигнал** — поле узла со списком колбэков. `connect(fn)` добавляет колбэк; движок вызывает его при событии с аргументами события. `other` — вошедшее тело. `connect` возвращает соединение с методом `:disconnect()`.

## Модуль монет

`coins.lua` создаёт по статичному телу на каждую позицию: триггер-коллайдер (игрок проходит сквозь него) и плоский золотой диск как меш. Каждый кадр `update` вращает диски и убирает подобранные.

```lua title="game/scenes/start/scripts/coins.lua"
-- The coins: small gold spheres that count when the player touches them.
local Coins = {}
Coins.__index = Coins

local SPIN_SPEED = 90 -- degrees per second

-- `onCollect(total)` is called every time the player picks one up.
function Coins.create(world, positions, onCollect)
    local self = setmetatable({ world = world, items = {}, onCollect = onCollect, count = 0 }, Coins)
    for index, position in ipairs(positions) do
        local coin = world:create('Body3D', {
            name = 'Coin' .. index,
            bodyType = 'Static',
            position = position,
        })
        -- A trigger collider reports overlaps but never blocks the player.
        coin:addCollider({ name = 'Pickup', shape = 'Sphere', size = { 1.4, 1.4, 1.4 }, isTrigger = true })
        local mesh = world:create('Mesh3D', {
            name = 'CoinMesh',
            shape = 'Sphere',
            size = { 0.6, 0.6, 0.15 },
            color = { 1, 0.82, 0.15 },
            castShadow = true,
        }, coin)
        coin.triggerEnter:connect(function(other)
            if other.name == 'Player' and not coin.collected then
                coin.collected = true
                self.count = self.count + 1
                self.onCollect(self.count)
            end
        end)
        self.items[#self.items + 1] = { body = coin, mesh = mesh }
    end
    self.total = #self.items
    return self
end

function Coins:update(dt)
    for index = #self.items, 1, -1 do
        local item = self.items[index]
        if item.body.collected then
            item.body:destroy()
            table.remove(self.items, index)
        else
            local rotation = item.mesh.rotation
            item.mesh.rotation = { rotation[1], rotation[2] + SPIN_SPEED * dt, rotation[3] }
        end
    end
end

return Coins
```

Модуль — обычная таблица с `create` и `update`, как и `player.lua`. `Coins.create(world, positions, onCollect)` принимает колбэк, который надо вызвать, поэтому монетам не нужно знать, что игра делает с подбором.

!!! warning
    Подбор случается внутри шага физики. Узел нельзя уничтожать, пока работает решатель, поэтому колбэк лишь ставит `coin.collected = true`, а `update`, идущий после шага, делает `destroy()`.

## Подключите монеты к игре

Замените `game.lua`. `COINS` — список позиций (по одной над платформой, последняя на земле за стартом); пока колбэк печатает счёт.

```lua title="game/scenes/start/scripts/game.lua"
-- The game: puts the level, the player and the coins into the world and steps them each frame.
local Game = {}
Game.__index = Game

local COINS = {
    { 6, 3, 4 },
    { 13, 5, 4 },
    { 19, 7, 9 },
    { 12, 8.5, 18 },
    { -6, 1, 6 },
}

function Game.create(scene, context)
    local world = scene.root:find('World3D')
    scene:createPhysics3D({ unitsPerMeter = 1, interpolate = true })
    world.physics = scene.physics3D

    local self = setmetatable({ scene = scene, world = world }, Game)
    context:require('scripts.level').build(world)
    self.player = context:require('scripts.player').create(scene, world)
    self.coins = context:require('scripts.coins').create(world, COINS, function(total)
        print('coins collected: ' .. total)
    end)
    return self
end

function Game:update(dt)
    local scene = self.scene
    local dt3D = scene.time:scaled(self.world)
    self.player:update(dt3D)
    scene.physics3D:update(dt3D)
    self.world:updateNodes(dt3D)
    self.coins:update(dt3D)
    self.player:follow(dt3D)
end

function Game:destroy()
    self.player:destroy()
end

return Game
```

Запустите игру и соберите монеты. Каждый подбор печатает `coins collected: N` в терминале, и монета исчезает. На следующей странице число появится на экране.

**Дальше:** [Текст на экране](06-the-screen-text.md).
