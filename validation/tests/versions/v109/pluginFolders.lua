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
    self:check(
        not ok and tostring(message):find('Two plugins are named', 1, true),
        'A duplicate name is refused'
    )
    local created, report = pcall(require('source.engine.nodes').getClass, 'InverseKinematics3D')
    self:check(
        not created
            and tostring(report):find('plugin "ik"', 1, true)
            and not tostring(report):find('plugin.lua', 1, true),
        'An unknown class of a plugin that is not enabled names the plugin to enable'
    )
    local Relative = require('source.katsa.core.native.relativeRequire')
    self:check(
        Relative.resolve('./scripts/test/script', 'a/b/c.lua') == 'a.b.scripts.test.script'
            and Relative.resolve('../x/y', 'a/b/c.lua') == 'a.x.y'
            and require('validation/tests/fixtures/manifest')
                == require('validation.tests.fixtures.manifest'),
        'A slash works wherever a dot does in module names, relative ones included'
    )
end

return Module
