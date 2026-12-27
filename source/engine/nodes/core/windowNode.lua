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
--   tools.closed:connect(function() print('tools closed') end)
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
local WindowSchema = require('./windowSchema')
local Sync = require('./windowSync')
local Signals = require('./signals')

local Window = Node.define('Window', 'Node')
Signals.declare(Window, {
    'opened',
    'closeRequested',
    'closed',
    'resized',
    'draw',
    'focusChanged',
    'visibilityChanged',
    'mousepressed',
    'mousemoved',
    'mousereleased',
    'wheelmoved',
    'touchpressed',
    'touchmoved',
    'touchreleased',
    'textinput',
    'keypressed',
    'keyreleased',
    'filedropped',
    'gamepadadded',
    'gamepadremoved',
    'gamepadpressed',
    'gamepadreleased',
    'gamepadaxis',
})

-- The katsa event names that would clash with a property or a method of the window are signalled
-- under another name; 'resize' is the `resized` signal.
local SIGNAL_OF_EVENT = { focus = 'focusChanged', visible = 'visibilityChanged' }

-- A disabled window is frozen, not closed: its update still runs to apply that (see update).
Window.runsWhenDisabled = true
-- Widgets created with a Window as parent go into its UI (see World3D:create).
Window.hostsWindowUI = true

require('./properties').define(Window, WindowSchema.properties)
Window.computed = WindowSchema.computed

local DEFAULTS = Tables.copyAuthored
local SYNC, contentOptions = Sync.entries, Sync.contentOptions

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
    if self.contentWidth > 0 or self.contentMode ~= 'Disabled' or self.contentFactor ~= 1 then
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
    Signals.emit(self, 'opened', window)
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
        if Signals.has(self, 'closeRequested') then
            Signals.emit(self, 'closeRequested')
            local current = rawget(self, '_window')
            if current then
                current._record.closeRequested = false
            end
        else
            self.open = false
        end
        return
    end
    Signals.emit(self, SIGNAL_OF_EVENT[name] or name, ...)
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
        Signals.emit(self, 'resized', self.width, self.height)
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
    if ui and not self._dirty and not Signals.has(self, 'draw') then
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
        Signals.emit(self, 'draw', window)
    end)
    -- Drawing lays the UI out, which bumps its revision: remember the one that was drawn.
    if ui then
        self._revision = ui.revision
    end
end

-- Watches the OS window: when the user closes it, the node forgets the window and its scene.
function Window:update(dt)
    local window = rawget(self, '_window')
    if window and not window:isOpen() then
        -- Closed from outside (a scene, the platform): the node follows.
        self._window, self._scene = nil, nil
        window = nil
        if self.open ~= false then
            self.open = false
        end
        Signals.emit(self, 'closed')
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
        Signals.emit(self, 'closed')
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
