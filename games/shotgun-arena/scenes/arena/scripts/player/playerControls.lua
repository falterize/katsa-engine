-- Devices to commands. Reads the scene's input actions every frame and writes a PlayerCommand;
-- the mouse turns the view while the cursor is captured (click the world to capture it, Esc frees
-- it). Nothing here moves anything.
local PlayerControls = { className = 'PlayerControls' }
PlayerControls.__index = PlayerControls

function PlayerControls.new(scene, look)
    local system = katsa.system.getOS()
    local touch = system == 'Android' or system == 'iOS' or os.getenv('SHOTGUN_TOUCH') == '1'
    return setmetatable({
        touch = touch,
        scene = scene,
        map = scene.input.map,
        look = look,
        command = PlayerCommand.new(),
        captured = touch, -- touch screens have no cursor to capture: buttons always work
        scripted = nil, -- a function(command, dt) that replaces the devices (tests, bots)
    }, PlayerControls)
end

-- False while a developer panel takes the input.
function PlayerControls:playing()
    return not self.scene:consume('capturesInput')
end

function PlayerControls:update(dt)
    local map, command = self.map, self.command
    local playing = self:playing()
    if not playing or map:justPressed('freeCursor') then
        self:captureCursor(false)
    end
    -- Alt-tabbing away drops the captured cursor without telling us: believe the real state.
    if self.captured and not self.touch and not self.scripted and not katsa.mouse.getRelativeMode() then
        self.captured = false
    end
    if playing and not self.blocked and not self.touch and not self.captured
        and (map:justPressed('fire') or map:justPressed('aim')) then
        self:captureCursor(true) -- the click that comes back to the window captures the mouse
        self.justCaptured = true
    end
    command:clearButtons()
    if self.scripted then
        self.scripted(command, dt, self.look)
        command.yaw, command.pitch = self.look.yaw, self.look.pitch
        return command
    end
    command.yaw, command.pitch = self.look.yaw, self.look.pitch
    if not playing or self.blocked then
        return command
    end
    local move = map:getWorldVector('moveLeft', 'moveRight', 'moveForward', 'moveBack')
    command.moveX, command.moveZ = move[1], move[2]
    command.jump = map:justPressed('jump')
    command.sprint = map:isDown('sprint')
    -- The cursor must be captured for the mouse to fire: the first click only captures it.
    local ready = self.captured and not self.justCaptured
    command.fire = ready and map:isDown('fire')
    command.firePressed = ready and map:justPressed('fire')
    self.justCaptured = false
    command.reload = map:justPressed('reload')
    command.aim = map:isDown('aim')
    command.flashlight = map:justPressed('flashlight')
    local stick = map:getVector('lookLeft', 'lookRight', 'lookUp', 'lookDown')
    local speed = Config.look.stickSpeed * dt
    self.look:turn(stick[1] * speed, stick[2] * speed)
    command.yaw, command.pitch = self.look.yaw, self.look.pitch
    return command
end

-- A click on the world captures the cursor on a computer.
function PlayerControls:pointerpressed(id, x, y)
    -- Any mouse button captures (the first click after coming back to the window included).
    if id == 'mouse' and not self.touch and self:playing() and not self.blocked then
        self:captureCursor(true)
    end
end

-- While the cursor is captured, the mouse turns the view.
function PlayerControls:pointermoved(id, dx, dy)
    if id == 'mouse' and katsa.mouse.getRelativeMode() then
        local sensitivity = Config.look.mouseSensitivity
        self.look:turn(dx * sensitivity, dy * sensitivity)
    end
end

function PlayerControls:captureCursor(captured)
    self.captured = captured
    if katsa.mouse.getRelativeMode() ~= captured then
        katsa.mouse.setRelativeMode(captured)
    end
end

return PlayerControls
