# Your first 3D game: winning, restarting and saving

The game needs an end. When the last coin is taken, you stop the timer, show the result and keep the best time for the next run.

**You will learn**

- how to add an input action,
- how to save and load a value,
- how to restart a run without reloading the scene.

## A restart action

Add `restart` to the actions of the scene. Replace `conf.lua` of the scene (`game/scenes/start/conf.lua`):

```lua title="game/scenes/start/conf.lua"
-- Scene settings: the input actions this scene reads (see docs/guides/input/inputMap.md).
return {
    input = {
        moveLeft = { 'key:a', 'key:left', 'axis:leftx.left' },
        moveRight = { 'key:d', 'key:right', 'axis:leftx.right' },
        moveForward = { 'key:w', 'key:up', 'axis:lefty.up' },
        moveBack = { 'key:s', 'key:down', 'axis:lefty.down' },
        jump = { 'key:space', 'pad:a' },
        restart = { 'key:r', 'pad:y' },
    },
}
```

`'pad:y'` is the Y button of a gamepad. Now `map:justPressed('restart')` works.

## Coins that can come back

A restart must put the coins back. `Coins` gets a `reset()` that removes what is left and builds all coins again; `create` calls it once.

```lua title="game/scenes/start/scripts/coins.lua"
-- The coins: small gold discs that count when the player touches them.
local Coins = {}
Coins.__index = Coins

local SPIN_SPEED = 90 -- degrees per second

-- `onCollect(count)` is called every time the player picks one up.
function Coins.create(world, positions, onCollect)
    local self = setmetatable({ world = world, positions = positions, onCollect = onCollect }, Coins)
    self.total = #positions
    self:reset()
    return self
end

-- Puts every coin back and sets the count to zero.
function Coins:reset()
    for _, item in ipairs(self.items or {}) do
        item.body:destroy()
    end
    self.items, self.count = {}, 0
    for index, position in ipairs(self.positions) do
        local coin = self.world:create('Body3D', {
            name = 'Coin' .. index,
            bodyType = 'Static',
            position = position,
        })
        -- A trigger collider reports overlaps but never blocks the player.
        coin:addCollider({ name = 'Pickup', shape = 'Sphere', size = { 1.4, 1.4, 1.4 }, isTrigger = true })
        local mesh = self.world:create('Mesh3D', {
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
end

function Coins:update(dt)
    for index = #self.items, 1, -1 do
        local item = self.items[index]
        if item.body.collected then
            -- Removed here, not inside the contact callback that reported the pickup.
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

## The game decides

`Game` counts the time, decides that the run is won and talks to the HUD, the player and the coins. The best time is stored with `scene.data`:

- `scene.data:scope('coinrun')` is a named folder in the save directory of the game (the folder named after `identity`).
- `save:write('best.txt', text)` writes a file there and `save:read('best.txt')` returns its text, or nothing when the file does not exist yet.

```lua title="game/scenes/start/scripts/game.lua"
-- The game: puts the level, the player and the coins into the world, counts the time and
-- decides when a run is won.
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

    local self = setmetatable({ scene = scene, world = world, time = 0, won = false }, Game)
    -- A scope is a named folder in the save directory of the game.
    self.save = scene.data:scope('coinrun')
    context:require('scripts.level').build(world)
    self.player = context:require('scripts.player').create(scene, world)
    self.hud = context:require('scripts.hud').create(scene)
    self.coins = context:require('scripts.coins').create(world, COINS, function(count)
        self:onCollect(count)
    end)
    self.hud:setCoins(0, #COINS)
    return self
end

function Game:onCollect(count)
    self.hud:setCoins(count, #COINS)
    if count == #COINS then
        self:win()
    end
end

function Game:win()
    self.won = true
    -- `read` returns the content, or nothing when the file does not exist yet.
    local text = self.save:read('best.txt')
    local best = tonumber(text)
    if not best or self.time < best then
        best = self.time
        self.save:write('best.txt', tostring(best))
    end
    self.hud:showMessage(('You win!  %.1f s  (best %.1f s)\nPress R to play again'):format(self.time, best))
end

function Game:restart()
    self.time, self.won = 0, false
    self.player:respawn()
    self.coins:reset()
    self.hud:setCoins(0, #COINS)
    self.hud:hideMessage()
end

function Game:update(dt)
    local scene = self.scene
    local dt3D = scene.time:scaled(self.world)
    if scene.input.map:justPressed('restart') then
        self:restart()
    end
    if not self.won then
        self.time = self.time + dt3D
    end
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

Run the game, collect all five coins. The message shows your time and the best one. Press **R**: the player returns to the start, the coins come back, the timer restarts. Close the game and run it again, win again: the best time is the lowest of all your runs, because it was read back from the file.

!!! note "Where is the save file?"
    `katsa.filesystem.getSaveDirectory()` prints the folder. On Linux it is under `~/.local/share/Katsa/katsa-coin-run`; on Windows `%APPDATA%/Katsa/katsa-coin-run`. Delete `saves/coinrun/best.txt` there to reset the best time. Save data is explained in [Save data](../../../guides/development/saveData.md).

**Next:** [Polish](08-polish.md).
