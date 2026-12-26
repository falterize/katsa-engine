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

local PORT = 7777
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
        name = 'PLAYER' .. math.random(10, 99),
        message = '',
    }, MainMenu)
    self.root = ui:create('Frame', {
        name = 'MainMenu',
        size = { 1, 0, 1, 0 },
        backgroundColor = { 0.01, 0.01, 0.012 },
        backgroundTransparency = 0.38,
        zIndex = 90,
        visible = false,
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
        interactable = false,
    }, self.root)
    self.title = style.text(ui, { position = { 0, 0, 0, 12 }, size = { 1, 0, 0, 30 }, text = '', fontSize = 22, textColor = style.colors.accent }, self.panel)
    self.rows = {}
    for i = 1, 7 do
        local row = ui:create('Label', {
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
        row.press:connect(function()
            if self.items[i] and self.open then
                self.selected = i
                self:activate()
            end
        end)
        self.rows[i] = row
    end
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

-- Items of the current screen: { text, action }.
function MainMenu:buildItems()
    local state = self.state
    local items = {}
    if self.screen == 'join' then
        self.title.text = 'LAN ROOMS'
        for _, server in ipairs(self.servers) do
            items[#items + 1] = {
                text = string.format('%s  %d/%d', string.upper(tostring(server.name)), server.players or 0, server.maxPlayers or 0),
                server = server,
            }
        end
        if #items == 0 then
            self.message = 'SEARCHING THE NETWORK ...'
        else
            self.message = ''
        end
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
        if not state.controls.touch then
            items[#items + 1] = { text = 'QUIT', quit = true }
        end
    end
    self.items = items
    self.selected = math.max(1, math.min(self.selected, #items))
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
        state:startRoom({ host = true, port = PORT, name = self.name })
        state.started = true
        self:show(false)
        state.tutorial:show(true)
    elseif item.join then
        self.screen, self.selected = 'join', 1
        self:startBrowser(true)
    elseif item.server then
        state:startRoom({ address = item.server.address, port = item.server.port, name = self.name })
        state.started = true
        self:show(false)
        state.tutorial:show(true)
    elseif item.leave then
        state:leaveRoom()
        self.screen, self.selected = 'main', 1
    elseif item.back then
        self.screen, self.selected = 'main', 1
        self:stopBrowser()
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
    x = x + math.sin(t * 0.8) * 0.006 * idle
    y = y + math.sin(t * 0.6 + 1) * 0.012 * idle
    -- Coming in, the logo also falls a little from above.
    y = y - (1 - ease(t / 1.6)) * 0.08
    local vx, vy = (x - self.lastLogo[1]) / math.max(dt, 1e-3), (y - self.lastLogo[2]) / math.max(dt, 1e-3)
    self.lastLogo[1], self.lastLogo[2] = x, y
    self.logoBox.position = { x, 0, y, 0 }
    self.logoBox.size = { 0, 560 * scale, 0, 210 * scale }
    -- Trail length in logo widths: long while it arrives, shorter while it flies, a shiver at rest.
    local arrive = (1 - ease(t / 1.8)) * 0.55
    local tx = Mathx.clamp(-vx * 0.9 + arrive, -0.7, 0.7)
    local ty = Mathx.clamp(-vy * 1.2, -0.3, 0.3)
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
    if self.panel.visible then
        if map:justPressed('menuDown') then
            self.selected = self.selected % #self.items + 1
        elseif map:justPressed('menuUp') then
            self.selected = (self.selected - 2) % #self.items + 1
        elseif map:justPressed('confirm') or map:justPressed('jump') then
            self:activate()
        elseif map:justPressed('menu') and self.state.started then
            self:show(false)
        end
    end
    self.panel.size = { 0, 380, 0, 70 + #self.items * 46 }
    local colors = UiStyle.colors
    for i, row in ipairs(self.rows) do
        local item = self.items[i]
        row.visible = item ~= nil
        if item then
            local picked = i == self.selected
            row.text = (picked and '> ' or '  ') .. item.text
            row.textColor = picked and colors.accent or colors.text
            row.backgroundTransparency = picked and 0.7 or 1
        end
    end
    self.footer.text = self.message ~= '' and self.message or (self.screen == 'main' and ('NAME  ' .. self.name) or '')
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
    camera.rig.position, camera.rig.rotation = node.position, node.rotation
    self.state.viewmodel.pivot.visible = false
end

function MainMenu:release()
    self:stopBrowser()
    self.root:destroy()
end

return MainMenu
