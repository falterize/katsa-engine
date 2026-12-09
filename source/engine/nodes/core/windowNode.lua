-- Window: an operating-system window as a node. The window exists while `open` is true and its
-- node is alive; destroying the node closes it. As for UI elements, `visible = false` hides the
-- window (its scene keeps running) and `enabled = false` freezes it: the scene is neither updated
-- nor drawn and takes no input, the window keeps its last frame and costs nothing. Properties are the settings of katsa.window
-- (title, size, position, borders, opacity, display, parent, modal ...) and are applied to the
-- window every frame they change, so they can be authored in the scene file, edited in the
-- inspector and animated or scripted like any other node. Changes made by the player (resizing,
-- closing) or by code (katsa.window calls) are written back to the properties.
--
-- `Window.view(window)` makes the same node for a window that already exists (the main window, or
-- one made from code): it opens and closes nothing, it shows and edits that window. The editor's
-- Explorer uses it to list every window (editor/tree/windowRows.lua).
--
--   local tools = world:create('Window', { title = 'Tools', width = 320, height = 480, scene = 'toolsPanel' })
--   tools:connect('closed', function() print('tools closed') end)
--   tools.title = 'Tools (2)'                -- applied on the next update
--
-- Without `scene` the window has a UI of its own: the node's `ui` child (a World2D named UI), drawn
-- into the window at scale 1 with the window's size as its layout size. Create widgets with the
-- node as parent (`world:create('Frame', { ... }, windowNode)`) or under `windowNode.ui.content`;
-- they get pointer, wheel and text input like a scene's UI, and the node's own signals still fire.
--
-- With `scene` set, that scene runs in the window (see katsa.scene.open, `fps`, `console`).
-- Without it the node draws the window itself: connect to `draw` and use katsa.graphics (the
-- window is the render target); window events arrive as signals named like the katsa callbacks
-- (`mousepressed`, `keypressed`, `resize` ...). A close request is a `closeRequested` signal when
-- something is connected to it (set `open = false` to close), otherwise the window just closes.
local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
local Node = require('./baseNode')
local Tables = require('../../core.util.tables')
local WindowInput = require('../../ui.scene.windowInput')
local Display = require('source.katsa.host.displayDpi')
local ContentScale = require('../../components.media.contentScale')

local Window = Node.define('Window', 'Node')

-- Views of existing windows hide what only a window made by this node can do.
local function owned(node)
    return not rawget(node, '_view')
end

local function notMain(node)
    return not rawget(node, '_main')
end

-- A disabled window is frozen, not closed: its update still runs to apply that (see update).
Window.runsWhenDisabled = true
-- Widgets created with a Window as parent go into its UI (see World3D:create).
Window.hostsWindowUI = true

Window.propertySchema = {
    open = {
        default = true,
        hint = 'The window exists while this is on; turn it off to close it. Closing the window '
            .. 'with its title bar turns it off.',
        visibleWhen = notMain,
    },
    enabled = {
        default = true,
        hint = 'Off freezes the window: its scene is not updated or drawn and gets no input, the '
            .. 'window keeps its last frame. Use visible to hide it.',
        visibleWhen = notMain,
    },
    title = { default = 'Window', hint = 'Text in the title bar and the taskbar.' },
    width = {
        default = 640,
        min = 1,
        hint = 'Client width in window units. Follows the window when the player resizes it.',
    },
    height = { default = 480, min = 1, hint = 'Client height in window units.' },
    centered = {
        default = true,
        hint = 'Place the window in the middle of its display; off uses x and y.',
    },
    x = {
        default = 0,
        hint = 'Left edge in desktop pixels.',
        visibleWhen = { key = 'centered', equals = false },
    },
    y = {
        default = 0,
        hint = 'Top edge in desktop pixels.',
        visibleWhen = { key = 'centered', equals = false },
    },
    display = { default = 1, min = 1, hint = 'Display the window opens on (1 = first).' },
    resizable = { default = true, hint = 'The player can drag the edges.' },
    borderless = { default = false, hint = 'Hide the title bar and the frame.' },
    alwaysOnTop = { default = false, hint = 'Keep the window above the others.' },
    fullscreen = { default = false, hint = 'Desktop fullscreen for this window.' },
    opacity = { default = 1, min = 0, max = 1, hint = 'Whole-window opacity.' },
    minWidth = {
        default = 0,
        min = 0,
        hint = 'Smallest width the player can resize to (0 = none).',
    },
    minHeight = {
        default = 0,
        min = 0,
        hint = 'Smallest height the player can resize to (0 = none).',
    },
    parentWindow = {
        default = nil,
        kind = 'node',
        nodeClass = 'Window',
        visibleWhen = notMain,
        hint = 'Window that owns this one: it stays above it and closes with it. Empty = the main window.',
    },
    modal = {
        default = false,
        hint = 'While open, blocks the input of the parent window.',
        visibleWhen = notMain,
    },
    quitOnClose = {
        default = false,
        hint = 'Closing this window ends the program (on by default for the main window; with it off, closing the main window only hides it).',
    },
    windowId = {
        default = '',
        hint = 'Id for katsa.window.get(id) and messages. Empty = the node name.',
    },
    scene = {
        default = '',
        hint = 'Scene id, folder or package to run in the window. Empty = the node draws it (draw signal).',
        visibleWhen = owned,
    },
    uiScale = {
        default = 1,
        min = 0.25,
        max = 8,
        hint = 'Extra scale of the UI inside this window, on top of the display scale '
            .. '(which each window takes from the display it is on).',
        visibleWhen = owned,
    },
    contentWidth = {
        default = 0,
        min = 0,
        hint = 'Base width of the game in its own units (0 = none): the game is laid out and drawn at '
            .. 'this size and scaled into the window, like Godot content_scale_size.',
    },
    contentHeight = { default = 0, min = 0, hint = 'Base height of the game (see contentWidth).' },
    contentMode = {
        default = 'disabled',
        options = { 'disabled', 'canvasItems', 'viewport' },
        hint = 'disabled: no stretching; canvasItems: the base size is stretched and drawn at the '
            .. 'window resolution (sharp); viewport: the game is drawn at the base size and that '
            .. 'picture is scaled (pixel art).',
    },
    contentFilter = {
        default = 'nearest',
        options = { 'nearest', 'linear' },
        hint = 'How the picture is scaled into the window (viewport mode).',
        visibleWhen = { key = 'contentMode', equals = 'viewport' },
    },
    contentLayoutScale = {
        default = 1,
        min = 0.01,
        max = 16,
        hint = 'Multiplies the scale of the UI layout inside the content: the UI is laid out in '
            .. 'size / this units. Use 1 / pixelation to keep a full-size layout in a coarse '
            .. 'picture. Not the same as uiScale, which makes the window UI larger on screen.',
        visibleWhen = { key = 'contentMode', oneOf = { 'canvasItems', 'viewport' } },
    },
    contentDisplayScale = {
        default = false,
        hint = 'Keep the display scale (Windows display scaling) for the layout of the content, as '
            .. 'an ordinary window does; off makes the units of the content its own.',
        visibleWhen = { key = 'contentMode', oneOf = { 'canvasItems', 'viewport' } },
    },
    fps = {
        default = 60,
        min = 1,
        max = 1000,
        hint = 'Most frames per second this window draws (it has no vertical sync of its own).',
        visibleWhen = owned,
    },
    console = {
        default = false,
        hint = 'Open a system console for this window (see console = true in conf.lua).',
        visibleWhen = owned,
    },
    clearColor = {
        default = { 0.03, 0.04, 0.06, 1 },
        hint = 'Background of a scene-less window, r g b a in 0..1.',
        visibleWhen = owned,
    },
}

local STRETCHED = { key = 'contentMode', oneOf = { 'canvasItems', 'viewport' } }
for key, descriptor in
    pairs(ContentScale.descriptors({
        contentAspect = { visibleWhen = STRETCHED },
        contentScaleMode = { visibleWhen = STRETCHED },
        contentFactor = {
            hint = 'Zooms the content: the game sees a size divided by it (disabled mode: one unit is '
                .. 'this many pixels).',
        },
    }))
do
    Window.propertySchema[key] = descriptor
end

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

local function contentOptions(n)
    return {
        width = n.contentWidth,
        height = n.contentHeight,
        mode = n.contentMode,
        aspect = n.contentAspect,
        scaleMode = n.contentScaleMode,
        factor = n.contentFactor,
        filter = n.contentFilter,
        layoutScale = n.contentLayoutScale,
        displayScale = n.contentDisplayScale,
    }
end

-- What each property does to a live window. `keys` are compared with what was applied last.
local SYNC = {
    {
        keys = { 'title' },
        apply = function(w, n)
            w:setTitle(n.title)
        end,
        read = function(w)
            return { title = w:getTitle() }
        end,
    },
    {
        keys = { 'width', 'height' },
        apply = function(w, n)
            w:setSize(n.width, n.height)
        end,
        read = function(w)
            local width, height = w:getSize()
            return { width = width, height = height }
        end,
    },
    {
        keys = { 'resizable' },
        apply = function(w, n)
            w:setResizable(n.resizable)
        end,
        read = function(w)
            return { resizable = w:isResizable() }
        end,
    },
    {
        keys = { 'borderless' },
        apply = function(w, n)
            w:setBorderless(n.borderless)
        end,
        read = function(w)
            return { borderless = w:isBorderless() }
        end,
    },
    {
        keys = { 'alwaysOnTop' },
        apply = function(w, n)
            w:setAlwaysOnTop(n.alwaysOnTop)
        end,
    },
    {
        keys = { 'fullscreen' },
        apply = function(w, n)
            w:setFullscreen(n.fullscreen)
        end,
        read = function(w)
            return { fullscreen = w:isFullscreen() }
        end,
    },
    {
        keys = { 'opacity' },
        apply = function(w, n)
            w:setOpacity(n.opacity)
        end,
        read = function(w)
            return { opacity = w:getOpacity() }
        end,
    },
    {
        keys = { 'minWidth', 'minHeight' },
        apply = function(w, n)
            w:setMinimumSize(n.minWidth, n.minHeight)
        end,
        read = function(w)
            local width, height = w:getMinimumSize()
            return { minWidth = width, minHeight = height }
        end,
    },
    {
        keys = {
            'contentWidth',
            'contentHeight',
            'contentMode',
            'contentAspect',
            'contentScaleMode',
            'contentFactor',
            'contentFilter',
            'contentLayoutScale',
            'contentDisplayScale',
        },
        apply = function(w, n)
            w:setContentScale(contentOptions(n))
        end,
        read = function(w)
            local c = w:getContentScale()
            return {
                contentWidth = c.width,
                contentHeight = c.height,
                contentMode = c.mode,
                contentAspect = c.aspect,
                contentScaleMode = c.scaleMode,
                contentFactor = c.factor,
                contentFilter = c.filter,
                contentLayoutScale = c.layoutScale,
                contentDisplayScale = c.displayScale,
            }
        end,
    },
    {
        keys = { 'visible' },
        apply = function(w, n)
            w:setVisible(n.visible ~= false)
        end,
    },
    {
        keys = { 'enabled' },
        apply = function(w, n)
            local host = w:getHost()
            if host then
                host:setFrozen(n.enabled == false)
            end
        end,
    },
    {
        keys = { 'modal' },
        apply = function(w, n)
            w:setModal(n.modal)
        end,
        read = function(w)
            return { modal = w:isModal() }
        end,
    },
    {
        keys = { 'quitOnClose' },
        apply = function(w, n)
            w:setQuitOnClose(n.quitOnClose)
        end,
        read = function(w)
            return { quitOnClose = w:getQuitOnClose() }
        end,
    },
    {
        keys = { 'centered', 'x', 'y' },
        apply = function(w, n)
            if n.centered then
                w:center()
            else
                w:setPosition(n.x, n.y)
            end
        end,
        -- Only a view follows the position (the OS adds the frame's offset to a window it placed).
        viewRead = function(w)
            local x, y = w:getPosition()
            return { x = x, y = y }
        end,
    },
    {
        keys = { 'display' },
        apply = function(w, n)
            w:moveToDisplay(n.display)
        end,
    },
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
        if self[key] == nil and descriptor.default ~= nil then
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
    -- The window's own UI, unless a scene will fill the window.
    if (properties.scene or '') == '' then
        local width, height = node.width, node.height
        local ui = world:create('World2D', { name = 'UI', width = width, height = height }, node)
        ui._window = node
        rawset(node, 'ui', ui)
        rawset(node, '_input', WindowInput.new(ui))
    end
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
        katsa.log.warn(
            'Window ' .. tostring(self.name) .. ' could not be opened: ' .. tostring(message),
            'window'
        )
        self.open = false
        return
    end
    self._window, self._applied = window, {}
    window._record.node = self -- the Explorer lists this node for the window
    for _, entry in ipairs(SYNC) do
        for _, key in ipairs(entry.keys) do
            self._applied[key] = self[key]
        end
    end
    -- Not creation flags: applied once now.
    window
        :setModal(self.modal)
        :setQuitOnClose(self.quitOnClose)
        :setMinimumSize(self.minWidth, self.minHeight)
    if self.opacity ~= 1 then
        window:setOpacity(self.opacity)
    end
    if self.contentWidth > 0 or self.contentMode ~= 'disabled' or self.contentFactor ~= 1 then
        window:setContentScale(contentOptions(self))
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
        local ok, host = pcall(
            window.runScene,
            window,
            self.scene,
            { fps = self.fps, console = self.console or nil }
        )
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

-- Events that a modal window above this one holds back.
local BLOCKED = {
    mousepressed = true,
    mousemoved = true,
    mousereleased = true,
    wheelmoved = true,
    touchpressed = true,
    touchmoved = true,
    touchreleased = true,
    keypressed = true,
    keyreleased = true,
    textinput = true,
}

-- The UI takes the window's pointer, wheel and text events (positions are window units).
local function routeToUI(self, name, ...)
    local input = rawget(self, '_input')
    if not input then
        return
    end
    -- Pointer positions stay in window units: `ui:hit` divides by the UI scale itself.
    if name == 'mousepressed' then
        local x, y = ...
        input:press('mouse', x, y)
    elseif name == 'mousemoved' then
        local x, y = ...
        input:move('mouse', x, y)
    elseif name == 'mousereleased' then
        local x, y = ...
        input:release('mouse', x, y)
    elseif name == 'touchpressed' then
        local id, x, y = ...
        input:press(id, x, y)
    elseif name == 'touchmoved' then
        local id, x, y = ...
        input:move(id, x, y)
    elseif name == 'touchreleased' then
        local id, x, y = ...
        input:release(id, x, y)
    elseif name == 'wheelmoved' then
        input:wheel(...)
    elseif name == 'keypressed' then
        input:keypressed((...))
    elseif name == 'textinput' then
        input:textinput((...))
    end
end

function Window:_event(name, ...)
    if self.enabled == false and name ~= 'close' then
        return
    end
    if BLOCKED[name] then
        local window = rawget(self, '_window')
        if window and window:isBlocked() then
            return
        end
    end
    if name == 'resize' or name == 'visible' or name == 'focus' then
        self._dirty = true
    end
    routeToUI(self, name, ...)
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
    if window then
        window._record.node = nil
    end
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
            if self[key] ~= applied[key] then
                changed = true
            end
        end
        if changed then
            for _, key in ipairs(entry.keys) do
                applied[key] = self[key]
            end
            entry.apply(window, self)
        end
    end
    if self.display ~= applied.display then
        applied.display = self.display
        window:moveToDisplay(self.display)
    end
    self:_pull(window)
end

local function different(a, b)
    if type(a) == 'number' and type(b) == 'number' then
        return math.abs(a - b) > 1e-3
    end
    return a ~= b
end

-- What the player or the code changed in the window: the properties follow, so the node says what
-- the window is. (A view also follows the position.)
function Window:_pull(window)
    local applied = self._applied
    local resized = false
    for _, entry in ipairs(SYNC) do
        local read = entry.read or (rawget(self, '_view') and entry.viewRead)
        if read then
            for key, value in pairs(read(window)) do
                if different(value, applied[key]) then
                    applied[key] = value
                    self[key] = value
                    resized = resized or key == 'width' or key == 'height'
                end
            end
        end
    end
    if resized then
        self._dirty = true
        self:emit('resized', self.width, self.height)
    end
end

-- A node for a window that already exists (the main window, one made from code): shows and edits
-- it, never creates or closes it. Not part of any world; the editor's Explorer keeps these.
function Window.view(window)
    local node =
        Node.new('Window', { name = window:isMain() and 'Main window' or window:getTitle() })
    rawset(node, '_view', true)
    rawset(node, '_main', window:isMain() or nil)
    rawset(node, '_window', window)
    node.windowId = window:getId() or ''
    node.centered, node.display = false, 1
    node.visible = window:isVisible()
    node._applied = { visible = node.visible, centered = false, display = 1 }
    node:_pull(window)
    return node
end

-- Pushes the view's edits to its window and refreshes it. False once the window is gone.
function Window:syncView()
    local window = rawget(self, '_window')
    if not window or not window:isOpen() then
        return false
    end
    if self.open == false and not window:isMain() then
        local host = window:getHost()
        if host then
            host:close()
        else
            window:close()
        end
        return false
    end
    self:_sync(window)
    return true
end

function Window:_draw(window, dt)
    self._elapsed = self._elapsed + dt
    if self._elapsed < 1 / self.fps or self.visible == false then
        return
    end
    self._elapsed = 0
    local ui = rawget(self, 'ui')
    -- A UI that did not change and a window nobody asked to redraw keep their last frame; a
    -- `draw` listener paints every frame.
    local scale = ui and window:call(Display.uiScale) * self.uiScale
    if scale ~= self._scale then
        self._scale, self._dirty = scale, true
    end
    if ui and not self._dirty and not self:hasConnections('draw') then
        local revision = ui:changed()
        if revision == self._revision and not ui.animated then
            return
        end
    end
    self._dirty = nil
    window:draw(function()
        local color = self.clearColor
        katsa.graphics.clear(color[1], color[2], color[3], color[4])
        if ui then
            local width, height = katsa.graphics.getDimensions()
            local scale = Display.uiScale() * self.uiScale
            ui.width, ui.height = width / scale, height / scale
            ui.scale, ui.offsetX, ui.offsetY = scale, 0, 0
            ui:setDensity(scale * katsa.graphics.getDPIScale())
            ui:draw()
        end
        self:emit('draw', window)
    end)
    -- Drawing lays the UI out, which bumps its revision: remember the one that was drawn.
    if ui then
        self._revision = ui.revision
    end
end

function Window:update(dt)
    local window = rawget(self, '_window')
    if window and not window:isOpen() then
        -- Closed from outside (a scene, the platform): the node follows.
        self._window, self._scene = nil, nil
        window = nil
        if self.open ~= false then
            self.open = false
        end
        self:emit('closed')
    end
    local wanted = self.open ~= false
    if wanted and not window then
        self:_create()
        window = rawget(self, '_window')
        if not window then
            return
        end
    elseif not wanted and window then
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
    if not self._scene and self.enabled ~= false then
        self:_draw(window, dt)
    end
end

return Window
