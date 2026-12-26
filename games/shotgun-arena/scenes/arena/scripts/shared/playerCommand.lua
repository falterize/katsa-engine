-- What a player wants during one frame, as plain numbers. Devices (or the network, or a bot) write
-- a command; the body, the weapon and the camera only read it. Nothing downstream knows whether
-- the keys came from a keyboard, a gamepad or a remote machine, which is what lets a server run
-- exactly the same simulation from the commands it receives.
local PlayerCommand = { className = 'PlayerCommand' }
PlayerCommand.__index = PlayerCommand

function PlayerCommand.new()
    return setmetatable({
        moveX = 0, -- strafe: -1 left .. 1 right
        moveZ = 0, -- forward: -1 back .. 1 forward
        yaw = 0, -- degrees, 0 looks along +Z
        pitch = 0, -- degrees, positive looks up
        jump = false, -- true for the frame in which jump was pressed
        sprint = false,
        fire = false, -- held
        firePressed = false, -- true for the frame in which fire went down
        reload = false, -- true for the frame in which reload was pressed
        aim = false, -- held: aim down the sights
        flashlight = false, -- true for the frame in which the torch was toggled
    }, PlayerCommand)
end

function PlayerCommand:clearButtons()
    self.moveX, self.moveZ = 0, 0
    self.jump, self.sprint, self.fire, self.firePressed, self.reload = false, false, false, false, false
    self.aim, self.flashlight = false, false
end

return PlayerCommand
