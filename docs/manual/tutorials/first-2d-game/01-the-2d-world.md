# The 2D world

In this tutorial you build **Star Hop**, a small 2D platformer: you run and jump over platforms, collect five stars against the clock, see sparks, and the game keeps your best time. It follows the same steps as [Your first 3D game](../first-3d-game/01-create-the-project.md) and uses the same project layout, so do that one first if you can; this one explains only what is different in 2D.

**You will learn**

- how a 2D scene is set up: the `World2D`, its physics and its camera,
- how a 2D level is made of `Body2D`, `Collider2D` and `Frame`,
- how the 2D coordinates work.

## Create the project

Start from the same starter project:

```text
python tools/project/createProject.py ../star-hop --name star-hop
```

The starter is a 3D scene. The 2D game keeps its layout (`main.lua`, `scripts/content.lua`, `systems/simulation.lua`) and replaces what it holds. Delete the 3D scripts you will not use: `scripts/player/playerCamera.lua`, `scripts/player/playerControls.lua` and `scripts/ui/touchControls.lua`. The other files are replaced page by page.

## 2D coordinates

![The level of Star Hop: five platforms over a green ground on a blue sky](../../../images/manual/first-2d-game/level.png)

- The 2D world is **Y up**, like the 3D one: the larger `y`, the higher. Gravity points down with `gravityDirection = { 0, -1 }`.
- The position of a 2D object is its **center**. A platform at `y = -20` that is 40 units tall has its top edge at `y = 0`.
- *Screen* widgets (labels, buttons) are laid out the other way round: `position = { 0, 24, 0, 16 }` is 24 units from the left and 16 from the top, and Y grows **down**. Page 4 explains it.

## The scene settings

Replace the scene's `conf.lua` with the actions the game reads. `moveLeft` and `moveRight` also work on a gamepad stick; `jump` has three keys so you can use W or the Up arrow.

```lua title="scenes/start/conf.lua"
-- The scene's settings: the input actions it reads (docs/manual/input/01-actions.md).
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

`content.lua` finds the 2D world, creates its physics and builds the level. A 2D world lies inside the 3D world of the scene, as the screen does; here it is the whole game.

```lua title="scenes/start/scripts/content.lua"
-- What the scene is made of: a 2D world with physics and the level. `create` returns the scene
-- state that main.lua hands to the systems.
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
    -- A camera that stands still over the start; the next page lets it follow the player.
    world2D:create('Camera2D', { name = 'Camera', position = { 640, 300 } })
    return self
end

return Content
```

- `layoutMode = 'Fit'` scales the whole 2D picture to the window, so the game looks the same on every window size.
- `unitsPerMeter = 64` says how many 2D units make a physical meter: it sets the feel of gravity and speeds. Leave it while you learn.
- `interpolate = true` draws moving bodies between physics steps, so the motion is smooth even though the physics runs in fixed steps.

The simulation steps the 2D world. It is an `update2D`: the scene calls it with the time of the 2D world.

```lua title="scenes/start/systems/simulation.lua"
-- Runs the 2D world every focused frame: the physics steps, then the nodes update (scripts,
-- animations, particles). `dt` is the 2D world's time (see main.lua).
local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

function Simulation:update2D(dt)
    local state = self.state
    state.physics:update(dt)
    state.world2D:updateNodes(dt)
end

return Simulation
```

`level.lua` makes the platforms from a table. Every platform is a `Body2D` (static: it never moves), a `Collider2D` child (the shape), and a `Frame` child of the collider (the colored rectangle). The sky is one huge `Frame` on a `Node2D`, which sits in the world behind everything.

```lua title="scenes/start/scripts/level.lua"
-- The level: a sky-blue backdrop and platforms.
local Level = { className = 'Level' }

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

Run the game (`luajit tools/dev/katsa.lua ../star-hop`). You see a still picture: green ground, four platforms and a blue sky. The `Camera2D` stands at `{ 640, 300 }`, which puts the ground near the bottom of a 1280 by 720 view.

!!! note
    A `Frame` that is a child of a `Collider2D` takes the collider's size with `size = { 1, 0, 1, 0 }` (100% of the parent). This is how a visual follows the shape of its body.

**Next:** [The player](02-the-player.md).
