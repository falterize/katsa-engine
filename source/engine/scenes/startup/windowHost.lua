-- The scenes of one window: a scene manager plus everything that turns what the window receives
-- into scene calls. The main window and every other window use the same code, so a scene behaves
-- the same wherever it runs: pointer, touch, wheel, keyboard, text, controllers, focus, visibility,
-- resizing, dropped files and close requests all reach it through `handle`.
--
--   local host = katsa.window.get('tools'):runScene('menu', { fps = 60 })
--   host:getScene(), host:isOpen(), host:close()
--
-- The main window's host wraps the program's own manager (see Bootstrap) and is stepped by the
-- frame loop. Another window's host steps itself from `WindowHost.updateAll`, at most `fps` times
-- per second, and presents its own frame. Everything shares the main window's GL context and
-- resource caches; only the target window differs.
local Runtime = require('../../core.loop.runtime')
local Manager = require('../../core.loop.sceneManager')
local WindowFailure = require('./windowFailure')
local Display = require('source.katsa.host.displayDpi')

local WindowHost = {}
WindowHost.__index = WindowHost

local hosts = {} -- hosts of windows other than the main one
local mainHost

local DEFAULT_FPS = 60

-- Hosts of the windows that have focus; controllers and shortcuts go there.
local function focusedHost()
    for _, host in ipairs(hosts) do
        if host.window._record.focus then
            return host
        end
    end
    return mainHost
end

--------------------------------------------------------------------------------------------------
-- Events: name -> function(host, ...), the names of the katsa callbacks.

local EVENTS = {}

-- Breadcrumbs: when a run is killed, the last lines of logs/previous.log say what it was doing.
function EVENTS.touchpressed(host, id, x, y)
    katsa.log.write('log', ('touch down %s at %.0f,%.0f'):format(tostring(id), x, y), 'input')
    host.manager:dispatch('pointerpressed', id, x, y)
    katsa.log.write('log', 'touch down handled', 'input')
end

function EVENTS.touchmoved(host, id, x, y, dx, dy)
    host.manager:dispatch('pointermoved', id, x, y, dx, dy)
end

function EVENTS.touchreleased(host, id, x, y)
    katsa.log.write('log', ('touch up %s'):format(tostring(id)), 'input')
    host.manager:dispatch('pointerreleased', id, x, y)
    katsa.log.write('log', 'touch up handled', 'input')
end

function EVENTS.mousepressed(host, x, y, button, istouch)
    if not istouch then
        host.manager:dispatch('mousebutton', button, true)
        if button == 1 then
            host.manager:dispatch('pointerpressed', 'mouse', x, y)
        end
    end
end

function EVENTS.mousemoved(host, x, y, dx, dy, istouch)
    if not istouch then
        host.manager:dispatch('pointermoved', 'mouse', x, y, dx, dy)
    end
end

function EVENTS.mousereleased(host, x, y, button, istouch)
    if not istouch then
        host.manager:dispatch('mousebutton', button, false)
        if button == 1 then
            host.manager:dispatch('pointerreleased', 'mouse', x, y)
        end
    end
end

function EVENTS.wheelmoved(host, x, y)
    host.manager:dispatch('wheelmoved', x, y)
end

function EVENTS.textinput(host, text)
    host.manager:dispatch('textinput', text)
end

function EVENTS.keyreleased(host, key)
    host.manager:dispatch('keyreleased', key)
end

function EVENTS.keypressed(host, key, scancode, isrepeat)
    if isrepeat and not katsa.keyboard.acceptsRepeat() then
        return
    end
    -- F11 toggles fullscreen in every scene (desktop only; Alt+Enter does too): the window the
    -- scene is in, since the handler runs aimed at it.
    if
        key == 'f11'
        or key == 'return' and (katsa.keyboard.isDown('lalt') or katsa.keyboard.isDown('ralt'))
    then
        if katsa.window.toggleFullscreen then
            katsa.window.toggleFullscreen()
        end
        return
    end
    host.manager:dispatch('keypressed', key)
end

function EVENTS.gamepadadded(host, id)
    host.manager:dispatch('gamepadadded', katsa.gamepad.get(id))
end

function EVENTS.gamepadremoved(host, id)
    host.manager:dispatch('gamepadremoved', katsa.gamepad.forget(id))
end

function EVENTS.gamepadpressed(host, id, button)
    host.manager:dispatch('gamepadpressed', katsa.gamepad.get(id), button)
end

function EVENTS.gamepadreleased(host, id, button)
    host.manager:dispatch('gamepadreleased', katsa.gamepad.get(id), button)
end

function EVENTS.gamepadaxis(host, id, axis, value)
    host.manager:dispatch('gamepadaxis', katsa.gamepad.get(id), axis, value)
end

function EVENTS.focus(host, focused)
    if host.hooks.focus and host.hooks.focus(host, focused) == false then
        return
    end
    host.focused, host.dirty = focused, true
    host.manager:focus(host.focused and host.visible)
end

function EVENTS.visible(host, visible)
    if host.hooks.visible and host.hooks.visible(host, visible) == false then
        return
    end
    host.visible, host.dirty = visible, true
    host.manager:focus(host.focused and host.visible)
end

function EVENTS.resize(host, width, height)
    if host.hooks.resize then
        host.hooks.resize(host, width, height)
    end
    host.width, host.height = width, height
    -- The compositor may drop the old contents while the size changes: draw a few frames.
    host.dirty, host.redraw = true, 4
    for _, scene in ipairs(host.manager.stack) do
        if scene.input then
            scene.input:reset()
        end
        if scene.resize then
            scene:resize(width, height)
        end
    end
end

-- A file dropped on the window: a scene that takes files itself sets `katsa.dropHandler`.
function EVENTS.filedropped(host, path)
    if host.hooks.filedropped then
        return host.hooks.filedropped(host, path)
    end
    if katsa.dropHandler then
        katsa.dropHandler(path)
    end
end

-- The user closed the window. A scene may refuse (its `quit` returns true), as may `onClose`.
function EVENTS.close(host)
    local keep = host.manager:dispatch('quit') == true
        or host.options.onClose and host.options.onClose(host) == false
    if keep then
        host.window._record.closeRequested = false
    else
        local quit = host.window:getQuitOnClose()
        host:close()
        if quit and not host.window:isMain() then
            katsa.event.quit()
        else
            -- A hidden main window that no longer quits on close: the last window going away ends it.
            local main = katsa.window.get('main')
            local open = false
            for _, other in ipairs(katsa.window.getWindows()) do
                open = open or other ~= host.window and other:isVisible()
            end
            if main and not main:isVisible() and not open then
                katsa.event.quit()
            end
        end
    end
end

WindowHost.EVENTS = EVENTS

--------------------------------------------------------------------------------------------------

local function build(window, manager, options, hooks)
    local self = setmetatable({
        window = window,
        manager = manager,
        options = options or {},
        hooks = hooks or {},
        focused = true,
        visible = true,
        accumulated = 0,
        interval = 1 / ((options and options.fps) or DEFAULT_FPS),
        clearColor = options and options.clearColor or { 0.03, 0.04, 0.06, 1 },
    }, WindowHost)
    window._record.host = self
    return self
end

-- The host of the main window around the program's own manager. `hooks` adds what only the main
-- window does (frame reuse flags, the session marker, headless servers): focus, visible, resize
-- and filedropped, each called first and able to return false to take the event over.
function WindowHost.attach(manager, hooks)
    mainHost = build(katsa.window.get('main'), manager, {}, hooks)
    return mainHost
end

-- Opens `source` (a scene id, folder or package, as for the main scene) in `window`.
-- options: fps (refresh ceiling, default 60), clearColor, onClose(host) -> false keeps it open,
-- onError(host, message) -> false closes the window after a scene error (else it shows the report),
-- manager (options for the scene manager).
function WindowHost.open(window, source, options)
    options = options or {}
    assert(window:isOpen(), 'The window is closed')
    assert(Runtime.createScene, 'Scene windows need the scene bootstrap')
    if window:isMain() then
        assert(mainHost, 'The main window has no scene manager yet')
        assert(mainHost.manager:switch(Runtime.createScene, source))
        return mainHost
    end
    local manager = Manager.new(options.manager)
    manager.sceneFactory, manager.startScene = Runtime.createScene, source
    local self = build(window, manager, options)
    window:setListener(function(name, ...)
        self:handle(name, ...)
    end)
    local scene, message
    self:aimed(function()
        manager.focused = true
        scene, message = manager:switch(Runtime.createScene, source)
        self.width, self.height = katsa.graphics.getDimensions()
    end)
    if not scene then
        self:close()
        error('Window scene failed: ' .. tostring(message), 0)
    end
    self.visible = window._record.visible ~= false
    hosts[#hosts + 1] = self
    self:openConsole()
    return self
end

-- Runs `fn` with the window's GL target bound and the platform aimed at it.
function WindowHost:aimed(fn)
    return katsa.graphics.withWindow(self.window._record, fn)
end

function WindowHost:getScene()
    return self.manager.stack[#self.manager.stack]
end

function WindowHost:isOpen()
    return not self.closed and self.window:isOpen()
end

function WindowHost:getWindow()
    return self.window
end

-- Freezes or thaws the window: a frozen window does not update or draw its scenes and takes no
-- input (it keeps its last frame and answers close requests), so it costs nothing.
function WindowHost:setFrozen(frozen)
    self.frozen = frozen == true
    if not self.frozen then
        self.dirty = true
    end
end

-- What a modal window above this one holds back: input, not focus or sizing.
local INPUT = {
    touchpressed = true,
    touchmoved = true,
    touchreleased = true,
    mousepressed = true,
    mousemoved = true,
    mousereleased = true,
    wheelmoved = true,
    textinput = true,
    keypressed = true,
    keyreleased = true,
}

-- Gives an event of the window to the scenes. The name is the katsa callback's.
function WindowHost:handle(name, ...)
    if self.closed then
        return
    end
    if self.frozen and INPUT[name] then
        return
    end
    if INPUT[name] then
        local blocked, modal = self.window:isBlocked()
        if blocked then
            if name == 'mousepressed' or name == 'touchpressed' then
                modal:focus()
            end
            return
        end
    end
    if self.failure then
        if WindowFailure.handle(self, name, ...) then
            self:close()
        end
        return
    end
    local event = EVENTS[name]
    if event then
        return event(self, ...)
    end
end

-- One update and one frame of the scene of another window, at most `fps` times per second.
function WindowHost:step(dt)
    local record = self.window._record
    if self.closed or not record.raw or self.frozen then
        return
    end
    self.accumulated = self.accumulated + dt
    if self.accumulated < self.interval or record.visible == false then
        return
    end
    local step = math.min(self.accumulated, 0.1)
    self.accumulated = 0
    local manager = self.manager
    local ok, message = pcall(function()
        if self.failure then
            if self.dirty then
                katsa.graphics.drawToWindow(record, function()
                    WindowFailure.draw(self)
                end)
                self.dirty = false
            end
            return
        end
        -- A scene that says its picture did not change (idle UI) is not drawn again, as in the
        -- main window; resizing, focus and visibility changes ask for fresh frames.
        local scene = self:getScene()
        -- The window may have moved to a display with another scale (checked twice a second):
        -- the scenes are fitted again, as for a resize.
        self.scaleClock = (self.scaleClock or 0) + step
        if self.scaleClock >= 0.5 or not self.uiScale then
            self.scaleClock = 0
            local scale = self.window:call(Display.uiScale)
            if self.uiScale and scale ~= self.uiScale then
                self.dirty = true
            end
            self.uiScale = scale
            self.fittedScale = self.fittedScale or scale
        end
        local reuse = not self.dirty
            and not self.redraw
            and scene
            and scene.canReuseWindowFrame
            and scene:canReuseWindowFrame()
        if reuse then
            self:aimed(function()
                manager:update(step, step)
            end)
            return
        end
        katsa.graphics.drawToWindow(record, function()
            local width, height = katsa.graphics.getDimensions()
            if width ~= self.width or height ~= self.height or self.fittedScale ~= self.uiScale then
                self.fittedScale = self.uiScale
                EVENTS.resize(self, width, height)
            end
            manager:update(step, step)
            local color = self.clearColor
            katsa.graphics.clear(color[1], color[2], color[3], color[4])
            manager:draw()
            -- Closes the profiler's frame; without it a recording of this scene stays empty.
            manager.profiler:frame()
        end)
        self.dirty = false
        if self.redraw then
            self.redraw = self.redraw > 1 and self.redraw - 1 or nil
        end
    end)
    if not ok then
        manager.journal:record('Window scene', message, nil, 'windowHost.step')
        katsa.log.error('Window scene stopped: ' .. tostring(message), 'windowHost')
        -- `onError(host, message)` returning false closes the window as before; otherwise the
        -- window stays and shows the report.
        if self.options.onError and self.options.onError(self, message) == false then
            self:close()
        else
            self.failure, self.dirty = tostring(message), true
        end
    end
end

-- Whether this window gets a console window of its own: `console` in the options of `runScene`,
-- else the scene's `console` setting, else the project's (see Bootstrap).
function WindowHost:wantsConsole()
    if self.options.console ~= nil then
        return self.options.console == true
    end
    local scene = self:getScene()
    local setting = scene and scene.settings and scene.settings.console
    if setting ~= nil then
        return setting == true and Runtime.windowConsoles == true
    end
    return Runtime.windowConsoles == true
end

function WindowHost:openConsole()
    if self.console or not self:wantsConsole() then
        return
    end
    local console, reason = require('source.engine.debug.console.windowConsole').open(self.window)
    if console then
        self.console = console
    else
        katsa.log.warn('No console for this window: ' .. tostring(reason), 'window')
    end
end

-- Stops the scenes and closes the window (the main window's host only stops answering).
function WindowHost:close()
    if self.closed then
        return
    end
    self.closed = true
    for index, other in ipairs(hosts) do
        if other == self then
            table.remove(hosts, index)
            break
        end
    end
    local window = self.window
    if self.console then
        self.console:close()
        self.console = nil
    end
    if window:isMain() then
        return
    end
    pcall(function()
        self:aimed(function()
            self.manager:release()
        end)
    end)
    window:setListener(nil)
    window._record.host = nil
    if window:isOpen() then
        window:close()
    end
end

-- Called every frame by the bootstrap, after the main scene's update.
function WindowHost.updateAll(dt)
    for index = #hosts, 1, -1 do
        local host = hosts[index]
        if host then
            host:step(dt)
        end
    end
end

function WindowHost.closeAll()
    for index = #hosts, 1, -1 do
        hosts[index]:close()
    end
end

-- The host that gets events that belong to no window, such as controller buttons: the focused
-- window's, the main window's when none has focus.
function WindowHost.focused()
    return focusedHost()
end

-- Adds `window:runScene(source, options)` to every window, the main one included (there it
-- switches the program's scene).
function WindowHost.install()
    local WindowObject = require('source.katsa.core.window.object')
    -- katsa.scene.open(source, options): a scene in a window. options.window is a window or an
    -- id; without it a new window is made from width, height, title, id, parent, modal... (the
    -- flags of katsa.window.create). Returns the window's host.
    katsa.scene = katsa.scene or {}
    function katsa.scene.open(source, options)
        options = options or {}
        local window = options.window
        if type(window) ~= 'table' and window ~= nil then
            window = assert(katsa.window.get(window), 'No window with the id ' .. tostring(window))
        end
        if not window then
            local flags = {}
            for key, value in pairs(options) do
                flags[key] = value
            end
            window = assert(katsa.window.create(options.width or 960, options.height or 540, flags))
        end
        return window:runScene(source, options)
    end
    function WindowObject:runScene(source, options)
        return WindowHost.open(self, source, options)
    end
    function WindowObject:getHost()
        return self._record.host
    end
end

return WindowHost
