local Node = require('../core.baseNode')
local Signals = require('../core.signals')
local Describe = require('../../core.util.describe')
local Properties = require('source.engine.nodes.core.properties')

-- The 2D twin of Button3D. Put it under any node of a World2D (a UI node, a Node2D, a Body2D,
-- a plain Node) and that node becomes clickable without a look of its own: with `includeDescendants`
-- every UI node below the target counts, so one Button2D on a Node2D or a physics body covers its
-- whole picture. A text button is a Label with a Button2D inside. Same settings and signals as
-- Button3D (`enabled`, `priority`, `includeDescendants`; press, release, click, cancel).
local Class = Node.define('Button2D', 'Node')
Properties.define(Class, {
    { 'includeDescendants', type = 'boolean' },
    { 'priority', type = 'number' },
})
Signals.declare(Class, { 'press', 'release', 'click', 'cancel' })

require('../../components.ordering.priority').describe(Class)

function Class.initialize(self)
    require('source.engine.components.ordering.priority').normalize(self)
    self.enabled = self.enabled ~= false
    self.includeDescendants = self.includeDescendants ~= false
end

function Class.mount(context, properties, parent)
    if not parent then
        error(
            'Button2D requires a parent: the node it makes clickable, got '
                .. Describe.value(parent)
        )
    end
    local node = Node.new('Button2D', properties, parent)
    -- The target finds its button through this field when a pointer lands on it or below it.
    rawset(parent, '_button2D', node)
    node:onDestroy(function()
        if rawget(parent, '_button2D') == node then
            rawset(parent, '_button2D', nil)
        end
    end)
    return node
end

-- Returns the node the button acts for: its parent.
function Class:getTarget()
    return self.parent
end

-- A Button2D answers pointer hits only while it is on and its target is visible.
function Class:canActivate()
    local target = self.parent
    return self.enabled and target and target.visible ~= false
end

require('../../components.interaction.pointerVerbs').install(Class)

return Class
