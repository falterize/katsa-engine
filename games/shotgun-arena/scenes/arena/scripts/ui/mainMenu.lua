-- The main menu: the title logo flies in with a motion blur and then hangs at the side, drifting a
-- little (the blur follows its speed); the actions are listed on the other side. It is a screen
-- of its own over the arena, which turns slowly behind it. Mouse, touch, keyboard and gamepad all
-- work: the items are buttons, and the up/down/confirm actions move and press the highlighted one.
--
--   OFFLINE   practice alone         HOST ROOM  start a room others on the LAN can join
--   JOIN      list of LAN rooms      QUIT
local Net = require('source.engine.net')

local MainMenu = { className = 'MainMenu' }
MainMenu.__index = MainMenu

local INTRO = 2.2 -- seconds until the logo starts to move to its place
local SETTLE = 1.1 -- and how long that takes
local GHOSTS = 10

local function ease(t)
    t = math.max(0, math.min(1, t))
    return t * t * (3 - 2 * t)
end

function MainMenu.new(state)
    local ui, style = state.world2D, UiStyle
    local self = setmetatable({
        state = state,
        ui = ui,
        open = false,
        time = 0,
        screen = 'main', -- main | join
        selected = 1,
        items = {},
        servers = {},
        lastLogo = { 0.5, 0.42 },
        orbit = 0,
        message = '',
    }, MainMenu)
    self.root = ui:create('Frame', {
        name = 'MainMenu',
        size = { 1, 0, 1, 0 },
        backgroundColor = { 0.01, 0.01, 0.012 },
        backgroundTransparency = 0.38,
        zIndex = 90,
        visible = false,
        interactable = true, -- the menu takes the clicks, the arena behind it gets none
    }, ui.content)

    -- The logo and the shader that blurs it, in a box that moves as one.
    self.logoBox = ui:create('Frame', {
        name = 'LogoBox',
        anchorPoint = { 0.5, 0.5 },
        position = { 0.5, 0, 0.42, 0 },
        size = { 0, 560, 0, 210 },
        backgroundTransparency = 1,
        interactable = false,
    }, self.root)
    -- The trail: copies of the logo that lag behind the sharp one along its movement and fade out.
    self.ghosts = {}
    for i = 1, GHOSTS do
        self.ghosts[i] = ui:create('ImageRect', {
            name = 'Trail' .. i,
            anchorPoint = { 0.5, 0.5 },
            position = { 0.5, 0, 0.5, 0 },
            size = { 1, 0, 1, 0 },
            image = 'shared://textures/logo.png',
            imageColor = { 1, 0.62, 0.5 },
            imageTransparency = 1,
            zIndex = i,
            interactable = false,
        }, self.logoBox)
    end
    self.logo = ui:create('ImageRect', {
        name = 'Logo',
        size = { 1, 0, 1, 0 },
        image = 'shared://textures/logo.png',
        imageTransparency = 1,
        zIndex = GHOSTS + 1,
        interactable = false,
    }, self.logoBox)

    self.panel = style.panel(ui, {
        name = 'MenuPanel',
        anchorPoint = { 0.5, 0.5 },
        position = { 0.74, 0, 0.5, 0 },
        size = { 0, 380, 0, 400 },
        backgroundTransparency = 1,
        visible = false,
    }, self.root)
    self.title = style.text(ui, { position = { 0, 0, 0, 12 }, size = { 1, 0, 0, 30 }, text = '', fontSize = 22, textColor = style.colors.accent }, self.panel)
    self.rows = {}
    for i = 1, 7 do
        local row = ui:labelButton({
            name = 'Item' .. i,
            position = { 0, 16, 0, 54 + (i - 1) * 46 },
            size = { 1, -32, 0, 40 },
            text = '',
            fontSize = 24,
            textColor = style.colors.text,
            align = 'Left',
            backgroundColor = style.colors.edge,
            backgroundTransparency = 1,
            visible = false,
        }, self.panel)
        ui:create('UIStroke', { target = 'Text', color = { 0, 0, 0 }, thickness = { 0, 2 } }, row)
        row.enter:connect(function()
            if self.items[i] and self.open and not self.editing then
                self.selected = i -- hovering highlights
            end
        end)
        row.click:connect(function()
            if self.items[i] and self.open and not self.editing then
                self.selected = i
                self:activate()
            end
        end)
        self.rows[i] = row
    end
    -- One text box serves every text row: it is moved over the row being edited.
    self.editor = ui:create('TextBox', {
        name = 'Editor',
        size = { 1, -32, 0, 40 },
        fontSize = 24,
        text = '',
        textColor = style.colors.accent,
        backgroundColor = { 0.02, 0.02, 0.02 },
        backgroundTransparency = 0.1,
        align = 'Left',
        visible = false,
        zIndex = 5,
    }, self.panel)
    ui:create('UIStroke', { target = 'Border', color = style.colors.accent, thickness = { 0, 2 } }, self.editor)
    self.editor.submitted:connect(function(_, text)
        self:commitEdit(text)
    end)
    self.editor.focusLost:connect(function()
        self:commitEdit(self.editor.text)
    end)
    self.footer = style.text(ui, {
        anchorPoint = { 0.5, 1 },
        position = { 0.74, 0, 1, -22 },
        size = { 0, 380, 0, 22 },
        text = '',
        fontSize = 15,
        textColor = style.colors.dim,
    }, self.root)
    return self
end

-- Items of the current screen. Kinds: plain actions, `field` (text typed into the editor, value in
-- Settings), `step` (a number changed with left/right or by clicking).
local STEPS = {
    maxPlayers = { 2, 16, 1, '%d' },
    density = { 0.5, 2, 0.25, '%.2f' },
    sensitivity = { 0.03, 0.4, 0.01, '%.2f' },
    fov = { 60, 110, 5, '%d' },
}

function MainMenu:buildItems()
    local state, v = self.state, Settings.values
    local items = {}
    local function field(label, key, max)
        items[#items + 1] = { label = label, field = key, max = max }
    end
    local function step(label, key)
        items[#items + 1] = { label = label, step = key }
    end
    if self.screen == 'join' then
        self.title.text = 'LAN ROOMS'
        for _, server in ipairs(self.servers) do
            items[#items + 1] = {
                text = string.format('%s  %d/%d', string.upper(tostring(server.name)), server.players or 0, server.maxPlayers or 0),
                server = server,
            }
        end
        if #items == 0 and self.message == '' then
            self.hint = 'SEARCHING THE NETWORK ...'
        end
        items[#items + 1] = { text = 'BACK', back = true }
    elseif self.screen == 'host' then
        self.title.text = 'HOST A ROOM'
        field('ROOM', 'roomName', 18)
        field('PORT', 'port', 5)
        step('PLAYERS', 'maxPlayers')
        items[#items + 1] = { text = 'START ROOM', start = true }
        items[#items + 1] = { text = 'BACK', back = true }
    elseif self.screen == 'settings' then
        self.title.text = 'SETTINGS'
        step('RENDER DENSITY', 'density')
        step('MOUSE SENS', 'sensitivity')
        step('FOV', 'fov')
        items[#items + 1] = { text = 'BACK', back = true }
    else
        self.title.text = state.net and 'PAUSED' or 'MAIN MENU'
        if state.net or state.started then
            items[#items + 1] = { text = 'RESUME', resume = true }
        end
        if state.net then
            items[#items + 1] = { text = 'LEAVE ROOM', leave = true }
        else
            items[#items + 1] = { text = state.started and 'RESTART OFFLINE' or 'PLAY OFFLINE', offline = true }
            items[#items + 1] = { text = 'HOST ROOM', host = true }
            items[#items + 1] = { text = 'JOIN ROOM', join = true }
        end
        field('NICK', 'name', 14)
        items[#items + 1] = { text = 'SETTINGS', settings = true }
        if not state.controls.touch then
            items[#items + 1] = { text = 'QUIT', quit = true }
        end
    end
    for _, item in ipairs(items) do
        if item.field then
            item.text = item.label .. '  ' .. tostring(v[item.field])
        elseif item.step then
            local def = STEPS[item.step]
            item.text = item.label .. '  < ' .. string.format(def[4], v[item.step]) .. ' >'
        end
    end
    self.items = items
    self.selected = math.max(1, math.min(self.selected, #items))
end

-- Left/right (or a click) on a step item.
function MainMenu:change(item, direction)
    local def = STEPS[item.step]
    local value = Settings.values[item.step] + direction * def[3]
    if value > def[2] + 1e-6 then
        value = def[1]
    elseif value < def[1] - 1e-6 then
        value = def[2]
    end
    Settings.values[item.step] = math.floor(value / def[3] + 0.5) * def[3]
    Settings.apply(self.state)
    Settings.save()
end

function MainMenu:startEdit(item, row)
    self.editing = item
    self.editor.position = { 0, 16, 0, row.position[4] }
    self.editor.maxLength = item.max
    self.editor.text = tostring(Settings.values[item.field])
    self.editor.visible = true
    self.editor:focus(true)
end

-- Takes the typed text: names are letters, digits, - and _; the port is a number.
function MainMenu:commitEdit(text)
    local item = self.editing
    if not item then
        return
    end
    self.editing, self.editCooldown = nil, 0.25
    self.editor.visible = false
    local v = Settings.values
    if item.field == 'port' then
        local port = math.floor(tonumber(text) or v.port)
        v.port = math.max(1024, math.min(65535, port))
    else
        local clean = tostring(text):gsub('[^%w_%-]', ''):sub(1, item.max)
        if clean ~= '' then
            v[item.field] = clean
        end
    end
    Settings.save()
end

function MainMenu:show(open)
    self.open = open
    self.root.visible = open
    self.state.controls.blocked = open or self.state.net ~= nil and not self.state.net.alive
    if open then
        self.screen, self.selected, self.time = 'main', 1, self.state.started and 3.4 or 0
        self.state.controls:captureCursor(false)
        self:startBrowser(false)
    else
        self:stopBrowser()
        if not self.state.controls.touch then
            self.state.controls:captureCursor(true)
        end
    end
    self.state.interface.root.visible = not open
    if not open then
        self.state.viewmodel.pivot.visible = self.state.net == nil or self.state.net.alive
    end
end

function MainMenu:startBrowser(on)
    self:stopBrowser()
    if on then
        local ok, browser = pcall(Net.browse)
        self.browser = ok and browser or nil
        self.refreshTimer = 0
        self.servers = {}
    end
end

function MainMenu:stopBrowser()
    if self.browser then
        pcall(self.browser.close)
        self.browser = nil
    end
end

function MainMenu:activate()
    local item = self.items[self.selected]
    if not item then
        return
    end
    self.message = ''
    local state = self.state
    if item.offline then
        state:leaveRoom()
        state:resetPlayer()
        state.started = true
        self:show(false)
        state.tutorial:show(true)
    elseif item.resume then
        self:show(false)
    elseif item.host then
        self.screen, self.selected = 'host', 1
    elseif item.start then
        local v = Settings.values
        if state:startRoom({ host = true, port = v.port, name = v.name, roomName = v.roomName, maxPlayers = v.maxPlayers }) then
            state.started = true
            self:show(false)
            state.tutorial:show(true)
        else
            self.message = 'COULD NOT HOST: PORT ' .. v.port .. ' IS BUSY?'
        end
    elseif item.settings then
        self.screen, self.selected = 'settings', 1
    elseif item.join then
        self.screen, self.selected = 'join', 1
        self:startBrowser(true)
    elseif item.server then
        state:startRoom({ address = item.server.address, port = item.server.port, name = Settings.values.name })
        state.started = true
        self:show(false)
        state.tutorial:show(true)
    elseif item.leave then
        state:leaveRoom()
        self.screen, self.selected = 'main', 1
    elseif item.back then
        self.screen, self.selected = 'main', 1
        self:stopBrowser()
    elseif item.field then
        -- Opened on the next frame: the Enter that selected the row must not also reach the box.
        self.pendingEdit = { item = item, row = self.rows[self.selected] }
    elseif item.step then
        self:change(item, 1)
    elseif item.quit then
        katsa.quit()
    end
end

function MainMenu:update(dt)
    local state = self.state
    local map = state.scene.input.map
    if not self.open then
        if map:justPressed('menu') and not state.tutorial.open then
            self:show(true)
        end
        return
    end
    self.time = self.time + dt

    -- The logo: fades in blurred, flies to the left, then hangs and drifts. The blur is the logo's
    -- speed in UV units per second, so any movement smears and a still logo is sharp.
    local t = self.time
    local fade = ease(t / 1.2)
    local move = ease((t - INTRO) / SETTLE)
    local x = 0.5 + (0.26 - 0.5) * move
    local y = 0.42 + (0.5 - 0.42) * move
    local scale = 1.25 - 0.3 * move
    local idle = ease((t - INTRO - SETTLE) / 0.6)
    -- A slow figure-eight drift, wide enough to see (about 45 px sideways, 30 px up and down).
    x = x + math.sin(t * 1.1) * 0.032 * idle
    y = y + math.sin(t * 2.2 + 1) * 0.03 * idle
    -- Coming in, the logo also falls a little from above.
    y = y - (1 - ease(t / 1.6)) * 0.08
    local vx, vy = (x - self.lastLogo[1]) / math.max(dt, 1e-3), (y - self.lastLogo[2]) / math.max(dt, 1e-3)
    self.lastLogo[1], self.lastLogo[2] = x, y
    self.logoBox.position = { x, 0, y, 0 }
    self.logoBox.size = { 0, 560 * scale, 0, 210 * scale }
    -- Trail length in logo widths: long while it arrives, shorter while it flies, a shiver at rest.
    local arrive = (1 - ease(t / 1.8)) * 0.55
    local tx = Mathx.clamp(-vx * 1.6 + arrive, -0.8, 0.8)
    local ty = Mathx.clamp(-vy * 1.6, -0.35, 0.35)
    self.logo.imageTransparency = 1 - fade
    for i, ghost in ipairs(self.ghosts) do
        local k = i / GHOSTS
        ghost.position = { 0.5, tx * k * 560 * scale, 0.5, ty * k * 210 * scale }
        local strength = (math.abs(tx) + math.abs(ty) * 2) * (1 - k) * 1.6
        ghost.imageTransparency = 1 - Mathx.clamp(strength, 0, 0.5) * fade
    end

    self.panel.visible = t > INTRO + SETTLE * 0.6
    self.panel.backgroundTransparency = 1 - 0.1 * ease((t - INTRO - SETTLE * 0.6) / 0.6)

    if self.browser then
        self.refreshTimer = self.refreshTimer - dt
        if self.refreshTimer <= 0 then
            self.browser.refresh()
            self.browser.refresh('127.0.0.1')
            self.refreshTimer = 1.5
        end
        self.servers = self.browser.update() or {}
    end
    self:buildItems()

    -- Keyboard and gamepad.
    if self.pendingEdit then
        local pending = self.pendingEdit
        self.pendingEdit = nil
        self:startEdit(pending.item, pending.row)
    end
    self.editCooldown = math.max(0, (self.editCooldown or 0) - dt)
    if self.panel.visible and not self.editing and self.editCooldown <= 0 then
        local item = self.items[self.selected]
        if item and item.step and map:justPressed('menuLeft') then
            self:change(item, -1)
        elseif item and item.step and map:justPressed('menuRight') then
            self:change(item, 1)
        elseif map:justPressed('menuDown') then
            self.selected = self.selected % #self.items + 1
        elseif map:justPressed('menuUp') then
            self.selected = (self.selected - 2) % #self.items + 1
        elseif map:justPressed('confirm') or map:justPressed('jump') then
            self:activate()
        elseif map:justPressed('menu') then
            -- Back one screen; from the first screen back into the game (once there is one).
            if self.screen ~= 'main' then
                self.screen, self.selected, self.message = 'main', 1, ''
                self:stopBrowser()
            elseif self.state.started then
                self:show(false)
            end
        end
    end
    self.panel.size = { 0, 380, 0, 70 + #self.items * 46 }
    local colors = UiStyle.colors
    for i, row in ipairs(self.rows) do
        local item = self.items[i]
        row.visible = item ~= nil
        if item then
            local picked = i == self.selected
            row.text = (picked and '> ' or '  ') .. ((self.editing == item) and '' or item.text)
            row.textColor = picked and colors.accent or colors.text
            row.backgroundTransparency = picked and 0.7 or 1
        end
    end
    local hint = 'UP/DOWN  ENTER SELECT  ESC BACK'
    local item = self.items[self.selected]
    if item and item.step then
        hint = 'LEFT/RIGHT CHANGE  ESC BACK'
    elseif item and item.field then
        hint = 'ENTER TO TYPE, ENTER AGAIN TO SAVE'
    end
    self.footer.text = self.message ~= '' and self.message or (self.hint or hint)
    self.hint = nil
end

-- The arena turns slowly behind the menu: called after the player camera has been placed.
function MainMenu:lateUpdate(dt)
    if not self.open then
        return
    end
    self.orbit = self.orbit + dt * 5
    local r = math.rad(self.orbit)
    local camera = self.state.camera
    local node = camera.node
    node.position = { math.sin(r) * 26, 6.5, math.cos(r) * 26 }
    node.rotation = { -9, self.orbit + 180, 0 }
    node.fov = 70
    camera:syncRig(node.position, node.rotation)
    self.state.viewmodel.pivot.visible = false
end

function MainMenu:release()
    self:stopBrowser()
    self.root:destroy()
end

return MainMenu
