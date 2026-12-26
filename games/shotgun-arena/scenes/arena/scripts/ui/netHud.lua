-- Everything the screen shows only in a room: health, the killfeed, the scoreboard (hold Tab, or
-- the touch button), the killcam banner and the connection status. Built when a room is joined and
-- destroyed when it is left.
local NetHud = { className = 'NetHud' }
NetHud.__index = NetHud

local ROWS = 8
local colors = nil

function NetHud.new(state, net)
    local ui, style = state.world2D, UiStyle
    colors = style.colors
    local self = setmetatable({ state = state, net = net, ui = ui, flash = 0 }, NetHud)
    self.root = ui:create('Frame', { name = 'NetHud', size = { 1, 0, 1, 0 }, backgroundTransparency = 1, interactable = false, zIndex = 20 }, ui.content)

    -- Health, above the speed readout in the lower left corner.
    local health = style.panel(ui, { anchorPoint = { 0, 1 }, position = { 0, 24, 1, -66 }, size = { 0, 230, 0, 34 }, interactable = false }, self.root)
    self.healthBar = ui:create('Frame', { position = { 0, 4, 0, 4 }, size = { 0, 222, 0, 26 }, backgroundColor = { 0.5, 0.08, 0.06 }, interactable = false }, health)
    self.healthLabel = style.text(ui, { size = { 1, 0, 1, 0 }, text = '100', fontSize = 20 }, health)

    -- A red wash when hurt.
    self.hurt = ui:create('Frame', { size = { 1, 0, 1, 0 }, backgroundColor = { 0.6, 0, 0 }, backgroundTransparency = 1, interactable = false }, self.root)

    -- The killfeed, top right.
    self.feed = {}
    for i = 1, 5 do
        self.feed[i] = style.text(ui, {
            anchorPoint = { 1, 0 },
            position = { 1, -20, 0, 48 + (i - 1) * 24 },
            size = { 0, 420, 0, 22 },
            text = '',
            fontSize = 17,
            align = 'Right',
        }, self.root)
    end

    -- The scoreboard.
    local board = style.panel(ui, {
        name = 'Scoreboard',
        anchorPoint = { 0.5, 0.5 },
        position = { 0.5, 0, 0.5, 0 },
        size = { 0, 560, 0, 90 + ROWS * 28 },
        backgroundTransparency = 0.05,
        visible = false,
        interactable = false,
    }, self.root)
    self.board = board
    style.text(ui, { position = { 0, 0, 0, 10 }, size = { 1, 0, 0, 34 }, text = 'PLAYERS', fontSize = 28, textColor = colors.accent }, board)
    local headings = { { 'NAME', 30, 'Left', 250 }, { 'KILLS', 290, 'Center', 80 }, { 'DEATHS', 380, 'Center', 80 }, { 'PING', 470, 'Center', 70 } }
    for _, h in ipairs(headings) do
        style.text(ui, { position = { 0, h[2], 0, 54 }, size = { 0, h[4], 0, 22 }, text = h[1], fontSize = 15, textColor = colors.dim, align = h[3] }, board)
    end
    self.rows = {}
    for i = 1, ROWS do
        local y = 80 + (i - 1) * 28
        local row = {}
        for c, h in ipairs(headings) do
            row[c] = style.text(ui, { position = { 0, h[2], 0, y }, size = { 0, h[4], 0, 24 }, text = '', fontSize = 18, align = h[3] }, board)
        end
        self.rows[i] = row
    end

    -- Killcam banner.
    self.banner = style.text(ui, { anchorPoint = { 0.5, 0 }, position = { 0.5, 0, 0.16, 0 }, size = { 0, 700, 0, 60 }, text = '', fontSize = 40, textColor = colors.danger, visible = false }, self.root)
    self.bannerSub = style.text(ui, { anchorPoint = { 0.5, 0 }, position = { 0.5, 0, 0.16, 56 }, size = { 0, 700, 0, 30 }, text = '', fontSize = 20, visible = false }, self.root)

    self.status = style.text(ui, { anchorPoint = { 0.5, 0 }, position = { 0.5, 0, 0, 70 }, size = { 0, 600, 0, 26 }, text = '', fontSize = 18, textColor = colors.dim }, self.root)

    state.events:on('damaged', function(lost)
        self.flash = math.min(0.7, 0.25 + lost / 120)
        state.camera:addTrauma(math.min(0.8, 0.3 + lost / 100))
    end)
    return self
end

function NetHud:update(dt)
    local net, state = self.net, self.state
    local health = net.health
    self.healthBar.size = { 0, math.max(0, 222 * health / 100), 0, 26 }
    self.healthLabel.text = tostring(math.ceil(health))
    self.healthLabel.textColor = health <= 30 and colors.danger or colors.text

    self.flash = math.max(0, self.flash - dt * 1.6)
    self.hurt.backgroundTransparency = 1 - self.flash

    for i, label in ipairs(self.feed) do
        local entry = net.feed[i]
        if entry then
            label.text = string.format('%s  >  %s', entry.killer, entry.victim)
            label.textColor = entry.mine and colors.accent or (entry.died and colors.danger or colors.text)
            label.textTransparency = math.max(0, (entry.age - 4.5) / 1.5)
        else
            label.text = ''
        end
    end

    local show = state.scene.input.map:isDown('scoreboard')
    self.board.visible = show
    if show then
        local sorted = {}
        for i, entry in ipairs(net.roster) do
            sorted[i] = entry
        end
        table.sort(sorted, function(a, b)
            if a.kills ~= b.kills then
                return a.kills > b.kills
            end
            return a.deaths < b.deaths
        end)
        for i, row in ipairs(self.rows) do
            local e = sorted[i]
            if e then
                local me = e.id == net.id
                row[1].text = (me and '> ' or '') .. e.name
                row[2].text, row[3].text, row[4].text = tostring(e.kills), tostring(e.deaths), tostring(e.ping)
                for _, label in ipairs(row) do
                    label.textColor = me and colors.accent or colors.text
                end
            else
                for _, label in ipairs(row) do
                    label.text = ''
                end
            end
        end
    end

    local cam = net.killcam
    self.banner.visible, self.bannerSub.visible = cam ~= nil, cam ~= nil
    if cam then
        self.banner.text = 'KILLED BY ' .. string.upper(cam.name)
        self.bannerSub.text = string.format('RESPAWN IN %d', math.max(0, math.ceil(3 - cam.time)))
    end
    self.status.text = net.status == 'connecting' and 'CONNECTING ...' or (net.status == 'disconnected' and 'DISCONNECTED' or '')
end

function NetHud:release()
    self.root:destroy()
end

return NetHud
