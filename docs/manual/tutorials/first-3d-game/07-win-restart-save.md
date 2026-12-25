# Win, restart, save

A run ends when the last coin is picked up. The game stops the clock, keeps the best time in a file, and starts again on a key or a click.

**You will learn**

- how to add an input action,
- how to add a system of your own,
- how to save and read a value,
- how a label becomes a button.

## A restart action

Add `restart` to the scene's `conf.lua`: R on the keyboard, Y on a gamepad.

```lua title="scenes/start/conf.lua"
-- The scene's settings. `input` lists the actions the scene reads and what triggers each one: keys,
-- mouse buttons, the wheel and gamepads (docs/manual/input/01-actions.md). The touch controls press
-- the same actions, so the player code reads one thing for every device.
return {
    input = {
        moveLeft = { 'key:a', 'key:left', 'axis:leftx.left' },
        moveRight = { 'key:d', 'key:right', 'axis:leftx.right' },
        moveForward = { 'key:w', 'key:up', 'axis:lefty.up' },
        moveBack = { 'key:s', 'key:down', 'axis:lefty.down' },
        lookLeft = { 'axis:rightx.left' },
        lookRight = { 'axis:rightx.right' },
        lookUp = { 'axis:righty.up' },
        lookDown = { 'axis:righty.down' },
        jump = { 'key:space', 'pad:a' },
        sprint = { 'key:lshift', 'key:rshift', 'pad:leftstick' },
        zoomIn = { 'wheel:up', 'pad:dpup' },
        zoomOut = { 'wheel:down', 'pad:dpdown' },
        freeCursor = { 'key:escape' },
        restart = { 'key:r', 'pad:y' },
    },
}
```

## The clock is a system

Every file in `systems/` is a system: the scene finds it by itself. Create `systems/run.lua`; it counts the time while the run lasts, shows it, and starts again when `restart` is pressed:

```lua title="scenes/start/systems/run.lua"
-- The run: counts the time until every coin is picked up and starts again on R (or Y on a gamepad).
-- Every file in systems/ is a system; this one runs after the simulation (main.lua orders them).
local Run = {}
Run.__index = Run

function Run.create(state)
    return setmetatable({ state = state }, Run)
end

function Run:update3D(dt)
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

A system's `create(state)` receives the scene state that `content.lua` returned. Give it an order in `main.lua`, after the simulation, so it counts the time of a frame whose pickups are already known:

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

Without an entry in `SYSTEMS` a system still runs, after the listed ones, ordered by name.

## The time and the message on the screen

Replace `interface.lua` once more. It adds the time in the top right corner and the message for the end of a run. The message is a button too: every widget has the signal `press`, so a click or a tap on it starts the next run, which is how a phone restarts without a keyboard.

```lua title="scenes/start/scripts/ui/interface.lua"
-- The screen: the coin counter and the time, the message at the end of a run, a line that lists the
-- controls, and on a phone or tablet the touch controls.
local Interface = { className = 'Interface' }
Interface.__index = Interface

local CONTROLS = 'WASD / left stick: move    Mouse / right stick: look    Space / A: jump    '
    .. 'Shift / L3: run    Wheel / d-pad: zoom    Esc: free the mouse'

-- A line of text with no background. `position` and `size` are UDim2: { scaleX, offsetX, scaleY,
-- offsetY } of the screen, offsets in layout units.
local function label(ui, properties)
    properties.backgroundTransparency = 1
    properties.textColor = properties.textColor or { 1, 1, 1 }
    return ui:create('Label', properties, ui.content)
end

function Interface.new(state)
    local ui = state.world2D
    local self = setmetatable({ state = state }, Interface)
    if state.controls.touch then
        self.touch = TouchControls.new(state.scene, state.camera)
    else
        self.help = label(ui, {
            name = 'Controls',
            position = { 0, 16, 1, -40 },
            size = { 1, -32, 0, 28 },
            text = CONTROLS,
            fontSize = 16,
        })
    end
    self.coins = label(ui, {
        name = 'Coins',
        position = { 0, 24, 0, 16 },
        size = { 0, 260, 0, 44 },
        align = 'Left',
        fontSize = 30,
        textColor = { 1, 0.9, 0.3 },
    })
    self.time = label(ui, {
        name = 'Time',
        position = { 1, -224, 0, 16 },
        size = { 0, 200, 0, 44 },
        align = 'Right',
        fontSize = 30,
    })
    -- The message is a button too: a click or a tap on it starts the next run.
    self.message = label(ui, {
        name = 'Message',
        position = { 0.5, -320, 0.2, 0 },
        size = { 0, 640, 0, 120 },
        fontSize = 36,
        visible = false,
    })
    self.message.press:connect(function()
        state:restart()
    end)
    return self
end

function Interface:setCoins(count, total)
    self.coins.text = ('Coins: %d / %d'):format(count, total)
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

## Win and restart

The content decides when a run is won and what a restart puts back. The new parts are `save`, `time`, `won`, and the functions `win` and `restart`:

```lua title="scenes/start/scripts/content.lua"
-- What the scene is made of: physics, the level, the player, its camera and controls, the coins and
-- the screen. `create` returns the scene state that main.lua hands to the systems; it also decides
-- when a run is won and starts the next one.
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
        -- A scope is a named folder in the game's save directory.
        save = scene.data:scope('coinRun'),
        time = 0,
        won = false,
    }, Content)
    Level.build(world)
    self.player = Player.new(world, self.physics)
    self.camera = PlayerCamera.new(world, self.physics, self.player.body)
    self.controls = PlayerControls.new(scene, self.camera)
    self.interface = Interface.new(self)
    self.coins = Coins.new(world, self.player, function(count)
        self:collected(count)
    end)
    self.interface:setCoins(0, self.coins.total)
    return self
end

function Content:collected(count)
    self.interface:setCoins(count, self.coins.total)
    if count == self.coins.total then
        self:win()
    end
end

-- Every coin is picked up: stop the clock, keep the best time and say so.
function Content:win()
    self.won = true
    -- `read` returns nil (and the reason) while the file does not exist yet.
    local text = self.save:read('best.txt')
    local best = tonumber(text)
    if not best or self.time < best then
        best = self.time
        self.save:write('best.txt', tostring(best))
    end
    self.controls:captureCursor(false)
    self.interface:showMessage(('You win!  %.1f s  (best %.1f s)'):format(self.time, best))
end

-- Back to the start: the player, every coin and the clock.
function Content:restart()
    self.time, self.won = 0, false
    self.player:respawn()
    self.coins:reset()
    self.interface:setCoins(0, self.coins.total)
    self.interface:hideMessage()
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

- `scene.data:scope('coinRun')` is a folder in the game's save directory (under the project's `identity`). `read` returns the text of a file, or nil while it does not exist; `write` creates or replaces it.
- `win` frees the mouse cursor so the message can be clicked.
- `restart` uses `Player:respawn` (back to the start, standing still) and `Coins:reset` from page 5.

Run the game and collect all five coins. The message shows your time and the best one; close the game, run it again, and the best time is still there.

**Next:** [Polish](08-polish.md).
