# Your first 2D game: stars

Stars are the same idea as the coins of the 3D game: static bodies whose collider is a *trigger*. Only the 2D details change.

**You will learn**

- the 2D trigger: `isTrigger = true` on the body,
- a round collider with `shape = 'Circle'`,
- a rounded `Frame` with `UICorner`.

## Triggers in 2D

A `Body2D` with `isTrigger = true` reports overlaps and never blocks. It has the same signal as in 3D: `body.triggerEnter:connect(function(other) ... end)`. The `other` is the body that came in.

!!! warning
    As in 3D, never destroy a body inside the callback of a contact. The callback only marks the star (`body.collected = true`) and `Stars:update`, which runs after the physics step, removes it.

## The stars module

A `Collider2D` with `shape = 'Circle'` is round; the `Frame` inside it is a square, and a `UICorner` child with `radius = { 0.5, 0 }` rounds its corners to half of its size: a disc. The module has the same shape as `coins.lua` of the 3D game: `create`, `reset`, `update`, and a callback for a pickup.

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

## Put the stars into the game

The positions are listed in `game.lua`; every star floats above a platform. For now a pickup prints the count.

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

Run the game and collect the stars. Each pickup prints `stars collected: N` in the terminal, and the star disappears.

**Next:** [Counter, win and save](04-counter-win-save.md).
