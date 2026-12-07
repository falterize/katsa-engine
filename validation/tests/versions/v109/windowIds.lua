-- Windows by id: create(..., { id = ... }), katsa.window.get, setBounds/getBounds on any window.
local Module = {}

function Module.run(self)
    local window = katsa.window
    local tools = assert(window.create(200, 150, { title = 'Tools', id = 'tools', x = 50, y = 60 }))
    local numbered = assert(window.create(180, 120, { title = 'Numbered', id = 7 }))
    self:check(
        window.get('tools') == tools and window.get(7) == numbered,
        'get finds a window by its id, string or number'
    )
    self:check(tools:getId() == 'tools' and numbered:getId() == 7, 'A window knows its id')
    self:check(window.get('missing') == nil, 'An unknown id gives nil')
    local duplicate, message = window.create(100, 100, { id = 'tools' })
    self:check(
        duplicate == nil and tostring(message):find('already used', 1, true) ~= nil,
        'An id in use is refused'
    )
    self:check(
        window.create(100, 100, { id = 'main' }) == nil,
        'The id main belongs to the main window'
    )

    tools:setBounds(120, 140, 260, 190)
    local x, y, width, height = tools:getBounds()
    self:check(
        x == 120 and y == 140 and width == 260 and height == 190,
        'setBounds places an extra window in one call'
    )
    tools:setBounds(120, 140, 260, 190) -- nothing changes: must be harmless
    self:check(
        select(3, tools:getBounds()) == 260,
        'setBounds with the same values changes nothing'
    )

    local main = window.get('main')
    self:check(
        window.get() == main and main:getId() == 'main',
        'The main window is get() and get("main")'
    )
    local mx, my, mw, mh = main:getBounds()
    self:check(
        mw == window.getSize() and select(4, window.getBounds()) == mh,
        'The main window answers the same methods'
    )
    main:setBounds(mx, my, mw, mh)
    self:check(
        select(3, window.getBounds()) == mw,
        'setBounds through get("main") leaves the main window alone when nothing changes'
    )

    local chained =
        window.get('tools'):setBounds(130, 150, 240, 180):setTitle('Chain'):setOpacity(1)
    self:check(
        chained == tools and select(3, chained:getBounds()) == 240,
        'Changing calls return the window, so they chain'
    )
    local _, applied = tools:setAlwaysOnTop(false)
    self:check(type(applied) == 'boolean' or applied == nil, 'A reported result comes second')
    self:check(
        main:setBounds(mx, my, mw, mh) == main
            and main:setTitle(window.getTitle and window.getTitle() or '') == main,
        'The main window chains too'
    )

    local innerWidth = window.with('tools', function()
        window.setBounds(130, 150, 210, 160)
        return window.getSize()
    end)
    self:check(
        innerWidth == 210 and window.getSize() == mw,
        'with aims katsa.window calls at a window and back'
    )
    self:check(not pcall(window.with, 'nobody', function() end), 'with refuses an unknown id')
    self:check(window.with('main', function()
        return window.getSize()
    end) == mw, 'with("main") aims at the main window')

    local ids = window.getIds()
    self:check(ids[1] == 'main' and #ids == 3, 'getIds lists main first, then the open windows')
    tools:close()
    self:check(window.get('tools') == nil and #window.getIds() == 2, 'A closed window frees its id')
    local again = window.create(120, 90, { id = 'tools' })
    self:check(again ~= nil and window.get('tools') == again, 'A freed id can be used again')
    again:close()
    numbered:close()
end

return Module
