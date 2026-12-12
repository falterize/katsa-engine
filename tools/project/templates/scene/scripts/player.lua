-- The player: a capsule body that walks with WASD or a stick and jumps with Space, and a camera
-- that follows it from behind.
local Character = require('source.engine.physics.3d.character')

local Player = {}
Player.__index = Player

local HEIGHT, RADIUS = 1.8, 0.4
local CAMERA_OFFSET = { 0, 5, -9 } -- behind and above the player (the player faces +Z)

function Player.create(scene, world)
    local body = world:create('Body3D', {
        name = 'Player',
        position = { 0, 2, 0 },
        friction = 0.2,
    })
    body:addCollider({
        name = 'PlayerCollider',
        shape = 'Capsule',
        radius = RADIUS,
        height = HEIGHT - 2 * RADIUS,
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
        speed = 6,
        jumpSpeed = 8,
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
        self.body.physics:teleport({ 0, 2, 0 })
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

function Player:destroy() end

return Player
