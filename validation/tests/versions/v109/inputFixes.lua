-- InputMap with scenes and real keys: a scene switch keeps the actions both scenes declare, a
-- listener may disconnect itself, a loaded save restores defaults, `key:ctrl` stands for either
-- Ctrl key and a misspelt key name is an error.
local Input = require('source.engine.input.input')
local InputMap = require('source.engine.input.inputMap')
local Module = {}

local function scene(map, input)
    return { manager = { inputMap = map }, settings = { input = input } }
end

function Module.run(self)
    local map = InputMap.new({ pause = { 'key:escape' } })
    local old = Input.new(scene(map, { jump = { 'key:space' }, pause = { 'key:p' } }))
    -- A switch prepares the new scene before the old one closes.
    local new = Input.new(scene(map, { jump = { 'key:space' }, fire = { 'mouse:1' } }))
    old:close()
    self:check(
        map:hasAction('jump') and map:hasAction('fire') and map:hasAction('pause'),
        'Closing the old scene keeps the actions the new scene declares and the project actions'
    )
    new:close()
    self:check(
        not map:hasAction('jump') and not map:hasAction('fire') and map:hasAction('pause'),
        'Actions no open scene declares leave the map; project actions stay'
    )

    local listened = InputMap.new({ jump = { 'key:space' } })
    local calls = {}
    local first
    first = listened:onPressed('jump', function()
        calls[#calls + 1] = 'first'
        first:disconnect()
    end)
    listened:onPressed('jump', function()
        calls[#calls + 1] = 'second'
    end)
    listened:setEventStrength('key:space', 1)
    local ok, message = pcall(listened.update, listened)
    self:check(
        ok and calls[1] == 'first' and calls[2] == 'second',
        'A listener that disconnects itself does not skip or break the others: '
            .. tostring(message)
    )

    local saved = InputMap.new({ aim = { events = { 'key:a' }, deadzone = 0.4, priority = 5 } })
    saved:loadData({ aim = { 'key:a' } })
    self:check(
        saved:getDeadzone('aim') == 0.2 and saved:getPriority('aim') == 0,
        'A save without options puts deadzone and priority back to their defaults'
    )

    local keys = Input.new(scene(InputMap.new({ save = { 'key:ctrl+key:s' } })))
    keys:keypressed('rctrl')
    keys:keypressed('s')
    keys.map:update()
    local pressed = keys.map:justPressed('save')
    keys:keyreleased('rctrl')
    keys.map:update()
    self:check(
        pressed and not keys.map:isDown('save'),
        'key:ctrl+key:s fires with the right Ctrl key and ends when it is released'
    )
    self:check(
        not pcall(InputMap.new, { jump = { 'key:spcae' } }),
        'A misspelt key name is an error when the action is defined'
    )
end

return Module
