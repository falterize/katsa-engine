# Coins

Coins are objects the player can touch but not bump into. You make them with a *trigger* and react to the touch with a signal.

**You will learn**

- what a trigger collider is,
- how to connect to a node's signal,
- why a node is not destroyed inside a collision callback,
- how to give your own code a class and put it into the frame.

## Triggers and signals

A `Collider3D` with `isTrigger = true` reports overlaps and never blocks. The body that owns it has the signal `triggerEnter`, which fires when another body enters:

```lua
-- fragment
coin.triggerEnter:connect(function(other)
    print(other.name .. ' touched the coin')
end)
```

A **signal** is a field of a node that holds a list of callbacks. `connect(fn)` adds one; the engine calls it when the event happens, with the event's arguments. `other` is the body that entered. `connect` returns a connection that has `:disconnect()`.

## The coins script

Create `scripts/coins.lua`. It declares the class `Coins`, so the rest of the scene can use it by name. Each coin is a static body with a trigger collider and a flat gold disc; `update` spins the discs and removes the picked-up ones. `reset` puts every coin back: page 7 uses it to start a new run.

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

`Coins.new(world, player, onCollect)` takes the callback it calls on a pickup, so the coins do not need to know what the game does with it. The callback compares `other` with the player's body: no other body counts.

!!! warning
    A pickup happens inside the physics step. A node must not be destroyed while the solver runs, so the callback only marks the coin; `update`, which runs after the step, does the `destroy()`.

## Put the coins into the scene

Add the coins to the content. For now the callback prints the count; the next page shows it on the screen.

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

## Spin them every frame

The coins need their `update` every frame, after the physics step (that is when pickups are known). Add one line to the simulation, after `updateNodes`:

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

Run the game and collect the coins: one floats over each platform and one is on the ground behind the start. Each pickup prints `coins: N / 5` in the terminal, and the coin vanishes.

**Next:** [The screen text](06-the-screen-text.md).
