-- The screen: a crosshair that opens with every shot, a hit marker, the shells left, the score,
-- floating score popups over destroyed targets and a help line. It only reads game state and
-- listens to events; the 3D game never depends on it.
local Hud = { className = 'Hud' }
Hud.__index = Hud

local TICK_LENGTH, TICK_WIDTH = 11, 3
local WHITE = { 1, 1, 1 }

local function frame(ui, props, parent)
    props.backgroundTransparency = props.backgroundTransparency or 0
    return ui:create('Frame', props, parent or ui.content)
end

function Hud.new(state)
    local ui = state.world2D
    local self = setmetatable({
        state = state,
        ui = ui,
        spread = Spring.new(260, 18),
        marker = 0,
        markerKill = false,
        popups = {},
        nextPopup = 1,
        helpVisible = true,
        shells = {},
        score = 0,
        destroyed = 0,
        ammoPunch = Spring.new(300, 16),
    }, Hud)
    self.root = ui:create('Frame', {
        name = 'Hud',
        size = { 1, 0, 1, 0 },
        backgroundTransparency = 1,
        interactable = false,
    }, ui.content)

    -- Crosshair: four ticks around the center and a dot.
    self.ticks = {}
    for i = 1, 4 do
        self.ticks[i] = frame(ui, {
            name = 'Tick' .. i,
            anchorPoint = { 0.5, 0.5 },
            backgroundColor = WHITE,
            interactable = false,
        }, self.root)
    end
    self.dot = frame(ui, {
        name = 'Dot',
        anchorPoint = { 0.5, 0.5 },
        position = { 0.5, 0, 0.5, 0 },
        size = { 0, 3, 0, 3 },
        backgroundColor = WHITE,
        interactable = false,
    }, self.root)

    self.markerLabel = ui:create('Label', {
        name = 'HitMarker',
        anchorPoint = { 0.5, 0.5 },
        position = { 0.5, 0, 0.5, 0 },
        size = { 0, 80, 0, 80 },
        text = 'X',
        fontSize = 40,
        textColor = WHITE,
        textTransparency = 1,
        backgroundTransparency = 1,
        interactable = false,
    }, self.root)

    -- Ammo: a row of shells in the lower right corner.
    self.ammoLabel = ui:create('Label', {
        name = 'Ammo',
        anchorPoint = { 1, 1 },
        position = { 1, -36, 1, -74 },
        size = { 0, 200, 0, 60 },
        text = '6',
        fontSize = 54,
        textColor = WHITE,
        align = 'Right',
        backgroundTransparency = 1,
        interactable = false,
    }, self.root)
    for i = 1, Config.shotgun.capacity do
        local x = -36 - (Config.shotgun.capacity - i) * 22
        self.shells[i] = {
            body = frame(ui, {
                anchorPoint = { 1, 1 },
                position = { 1, x, 1, -36 },
                size = { 0, 14, 0, 30 },
                backgroundColor = { 0.9, 0.15, 0.12 },
                interactable = false,
            }, self.root),
            brass = frame(ui, {
                anchorPoint = { 1, 1 },
                position = { 1, x, 1, -26 },
                size = { 0, 14, 0, 10 },
                backgroundColor = { 0.95, 0.75, 0.3 },
                interactable = false,
            }, self.root),
        }
    end

    self.scoreLabel = ui:create('Label', {
        name = 'Score',
        anchorPoint = { 0.5, 0 },
        position = { 0.5, 0, 0, 22 },
        size = { 0, 420, 0, 40 },
        text = 'DESTROYED 0   SCORE 0',
        fontSize = 26,
        textColor = WHITE,
        backgroundTransparency = 1,
        interactable = false,
    }, self.root)
    self.speedLabel = ui:create('Label', {
        name = 'Speed',
        anchorPoint = { 0, 1 },
        position = { 0, 28, 1, -36 },
        size = { 0, 260, 0, 32 },
        text = '',
        fontSize = 22,
        textColor = { 0.8, 0.9, 1 },
        align = 'Left',
        backgroundTransparency = 1,
        interactable = false,
    }, self.root)
    self.touch = state.controls.touch
    self.help = ui:create('Label', {
        name = 'Help',
        position = { 0, 24, 0, 20 },
        size = { 0, 560, 0, 150 },
        text = 'WASD move   Mouse look   LMB fire   R reload   Shift sprint   Space jump\n'
            .. 'T respawn targets   F5 retro look   H hide help   Esc free the mouse\n'
            .. 'Click the window first to capture the mouse',
        fontSize = 18,
        textColor = { 1, 1, 1 },
        textTransparency = 0.15,
        visible = not state.controls.touch,
        align = 'Left',
        verticalAlign = 'Top',
        backgroundTransparency = 1,
        interactable = false,
    }, self.root)

    for i = 1, 10 do
        self.popups[i] = {
            label = ui:create('Label', {
                name = 'Popup',
                anchorPoint = { 0.5, 0.5 },
                size = { 0, 140, 0, 36 },
                text = '',
                fontSize = 28,
                textColor = { 1, 0.9, 0.3 },
                textTransparency = 1,
                backgroundTransparency = 1,
                interactable = false,
            }, self.root),
            age = 1,
            world = { 0, 0, 0 },
        }
    end

    local events = state.events
    events:on('shot', function()
        self.spread:impulse(900)
    end)
    events:on('pelletHit', function(hit)
        if hit.target then
            self.marker, self.markerKill = 1, self.markerKill and self.marker > 0
        end
    end)
    events:on('targetDestroyed', function(target, center)
        self.marker, self.markerKill = 1, true
        self:popup(center, '+' .. target.kind.score)
    end)
    events:on('ammoChanged', function()
        self.ammoPunch:impulse(-120)
    end)
    events:on('scoreChanged', function(score, destroyed)
        self.score, self.destroyed = score, destroyed
        self.scoreLabel.text = string.format('DESTROYED %d   SCORE %d', destroyed, score)
    end)
    return self
end

function Hud:popup(position, text)
    local popup = self.popups[self.nextPopup]
    self.nextPopup = self.nextPopup % #self.popups + 1
    popup.world = { position[1], position[2] + 0.6, position[3] }
    popup.age = 0
    popup.label.text = text
end

function Hud:update(dt)
    local state = self.state
    if state.scene.input.map:justPressed('toggleHelp') then
        self.helpVisible = not self.helpVisible
        self.help.visible = self.helpVisible
    end
    self.spread:update(dt)
    self.ammoPunch:update(dt)

    -- The crosshair opens with the shot spring and with movement.
    local movement = Mathx.clamp(state.player.horizontalSpeed / 12, 0, 1) * 8
    local gap = 6 + movement + math.max(0, self.spread.value) * 0.03 + (state.player.grounded and 0 or 8)
    local cx = { { 0, -gap - TICK_LENGTH / 2, 0, 0 }, { 0, gap + TICK_LENGTH / 2, 0, 0 } }
    for i, tick in ipairs(self.ticks) do
        local horizontal = i <= 2
        local side = (i % 2 == 1) and -1 or 1
        local offset = side * (gap + TICK_LENGTH / 2)
        tick.position = horizontal and { 0.5, offset, 0.5, 0 } or { 0.5, 0, 0.5, offset }
        tick.size = horizontal and { 0, TICK_LENGTH, 0, TICK_WIDTH } or { 0, TICK_WIDTH, 0, TICK_LENGTH }
        tick.backgroundColor = self.marker > 0.01 and (self.markerKill and { 1, 0.3, 0.25 } or { 1, 0.9, 0.4 }) or WHITE
    end

    self.marker = math.max(0, self.marker - dt * 4)
    self.markerLabel.textTransparency = 1 - self.marker
    self.markerLabel.textColor = self.markerKill and { 1, 0.25, 0.2 } or { 1, 1, 1 }
    self.markerLabel.fontSize = 40 + (self.markerKill and 14 or 0) + self.marker * 10

    -- Ammo shells and the number.
    local ammo = state.weapon.ammo
    for i, shell in ipairs(self.shells) do
        local filled = i <= ammo
        shell.body.backgroundTransparency = filled and 0 or 0.78
        shell.brass.backgroundTransparency = filled and 0 or 0.78
    end
    self.ammoLabel.text = tostring(ammo)
    self.ammoLabel.textColor = ammo == 0 and { 1, 0.3, 0.25 } or WHITE
    self.ammoLabel.fontSize = 54 + self.ammoPunch.value * 0.1

    self.speedLabel.text = string.format('%.1f m/s', state.player.horizontalSpeed)

    -- Popups drift up over the target and fade.
    local camera = state.camera.node
    for _, popup in ipairs(self.popups) do
        if popup.age < 1 then
            popup.age = popup.age + dt * 1.1
            local x, y, depth = camera:project(popup.world)
            if x and depth and depth > 0 then
                popup.label.position = { 0, x, 0, y - popup.age * 60 }
                popup.label.textTransparency = Mathx.clamp(popup.age * popup.age, 0, 1)
            else
                popup.label.textTransparency = 1
            end
        end
    end
end

function Hud:release()
    self.root:destroy()
end

return Hud
