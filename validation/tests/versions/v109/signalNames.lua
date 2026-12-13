-- connect() points at the engine signal a misspelled name probably meant.
local Signals = require('source.engine.nodes.core.signals')

local Module = {}

function Module.run(self)
    self:check(Signals.suggest('clicked') == 'click', "'clicked' suggests 'click'")
    self:check(Signals.suggest('Started') == 'started', "'Started' suggests 'started'")
    self:check(Signals.suggest('click') == nil, 'An engine signal name is accepted as it is')
    self:check(Signals.suggest('hitWall') == nil, 'A custom signal name is accepted')
end

return Module
