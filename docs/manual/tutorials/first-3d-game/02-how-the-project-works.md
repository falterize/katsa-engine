# How the project works

Before changing anything, look at what `createProject.py` made. The page names every file you will touch.

**You will learn**

- what `conf.lua` does,
- what a scene is: its lifecycle, its content and its systems,
- how the scripts of the starter fit together.

## The folders

```text
coin-run/
  conf.lua                      title, save identity, the first scene
  assets/                       files every scene shares (shared://...)
  scenes/start/                 your only scene for now
    conf.lua                    the scene's settings: the input actions it reads
    main.lua                    the lifecycle: create, update, destroy
    scripts/content.lua         what the scene is made of
    scripts/level.lua           the platforms, the sun and the sky
    scripts/player/             the player, its camera and its controls
    scripts/ui/                 the screen and the touch controls
    systems/simulation.lua      what runs every frame, in order
```

The engine itself is not inside the project. The engine checkout opens it, and when you ship, the packer puts the engine and the project into one file.

## conf.lua of the project

```lua
return {
    title = 'Coin Run',
    identity = 'katsa-coin-run',
    startScene = 'scenes/start',
}
```

`title` is the window title. `identity` names the save folder; **never change it after you share the game**, or saves are not found. `startScene` is the scene that starts first. The real file has an `app` table too, with a company name, version and icon for the program you ship.

## A scene is a folder

The scene's `main.lua` has only the lifecycle. The engine calls three functions on it:

```lua
local Scene = {}

local SYSTEMS = {
    simulation = { order = 10 },
}

function Scene.create(scene, context)
    local state = require('scene.scripts.content').create(scene)
    scene.systems:discover(context, state, SYSTEMS)
    return state
end

function Scene.update(state, dt)
    local scene = state.scene
    scene.systems:update(dt)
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

- `create(scene, context)` runs once. `scene` is the running scene: its node tree (`scene.root`), input, time and services. It returns the **state**, the table that holds everything of this scene.
- `update(state, dt)` runs every frame with the seconds since the last one.
- `destroy(state)` runs when the scene closes.

`require('scene.scripts.content')` loads `scripts/content.lua` of *this* scene: the prefix `scene.` always means the folder of the running scene.

## The content

`scripts/content.lua` builds the scene and returns its state: the worlds, the physics, and one object for each part.

```lua
-- fragment
Level.build(world)
self.player = Player.new(world, self.physics)
self.camera = PlayerCamera.new(world, self.physics, self.player.body)
self.controls = PlayerControls.new(scene, self.camera)
self.interface = Interface.new(self)
```

`Level`, `Player` and the others are not required anywhere: each script of the scene declares a class name in its first lines (`local Player = { className = 'Player' }`), and the scene's scripts reach it by that name. A class loads the first time it is used.

## The systems

Every file in `systems/` is a **system**: a table with an `update3D` (and optionally `update2D`, `update`, `release`) that the scene calls every frame. `scene.systems:discover` finds them; `SYSTEMS` in `main.lua` gives their order. The starter has one:

```lua
-- fragment
function Simulation:update3D(dt)
    local state = self.state
    state.controls:update(dt)                                  -- read the devices
    state.player:update(dt, state.controls, state.camera.yaw)  -- what the player wants
    state.physics:update(dt)                                   -- fixed physics steps
    state.world:updateNodes(dt)                                -- scripts, animations, particles
    state.camera:update(dt)                                    -- follow the player
end
```

The order is the frame: read input, step physics, then place the camera where the player ended up. `update3D` gets the time of the 3D world and runs only while the window has focus; the world's `TimeScale` can slow it down or pause it.

## The scene's conf.lua

The scene's `conf.lua` lists the **input actions**: names the code reads, and the keys, buttons and sticks that press them.

```lua
-- fragment
input = {
    moveForward = { 'key:w', 'key:up', 'axis:lefty.up' },
    jump = { 'key:space', 'pad:a' },
    sprint = { 'key:lshift', 'key:rshift', 'pad:leftstick' },
}
```

The code never asks for the Space key, only for `jump`. To add a key, add it to the list. The touch controls press the same actions. [Input actions](../../input/01-actions.md) has every source.

**Next:** [Build the level](03-build-the-level.md).
