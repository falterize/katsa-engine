-- The Window node: an OS window with properties, driven by the node's update.
local Schema = require('source.engine.editor.inspectors.schema')

local Module = {}

function Module.run(self)
    local resources = self.manager.resources:scope()
    local world = require('source.engine.world.world').new(resources)
    local node =
        world:create('Window', { name = 'ProbeWindow', title = 'Probe', width = 321, height = 222 })
    self:check(
        node.enabled == true and node.fps == 60 and node.modal == false,
        'A Window node has defaults'
    )
    self:check(node:getWindow() == nil, 'The window opens on the first update')
    world:updateNodes(0.02)
    local window = node:getWindow()
    self:check(
        window ~= nil and window:getTitle() == 'Probe' and katsa.window.get('ProbeWindow') == window,
        'The node opens a window with its title and id'
    )
    local w, h = window:getSize()
    self:check(w == 321 and h == 222, 'The window has the node size')

    node.title, node.width, node.opacity, node.alwaysOnTop = 'Renamed', 400, 0.8, true
    world:updateNodes(0.02)
    self:check(
        window:getTitle() == 'Renamed' and window:getSize() == 400 and window:getOpacity() > 0.79,
        'Changed properties reach the window'
    )

    window:setSize(500, 300)
    world:updateNodes(0.02)
    self:check(node.width == 500 and node.height == 300, 'A resize by the player is written back')

    local drawn = 0
    node:connect('draw', function()
        drawn = drawn + 1
    end)
    world:updateNodes(0.05)
    self:check(drawn >= 1, 'A scene-less window emits draw')

    local child = world:create('Window', {
        name = 'ProbeChild',
        title = 'Child',
        parentWindow = node,
        modal = true,
        width = 200,
        height = 150,
    })
    world:updateNodes(0.02)
    self:check(
        child:getWindow():getParent() == window and window:isBlocked(),
        'parentWindow and modal reach the window system'
    )

    local keys = Schema.keys(node, {})
    local seen = {}
    for _, key in ipairs(keys) do
        seen[key] = true
    end
    self:check(
        seen.title and seen.width and seen.parentWindow and seen.scene and seen.focused,
        'The inspector lists the window properties'
    )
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
    self:check(
        node.open == false and closed == 1,
        'Closing the window turns open off and emits closed'
    )

    -- visible only hides: the window and its node stay.
    node.open = true
    world:updateNodes(0.02)
    local shown = node:getWindow()
    node.visible = false
    world:updateNodes(0.02)
    self:check(
        node:getWindow() == shown and shown:isOpen() and not shown:isVisible(),
        'visible = false hides the window without closing it'
    )
    node.visible = true
    world:updateNodes(0.02)

    -- enabled = false freezes: nothing is drawn, the window stays open and visible.
    local drawsBefore = drawn
    node.enabled = false
    world:updateNodes(0.1)
    world:updateNodes(0.1)
    self:check(
        drawn == drawsBefore and shown:isOpen() and shown:isVisible(),
        'enabled = false stops drawing and keeps the window'
    )
    node.enabled = true
    world:updateNodes(0.1)
    self:check(drawn > drawsBefore, 'enabled = true thaws it')

    local scened = world:create(
        'Window',
        { name = 'ProbeScene', scene = 'objects', width = 300, height = 200 }
    )
    world:updateNodes(0.02)
    self:check(
        scened:getHost() ~= nil and scened:getHost():getScene() ~= nil,
        'scene runs a scene in the window'
    )
    local hosted = scened:getHost():getScene()
    scened.enabled = false
    world:updateNodes(0.02)
    local time = hosted.time.elapsed
    scened:getHost():step(0.1)
    scened:getHost():handle('keypressed', 'a', 'a', false)
    self:check(
        scened:getHost().frozen and hosted.time.elapsed == time,
        'A frozen window does not update its scene'
    )
    scened.enabled = true
    world:updateNodes(0.02)
    scened:getHost():step(0.1)
    self:check(
        not scened:getHost().frozen and hosted.time.elapsed > time,
        'A thawed window updates it again'
    )
    local sceneWindow = scened:getWindow()
    scened:destroy()
    self:check(not sceneWindow:isOpen(), 'Destroying the node closes its window and scene')
    child:destroy()
    node:destroy()
    world:release()

    -- The embedded UI: widgets created under the node are drawn in its window and take input.
    local ui_world = require('source.engine.world.world').new(self.manager.resources:scope())
    local panel =
        ui_world:create('Window', { name = 'UIPanel', title = 'UI', width = 300, height = 200 })
    self:check(
        panel.ui ~= nil and panel.ui:isA('World2D') and panel.ui._window == panel,
        'A scene-less Window node has a UI of its own'
    )
    local box = ui_world:create(
        'Frame',
        { name = 'Box', position = { 0, 10, 0, 10 }, size = { 0, 100, 0, 40 } },
        panel
    )
    self:check(
        box.parent == panel.ui.content and box.ui == panel.ui,
        'Widgets created with the node as parent go into its UI'
    )
    local clicks = 0
    box:connect('click', function()
        clicks = clicks + 1
    end)
    local draws = 0
    local drawUI = panel.ui.draw
    panel.ui.draw = function(...)
        draws = draws + 1
        return drawUI(...)
    end
    ui_world:updateNodes(0.1)
    self:check(
        panel:getWindow() ~= nil and draws == 1 and panel.ui.width == 300,
        'The window draws its UI at the window size'
    )
    ui_world:updateNodes(0.1)
    ui_world:updateNodes(0.1)
    self:check(draws == 1, 'An unchanged UI is not drawn again')
    box.size = { 0, 120, 0, 40 }
    ui_world:updateNodes(0.1)
    self:check(draws == 2, 'A changed widget is drawn again')
    panel:_event('mousemoved', 20, 20, 0, 0)
    panel:_event('mousepressed', 20, 20, 1, false)
    panel:_event('mousereleased', 20, 20, 1, false)
    self:check(clicks == 1, 'A click in the window reaches the widget')
    panel:_event('mousepressed', 250, 150, 1, false)
    panel:_event('mousereleased', 250, 150, 1, false)
    self:check(clicks == 1, 'A click beside the widget does not')
    panel.enabled = false
    ui_world:updateNodes(0.1)
    local frozenDraws = draws
    box.size = { 0, 90, 0, 40 }
    ui_world:updateNodes(0.1)
    panel:_event('mousepressed', 20, 20, 1, false)
    panel:_event('mousereleased', 20, 20, 1, false)
    self:check(
        draws == frozenDraws and clicks == 1,
        'A frozen window neither draws nor takes input'
    )
    panel.enabled = true
    ui_world:updateNodes(0.1)
    self:check(draws > frozenDraws, 'A thawed window draws the change')
    local win = panel:getWindow()
    panel:destroy()
    self:check(not win:isOpen(), 'Destroying the node closes the window with its UI')
    ui_world:release()

    -- UI scale: the node's uiScale enlarges the UI and pointer input follows it.
    local scaled_world = require('source.engine.world.world').new(self.manager.resources:scope())
    local zoomed =
        scaled_world:create('Window', { name = 'Zoomed', width = 300, height = 200, uiScale = 2 })
    local zbox = scaled_world:create(
        'Frame',
        { name = 'ZBox', position = { 0, 10, 0, 10 }, size = { 0, 100, 0, 40 } },
        zoomed
    )
    local zclicks = 0
    zbox:connect('click', function()
        zclicks = zclicks + 1
    end)
    scaled_world:updateNodes(0.1)
    self:check(
        zoomed.ui.scale == 2 and zoomed.ui.width == 150,
        'uiScale lays the UI out at a larger scale'
    )
    zoomed:_event('mousemoved', 40, 40, 0, 0)
    zoomed:_event('mousepressed', 40, 40, 1, false)
    zoomed:_event('mousereleased', 40, 40, 1, false)
    self:check(zclicks == 1, 'A click lands on the scaled widget')
    zoomed:_event('mousepressed', 270, 40, 1, false)
    zoomed:_event('mousereleased', 270, 40, 1, false)
    self:check(zclicks == 1, 'A click past the scaled widget misses it')
    zoomed:destroy()
    scaled_world:release()

    -- A view of the main window and of a window made from code.
    local WindowNode = require('source.engine.nodes.core.windowNode')
    local main = katsa.window.get('main')
    local mainView = WindowNode.view(main)
    self:check(
        mainView.title == main:getTitle() and mainView._main and mainView.width == main:getSize(),
        'A view of the main window shows its settings'
    )
    self:check(
        not Schema.visible(mainView, 'modal')
            and not Schema.visible(mainView, 'scene')
            and not Schema.visible(mainView, 'open')
            and not Schema.visible(mainView, 'enabled')
            and Schema.visible(mainView, 'title'),
        'The main window view hides what only an owned window has'
    )
    local before = main:getTitle()
    mainView.title = 'Viewed title'
    mainView:syncView()
    self:check(main:getTitle() == 'Viewed title', 'Editing a view changes the window')
    main:setTitle('Code title')
    mainView:syncView()
    self:check(mainView.title == 'Code title', 'A change made by code shows in the view')
    main:setTitle(before)
    -- Content scaling as properties.
    local scaled_world2 = require('source.engine.world.world').new(self.manager.resources:scope())
    local scaled = scaled_world2:create('Window', {
        name = 'Scaled',
        width = 400,
        height = 300,
        contentWidth = 64,
        contentHeight = 48,
        contentMode = 'Viewport',
        contentScaleMode = 'Integer',
    })
    scaled_world2:updateNodes(0.05)
    local cw, ch = scaled:getWindow():getContentSize()
    self:check(
        cw == 64 and ch == 48,
        'contentWidth and contentHeight scale the content of the window'
    )
    scaled.contentWidth, scaled.contentHeight = 100, 50
    scaled_world2:updateNodes(0.05)
    cw, ch = scaled:getWindow():getContentSize()
    self:check(cw == 100 and ch == 50, 'Changing the content size reaches the window')
    scaled.contentLayoutScale = 0.5
    scaled_world2:updateNodes(0.05)
    self:check(
        scaled:getWindow():getContentScale().layoutScale == 0.5,
        'contentLayoutScale reaches the window'
    )
    self:check(Schema.visible(scaled, 'contentAspect') and (function()
        scaled.contentMode = 'Disabled'
        return not Schema.visible(scaled, 'contentAspect')
    end)(), 'The stretch options show only while the content is stretched')
    scaled:destroy()
    scaled_world2:release()

    -- quit-on-close can be switched on any window, the main one included.
    local main_quit = main:getQuitOnClose()
    main:setQuitOnClose(false)
    self:check(
        main_quit == true and main:getQuitOnClose() == false,
        'The main window quits on close by default and the flag can be switched off'
    )
    main:setQuitOnClose(nil)
    self:check(main:getQuitOnClose() == true, 'nil restores the default')
    local coded = assert(katsa.window.create(260, 180, { title = 'Coded' }))
    local coder = WindowNode.view(coded)
    coder.open = false
    self:check(
        coder:syncView() == false and not coded:isOpen(),
        'Setting open = false on a view closes its window'
    )
end

return Module
