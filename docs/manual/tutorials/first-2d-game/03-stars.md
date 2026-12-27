# Stars

Stars are the same idea as the coins of the 3D game: static bodies that are *triggers*. Only the 2D details change.

**You will learn**

- the 2D trigger: `isTrigger = true` on the body,
- a round collider with `shape = 'Circle'`,
- a round `Frame` with `UICorner`.

## Triggers in 2D

A `Body2D` with `isTrigger = true` reports overlaps and never blocks. It has the same signal as in 3D: `body.triggerEnter:connect(function(other) ... end)`. The `other` is the body that came in.

!!! warning
    As in 3D, never destroy a body inside the callback of a contact. The callback only marks the star and `Stars:update`, which runs after the physics step, removes it.

## The stars script

A `Collider2D` with `shape = 'Circle'` is round; the `Frame` inside it is a square, and a `UICorner` child with `radius = { 0.5, 0 }` (half of the shorter side, no extra pixels) rounds its corners to half of its size: a disc. The script has the same shape as `coins.lua` of the 3D game: `new`, `reset`, `update`, and a callback for a pickup that also gets the star's position (page 5 uses it).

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

## Put the stars into the scene

For now a pickup prints the count:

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

The simulation removes the picked-up stars after the physics step:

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

Run the game and collect the stars: every star floats above a platform. Each pickup prints `stars: N / 5` in the terminal, and the star disappears.

**Next:** [Counter, win and save](04-counter-win-save.md).
