-- The screen: a crosshair that opens with every shot, a hit marker, the shells left, the score,
-- floating score popups over destroyed targets and a help line. It only reads game state and
-- listens to events; the 3D game never depends on it.
local Hud = { className = 'Hud' }
Hud.__index = Hud

local TICK_LENGTH, TICK_WIDTH = 11, 3
local WHITE = { 0.86, 0.82, 0.7 }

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

    -- Ammo: a panel in the lower right corner with the count and a row of shells.
    local ammoPanel = UiStyle.panel(ui, {
        name = 'AmmoPanel',
        anchorPoint = { 1, 1 },
        position = { 1, -24, 1, -24 },
        size = { 0, 250, 0, 78 },
        interactable = false,
    }, self.root)
    self.ammoLabel = UiStyle.text(ui, {
        name = 'Ammo',
        position = { 0, 10, 0, 6 },
        size = { 0, 70, 0, 66 },
        text = '6',
        fontSize = 56,
        align = 'Center',
    }, ammoPanel)
    local capacity = Config.shotgun.capacity
    for i = 1, capacity do
        local x = 94 + (i - 1) * 24
        self.shells[i] = {
            body = frame(ui, {
                position = { 0, x, 0, 16 },
                size = { 0, 16, 0, 34 },
                backgroundColor = { 0.62, 0.1, 0.08 },
                interactable = false,
            }, ammoPanel),
            brass = frame(ui, {
                position = { 0, x, 0, 50 },
                size = { 0, 16, 0, 12 },
                backgroundColor = { 0.68, 0.52, 0.22 },
                interactable = false,
            }, ammoPanel),
        }
    end

    local scorePanel = UiStyle.panel(ui, {
        name = 'ScorePanel',
        anchorPoint = { 0.5, 0 },
        position = { 0.5, 0, 0, 18 },
        size = { 0, 380, 0, 44 },
        interactable = false,
    }, self.root)
    self.scoreLabel = UiStyle.text(ui, {
        name = 'Score',
        size = { 1, 0, 1, 0 },
        text = 'DESTROYED 0   SCORE 0',
        fontSize = 24,
    }, scorePanel)
    local speedPanel = UiStyle.panel(ui, {
        name = 'SpeedPanel',
        anchorPoint = { 0, 1 },
        position = { 0, 24, 1, -24 },
        size = { 0, 150, 0, 34 },
        interactable = false,
    }, self.root)
    self.speedLabel = UiStyle.text(ui, {
        name = 'Speed',
        size = { 1, 0, 1, 0 },
        text = '',
        fontSize = 18,
        textColor = UiStyle.colors.dim,
    }, speedPanel)
    self.touch = state.controls.touch
    -- A small reminder; the full list is the help window (H).
    self.help = UiStyle.text(ui, {
        name = 'Help',
        anchorPoint = { 1, 0 },
        position = { 1, -20, 0, 20 },
        size = { 0, 200, 0, 22 },
        text = self.touch and '' or 'H  HELP     ESC  MENU',
        fontSize = 15,
        textColor = UiStyle.colors.dim,
        align = 'Right',
    }, self.root)

    for i = 1, 10 do
        self.popups[i] = {
            label = UiStyle.text(ui, {
                name = 'Popup',
                anchorPoint = { 0.5, 0.5 },
                size = { 0, 140, 0, 36 },
                text = '',
                fontSize = 28,
                textColor = { 0.85, 0.65, 0.25 },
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
    events:on('playerHit', function()
        self.marker, self.markerKill = 1, false
    end)
    events:on('targetDestroyed', function(target, center)
        self.marker, self.markerKill = 1, true
        self:popup(center, '+' .. target.kind.score * math.max(1, state.targets.combo))
    end)
    events:on('ammoChanged', function()
        self.ammoPunch:impulse(-120)
    end)
    events:on('scoreChanged', function(score, destroyed, combo)
        self.score, self.destroyed = score, destroyed
        local streak = (combo or 0) > 1 and string.format('   COMBO x%d', combo) or ''
        self.scoreLabel.text = string.format('DESTROYED %d   SCORE %d%s', destroyed, score, streak)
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
    self.spread:update(dt)
    self.ammoPunch:update(dt)

    -- The crosshair opens with the shot spring and with movement.
    local movement = Mathx.clamp(state.player.horizontalSpeed / 12, 0, 1) * 8
    local ads = state.camera.ads
    local gap = (6 + movement + math.max(0, self.spread.value) * 0.03 + (state.player.grounded and 0 or 8)) * (1 - ads * 0.45)
    local cx = { { 0, -gap - TICK_LENGTH / 2, 0, 0 }, { 0, gap + TICK_LENGTH / 2, 0, 0 } }
    for i, tick in ipairs(self.ticks) do
        local horizontal = i <= 2
        local side = (i % 2 == 1) and -1 or 1
        local offset = side * (gap + TICK_LENGTH / 2)
        tick.position = horizontal and { 0.5, offset, 0.5, 0 } or { 0.5, 0, 0.5, offset }
        tick.size = horizontal and { 0, TICK_LENGTH, 0, TICK_WIDTH } or { 0, TICK_WIDTH, 0, TICK_LENGTH }
        tick.backgroundColor = self.marker > 0.01 and (self.markerKill and { 0.85, 0.12, 0.08 } or { 0.9, 0.7, 0.3 }) or WHITE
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
    self.ammoLabel.textColor = ammo == 0 and UiStyle.colors.danger or UiStyle.colors.text
    self.ammoLabel.fontSize = 56 + self.ammoPunch.value * 0.1

    self.speedLabel.text = string.format('%.1f M/S', state.player.horizontalSpeed)

    -- Popups drift up over the target and fade.
    local camera = state.camera.node
    for _, popup in ipairs(self.popups) do
        if popup.age < 1 then
            popup.age = popup.age + dt * 1.1
            local x, y, depth = camera:project(popup.world)
            if x and depth and depth > 0 then
                popup.label.position = { 0, x, 0, y - popup.age * 60 }
                local fade = Mathx.clamp(popup.age * popup.age, 0, 1)
                popup.label.textTransparency = fade
                popup.label.stroke.transparency = fade -- the outline fades with the letters, or it is left alone
            else
                popup.label.textTransparency = 1
                popup.label.stroke.transparency = 1
            end
        end
    end
end

function Hud:release()
    self.root:destroy()
end

return Hud
