# Монеты

Монеты — объекты, которых игрок касается, но не упирается в них. Вы сделаете их *триггером* и отреагируете на касание сигналом.

**Вы узнаете**

- что такое триггер-коллайдер,
- как подключиться к сигналу узла,
- почему узел не уничтожают внутри колбэка столкновения,
- как оформить собственный код классом и встроить его в кадр.

## Триггеры и сигналы

`Collider3D` с `isTrigger = true` сообщает о пересечениях и никогда не блокирует. У тела-владельца есть сигнал `triggerEnter`, который срабатывает, когда входит другое тело:

```lua
-- fragment
coin.triggerEnter:connect(function(other)
    print(other.name .. ' touched the coin')
end)
```

**Сигнал** — поле узла со списком колбэков. `connect(fn)` добавляет колбэк; движок вызывает его при событии с аргументами события. `other` — вошедшее тело. `connect` возвращает соединение с методом `:disconnect()`.

## Скрипт монет

Создайте `scripts/coins.lua`. Он объявляет класс `Coins`, поэтому остальная сцена обращается к нему по имени. Каждая монета — статичное тело с триггер-коллайдером и плоским золотым диском; `update` вращает диски и убирает подобранные. `reset` возвращает все монеты на место: страница 7 использует его для нового забега.

```lua title="scenes/start/scripts/coins.lua"
-- The coins: gold discs that spin and count when the player touches them.
local Coins = { className = 'Coins' }
Coins.__index = Coins

-- Where the coins float: one over each platform and one on the ground behind the start.
local POSITIONS = {
    { 6, 2, 6 },
    { 12, 3, 9 },
    { 12, 4, 16 },
    { -6, 6, 18 },
    { -8, 1, -6 },
}
local SPIN_SPEED = 120 -- degrees per second

-- `onCollect(count)` is called every time the player picks a coin up.
function Coins.new(world, player, onCollect)
    local self = setmetatable({
        world = world,
        player = player,
        onCollect = onCollect,
        total = #POSITIONS,
        items = {},
        count = 0,
    }, Coins)
    self:reset()
    return self
end

-- One coin: a Body3D with a trigger collider (it reports a touch but never blocks) and a disc.
function Coins:add(index, position)
    local coin = self.world:create('Body3D', {
        name = 'Coin' .. index,
        bodyType = 'Static',
        position = position,
    })
    self.world:create('Collider3D', {
        name = 'Pickup',
        shape = 'Sphere',
        size = { 1.4, 1.4, 1.4 },
        isTrigger = true,
    }, coin)
    -- The disc is a flattened sphere. A static body stays put, so the disc spins on its own.
    local disc = self.world:create('Mesh3D', {
        name = 'Disc',
        shape = 'Sphere',
        size = { 0.8, 0.8, 0.18 },
        color = { 1, 0.82, 0.15 },
        castShadow = true,
    }, coin)
    local item = { body = coin, disc = disc, spin = 0 }
    coin.triggerEnter:connect(function(other)
        if other == self.player.body and not item.collected then
            item.collected = true
            self.count = self.count + 1
            self.onCollect(self.count)
        end
    end)
    self.items[#self.items + 1] = item
end

-- Puts every coin back and sets the count to zero.
function Coins:reset()
    for _, item in ipairs(self.items) do
        item.body:destroy()
    end
    self.items, self.count = {}, 0
    for index, position in ipairs(POSITIONS) do
        self:add(index, position)
    end
end

function Coins:update(dt)
    for index = #self.items, 1, -1 do
        local item = self.items[index]
        if item.collected then
            -- Removed here, after the physics step, not inside the touch callback.
            item.body:destroy()
            table.remove(self.items, index)
        else
            item.spin = item.spin + SPIN_SPEED * dt
            item.disc.rotation = { 0, item.spin, 0 }
        end
    end
end

return Coins
```

`Coins.new(world, player, onCollect)` принимает колбэк, который вызывается при подборе, поэтому монетам не нужно знать, что игра с ним делает. Колбэк сравнивает `other` с телом игрока: другие тела не считаются.

!!! warning
    Подбор происходит внутри шага физики. Пока работает решатель, узел уничтожать нельзя, поэтому колбэк только помечает монету, а `destroy()` делает `update`, который выполняется после шага.

## Добавьте монеты в сцену

Добавьте монеты в содержимое. Пока колбэк печатает счёт; на следующей странице он появится на экране.

```lua title="scenes/start/scripts/content.lua"
-- What the scene is made of: physics, the level, the player, its camera and controls, the coins and
-- the screen. `create` returns the scene state that main.lua hands to the systems.
local Content = {}
Content.__index = Content

function Content.create(scene)
    local world = scene.root:find('World3D')
    local self = setmetatable({
        scene = scene,
        world = world,
        world2D = world:find('World2D'),
        -- One unit is one meter. `interpolate` draws moving bodies between the fixed physics
        -- steps, so motion is smooth at any frame rate.
        physics = scene:createPhysics3D({ unitsPerMeter = 1, interpolate = true }),
    }, Content)
    Level.build(world)
    self.player = Player.new(world, self.physics)
    self.camera = PlayerCamera.new(world, self.physics, self.player.body)
    self.controls = PlayerControls.new(scene, self.camera)
    self.interface = Interface.new(self)
    self.coins = Coins.new(world, self.player, function(count)
        self:collected(count)
    end)
    return self
end

function Content:collected(count)
    print(('coins: %d / %d'):format(count, self.coins.total))
end

-- Pointer events reach the scene state before the screen widgets (see "Pointers and picking" in
-- the manual): the controls take the mouse from here.
function Content:pointerpressed(id, x, y)
    self.controls:pointerpressed(id, x, y)
end

function Content:pointermoved(id, x, y, dx, dy)
    self.controls:pointermoved(id, dx, dy)
end

return Content
```

## Вращайте их каждый кадр

Монетам нужен свой `update` каждый кадр, после шага физики (тогда подборы уже известны). Добавьте в симуляцию одну строку после `updateNodes`:

```lua title="scenes/start/systems/simulation.lua"
-- Runs the scene every focused frame, in a fixed order: the controls read the devices, the player
-- takes what they read, the physics steps (the player moves inside each step), the nodes update
-- (scripts, animations, particles), the coins spin and the camera follows the pose the player
-- reached. `dt` is already scaled by each world's TimeScale (see main.lua).
local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

function Simulation:update3D(dt)
    local state = self.state
    state.controls:update(dt)
    state.player:update(dt, state.controls, state.camera.yaw)
    state.physics:update(dt)
    state.world:updateNodes(dt)
    state.coins:update(dt)
    state.camera:update(dt)
end

function Simulation:update2D(dt)
    self.state.world2D:updateNodes(dt)
end

return Simulation
```

Запустите игру и соберите монеты: над каждой платформой висит по одной, и ещё одна лежит на земле позади старта. Каждый подбор печатает в терминале `coins: N / 5`, а монета исчезает.

**Дальше:** [Текст на экране](06-the-screen-text.md).
