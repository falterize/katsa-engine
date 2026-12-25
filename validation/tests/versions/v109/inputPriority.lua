-- InputMap priority and consume: a consuming action takes shared events from lower-ranked ones.
local Tests = {}

function Tests.run(tester)
    local InputMap = require('source.engine.input.inputMap')
    local map = InputMap.new({ back = { 'key:s' }, save = { 'key:ctrl+key:s' } })
    map:setEventStrength('key:ctrl', 1)
    map:setEventStrength('key:s', 1)
    tester:check(map:isDown('back') and map:isDown('save'), 'Without consume both actions fire')

    map:setConsume('save', true)
    tester:check(
        map:isDown('save') and not map:isDown('back'),
        'A consuming chord takes the shared key from the shorter binding'
    )
    map:setEventStrength('key:ctrl', 0)
    tester:check(map:isDown('back'), 'The key goes back to the lower action when the chord ends')
    map:setEventStrength('key:ctrl', 1)
    tester:check(not map:isDown('back'), 'Pressing the modifier second takes the key as well')
    map:setEventStrength('key:s', 0)
    map:setEventStrength('key:ctrl', 0)

    map:addAction('menu', { 'key:s' }, { priority = 5, consume = true })
    map:setEventStrength('key:s', 1)
    tester:check(
        map:isDown('menu') and not map:isDown('back'),
        'A higher priority beats a lower one on the same key'
    )
    map:setPriority('back', 9)
    tester:check(map:getPriority('back') == 9, 'The priority is readable')
    map:setEventStrength('key:s', 0)

    local data = map:toData()
    tester:check(
        data.menu.priority == 5 and data.menu.consume == true and data.back.priority == 9,
        'toData keeps priority and consume'
    )
    tester:check(
        type(data.save) == 'table' and data.save.consume == true,
        'A consuming action saves'
    )
    local plain = InputMap.new({ jump = { 'key:space' } })
    tester:check(
        type(plain:toData().jump[1]) == 'string',
        'Actions at their defaults still save as a plain list'
    )
    local copy = InputMap.new(data)
    tester:check(
        copy:getPriority('menu') == 5 and copy:getConsume('menu') and not copy:getConsume('back'),
        'loadData restores the settings'
    )
end

return Tests
