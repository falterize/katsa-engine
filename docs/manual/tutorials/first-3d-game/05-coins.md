# Your first 3D game: coins

Coins are objects the player can touch but not bump into. You make them with a *trigger* and react to the touch with a signal.

**You will learn**

- what a trigger collider is,
- how to connect to a node's signal,
- why a node is not destroyed inside a collision callback,
- how to give your own code a class-like shape.

## Triggers and signals

A `Collider3D` with `isTrigger = true` reports overlaps and never blocks. The body that owns it has the signal `triggerEnter`, which fires when another body enters:

```lua
-- fragment
coin.triggerEnter:connect(function(other)
    print(other.name .. ' touched the coin')
end)
```

A **signal** is a field of a node that holds a list of callbacks. `connect(fn)` adds one; the engine calls it when the event happens, with the event's arguments. `other` is the body that entered. `connect` returns a connection that has `:disconnect()`.

## The coins module

`coins.lua` creates one static body per position: a trigger collider (so the player walks through it), and a flat gold disc as the mesh. Each frame `update` spins the discs and removes the picked-up ones.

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

The module is a plain table with `create` and `update`, the same shape as `player.lua`. `Coins.create(world, positions, onCollect)` takes the callback it should call, so the coins do not need to know what the game does with a pickup.

!!! warning
    A pickup happens inside the physics step. A node must not be destroyed while the solver runs, so the callback only sets `coin.collected = true`; `update`, which runs after the step, does the `destroy()`.

## Put the coins into the game

Replace `game.lua`. `COINS` lists the positions (one hovers above each platform, the last is on the ground behind the start); the callback prints the count for now.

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

Run the game and collect the coins. Each pickup prints `coins collected: N` in the terminal, and the coin vanishes. The next page shows the number on the screen.

**Next:** [The screen text](06-the-screen-text.md).
