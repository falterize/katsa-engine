# Your first 3D game: the player

The starter already has a walking capsule. In this page you read how it works, then tune it and add a way to put it back at the start.

**You will learn**

- how input *actions* replace key checks,
- how a character moves through physics,
- how a camera follows a node.

## Input actions

The game never asks "is W down?". It asks for an *action*. The actions are listed in the scene's `conf.lua`, each with the keys, buttons and stick directions that trigger it:

```lua
return {
    input = {
        moveLeft = { 'key:a', 'key:left', 'axis:leftx.left' },
        moveRight = { 'key:d', 'key:right', 'axis:leftx.right' },
        moveForward = { 'key:w', 'key:up', 'axis:lefty.up' },
        moveBack = { 'key:s', 'key:down', 'axis:lefty.down' },
        jump = { 'key:space', 'pad:a' },
    },
}
```

This is why the same game works with a keyboard and a gamepad. To let the player use a different key, add a name to the list. The code reads actions from `scene.input.map`:

```lua
-- fragment
local map = self.scene.input.map
local move = map:getWorldVector('moveLeft', 'moveRight', 'moveForward', 'moveBack')
if map:justPressed('jump') then
    self.character:jump()
end
```

`getWorldVector` combines four actions into a pair of numbers from -1 to 1. `justPressed` is true for the single frame in which the action went down.

## The character

`player.lua` makes a `Body3D` named `Player` with a capsule collider and a capsule mesh, then wraps the body in a *character controller*. The controller does the moving: it accelerates, stops at slopes, knows when the player stands on the ground, and jumps. Your code only tells it where to go:

- `character:setMove(x, z)` sets the wanted direction,
- `character:jump()` jumps when the player stands on the ground.

The controller pushes the body once per **physics step**, not once per frame. A physics step has a fixed length, so that the game plays the same on a fast and on a slow computer. The line `scene.physics3D.beforeStep = ...` hooks it in.

## The camera

`Camera3D` is the eye of a world; the world draws through its `currentCamera`. `Player:follow()` places the camera at a fixed offset from the player every frame. The camera has no controller, so the follow is an ordinary assignment: simple, and the movement is exact.

## Replace player.lua

This version raises the speed and the jump a little, remembers the start position in `SPAWN` and adds `respawn()`, which the next pages use after a win.

```lua title="game/scenes/start/scripts/player.lua"
-- The player: a capsule body that walks with WASD or a stick and jumps with Space, and a camera
-- that follows it from behind.
local Character = require('source.engine.physics.3d.character')

local Player = {}
Player.__index = Player

local HEIGHT, RADIUS = 1.8, 0.4
local SPAWN = { 0, 2, 0 } -- where the player starts and returns to after a fall
local CAMERA_OFFSET = { 0, 5, -9 } -- behind and above the player (the player faces +Z)

function Player.create(scene, world)
    local body = world:create('Body3D', {
        name = 'Player',
        position = SPAWN,
        friction = 0.2,
    })
    body:addCollider({
        name = 'PlayerCollider',
        shape = 'Capsule',
        size = { RADIUS * 2, HEIGHT, RADIUS * 2 },
    })
    world:create('Mesh3D', {
        name = 'PlayerMesh',
        shape = 'Capsule',
        size = { RADIUS * 2, HEIGHT, RADIUS * 2 },
        color = { 0.95, 0.35, 0.3 },
        castShadow = true,
    }, body)

    local camera = world:create('Camera3D', { name = 'Camera' })
    world.currentCamera = camera

    local self = setmetatable({ scene = scene, body = body, camera = camera }, Player)
    body:update(0)
    self.character = Character.new(body.physics, nil, {
        radius = RADIUS,
        height = HEIGHT,
        speed = 7,
        jumpSpeed = 9,
        acceleration = 200,
        airAcceleration = 80,
        groundTolerance = 0.3,
    })
    -- The character pushes the body once per fixed physics step, not once per frame.
    scene.physics3D.beforeStep = function()
        self.character:step()
    end
    self:follow(0)
    return self
end

-- Reads the input actions and hands the move to the character before the physics step.
function Player:update()
    local map = self.scene.input.map
    local move = map:getWorldVector('moveLeft', 'moveRight', 'moveForward', 'moveBack')
    self.character:setMove(move[1], move[2])
    if map:justPressed('jump') then
        self.character:jump()
    end
    if self.body.position[2] < -20 then
        self.body.physics:teleport(SPAWN)
        self.body.physics:setVelocity({ 0, 0, 0 })
    end
end

function Player:follow()
    local p = self.body.position
    self.camera.position = {
        p[1] + CAMERA_OFFSET[1],
        p[2] + CAMERA_OFFSET[2],
        p[3] + CAMERA_OFFSET[3],
    }
    self.camera.rotation = { -25, 0, 0 }
end

-- Puts the player back at the start, standing still.
function Player:respawn()
    self.body.physics:teleport(SPAWN)
    self.body.physics:setVelocity({ 0, 0, 0 })
end

function Player:destroy() end

return Player
```

Run the game. The capsule is a bit faster and jumps higher. Walk off the ground and you reappear at the start after you fall below -20 meters.

!!! note
    The `Player` name matters: the coins on the next page look for it. A node's `name` does not have to be unique, but the code that finds it by name wants one.

**Next:** [Coins](05-coins.md).
