-- Scene load speed: model instances share the read-only animation samples, and a lazily built
-- scene field is created on first read only.
local Module = {}

function Module.run(self)
    local Resources = require('source.engine.core.resources')
    local Models = require('source.engine.import.models')
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local a = Models.load('assets/models/characters/player.glb', resources)
    local b = Models.load('assets/models/characters/player.glb', resources)
    local first, second = a.animations[1].channels[1], b.animations[1].channels[1]
    self:check(first ~= second, 'A model instance owns its animation channels')
    self:check(
        first.times == second.times and first.values == second.values,
        'Instances share the read-only key times and values of a channel'
    )
    self:check(
        first.node == a.nodes[first.node.index] and second.node == b.nodes[second.node.index],
        'Each channel still targets the node of its own instance'
    )
    local root = Resources.new({})
    local loads = 0
    local function loader(owner)
        loads = loads + 1
        return { owner = owner }
    end
    Resources.hold()
    local one = root:scope()
    local value = one:cached('thing', 'k', loader)
    one:release()
    local two = root:scope()
    local again = two:cached('thing', 'k', loader)
    self:check(again == value and loads == 1, 'An asset freed during a load is reused')
    two:release()
    Resources.settle()
    self:check(
        value.owner.released == true and root.store.entries['thing:k'] == nil,
        'Settling frees what nobody took again'
    )
    local three = root:scope()
    three:cached('thing', 'k', loader)
    self:check(loads == 2, 'and a later request loads it again')
    three:release()
    local Host = require('source.engine.scenes.runtime.host')
    local scene = setmetatable({}, Host)
    local built = 0
    scene:lazyField('thing', function()
        built = built + 1
        return { 1 }
    end)
    self:check(built == 0 and rawget(scene, 'thing') == nil, 'A lazy field is not built on load')
    self:check(scene.thing[1] == 1 and scene.thing == scene.thing, 'It is built on first read')
    self:check(built == 1, 'and only once')
end

return Module
