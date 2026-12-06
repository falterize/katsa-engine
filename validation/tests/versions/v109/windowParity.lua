-- Every window is a full window: the main window and the ones made by create share one class, so
-- whatever katsa.window can do (including running a scene) every window can do.
local Module = {}

-- Functions of katsa.window that are about the set of windows, not about one window.
local GLOBAL = {
    setPlatform = true, onModeSet = true, setMode = true, isOpen = true, create = true, get = true,
    getIds = true, getWindows = true, with = true, current = true, deliver = true, close = true,
    moveWindows = true, getDisplayCount = true, getDisplayBounds = true, getDesktopSize = true,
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
    self:check(#missing == 0, 'Every katsa.window function is a method of every window: ' .. table.concat(missing, ', '))
    for _, name in ipairs({ 'runScene', 'draw', 'call', 'setListener', 'getId', 'isOpen', 'close', 'minimize', 'focus', 'setOwned' }) do
        self:check(type(main[name]) == 'function' and type(other[name]) == 'function', 'Both kinds of window have ' .. name)
    end

    local mainTitle = main:getTitle()
    other:setTitle('Renamed')
    self:check(other:getTitle() == 'Renamed' and main:getTitle() == mainTitle, 'A window has a title of its own')
    self:check(katsa.window.current() == main, 'The main window is the current one by default')
    other:call(function()
        self:check(katsa.window.current() == other, 'Inside a window call the current window is that window')
        self:check(katsa.window.getTitle() == 'Renamed', 'The plain calls act on the current window')
    end)
    self:check(katsa.window.current() == main, 'The current window is restored afterwards')

    -- Events of another window arrive aimed at it.
    local seen
    other:setListener(function(name, ...)
        seen = { name, katsa.window.current() == other, ... }
    end)
    katsa.window.deliver(other._record.id, { 'keypressed', 'a', 'a', false })
    self:check(seen and seen[1] == 'keypressed' and seen[2] and seen[3] == 'a', 'A window event reaches the listener of that window')
    katsa.window.deliver(other._record.id, { 'close' })
    self:check(other:isCloseRequested(), 'A close request is remembered on the window')
    other:setListener(nil)

    -- A window with a scene handles every kind of event, and a scene can refuse to close.
    local scene = other:runScene('objects', { fps = 1000 })
    for _, event in ipairs({
        { 'touchpressed', 1, 10, 10 }, { 'touchmoved', 1, 12, 12, 2, 2 }, { 'touchreleased', 1, 12, 12 },
        { 'mousepressed', 5, 5, 1, false }, { 'mousereleased', 5, 5, 1, false }, { 'wheelmoved', 0, 1 },
        { 'textinput', 'x' }, { 'focus', true }, { 'visible', true }, { 'resize', 300, 200 },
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
    self:check(scene:isOpen() and not other:isCloseRequested(), 'A scene that refuses to quit keeps its window open')
    top.quit = nil
    katsa.window.deliver(other._record.id, { 'close' })
    self:check(not scene:isOpen() and not other:isOpen(), 'Closing a window closes its scene')

    local viaMain = main:runScene('objects')
    self:check(viaMain == main:getHost() and viaMain:getScene() ~= nil, 'The main window runs a scene through the same call')
end

return Module
