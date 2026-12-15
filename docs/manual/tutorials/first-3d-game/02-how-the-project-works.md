# Your first 3D game: how the project works

Before changing anything, look at what `createProject.py` made. The page names every file you will touch.

**You will learn**

- what `conf.lua` does,
- what a scene is and what its three hooks are,
- how the scripts of the starter fit together.

## The folders

```text
coin-run/
  conf.lua                  title, save identity, the first scene
  assets/                   files shared by every scene: models, textures, audio, fonts
  game/scenes/start/        your only scene for now
    conf.lua                the scene's settings: the input actions it reads
    main.lua                the lifecycle: create, update, destroy
    menu-settings.lua       how a menu lists the scene (title, tags)
    scripts/                game.lua, level.lua, player.lua
    assets/ nodes/ systems/ files that belong to this scene only
```

The engine itself is not inside the project. The engine checkout opens it, and when you ship, the packer puts the engine and the project into one file.

## conf.lua of the project

```lua
return {
    title = 'Coin Run',
    identity = 'katsa-coin-run',
    startScene = 'game/scenes/start',
    scenes = 'game/scenes',
}
```

`title` is the window title. `identity` names the save folder; **never change it after you share the game**, or saves are not found. `startScene` is the scene that starts first. The real file has an `app` table too, with a company name, version and icon for the program you ship.

## A scene is a folder

The scene's `main.lua` has only the lifecycle. The engine calls three functions on it:

```lua
local Scene = {}

function Scene.create(scene, context)
    return context:require('scripts.game').create(scene, context)
end

function Scene.update(game, dt)
    game:update(dt)
end

function Scene.destroy(game)
    game:destroy()
end

return Scene
```

- `create(scene, context)` runs once. `scene` is the running scene (its nodes, input, time, saving); `context` loads the scene's own files: `context:require('scripts.game')` is the file `scripts/game.lua`. What `create` returns is handed back to `update` and `destroy`.
- `update(game, dt)` runs every frame; `dt` is the time since the last frame in seconds.
- `destroy(game)` runs when the scene closes.

This is the whole contract. All game code in the tutorial lives in `scripts/`, so `main.lua` never changes.

## Everything is a node

`scene.root` holds the world as a tree of **nodes**. The tree has a `World3D` (the 3D world), and inside it a `World2D` (the screen). You create a node with `world:create(className, properties, parent)`:

```lua
-- example
local box = world:create('Mesh3D', { shape = 'Box', size = { 1, 1, 1 }, position = { 0, 0.5, 0 } })
print(box.name, box.position[2])
```

and read or change its properties like fields. Properties are camelCase, option names are PascalCase strings (`'Box'`, `'Static'`).

## The starter scripts

`scripts/game.lua` builds the world and steps it each frame:

```lua
local Game = {}
Game.__index = Game

function Game.create(scene, context)
    local world = scene.root:find('World3D')
    scene:createPhysics3D({ unitsPerMeter = 1, interpolate = true })
    world.physics = scene.physics3D

    local self = setmetatable({ scene = scene, world = world }, Game)
    context:require('scripts.level').build(world)
    self.player = context:require('scripts.player').create(scene, world)
    return self
end

function Game:update(dt)
    local scene = self.scene
    local dt3D = scene.time:scaled(self.world)
    self.player:update(dt3D)
    scene.physics3D:update(dt3D)
    self.world:updateNodes(dt3D)
    self.player:follow(dt3D)
end

function Game:destroy()
    self.player:destroy()
end

return Game
```

`create` finds the 3D world, switches physics on for it, then asks `level.lua` to build the level and `player.lua` to make the player. `update` runs one frame in a fixed order: read the player's input, step the physics, update the nodes, move the camera. `scene.time:scaled(world)` is the frame time of that world: if you slow a world down, its `dt` shrinks.

The next pages replace `level.lua` and `player.lua`, and add `coins.lua`, `hud.lua` and changes to `game.lua`. You never open `main.lua` again.

**Next:** [Build the level](03-build-the-level.md).
