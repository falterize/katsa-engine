-- The starter scene of createProject.py (tools/project/templates/scene), run frame by frame: the
-- player lands and stands on the ground, walks where the camera looks, jumps once (not again in
-- the air), runs faster than it walks and falls back to the start; the camera keeps the player in
-- the middle of the view and stays in front of walls; the touch stick and the Jump button press
-- the same actions as the keys.
local Loader = require('source.engine.scenes.package.loader')
local Host = require('source.engine.scenes.runtime.host')

local Module = {}

local FOLDER = 'tools/project/templates/scene'
local STEP = 1 / 60

local function frames(scene, count)
    -- The scene manager advances the input map once a frame (justPressed); here the test does.
    for _ = 1, count do
        scene.input.map:update()
        scene:update(STEP, STEP)
    end
end

local function distance2D(a, b)
    return math.sqrt((a[1] - b[1]) ^ 2 + (a[3] - b[3]) ^ 2)
end

-- Holds an action for `count` frames and returns how far the player went (x, z).
local function hold(scene, action, count)
    local state, map = scene.state, scene.input.map
    local at = state.player.body.position
    local from = { at[1], at[2], at[3] }
    map:pressAction(action)
    frames(scene, count)
    map:releaseAction(action)
    local to = state.player.body.position
    return to[1] - from[1], to[3] - from[3]
end

function Module.run(self)
    local package = Loader.open(FOLDER)
    local scene = Host.new(self.manager, package, { modules = {} })
    scene:load()
    local ok, problem = pcall(Module.play, self, scene)
    scene:release()
    self:check(ok, 'The starter scene runs: ' .. tostring(problem))
end

function Module.play(self, scene)
    local state = scene.state
    local player, camera, map = state.player, state.camera, scene.input.map
    frames(scene, 90)
    local p = player.body.position
    self:check(
        player.grounded and math.abs(p[2] - 0.9) < 0.15,
        ('The player lands and stands on the ground (y %.2f)'):format(p[2])
    )

    -- The camera looks along +Z at first: forward goes +Z, right goes to the screen's right.
    local dx, dz = hold(scene, 'moveForward', 30)
    self:check(
        dz > 1.5 and math.abs(dx) < 0.3,
        ('Forward walks away from the camera (%.2f)'):format(dz)
    )
    -- Measured along the camera's right vector, so the window size does not matter.
    local right = camera.camera:getWorldCFrame():rightVector()
    local before = player.body:getWorldPosition()
    hold(scene, 'moveRight', 30)
    local after = player.body:getWorldPosition()
    local across = (after[1] - before[1]) * right[1] + (after[3] - before[3]) * right[3]
    self:check(
        across > 1.5,
        ('Right walks to the right of the screen (%.2f along the camera right)'):format(across)
    )
    -- Turned a quarter to the left (toward open ground), forward follows the camera.
    camera:look(-90, 0)
    frames(scene, 2)
    dx, dz = hold(scene, 'moveForward', 30)
    local look = camera.camera:getLookRotation()
    self:check(
        math.abs(look[2] + 90) < 5 and look[1] < -5,
        ('The camera looks where its yaw says, and down at the player (%.0f, %.0f)'):format(
            look[2],
            look[1]
        )
    )
    self:check(
        dx < -1.5 and math.abs(dz) < 0.5,
        ('Forward follows the camera yaw (%.2f, %.2f)'):format(dx, dz)
    )
    camera:look(90, 0)
    frames(scene, 30)

    local x, y = camera.camera:project(player.body:getRenderWorldPosition())
    local width, height = scene.camera.width or 1280, scene.camera.height or 720
    self:check(
        math.abs(x - width / 2) < width * 0.1 and math.abs(y - height / 2) < height * 0.25,
        ('The camera keeps the player near the middle (%d, %d)'):format(x, y)
    )
    self:check(player.look.rotation[2] ~= 0, 'The look turns toward where the player walked')

    -- Walking and running for the same time: running goes farther.
    local walkX, walkZ = hold(scene, 'moveBack', 40)
    frames(scene, 20)
    map:pressAction('sprint')
    local runX, runZ = hold(scene, 'moveBack', 40)
    map:releaseAction('sprint')
    self:check(
        math.sqrt(runX ^ 2 + runZ ^ 2) > math.sqrt(walkX ^ 2 + walkZ ^ 2) * 1.3,
        'Running covers more ground than walking'
    )
    frames(scene, 30)

    -- A jump rises; a second press in the air does not jump again.
    map:triggerAction('jump')
    frames(scene, 6)
    local rising = player.body.physics:getVelocity({})[2]
    map:triggerAction('jump')
    frames(scene, 6)
    local later = player.body.physics:getVelocity({})[2]
    self:check(
        rising > 4 and later < rising and not player.grounded,
        ('One jump, and none in the air (%.2f then %.2f m/s)'):format(rising, later)
    )
    frames(scene, 90)
    self:check(player.grounded, 'The player lands again')

    -- A wall between the player and the camera pulls the camera in front of it.
    local at = player.body.position
    local start = { at[1], at[2], at[3] }
    local wall = state.world:create('Body3D', {
        name = 'TestWall',
        bodyType = 'Static',
        position = { start[1], start[2] + 1, start[3] - 3 },
    })
    state.world:create('Collider3D', { shape = 'Box', size = { 8, 6, 0.5 } }, wall)
    frames(scene, 10)
    local eye = camera.camera.position
    self:check(
        eye[3] > start[3] - 3,
        ('The camera stays in front of a wall (z %.2f)'):format(eye[3])
    )
    wall:destroy()
    frames(scene, 2)

    -- Falling off the world puts the player back at the start.
    player.body.physics:teleport({ 40, -25, 40 })
    frames(scene, 2)
    self:check(
        distance2D(player.body.position, { 0, 0, 0 }) < 1,
        'Below the fall limit the player returns to the start'
    )
    frames(scene, 60)

    -- A click on the world captures the mouse, which then turns the camera; Esc frees it.
    local controls = state.controls
    controls:pointerpressed('mouse', 640, 300)
    local captured = katsa.mouse.getRelativeMode()
    local yawBefore = camera.yaw
    controls:pointermoved('mouse', 100, 0)
    local turned = camera.yaw ~= yawBefore
    map:triggerAction('freeCursor')
    frames(scene, 1)
    self:check(
        captured and turned and not katsa.mouse.getRelativeMode(),
        'A click captures the mouse, the mouse turns the camera and Esc frees it'
    )

    -- The touch controls press the move and jump actions.
    scene.package:require('scripts.ui.touchControls').new(scene, camera)
    local ui = state.world2D
    local function screen(lx, ly)
        return lx * ui.scale + ui.offsetX, ly * ui.scale + ui.offsetY
    end
    local sx, sy = screen(ui.width * 0.15, ui.height * 0.6)
    scene.input:press(1, sx, sy)
    scene.input:move(1, sx, sy - 70 * ui.scale, 0, -70 * ui.scale)
    local forward = map:getStrength('moveForward')
    local running = map:isDown('sprint')
    scene.input:release(1, sx, sy - 70 * ui.scale)
    self:check(
        forward > 0.9 and running and map:getStrength('moveForward') == 0,
        'The touch stick walks forward, runs when pushed all the way and stops on release'
    )
    local yaw = camera.yaw
    sx, sy = screen(ui.width * 0.7, ui.height * 0.3)
    scene.input:press(2, sx, sy)
    scene.input:move(2, sx + 50 * ui.scale, sy, 50 * ui.scale, 0)
    scene.input:release(2, sx + 50 * ui.scale, sy)
    self:check(camera.yaw ~= yaw, 'A drag on the right half turns the camera')
    sx, sy = screen(ui.width - 105, ui.height - 105)
    scene.input:press(3, sx, sy)
    local jumping = map:isDown('jump')
    scene.input:release(3, sx, sy)
    self:check(jumping and not map:isDown('jump'), 'The Jump button holds the jump action')

    -- A screen-wide layer a project adds (the examples' pause menu layer) covers the screen at
    -- any window size; the engine itself ships no such layer.
    local layer = ui:create('CanvasGroup', { size = { 1, 0, 1, 0 }, zIndex = 50 })
    frames(scene, 1)
    scene:draw()
    self:check(
        math.abs(layer._width - ui.width) < 1 and math.abs(layer._height - ui.height) < 1,
        ('A screen-wide layer covers the whole screen (%d x %d of %d x %d)'):format(
            layer._width,
            layer._height,
            ui.width,
            ui.height
        )
    )
    self:check(
        not pcall(require, 'source.engine.scenes.runtime.overlays'),
        'The engine ships no overlay layer: projects build their own'
    )
end

return Module
