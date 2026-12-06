-- Window: an operating-system window as a node. The window exists while `open` is true and its
-- node is alive; destroying the node closes it. Properties are the settings of katsa.window
-- (title, size, position, borders, opacity, display, parent, modal ...) and are applied to the
-- window every frame they change, so they can be authored in the scene file, edited in the
-- inspector and animated or scripted like any other node. Changes made by the player (resizing,
-- closing) are written back to the properties.
--
--   local tools = world:create('Window', { title = 'Tools', width = 320, height = 480, scene = 'toolsPanel' })
--   tools:connect('closed', function() print('tools closed') end)
--   tools.title = 'Tools (2)'                -- applied on the next update
--
-- With `scene` set, that scene runs in the window (see katsa.scene.open, `fps`, `console`).
-- Without it the node draws the window itself: connect to `draw` and use katsa.graphics (the
-- window is the render target); window events arrive as signals named like the katsa callbacks
-- (`mousepressed`, `keypressed`, `resize` ...). A close request is a `closeRequested` signal when
-- something is connected to it (set `open = false` to close), otherwise the window just closes.
local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
local Node = require('./baseNode')
local Tables = require('../../core.tables')

local Window = Node.define('Window', 'Node')

Window.propertySchema = {
    open = { default = true, hint = 'The window exists while this is on; closing it with the title bar turns it off.' },
    title = { default = 'Window', hint = 'Text in the title bar and the taskbar.' },
    width = { default = 640, min = 1, hint = 'Client width in window units. Follows the window when the player resizes it.' },
    height = { default = 480, min = 1, hint = 'Client height in window units.' },
    centered = { default = true, hint = 'Place the window in the middle of its display; off uses x and y.' },
    x = { default = 0, hint = 'Left edge in desktop pixels.', visibleWhen = { key = 'centered', equals = false } },
    y = { default = 0, hint = 'Top edge in desktop pixels.', visibleWhen = { key = 'centered', equals = false } },
    display = { default = 1, min = 1, hint = 'Display the window opens on (1 = first).' },
    resizable = { default = true, hint = 'The player can drag the edges.' },
    borderless = { default = false, hint = 'Hide the title bar and the frame.' },
    alwaysOnTop = { default = false, hint = 'Keep the window above the others.' },
    fullscreen = { default = false, hint = 'Desktop fullscreen for this window.' },
    opacity = { default = 1, min = 0, max = 1, hint = 'Whole-window opacity.' },
    minWidth = { default = 0, min = 0, hint = 'Smallest width the player can resize to (0 = none).' },
    minHeight = { default = 0, min = 0, hint = 'Smallest height the player can resize to (0 = none).' },
    parentWindow = {
        default = nil,
        kind = 'node',
        nodeClass = 'Window',
        hint = 'Window that owns this one: it stays above it and closes with it. Empty = the main window.',
    },
    modal = { default = false, hint = 'While open, blocks the input of the parent window.' },
    quitOnClose = { default = false, hint = 'Closing this window ends the program.' },
    windowId = { default = '', hint = 'Id for katsa.window.get(id) and messages. Empty = the node name.' },
    scene = { default = '', hint = 'Scene id, folder or package to run in the window. Empty = the node draws it (draw signal).' },
    fps = { default = 60, min = 1, max = 1000, hint = 'Most frames per second this window draws (it has no vertical sync of its own).' },
    console = { default = false, hint = 'Open a system console for this window (see console = true in conf.lua).' },
    clearColor = { default = { 0.03, 0.04, 0.06, 1 }, hint = 'Background of a scene-less window, r g b a in 0..1.' },
}

Window.computed = {
    focused = {
        get = function(self)
            local window = rawget(self, '_window')
            return window ~= nil and window:isOpen() and window:isFocused()
        end,
    },
}
Window.propertySchema.focused = { readOnly = true, get = Window.computed.focused.get }

local DEFAULTS = Tables.copyAuthored

-- What each property does to a live window. `keys` are compared with what was applied last.
local SYNC = {
    { keys = { 'title' }, apply = function(w, n) w:setTitle(n.title) end },
    { keys = { 'width', 'height' }, apply = function(w, n) w:setSize(n.width, n.height) end },
    { keys = { 'resizable' }, apply = function(w, n) w:setResizable(n.resizable) end },
    { keys = { 'borderless' }, apply = function(w, n) w:setBorderless(n.borderless) end },
    { keys = { 'alwaysOnTop' }, apply = function(w, n) w:setAlwaysOnTop(n.alwaysOnTop) end },
    { keys = { 'fullscreen' }, apply = function(w, n) w:setFullscreen(n.fullscreen) end },
    { keys = { 'opacity' }, apply = function(w, n) w:setOpacity(n.opacity) end },
    { keys = { 'minWidth', 'minHeight' }, apply = function(w, n) w:setMinimumSize(n.minWidth, n.minHeight) end },
    { keys = { 'visible' }, apply = function(w, n) w:setVisible(n.visible ~= false) end },
    { keys = { 'modal' }, apply = function(w, n) w:setModal(n.modal) end },
    { keys = { 'quitOnClose' }, apply = function(w, n) w:setQuitOnClose(n.quitOnClose) end },
    {
        keys = { 'centered', 'x', 'y' },
        apply = function(w, n)
            if n.centered then
                w:center()
            else
                w:setPosition(n.x, n.y)
            end
        end,
    },
    { keys = { 'display' }, apply = function(w, n) w:moveToDisplay(n.display) end },
    {
        keys = { 'parentWindow' },
        apply = function(w, n)
            local parent = n.parentWindow
            w:setParent(parent and rawget(parent, '_window') or nil)
        end,
    },
}

function Window.initialize(self)
    for key, descriptor in pairs(Window.propertySchema) do
        if rawget(self, key) == nil and descriptor.default ~= nil then
            self[key] = DEFAULTS(descriptor.default)
        end
    end
    self._applied = {}
    self._elapsed = 0
end

function Window.mount(world, properties, parent)
    local node = Node.new(properties.className or 'Window', properties, parent)
    node._world = world
    node:setProcess(true)
    node:onDestroy(function()
        node:_close()
    end)
    return node
end

-- The window as katsa.window object, nil while closed.
function Window:getWindow()
    local window = rawget(self, '_window')
    return window and window:isOpen() and window or nil
end

-- The host of the scene running in the window, nil without a scene.
function Window:getHost()
    local window = self:getWindow()
    return window and window:getHost() or nil
end

local function windowId(self)
    return (self.windowId ~= '' and self.windowId) or self.name
end

function Window:_create()
    local flags = {
        title = self.title,
        resizable = self.resizable,
        borderless = self.borderless,
        alwaysontop = self.alwaysOnTop,
        hidden = self.visible == false,
        id = windowId(self),
    }
    -- Several nodes can share a name; only the first gets it as the window id.
    if flags.id and katsa.window.get(flags.id) then
        flags.id = nil
    end
    if not self.centered then
        flags.x, flags.y = self.x, self.y
    end
    local parent = self.parentWindow
    flags.parent = parent and rawget(parent, '_window') or nil
    local window, message = katsa.window.create(self.width, self.height, flags)
    if not window then
        katsa.log.warn('Window ' .. tostring(self.name) .. ' could not be opened: ' .. tostring(message), 'window')
        self.open = false
        return
    end
    self._window, self._applied = window, {}
    for _, entry in ipairs(SYNC) do
        for _, key in ipairs(entry.keys) do
            self._applied[key] = rawget(self, key)
        end
    end
    -- Not creation flags: applied once now.
    window:setModal(self.modal):setQuitOnClose(self.quitOnClose):setMinimumSize(self.minWidth, self.minHeight)
    if self.opacity ~= 1 then
        window:setOpacity(self.opacity)
    end
    if self.fullscreen then
        window:setFullscreen(true)
    end
    if self.centered then
        window:center()
    end
    if self.display > 1 then
        window:moveToDisplay(self.display)
    end
    self._applied.display = self.display
    if self.scene ~= '' then
        self._scene = self.scene
        local ok, host = pcall(window.runScene, window, self.scene, { fps = self.fps, console = self.console or nil })
        if not ok then
            katsa.log.warn('Window ' .. tostring(self.name) .. ': ' .. tostring(host), 'window')
            self._scene = nil
        end
    else
        window:setListener(function(name, ...)
            self:_event(name, ...)
        end)
    end
    self:emit('opened', window)
end

function Window:_event(name, ...)
    if name == 'close' then
        if self:hasConnections('closeRequested') then
            self:emit('closeRequested')
            local current = rawget(self, '_window')
            if current then
                current._record.closeRequested = false
            end
        else
            self.open = false
        end
        return
    end
    self:emit(name, ...)
end

function Window:_close()
    local window = rawget(self, '_window')
    self._window, self._scene = nil, nil
    if window and window:isOpen() then
        local host = window:getHost()
        if host then
            host:close()
        else
            window:setListener(nil)
            window:close()
        end
    end
end

-- Pushes changed properties to the window and reads what the player changed back.
function Window:_sync(window)
    local applied = self._applied
    for _, entry in ipairs(SYNC) do
        local changed = false
        for _, key in ipairs(entry.keys) do
            if rawget(self, key) ~= applied[key] then
                changed = true
            end
        end
        if changed then
            for _, key in ipairs(entry.keys) do
                applied[key] = rawget(self, key)
            end
            entry.apply(window, self)
        end
    end
    if self.display ~= applied.display then
        applied.display = self.display
        window:moveToDisplay(self.display)
    end
    -- The player resized the window: the properties follow.
    local width, height = window:getSize()
    if width ~= applied.width or height ~= applied.height then
        applied.width, applied.height = width, height
        self.width, self.height = width, height
        self:emit('resized', width, height)
    end
end

function Window:_draw(window, dt)
    self._elapsed = self._elapsed + dt
    if self._elapsed < 1 / self.fps or self.visible == false then
        return
    end
    self._elapsed = 0
    window:draw(function()
        local color = self.clearColor
        katsa.graphics.clear(color[1], color[2], color[3], color[4])
        self:emit('draw', window)
    end)
end

function Window:update(dt)
    local window = rawget(self, '_window')
    if window and not window:isOpen() then
        -- Closed from outside (a scene, the platform): the node follows.
        self._window, self._scene = nil, nil
        window = nil
        if self.open then
            self.open = false
        end
        self:emit('closed')
    end
    if self.open and not window then
        self:_create()
        window = rawget(self, '_window')
        if not window then
            return
        end
    elseif not self.open and window then
        self:_close()
        self:emit('closed')
        return
    end
    if not window then
        return
    end
    if self.scene ~= (self._scene or '') then
        -- Another scene: the window is reopened with it.
        self:_close()
        self:_create()
        return
    end
    self:_sync(window)
    if not self._scene then
        self:_draw(window, dt)
    end
end

return Window
