-- What the player wants this frame, from every device at once. Keys, gamepad buttons and sticks
-- are input actions (the scene's conf.lua); the touch controls press the same actions. The mouse
-- turns the camera while the cursor is captured: click the world to capture it, Esc frees it.
-- The player reads `move` (x to the right, y forward, length up to 1), `jump` and `sprint`.
local PlayerControls = { className = 'PlayerControls' }
PlayerControls.__index = PlayerControls

local MOUSE_TURN = 0.15 -- degrees per pixel the mouse moves
local STICK_TURN = 150 -- degrees per second with the right stick pushed all the way
local ZOOM_STEP = 1 -- meters per wheel notch or d-pad press

function PlayerControls.new(scene, camera)
    local system = katsa.system.getOS()
    return setmetatable({
        scene = scene,
        map = scene.input.map,
        camera = camera,
        touch = system == 'Android' or system == 'iOS',
        move = { 0, 0 },
        jump = false,
        sprint = false,
    }, PlayerControls)
end

-- False while an editor or menu panel takes the input (the developer tools ask for it).
function PlayerControls:playing()
    return not self.scene:consume('capturesInput')
end

function PlayerControls:update(dt)
    local map = self.map
    local playing = self:playing()
    if not playing or map:justPressed('freeCursor') then
        self:captureCursor(false)
    end
    if not playing then
        self.move[1], self.move[2], self.jump, self.sprint = 0, 0, false, false
        return
    end
    local move = map:getWorldVector('moveLeft', 'moveRight', 'moveForward', 'moveBack')
    self.move[1], self.move[2] = move[1], move[2]
    self.jump = map:justPressed('jump')
    self.sprint = map:isDown('sprint')
    -- The right stick: Y down like the screen, so pushing it down looks down.
    local look = map:getVector('lookLeft', 'lookRight', 'lookUp', 'lookDown')
    self.camera:look(look[1] * STICK_TURN * dt, look[2] * STICK_TURN * dt)
    if map:justPressed('zoomIn') then
        self.camera:zoom(-ZOOM_STEP)
    elseif map:justPressed('zoomOut') then
        self.camera:zoom(ZOOM_STEP)
    end
end

-- A click on the world (not on a widget) captures the cursor on a computer.
function PlayerControls:pointerpressed(id, x, y)
    if
        id == 'mouse'
        and not self.touch
        and self:playing()
        and not self.scene.root:find('World3D/World2D'):hit(x, y)
    then
        self:captureCursor(true)
    end
end

-- While the cursor is captured, the mouse turns the camera.
function PlayerControls:pointermoved(id, dx, dy)
    if id == 'mouse' and katsa.mouse.getRelativeMode() then
        self.camera:look(dx * MOUSE_TURN, dy * MOUSE_TURN)
    end
end

-- A captured cursor is hidden and only its movement arrives (relative mouse mode).
function PlayerControls:captureCursor(captured)
    if katsa.mouse.getRelativeMode() ~= captured then
        katsa.mouse.setRelativeMode(captured)
    end
end

return PlayerControls
