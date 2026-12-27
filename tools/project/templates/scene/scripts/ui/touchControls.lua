-- The controls of a touch screen. The left half of the screen is a stick that appears where the
-- thumb lands; pushed all the way it runs. The right half turns the camera, and the round button
-- jumps. They press the same input actions as the keys and the gamepad, so the player code does
-- not know about touch.
local TouchControls = { className = 'TouchControls' }
TouchControls.__index = TouchControls

local STICK_RADIUS = 70 -- layout units
local KNOB_SIZE = 56
local RUN_TILT = 0.95 -- pushed this far, the player runs
local TOUCH_TURN = 0.3 -- degrees per layout unit a finger drags

-- A transparent half of the screen that reports the fingers on it.
local function area(ui, name, x)
    return ui:create('Frame', {
        name = name,
        position = { x, 0, 0, 0 },
        size = { 0.5, 0, 1, 0 },
        backgroundTransparency = 1,
    }, ui.content)
end

-- A filled circle of `size` layout units.
local function circle(ui, properties, parent)
    local node = ui:create('Frame', properties, parent)
    ui:create('UICorner', { radius = { 0.5, 0 } }, node)
    return node
end

function TouchControls.new(scene, camera)
    local ui = scene.root:find('World3D/World2D')
    local self = setmetatable({ ui = ui, map = scene.input.map, camera = camera }, TouchControls)
    local moveArea, lookArea = area(ui, 'MoveArea', 0), area(ui, 'LookArea', 0.5)
    self.stick = circle(ui, {
        name = 'Stick',
        size = { 0, STICK_RADIUS * 2, 0, STICK_RADIUS * 2 },
        anchorPoint = { 0.5, 0.5 },
        backgroundColor = { 0.1, 0.15, 0.2 },
        backgroundTransparency = 0.5,
        visible = false,
    }, moveArea)
    self.knob = circle(ui, {
        name = 'Knob',
        size = { 0, KNOB_SIZE, 0, KNOB_SIZE },
        anchorPoint = { 0.5, 0.5 },
        position = { 0.5, 0, 0.5, 0 },
        backgroundColor = { 0.65, 0.85, 1 },
        backgroundTransparency = 0.2,
    }, self.stick)
    local jump = ui:create('Label', {
        name = 'JumpButton',
        text = 'Jump',
        fontSize = 26,
        size = { 0, 130, 0, 130 },
        anchorPoint = { 1, 1 },
        position = { 1, -40, 1, -40 },
        backgroundColor = { 0.1, 0.15, 0.2 },
        backgroundTransparency = 0.4,
    }, ui.content)
    ui:create('UICorner', { radius = { 0.5, 0 } }, jump)

    moveArea.press:connect(function(_, x, y)
        self:startStick(x, y)
    end)
    moveArea.move:connect(function(_, x, y)
        self:moveStick(x, y)
    end)
    lookArea.press:connect(function(_, x, y)
        self.lookX, self.lookY = ui:screenToLayout(x, y)
    end)
    lookArea.move:connect(function(_, x, y)
        self:drag(x, y)
    end)
    jump.press:connect(function()
        self.map:pressAction('jump')
    end)
    for _, signal in ipairs({ 'release', 'cancel' }) do
        moveArea[signal]:connect(function()
            self:stopStick()
        end)
        lookArea[signal]:connect(function()
            self.lookX = nil
        end)
        jump[signal]:connect(function()
            self.map:releaseAction('jump')
        end)
    end
    return self
end

-- The stick appears under the thumb: that point is the middle, where the player stands still.
function TouchControls:startStick(x, y)
    self.stickX, self.stickY = self.ui:screenToLayout(x, y)
    self.stick.position = { 0, self.stickX, 0, self.stickY }
    self.stick.visible = true
    self:moveStick(x, y)
end

-- How far the thumb is from the middle, as a vector of length up to 1 (Y down like the screen).
function TouchControls:moveStick(x, y)
    local lx, ly = self.ui:screenToLayout(x, y)
    local dx, dy = (lx - self.stickX) / STICK_RADIUS, (ly - self.stickY) / STICK_RADIUS
    local length = math.sqrt(dx * dx + dy * dy)
    if length > 1 then
        dx, dy, length = dx / length, dy / length, 1
    end
    self.knob.position = { 0.5, dx * STICK_RADIUS, 0.5, dy * STICK_RADIUS }
    self.map:pressVector('moveLeft', 'moveRight', 'moveForward', 'moveBack', { dx, dy })
    if length >= RUN_TILT then
        self.map:pressAction('sprint')
    else
        self.map:releaseAction('sprint')
    end
end

function TouchControls:stopStick()
    self.stick.visible = false
    self.map:releaseVector('moveLeft', 'moveRight', 'moveForward', 'moveBack')
    self.map:releaseAction('sprint')
end

-- A finger dragged on the right half turns the camera.
function TouchControls:drag(x, y)
    if not self.lookX then
        return
    end
    local lx, ly = self.ui:screenToLayout(x, y)
    self.camera:look((lx - self.lookX) * TOUCH_TURN, (ly - self.lookY) * TOUCH_TURN)
    self.lookX, self.lookY = lx, ly
end

return TouchControls
