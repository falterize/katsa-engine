local ipairs = require('../../math.array').ipairs
local Node = require('../../nodes')
local Signals = require('../../nodes.core.signals')
local GroupOptions = require('source.engine.nodes.core.groupOptions')
local Properties = require('source.engine.nodes.core.properties')

-- Base of every UI node: layout (position, size, anchor), `enabled` and `layerGroup`. What is drawn
-- (`visible`, background, `interactable`) belongs to Frame. Modifiers (UICorner, UIStroke,
-- Shader2D) act on their parent and have no layout or layer group of their own.
local UINode = Node.define('UINode', 'Node')
Signals.declare(UINode, {
    'press',
    'release',
    'move',
    'cancel',
    'click',
    'enter',
    'leave',
    'hover',
})
Properties.define(UINode, {
    { 'position', type = 'udim2' },
    { 'size', type = 'udim2' },
    { 'anchorPoint', type = 'vector2', min = 0, max = 1 },
    { 'relativeTo', type = 'string', options = { 'XY', 'XX', 'YY' } },
    { 'positionRelativeTo', type = 'string', options = { 'XY', 'XX', 'YY' } },
    { 'sizeRelativeTo', type = 'string', options = { 'XY', 'XX', 'YY' } },
    { 'zIndex', type = 'number', min = -100000, max = 100000, integer = true },
    { 'layoutStatus', type = 'string' },
    { 'layerGroup', type = 'string', options = GroupOptions.layer },
})

function UINode.initialize(self)
    if not self._class.modifier then
        self.layerGroup = self.layerGroup or 'Default'
        self.position = self.position or { 0, 0, 0, 0 }
        self.size = self.size or { 0, 0, 0, 0 }
        self.anchorPoint = self.anchorPoint or { 0, 0 }
    end
    self.enabled = self.enabled ~= false
end

function UINode.mount(ui, properties, parent)
    return ui:add(properties, parent)
end

-- A bare UINode (an effect or a modifier) paints nothing; Frame draws the background.
function UINode:drawSelf(ui) end

-- Handles a pointer phase for the node; the base node does nothing, classes such as Slider and
-- TextBox override it.
function UINode:pointer(ui, phase, x, y, id) end

-- Resolved layout in interface units (the UI's own logical resolution, before the window scales
-- it). Layout is lazy, so ask the owner to resolve it first. A node that is not laid out yet
-- (no UI) reports zeros.
function UINode:getAbsoluteSize()
    local ui = self.ui
    if not ui then
        return 0, 0
    end
    ui:layoutOnce()
    return self._width or 0, self._height or 0
end

-- Top-left corner measured from the top-left of the UI, scroll offsets included.
function UINode:getAbsolutePosition()
    local ui = self.ui
    if not ui then
        return 0, 0
    end
    return ui:position(self)
end

-- The same size in window pixels (interface units times the UI scale).
function UINode:getPixelSize()
    local width, height = self:getAbsoluteSize()
    local scale = self.ui and self.ui.scale or 1
    return width * scale, height * scale
end

-- The same corner in window pixels, letterbox offset included.
function UINode:getPixelPosition()
    local ui = self.ui
    local x, y = self:getAbsolutePosition()
    if not ui then
        return x, y
    end
    return ui.offsetX + x * ui.scale, ui.offsetY + y * ui.scale
end

-- Centre of the node in window pixels, where a finger would touch (screen UI only).
function UINode:getScreenCenter()
    local x, y = self:getPixelPosition()
    local width, height = self:getPixelSize()
    return x + width / 2, y + height / 2
end

-- Pointer verbs for code, the same as Button3D: the node gets the events a touch at its centre
-- would give (`press`, `release`, and `click` when released over the node). `id` names the pointer
-- ('code' by default). They go straight to this node, whatever covers it; use `input:tap(x, y)` for
-- a touch that respects what is on top.
function UINode:pointerDown(id)
    local x, y = self:getScreenCenter()
    self.ui:pointer(self, 'press', x, y, id or 'code')
end

-- Releases the node as a finger or the mouse would, for a pointer id (default 'code').
function UINode:pointerUp(id)
    local x, y = self:getScreenCenter()
    self.ui:pointer(self, 'release', x, y, id or 'code')
end

-- Presses and releases the node at once, like a tap: node:tap(). Connected click handlers run.
function UINode:tap(id)
    self:pointerDown(id)
    self:pointerUp(id)
end

-- Returns the horizontal offset added to the children; 0 for a normal node.
function UINode:getChildOffsetX()
    return 0
end

-- Returns the vertical offset added to the children; 0 for a normal node (a ScrollFrame returns its
-- scroll position).
function UINode:getChildOffset()
    return 0
end

return UINode
