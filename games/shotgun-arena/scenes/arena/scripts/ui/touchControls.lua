-- The controls of a touch screen (phones and tablets). The left half of the screen is a stick that
-- appears where the thumb lands; pushed all the way it sprints. The right half turns the view, and
-- round buttons fire, jump and reload. Everything presses the same input actions as the keys and
-- the gamepad, so the game code does not know about touch. Positions are relative to the screen
-- corners, so the layout works on any size and orientation.
local TouchControls = { className = 'TouchControls' }
TouchControls.__index = TouchControls

local STICK_RADIUS = 78 -- layout units
local KNOB_SIZE = 60
local RUN_TILT = 0.95 -- pushed this far, the player sprints
local TOUCH_TURN = 0.32 -- degrees per layout unit a finger drags

local function area(ui, name, x)
    return ui:create('Frame', {
        name = name,
        position = { x, 0, 0, 0 },
        size = { 0.5, 0, 1, 0 },
        backgroundTransparency = 1,
    }, ui.content)
end

local function circle(ui, properties, parent)
    local node = ui:create('Frame', properties, parent)
    ui:create('UICorner', { radiusScale = 0.5 }, node)
    return node
end

-- A round hold button that presses `action` while a finger is on it.
local function button(self, ui, text, action, size, right, bottom, color)
    local node = ui:create('Label', {
        name = text .. 'Button',
        text = text,
        fontSize = size > 100 and 28 or 20,
        textColor = { 1, 1, 1 },
        size = { 0, size, 0, size },
        anchorPoint = { 1, 1 },
        position = { 1, -right, 1, -bottom },
        backgroundColor = color,
        backgroundTransparency = 0.35,
        zIndex = 5,
    }, ui.content)
    ui:create('UICorner', { radiusScale = 0.5 }, node)
    node.press:connect(function()
        self.map:pressAction(action)
    end)
    for _, signal in ipairs({ 'release', 'cancel' }) do
        node[signal]:connect(function()
            self.map:releaseAction(action)
        end)
    end
    return node
end

function TouchControls.new(scene, look)
    local ui = scene.root:find('World3D/World2D')
    local self = setmetatable({ ui = ui, map = scene.input.map, look = look }, TouchControls)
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
    button(self, ui, 'Fire', 'fire', 130, 50, 120, { 0.85, 0.2, 0.15 })
    button(self, ui, 'Jump', 'jump', 96, 200, 50, { 0.15, 0.3, 0.5 })
    button(self, ui, 'R', 'reload', 76, 60, 270, { 0.5, 0.4, 0.1 })
    button(self, ui, 'Aim', 'aim', 76, 200, 170, { 0.3, 0.3, 0.3 })
    button(self, ui, 'Light', 'flashlight', 76, 60, 360, { 0.35, 0.32, 0.12 })
    button(self, ui, 'Menu', 'menu', 56, 20, 470, { 0.25, 0.25, 0.28 })
    button(self, ui, 'Tab', 'scoreboard', 56, 90, 470, { 0.25, 0.25, 0.28 })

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
    for _, signal in ipairs({ 'release', 'cancel' }) do
        moveArea[signal]:connect(function()
            self:stopStick()
        end)
        lookArea[signal]:connect(function()
            self.lookX = nil
        end)
    end
    return self
end

function TouchControls:startStick(x, y)
    self.stickX, self.stickY = self.ui:screenToLayout(x, y)
    self.stick.position = { 0, self.stickX, 0, self.stickY }
    self.stick.visible = true
    self:moveStick(x, y)
end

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

-- A finger dragged on the right half turns the view.
function TouchControls:drag(x, y)
    if not self.lookX then
        return
    end
    local lx, ly = self.ui:screenToLayout(x, y)
    self.look:turn((lx - self.lookX) * TOUCH_TURN, (ly - self.lookY) * TOUCH_TURN)
    self.lookX, self.lookY = lx, ly
end

function TouchControls:release() end

return TouchControls
