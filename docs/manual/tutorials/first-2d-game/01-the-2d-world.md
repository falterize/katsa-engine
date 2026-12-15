# Your first 2D game: the 2D world

In this tutorial you build **Star Hop**, a small 2D platformer: you run and jump over platforms, collect five stars, see a counter, a timer result and sparks, and the game keeps your best time. It follows the same steps as [Your first 3D game](../first-3d-game/01-create-the-project.md), so do that one first if you can; this one explains only what is different in 2D.

**You will learn**

- how a 2D scene is set up: the `World2D`, its physics and its camera,
- how a 2D level is made of `Body2D`, `Collider2D` and `Frame`,
- how the 2D coordinates work.

## Create the project

Start from the same starter project. It is a 3D scene, and in this tutorial you replace its three scripts with 2D ones, so the project has no 3D leftovers:

```text
python tools/project/createProject.py ../star-hop --name star-hop
luajit tools/dev/katsa.lua ../star-hop
```

You see the 3D capsule. Close it; from now on every page gives you whole files to paste over `game/scenes/start/`.

## 2D coordinates

![The level of Star Hop: five platforms over a green ground on a blue sky](../../../images/manual/first-2d-game/level.png)

- The 2D world is **Y up**, like the 3D one: the larger `y`, the higher. Gravity points down with `gravityDirection = { 0, -1 }`.
- The position of a 2D object is its **center**. A platform at `y = -20` that is 40 units tall has its top edge at `y = 0`.
- *Screen* widgets (labels, buttons) are laid out the other way round: `position = { 0, 20, 0, 16 }` is 20 pixels from the left and 16 from the top, and Y grows **down**. The HUD page explains it.

## The scene settings

Replace `conf.lua` of the scene (`game/scenes/start/conf.lua`) with the actions the game reads. `moveLeft` and `moveRight` also work on a gamepad stick; `jump` has three keys so you can use W or the Up arrow.

```lua title="game/scenes/start/conf.lua"
-- Scene settings: the input actions this scene reads.
return {
    input = {
        moveLeft = { 'key:a', 'key:left', 'axis:leftx.left' },
        moveRight = { 'key:d', 'key:right', 'axis:leftx.right' },
        jump = { 'key:space', 'key:w', 'key:up', 'pad:a' },
        restart = { 'key:r', 'pad:y' },
    },
}
```

## The world and the level

`game.lua` finds the 2D world, switches physics on for it, and calls the level builder. `Game:update` steps the physics and the nodes each frame. A 2D world keeps its own physics, `world.physics`.

```lua title="game/scenes/start/scripts/game.lua"
-- The game: a 2D world with physics, a camera and a level. Everything below `create` runs
-- every frame.
local Game = {}
Game.__index = Game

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
    world:create('Camera2D', { name = 'Camera', position = { 640, 300 } })
    return self
end

function Game:update(dt)
    local dt2D = self.scene.time:scaled(self.world)
    self.world.physics:update(dt2D)
    self.world:updateNodes(dt2D)
end

function Game:destroy() end

return Game
```

- `layoutMode = 'Fit'` scales the whole 2D picture to the window, so the game looks the same on every window size.
- `unitsPerMeter = 64` says how many 2D units make a physical meter: it sets the feel of gravity and speeds. Leave it while you learn.
- `interpolate = true` draws moving bodies between physics steps, so the motion is smooth even though the physics runs in fixed steps.

`level.lua` makes the platforms from a table. Every platform is a `Body2D` (static: it never moves), a `Collider2D` child (the shape), and a `Frame` child of the collider (the colored rectangle). The sky is one huge `Frame` on a `Node2D`, which sits in the world behind everything.

```lua title="game/scenes/start/scripts/level.lua"
-- The level: a sky-blue backdrop and platforms.
local Level = {}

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

Run the game. You see a static picture: green ground, four platforms and a blue sky. The camera is fixed at `{ 640, 300 }`, which is the center of a 1280 by 720 view shifted up so the ground is near the bottom.

!!! note
    A `Frame` that is a child of a `Collider2D` takes the collider's size with `size = { 1, 0, 1, 0 }` (100% of the parent). This is how a visual follows the shape of its body.

**Next:** [The player](02-the-player.md).
