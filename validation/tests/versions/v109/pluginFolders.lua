-- Plugins can sit in any folder under source/plugins: a folder with a plugin.lua is a plugin,
-- other folders are only searched deeper.
local Module = {}

function Module.run(self)
    local Plugins = require('source.engine.plugins')
    local found = Plugins.scan('validation/tests/fixtures/plugins', 'fixtures.plugins')
    self:check(
        found.flat == 'fixtures.plugins.flat'
            and found.inner == 'fixtures.plugins.group.inner'
            and found.more == 'fixtures.plugins.group.deeper.more',
        'Plugins are found directly and in nested group folders'
    )
    self:check(found.group == nil and found.deeper == nil, 'A group folder is not a plugin')
    local names = Plugins.names()
    self:check(
        Plugins.module('imgui') == 'source.plugins.tools.imgui' and #names >= 8,
        'The real plugins are still found with their module names'
    )
    local ok, message = pcall(function()
        local clash = Plugins.scan('validation/tests/fixtures/plugins', 'a', {})
        Plugins.scan('validation/tests/fixtures/plugins', 'b', clash)
    end)
    self:check(not ok and tostring(message):find('Two plugins are named', 1, true), 'A duplicate name is refused')
end

return Module
