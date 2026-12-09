-- Every window is a full window: the main window and the ones made by create share one class, so
-- whatever katsa.window can do (including running a scene) every window can do.
local Module = {}

-- Functions of katsa.window that are about the set of windows, not about one window.
local GLOBAL = {
    setPlatform = true,
    onModeSet = true,
    setMode = true,
    isOpen = true,
    create = true,
    get = true,
    getIds = true,
    getWindows = true,
    broadcast = true,
    flushMessages = true,
    getCapabilities = true,
    with = true,
    current = true,
    deliver = true,
    close = true,
    moveWindows = true,
    getDisplayCount = true,
    getDisplayBounds = true,
    getDesktopSize = true,
    install = true,
}

function Module.run(self)
    local main = katsa.window.get('main')
    local other = assert(katsa.window.create(260, 160, { title = 'Parity', id = 'parity' }))
    local missing = {}
    for name, value in pairs(katsa.window) do
        if type(value) == 'function' and not GLOBAL[name] then
            if type(main[name]) ~= 'function' or type(other[name]) ~= 'function' then
                missing[#missing + 1] = name
            end
        end
    end
    table.sort(missing)
    self:check(
        #missing == 0,
        'Every katsa.window function is a method of every window: ' .. table.concat(missing, ', ')
    )
    for _, name in ipairs({
        'runScene',
        'draw',
        'call',
        'setListener',
        'getId',
        'isOpen',
        'close',
        'minimize',
        'focus',
        'setOwned',
    }) do
        self:check(
            type(main[name]) == 'function' and type(other[name]) == 'function',
            'Both kinds of window have ' .. name
        )
    end

    local mainTitle = main:getTitle()
    other:setTitle('Renamed')
    self:check(
        other:getTitle() == 'Renamed' and main:getTitle() == mainTitle,
        'A window has a title of its own'
    )
    self:check(katsa.window.current() == main, 'The main window is the current one by default')
    other:call(function()
        self:check(
            katsa.window.current() == other,
            'Inside a window call the current window is that window'
        )
        self:check(
            katsa.window.getTitle() == 'Renamed',
            'The plain calls act on the current window'
        )
    end)
    self:check(katsa.window.current() == main, 'The current window is restored afterwards')

    -- Events of another window arrive aimed at it.
    local seen
    other:setListener(function(name, ...)
        seen = { name, katsa.window.current() == other, ... }
    end)
    katsa.window.deliver(other._record.id, { 'keypressed', 'a', 'a', false })
    self:check(
        seen and seen[1] == 'keypressed' and seen[2] and seen[3] == 'a',
        'A window event reaches the listener of that window'
    )
    katsa.window.deliver(other._record.id, { 'close' })
    self:check(other:isCloseRequested(), 'A close request is remembered on the window')
    other:setListener(nil)

    -- A window with a scene handles every kind of event, and a scene can refuse to close.
    local scene = other:runScene('objects', { fps = 1000 })
    for _, event in ipairs({
        { 'touchpressed', 1, 10, 10 },
        { 'touchmoved', 1, 12, 12, 2, 2 },
        { 'touchreleased', 1, 12, 12 },
        { 'mousepressed', 5, 5, 1, false },
        { 'mousereleased', 5, 5, 1, false },
        { 'wheelmoved', 0, 1 },
        { 'textinput', 'x' },
        { 'focus', true },
        { 'visible', true },
        { 'resize', 300, 200 },
        { 'gamepadadded', 1 },
    }) do
        local ok, message = pcall(scene.handle, scene, unpack(event))
        if event[1] ~= 'gamepadadded' then
            self:check(ok, 'A window scene takes ' .. event[1] .. ': ' .. tostring(message))
        end
    end
    local top = scene:getScene()
    top.quit = function()
        return true
    end
    katsa.window.deliver(other._record.id, { 'close' })
    self:check(
        scene:isOpen() and not other:isCloseRequested(),
        'A scene that refuses to quit keeps its window open'
    )
    top.quit = nil
    katsa.window.deliver(other._record.id, { 'close' })
    self:check(not scene:isOpen() and not other:isOpen(), 'Closing a window closes its scene')

    -- Messages, parents, modality and scenes opened by katsa.scene.open.
    local first = assert(katsa.window.create(200, 120, { title = 'First', id = 'first' }))
    local child =
        assert(katsa.window.create(200, 120, { title = 'Child', parent = 'first', modal = true }))
    local got = {}
    first:on('hello', function(...)
        got[#got + 1] = { current = katsa.window.current() == first, ... }
    end)
    child:send('nobody', 1)
    first:send('hello', 'a', 2)
    katsa.window.flushMessages()
    self:check(
        #got == 1 and got[1][1] == 'a' and got[1][2] == 2 and got[1].current,
        'A message is delivered inside the receiving window'
    )
    local seenOthers = 0
    child:on('all', function()
        seenOthers = seenOthers + 1
    end)
    katsa.window.broadcast('all')
    katsa.window.flushMessages()
    self:check(seenOthers == 1, 'A broadcast reaches the other windows')
    self:check(
        child:getParent() == first and first:getChildren()[1] == child,
        'A window knows its parent and its children'
    )
    self:check(first:isBlocked() and not child:isBlocked(), 'A modal window blocks its parent')
    first:setParent(nil)
    self:check(first:getParent() == main, 'A window without a parent belongs to the main window')
    local cycle = pcall(first.setParent, first, child)
    self:check(not cycle, 'A window cannot take its own child as parent')
    first:close()
    self:check(not child:isOpen() and not first:isOpen(), 'Closing a parent closes its children')
    self:check(not main:isBlocked(), 'Nothing blocks the main window afterwards')
    local capabilities = katsa.window.getCapabilities()
    self:check(
        capabilities.multipleWindows == true and type(capabilities.videoDriver) == 'string',
        'The window capabilities are reported'
    )
    local opened =
        katsa.scene.open('objects', { width = 300, height = 200, title = 'Opened', id = 'opened' })
    self:check(
        opened:isOpen() and katsa.window.get('opened') == opened:getWindow(),
        'katsa.scene.open makes a window and runs the scene in it'
    )
    opened:close()

    -- Log tagging, the console command lines, modal input blocking and quitOnClose.
    local logged = assert(katsa.window.create(200, 120, { title = 'Logged', id = 'logged' }))
    logged:call(function()
        katsa.log.write('log', 'window-tag-probe', 'test')
    end)
    self:check(
        #katsa.log.entries(nil, 'window-tag-probe', logged:getKey()) == 1,
        'A log entry remembers its window'
    )
    self:check(
        #katsa.log.entries(nil, 'window-tag-probe', main:getKey()) == 0,
        'Another window does not see that entry'
    )
    local WindowConsole = require('source.engine.debug.console.windowConsole')
    local windows = WindowConsole.commands('Windows', "It's", 'C:/a b/log.txt')
    self:check(
        windows[1].command[1] == 'powershell'
            and windows[1].command[#windows[1].command]:find("It''s", 1, true),
        'The Windows console is a titled PowerShell'
    )
    local linux = WindowConsole.commands('Linux', 'Probe', '/tmp/x y.log')
    self:check(
        #linux >= 2 and linux[1].command[3] == 'Probe',
        'The Linux console tries terminal emulators'
    )
    local blocker =
        assert(katsa.window.create(200, 120, { title = 'Blocker', id = 'blocker', modal = true }))
    self:check(
        main:isBlocked() and not blocker:isBlocked(),
        'A modal window blocks the main window'
    )
    blocker:close()
    self:check(not main:isBlocked(), 'Closing the modal window frees the main window')
    logged:close()

    local viaMain = main:runScene('objects')
    self:check(
        viaMain == main:getHost() and viaMain:getScene() ~= nil,
        'The main window runs a scene through the same call'
    )
end

return Module
