-- The Window node: an OS window with properties, driven by the node's update.
local Schema = require('source.engine.editor.inspectors.schema')

local Module = {}

function Module.run(self)
    local resources = self.manager.resources:scope()
    local world = require('source.engine.world.world').new(resources)
    local node = world:create('Window', { name = 'ProbeWindow', title = 'Probe', width = 321, height = 222 })
    self:check(node.open == true and node.fps == 60 and node.modal == false, 'A Window node has defaults')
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

    local scened = world:create('Window', { name = 'ProbeScene', scene = 'objects', width = 300, height = 200 })
    world:updateNodes(0.02)
    self:check(scened:getHost() ~= nil and scened:getHost():getScene() ~= nil, 'scene runs a scene in the window')
    local sceneWindow = scened:getWindow()
    scened:destroy()
    self:check(not sceneWindow:isOpen(), 'Destroying the node closes its window and scene')
    child:destroy()
    node:destroy()
    world:release()
end

return Module
