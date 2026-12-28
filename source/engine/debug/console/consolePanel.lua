-- On-screen console: level filter (All / Warn / Error), text filter-free tail of katsa.log,
-- JSON/CSV export, Copy, Share (a .log file to the system share sheet) and Clear. Refreshes only while visible and only when entries arrive.
local Export = require('../log.logExport')

local Panel = {}
Panel.__index = Panel

local LINES = 200
local ROW = 15 -- pixel height of one 12 px log line
-- The buttons share the width of the panel, so all of them stay on screen on a phone held upright
-- (about 540 units wide): a row of fixed-width buttons ran past the edge from the seventh on. The
-- status line has a row of its own below them.
local BUTTONS_Y, BUTTON_HEIGHT, BUTTON_GAP = 8, 26, 4
local STATUS_Y, STATUS_HEIGHT = BUTTONS_Y + BUTTON_HEIGHT + 4, 18
local LOG_Y = STATUS_Y + STATUS_HEIGHT + 4
local TAGS = { log = ' ', warn = 'W', error = 'E' }

-- The console of the window the scene runs in: it shows that window's log (the entries carry the
-- window they were written for); the `Window` / `All` button switches to every window's.
function Panel.new(ui, parent)
    local window = katsa.window.current()
    local self = setmetatable({
        ui = ui,
        filter = nil,
        dirty = true,
        visible = false,
        window = window,
        key = window:getKey(),
        scope = 'window',
    }, Panel)
    self.root = ui:create('Frame', {
        name = 'Console',
        position = { 0, 12, 0, 12 },
        size = { 1, -24, 0.45, 0 },
        capture = true,
        visible = false,
        zIndex = 20,
        backgroundColor = { 0.02, 0.03, 0.05 },
        backgroundTransparency = 0.05,
    }, parent)
    local buttons = {
        {
            'All',
            function()
                self:setFilter(nil)
            end,
        },
        {
            'Warn+',
            function()
                self:setFilter('warn')
            end,
        },
        {
            'Errors',
            function()
                self:setFilter('error')
            end,
        },
        {
            'JSON',
            function()
                self:export('json')
            end,
        },
        {
            'CSV',
            function()
                self:export('csv')
            end,
        },
        {
            'Copy',
            function()
                self:copy()
            end,
        },
        {
            'Share',
            function()
                self:share()
            end,
        },
        {
            'Window',
            function(node)
                self:toggleScope(node)
            end,
        },
        {
            'Clear',
            function()
                katsa.log.clear()
            end,
        },
    }
    for index, button in ipairs(buttons) do
        do
            local node = ui:labelButton({
                position = { (index - 1) / #buttons, BUTTON_GAP, 0, BUTTONS_Y },
                size = { 1 / #buttons, -BUTTON_GAP, 0, BUTTON_HEIGHT },
                text = button[1],
                fontSize = 12,
            }, self.root)
            if button[1] == 'Window' then
                self.scopeButton = node
            end
            if button[2] then
                node.press:connect(function()
                    button[2](node)
                end)
            end
        end
    end
    self.status = ui:create('Label', {
        position = { 0, 8, 0, STATUS_Y },
        size = { 1, -16, 0, STATUS_HEIGHT },
        fontSize = 12,
        align = 'Left',
        verticalAlign = 'Center',
        _fixedTextLayout = true,
    }, self.root)
    self.scroll = ui:create('ScrollFrame', {
        position = { 0, 8, 0, LOG_Y },
        size = { 1, -16, 1, -(LOG_Y + 8) },
        canvasSize = { 0, 0, 0, 400 },
        backgroundColor = { 0.04, 0.05, 0.08 },
    }, self.root)
    self.body = ui:create('Label', {
        position = { 0, 6, 0, 4 },
        size = { 1, -12, 0, 380 },
        fontSize = 12,
        align = 'Left',
        verticalAlign = 'Top',
        _fixedTextLayout = true,
    }, self.scroll)
    self.unsubscribe = katsa.log.subscribe(function()
        self.dirty, self.message = true, nil
    end)
    return self
end

-- The key of the window whose entries are shown, nil for all windows.
function Panel:windowKey()
    return self.scope == 'window' and self.key or nil
end

function Panel:toggleScope(node)
    self.scope = self.scope == 'window' and 'all' or 'window'
    if node then
        node.text = self.scope == 'window' and 'Window' or 'All win.'
    end
    self.message, self.dirty = nil, true
end

function Panel:setFilter(level)
    self.filter, self.message, self.dirty = level, nil, true
end

function Panel:export(format)
    local ok, result = pcall(function()
        return Export.save(katsa.log.entries(self.filter, nil, self:windowKey()), format)
    end)
    self.message = ok and ('Saved ' .. result) or ('Export failed: ' .. tostring(result))
    self.dirty = true
end

-- The clipboard is the way off a phone: paste the log into a message or an issue.
function Panel:copy()
    self.message = 'Copied '
        .. Export.copy(katsa.log.entries(self.filter, nil, self:windowKey()))
        .. ' entries'
    self.dirty = true
end

-- Saves the (filtered) log as a .log file and opens the system share sheet with it (Android), so
-- the file goes straight to a messenger or mail. Elsewhere the file is saved and its path shown.
function Panel:share()
    local ok, path = pcall(function()
        return Export.save(katsa.log.entries(self.filter, nil, self:windowKey()), 'log')
    end)
    if not ok then
        self.message = 'Share failed: ' .. tostring(path)
    else
        local shared, reason = katsa.system.shareFile(path, 'Share the log')
        self.message = shared and ('Sharing ' .. path) or reason
    end
    self.dirty = true
end

function Panel:setVisible(visible)
    self.visible = visible
    self.root.visible = visible
    self.dirty = visible
end

function Panel:toggle()
    self:setVisible(not self.visible)
end

function Panel:refresh()
    local key = self:windowKey()
    local entries = katsa.log.entries(self.filter, nil, key)
    local first = math.max(1, #entries - LINES + 1)
    local lines = {}
    for index = first, #entries do
        local entry = entries[index]
        lines[#lines + 1] = string.format(
            '%s %8.2f  %s',
            TAGS[entry.level],
            entry.time,
            (entry.message:gsub('\n.*', ' ...'))
        )
    end
    self.lines = lines
    local height = math.max(380, #lines * ROW + 12)
    self.scroll.canvasSize[4] = height + 8
    self.status.text = self.message
        or string.format(
            'Console - %s | %d entries | %d warnings | %d errors',
            self.window:getTitle(),
            katsa.log.count(nil, key),
            katsa.log.count('warn', key),
            katsa.log.count('error', key)
        )
    self:showRows(true)
end

-- Only the rows inside the scroll window (plus a margin) are laid out. The panel keeps up to 200
-- lines, and drawing all of them as one text node cost several milliseconds every frame while
-- the console was open.
function Panel:showRows(force)
    local lines = self.lines
    if not lines then
        return
    end
    local scrollY = self.scroll.scrollY or 0
    local windowHeight = self.scroll._windowHeight or 600
    local first = math.max(1, math.floor(scrollY / ROW) - 1)
    local last = math.min(#lines, first + math.ceil(windowHeight / ROW) + 3)
    if not force and first == self.firstRow and last == self.lastRow then
        return
    end
    self.firstRow, self.lastRow = first, last
    self.body.text = table.concat(lines, '\n', first, last)
    self.body.position = { 0, 6, 0, 4 + (first - 1) * ROW }
    self.body.size = { 1, -12, 0, math.max(0, last - first + 1) * ROW + 12 }
end

function Panel:update()
    if not self.visible then
        return
    end
    if self.dirty then
        self.dirty = false
        self:refresh()
    else
        self:showRows(false)
    end
end

function Panel:release()
    self.unsubscribe()
end

return Panel
