# Counter, win and save

The game gets its screen text, an end and a remembered best time. The code is the 3D game's, with the 2D world in place of the 3D one.

**You will learn**

- how screen widgets differ from spatial 2D nodes,
- the same clock, win, restart and save steps in 2D.

## Screen widgets and world nodes

A 2D world has two kinds of children:

- **Spatial nodes** (`Body2D`, `Camera2D`, a `Frame` inside a collider) live in world coordinates, move with the camera and use Y up.
- **Screen widgets** (`Label`, buttons) are children of `world.content` and are not moved by the camera. They are laid out in fractions and layout units with Y down: `position = { scaleX, offsetX, scaleY, offsetY }`.

So the counter at `{ 0, 24, 0, 16 }` stays in the top left corner while the player moves through the level.

## The interface

Replace `scripts/ui/interface.lua`: the star counter, the time and the message at the end of a run. A click or a tap on the message starts the next run.

```lua title="scenes/start/scripts/ui/interface.lua"
-- The screen: the star counter and the time, and the message at the end of a run.
local Interface = { className = 'Interface' }
Interface.__index = Interface

-- A line of text with no background. On the screen Y grows downward: `position` and `size` are
-- UDim2 values { scaleX, offsetX, scaleY, offsetY }.
local function label(ui, properties)
    properties.backgroundTransparency = 1
    properties.textColor = { 1, 1, 1 }
    return ui:create('Label', properties, ui.content)
end

function Interface.new(state)
    local ui = state.world2D
    local self = setmetatable({}, Interface)
    self.stars = label(ui, {
        name = 'Stars',
        position = { 0, 24, 0, 16 },
        size = { 0, 260, 0, 44 },
        align = 'Left',
        fontSize = 30,
    })
    self.time = label(ui, {
        name = 'Time',
        position = { 1, -224, 0, 16 },
        size = { 0, 200, 0, 44 },
        align = 'Right',
        fontSize = 30,
    })
    -- A click or a tap on the message starts the next run.
    self.message = label(ui, {
        name = 'Message',
        position = { 0.5, -320, 0.3, 0 },
        size = { 0, 640, 0, 120 },
        fontSize = 36,
        visible = false,
    })
    self.message.press:connect(function()
        state:restart()
    end)
    return self
end

function Interface:setStars(count, total)
    self.stars.text = ('Stars: %d / %d'):format(count, total)
end

function Interface:setTime(seconds)
    self.time.text = ('%.1f s'):format(seconds)
end

function Interface:showMessage(text)
    self.message.text = text .. '\nPress R or click here to play again'
    self.message.visible = true
end

function Interface:hideMessage()
    self.message.visible = false
end

return Interface
```

## The clock

Create `systems/run.lua`. It counts the time of the 2D world while the run lasts and restarts on R:

```lua title="scenes/start/systems/run.lua"
-- The run: counts the time until every star is picked up and starts again on R (or Y on a gamepad).
local Run = {}
Run.__index = Run

function Run.create(state)
    return setmetatable({ state = state }, Run)
end

function Run:update2D(dt)
    local state = self.state
    if state.scene.input.map:justPressed('restart') then
        state:restart()
    end
    if not state.won then
        state.time = state.time + dt
        state.interface:setTime(state.time)
    end
end

return Run
```

and give it its order in `main.lua`, after the simulation:

```lua title="scenes/start/main.lua"
-- The scene's lifecycle. `scripts/content.lua` builds the scene; the systems in `systems/` run it
-- every frame, in the order of SYSTEMS (systems not listed run after them, by name).
local Scene = {}

local SYSTEMS = {
    simulation = { order = 10 },
    run = { order = 20 },
}

function Scene.create(scene, context)
    local state = require('scene.scripts.content').create(scene)
    scene.systems:discover(context, state, SYSTEMS)
    return state
end

function Scene.update(state, dt)
    local scene = state.scene
    scene.systems:update(dt)
    -- The worlds stand still while the window has no focus.
    if scene.focused then
        scene.systems:update3D(scene.time:scaled(state.world))
        scene.systems:update2D(scene.time:scaled(state.world2D))
    end
end

function Scene.destroy(state)
    state.scene.systems:release()
end

return Scene
```

## The content decides

`content.lua` adds the save scope, the win check and the restart. These are the steps of [the 3D game](../first-3d-game/07-win-restart-save.md): `scene.data:scope('starHop')` is a named save folder, `save:write` and `save:read` write and read a file in it, and `restart` puts the player and the stars back.

```lua title="scenes/start/scripts/content.lua"
-- What the scene is made of: a 2D world with physics, the level, the player, the stars and the
-- screen. `create` returns the scene state; it also decides when a run is won.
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
        -- A scope is a named folder in the game's save directory.
        save = scene.data:scope('starHop'),
        time = 0,
        won = false,
    }, Content)
    Level.build(world2D)
    self.player = Player.new(scene, world2D, self.physics)
    self.interface = Interface.new(self)
    self.stars = Stars.new(world2D, self.player, function(count)
        self:collected(count)
    end)
    self.interface:setStars(0, self.stars.total)
    return self
end

function Content:collected(count)
    self.interface:setStars(count, self.stars.total)
    if count == self.stars.total then
        self:win()
    end
end

-- Every star is picked up: stop the clock, keep the best time and say so.
function Content:win()
    self.won = true
    -- `read` returns nil (and the reason) while the file does not exist yet.
    local text = self.save:read('best.txt')
    local best = tonumber(text)
    if not best or self.time < best then
        best = self.time
        self.save:write('best.txt', tostring(best))
    end
    self.interface:showMessage(('You win!  %.1f s  (best %.1f s)'):format(self.time, best))
end

-- Back to the start: the player, every star and the clock.
function Content:restart()
    self.time, self.won = 0, false
    self.player:respawn()
    self.stars:reset()
    self.interface:setStars(0, self.stars.total)
    self.interface:hideMessage()
end

return Content
```

Run the game and collect all five stars. The message shows your time and the best. Press **R** (or click the message) to play again.

![Star Hop: the counter and the time, the player on the ground, a star ahead](../../../images/manual/first-2d-game/play.png)

!!! note "Where is the save file?"
    In the save folder named after `identity` (`katsa-star-hop`), file `saves/starHop/best.txt`. Delete it to reset the best time.

**Next:** [Sparks](05-sparks.md).
