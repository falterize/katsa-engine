-- A single-line TextBox keeps its text centred while it has focus; only a multiline box scrolls.
local Node = require('source.engine.nodes')
local Resources = require('source.engine.core.resources')
local UI = require('source.engine.ui')
local Focus = require('source.engine.ui.widgets.textFocus')

local Module = {}

local function scrollAfterFocus(multiline)
    local ui = UI.new(300, 120, Resources.new(require('validation.tests.fixtures.manifest')))
    ui.parent = Node.new('World3D', {})
    local box = ui:create('TextBox', {
        position = { 0, 10, 0, 10 },
        size = { 0, 260, 0, 36 },
        text = 'CARS',
        fontSize = 18,
        padding = 10,
        multiline = multiline,
    }, ui.content)
    Focus.current = box
    ui:draw()
    Focus.current = nil
    return box._scrollY
end

function Module.run(self)
    self:check(scrollAfterFocus(false) == 0, 'A focused single-line TextBox does not lift its text')
    self:check(
        scrollAfterFocus(true) >= 0,
        'A focused multiline TextBox still keeps its caret in view'
    )
end

return Module
