-- The start-of-round help window. It lists the controls for the device in use and closes on any
-- key, click, tap or gamepad button; until then the game takes no input. H opens it again.
local Tutorial = { className = 'Tutorial' }
Tutorial.__index = Tutorial

local KEYBOARD = {
    { 'W A S D', 'MOVE' },
    { 'MOUSE', 'LOOK' },
    { 'LEFT CLICK', 'FIRE' },
    { 'RIGHT CLICK', 'AIM (HOLD)' },
    { 'F', 'FLASHLIGHT' },
    { 'R', 'RELOAD' },
    { 'SHIFT', 'SPRINT' },
    { 'SPACE', 'JUMP' },
    { 'T', 'RESET TARGETS' },
    { 'F5', 'PSX / MODERN LOOK' },
    { 'TAB', 'SCOREBOARD (HOLD)' },
    { 'ESC / M', 'MENU (ROOMS, SETTINGS)' },
}
local GAMEPAD = {
    { 'LEFT STICK', 'MOVE' },
    { 'RIGHT STICK', 'LOOK' },
    { 'RT', 'FIRE' },
    { 'LT', 'AIM (HOLD)' },
    { 'D-PAD UP', 'FLASHLIGHT' },
    { 'X', 'RELOAD' },
    { 'A', 'JUMP' },
    { 'L3', 'SPRINT' },
    { 'BACK', 'SCOREBOARD' },
    { 'START', 'MENU' },
}
local TOUCH = {
    { 'LEFT THUMB', 'MOVE (PUSH FAR TO SPRINT)' },
    { 'RIGHT THUMB', 'LOOK' },
    { 'FIRE / AIM / JUMP', 'BUTTONS ON THE RIGHT' },
    { 'R / LIGHT', 'RELOAD / FLASHLIGHT' },
    { 'MENU / TAB', 'BUTTONS AT THE BOTTOM RIGHT' },
}

function Tutorial.new(state)
    local ui = state.world2D
    local style = UiStyle
    local self = setmetatable({ state = state, ui = ui, open = false }, Tutorial)
    self.root = ui:create('Frame', {
        name = 'Tutorial',
        size = { 1, 0, 1, 0 },
        backgroundColor = { 0, 0, 0 },
        backgroundTransparency = 0.45,
        zIndex = 100,
        visible = false,
    }, ui.content)
    local touch = state.controls.touch
    local lists = touch and { { 'TOUCH', TOUCH } } or { { 'KEYBOARD + MOUSE', KEYBOARD }, { 'GAMEPAD', GAMEPAD } }
    local rows = 0
    for _, list in ipairs(lists) do
        rows = math.max(rows, #list[2])
    end
    local width = touch and 520 or 780
    local height = 150 + rows * 30
    local panel = style.panel(ui, {
        name = 'Panel',
        anchorPoint = { 0.5, 0.5 },
        position = { 0.5, 0, 0.5, 0 },
        size = { 0, width, 0, height },
        backgroundTransparency = 0.08,
        interactable = false,
    }, self.root)
    style.text(ui, {
        position = { 0, 0, 0, 14 },
        size = { 1, 0, 0, 44 },
        text = 'SHOTGUN ARENA',
        fontSize = 38,
        textColor = style.colors.accent,
    }, panel)
    style.text(ui, {
        position = { 0, 0, 0, 56 },
        size = { 1, 0, 0, 24 },
        text = 'SHOOT EVERYTHING. KEEP MOVING.',
        fontSize = 17,
        textColor = style.colors.dim,
    }, panel)
    local columnWidth = (width - 40) / #lists
    for c, list in ipairs(lists) do
        local x = 20 + (c - 1) * columnWidth
        style.text(ui, {
            position = { 0, x, 0, 92 },
            size = { 0, columnWidth - 10, 0, 24 },
            text = list[1],
            fontSize = 18,
            textColor = style.colors.accent,
            align = 'Left',
        }, panel)
        for i, row in ipairs(list[2]) do
            local y = 92 + i * 28
            style.text(ui, {
                position = { 0, x, 0, y },
                size = { 0, columnWidth * 0.42, 0, 24 },
                text = row[1],
                fontSize = 16,
                align = 'Left',
            }, panel)
            style.text(ui, {
                position = { 0, x + columnWidth * 0.42, 0, y },
                size = { 0, columnWidth * 0.55, 0, 24 },
                text = row[2],
                fontSize = 16,
                textColor = style.colors.dim,
                align = 'Left',
            }, panel)
        end
    end
    self.prompt = style.text(ui, {
        anchorPoint = { 0, 1 },
        position = { 0, 0, 1, -14 },
        size = { 1, 0, 0, 26 },
        text = touch and 'TAP TO START' or 'PRESS ANY KEY TO START',
        fontSize = 20,
        textColor = style.colors.text,
    }, panel)
    self.clock = 0
    self.autoClose = os.getenv('SHOTGUN_TUTORIAL') == '1' and os.getenv('SHOTGUN_SCRIPT') ~= nil -- dev screenshots
    self:show(self.autoClose)
    return self
end

function Tutorial:show(open)
    self.open = open
    self.root.visible = open
    self.state.controls.blocked = open
    self.opened = 0
    if open then
        self.state.controls:captureCursor(false)
    elseif not self.state.controls.touch then
        self.state.controls:captureCursor(true)
    end
end

function Tutorial:update(dt)
    local map = self.state.scene.input.map
    if self.open then
        self.clock = self.clock + dt
        self.opened = self.opened + dt
        self.prompt.textTransparency = 0.5 + 0.5 * math.sin(self.clock * 5)
        -- A short grace period keeps the key that opened the window from closing it again.
        if self.autoClose and self.opened > 1.2 then
            self:show(false)
            return
        end
        if self.opened > 0.25 then
            for _, action in ipairs({ 'confirm', 'jump', 'fire', 'reload', 'freeCursor' }) do
                if map:justPressed(action) then
                    self:show(false)
                    return
                end
            end
        end
    elseif map:justPressed('toggleHelp') then
        self:show(true)
    end
end

-- A click or a tap anywhere closes it.
function Tutorial:pointerpressed()
    if self.open and self.opened > 0.25 then
        self:show(false)
        return true
    end
    return false
end

function Tutorial:release()
    self.root:destroy()
end

return Tutorial
