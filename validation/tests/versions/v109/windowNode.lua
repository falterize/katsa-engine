-- The Window node: an OS window with properties, driven by the node's update.
local Schema = require('source.engine.editor.inspectors.schema')

local Module = {}

function Module.run(self)
    local resources = self.manager.resources:scope()
    local world = require('source.engine.world.world').new(resources)
    local node = world:create('Window', { name = 'ProbeWindow', title = 'Probe', width = 321, height = 222 })
    self:check(node.enabled == true and node.fps == 60 and node.modal == false, 'A Window node has defaults')
    self:check(node:getWindow() == nil, 'The window opens on the first update')
    world:updateNodes(0.02)
    local window = node:getWindow()
    self:check(window ~= nil and window:getTitle() == 'Probe' and katsa.window.get('ProbeWindow') == window, 'The node opens a window with its title and id')
    local w, h = window:getSize()
    self:check(w == 321 and h == 222, 'The window has the node size')

    node.title, node.width, node.opacity, node.alwaysOnTop = 'Renamed', 400, 0.8, true
    world:updateNodes(0.02)
    self:check(window:getTitle() == 'Renamed' and window:getSize() == 400 and window:getOpacity() > 0.79, 'Changed properties reach the window')

    window:setSize(500, 300)
    world:updateNodes(0.02)
    self:check(node.width == 500 and node.height == 300, 'A resize by the player is written back')

    local drawn = 0
    node:connect('draw', function()
        drawn = drawn + 1
    end)
    world:updateNodes(0.05)
    self:check(drawn >= 1, 'A scene-less window emits draw')

    local child = world:create('Window', { name = 'ProbeChild', title = 'Child', parentWindow = node, modal = true, width = 200, height = 150 })
    world:updateNodes(0.02)
    self:check(child:getWindow():getParent() == window and window:isBlocked(), 'parentWindow and modal reach the window system')

    local keys = Schema.keys(node, {})
    local seen = {}
    for _, key in ipairs(keys) do
        seen[key] = true
    end
    self:check(seen.title and seen.width and seen.parentWindow and seen.scene and seen.focused, 'The inspector lists the window properties')
    self:check(not Schema.visible(node, 'x') and (function()
        node.centered = false
        return Schema.visible(node, 'x')
    end)(), 'x and y show only for an uncentered window')

    node.open = false
    world:updateNodes(0.02)
    self:check(not window:isOpen() and node:getWindow() == nil, 'open = false closes the window')
    local closed = 0
    node:connect('closed', function()
        closed = closed + 1
    end)
    node.open = true
    world:updateNodes(0.02)
    local reopened = node:getWindow()
    self:check(reopened ~= nil and reopened ~= window, 'open = true opens it again')
    reopened:close()
    world:updateNodes(0.02)
    self:check(node.open == false and closed == 1, 'Closing the window turns open off and emits closed')

    -- visible only hides: the window and its node stay.
    node.open = true
    world:updateNodes(0.02)
    local shown = node:getWindow()
    node.visible = false
    world:updateNodes(0.02)
    self:check(node:getWindow() == shown and shown:isOpen() and not shown:isVisible(), 'visible = false hides the window without closing it')
    node.visible = true
    world:updateNodes(0.02)

    -- enabled = false freezes: nothing is drawn, the window stays open and visible.
    local drawsBefore = drawn
    node.enabled = false
    world:updateNodes(0.1)
    world:updateNodes(0.1)
    self:check(drawn == drawsBefore and shown:isOpen() and shown:isVisible(), 'enabled = false stops drawing and keeps the window')
    node.enabled = true
    world:updateNodes(0.1)
    self:check(drawn > drawsBefore, 'enabled = true thaws it')

    local scened = world:create('Window', { name = 'ProbeScene', scene = 'objects', width = 300, height = 200 })
    world:updateNodes(0.02)
    self:check(scened:getHost() ~= nil and scened:getHost():getScene() ~= nil, 'scene runs a scene in the window')
    local hosted = scened:getHost():getScene()
    scened.enabled = false
    world:updateNodes(0.02)
    local time = hosted.time
    scened:getHost():step(0.1)
    scened:getHost():handle('keypressed', 'a', 'a', false)
    self:check(scened:getHost().frozen and hosted.time == time, 'A frozen window does not update its scene')
    scened.enabled = true
    world:updateNodes(0.02)
    scened:getHost():step(0.1)
    self:check(not scened:getHost().frozen and hosted.time > time, 'A thawed window updates it again')
    local sceneWindow = scened:getWindow()
    scened:destroy()
    self:check(not sceneWindow:isOpen(), 'Destroying the node closes its window and scene')
    child:destroy()
    node:destroy()
    world:release()

    -- A view of the main window and of a window made from code.
    local WindowNode = require('source.engine.nodes.core.windowNode')
    local main = katsa.window.get('main')
    local mainView = WindowNode.view(main)
    self:check(mainView.title == main:getTitle() and mainView._main and mainView.width == main:getSize(), 'A view of the main window shows its settings')
    self:check(not Schema.visible(mainView, 'modal') and not Schema.visible(mainView, 'scene') and not Schema.visible(mainView, 'open') and not Schema.visible(mainView, 'enabled') and Schema.visible(mainView, 'title'), 'The main window view hides what only an owned window has')
    local before = main:getTitle()
    mainView.title = 'Viewed title'
    mainView:syncView()
    self:check(main:getTitle() == 'Viewed title', 'Editing a view changes the window')
    main:setTitle('Code title')
    mainView:syncView()
    self:check(mainView.title == 'Code title', 'A change made by code shows in the view')
    main:setTitle(before)
    local coded = assert(katsa.window.create(260, 180, { title = 'Coded' }))
    local coder = WindowNode.view(coded)
    coder.open = false
    self:check(coder:syncView() == false and not coded:isOpen(), 'Setting open = false on a view closes its window')
end

return Module
