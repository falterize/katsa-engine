-- Debug drawing starts off: a new world draws no light gizmos, bones, wireframes or physics
-- shapes until the project (or F4 / the Debug panel) turns them on.
local Module = {}

function Module.run(self)
    local debug = require('source.engine.graphics.lighting.defaults').create().debug
    self:check(debug.gizmos.enabled == false, 'Light gizmos are off in a new environment')
    local on = {}
    for key, value in pairs(debug) do
        if value == true then
            on[#on + 1] = key
        end
    end
    for key, value in pairs(debug.physics or {}) do
        if value == true then
            on[#on + 1] = 'physics.' .. key
        end
    end
    table.sort(on)
    self:check(#on == 0, 'No debug drawing is on by default: ' .. table.concat(on, ', '))
    -- An Environment node whose saved settings carry no gizmos block starts with them off too.
    local environment = { debug = {} }
    require('source.engine.nodes.lighting.environment').initialize(environment)
    self:check(
        environment.debug.gizmos.enabled == false,
        'An Environment node without saved gizmo settings starts with gizmos off'
    )
end

return Module
