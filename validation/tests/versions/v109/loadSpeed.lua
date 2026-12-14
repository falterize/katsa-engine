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
    local data = resources:loadModel('assets/models/characters/player.glb')
    self:check(#data.parts > 0 and data.root == nil, 'resources:loadModel gives data only')
    self:check(
        require('source.engine.core.globals').list().Cleanup ~= nil,
        'Cleanup is a project global'
    )
    local scene = require('game.runtime.application').new(self.manager, 'physics2D')
    scene:load()
    local world3D = scene.root:find({ className = 'World3D' })
    local root, model, meshes = world3D:loadModel('assets/models/characters/player.glb', {
        name = 'Probe',
    })
    self:check(root.name == 'Probe' and model.root == root and #meshes > 0, 'world3D:loadModel')
    local ui = scene.root:find('World3D/World2D')
    local group = ui:create('CanvasGroup', { name = 'ProbeGroup', size = { 1, 0, 1, 0 } })
    local panel = ui:create('Frame', { name = 'ProbePanel', size = { 0, 100, 0, 100 } }, group)
    local ControlPanels = ControlPanels or require('scripts.controlPanels')
    local toggle = ControlPanels.add(scene, panel, 'Probe')
    self:check(toggle ~= nil and scene.controlPanels[#scene.controlPanels].panel == panel, 'panel')
    ControlPanels.adopt(scene, 'Loose', panel)
    self:check(scene.controlPanels[#scene.controlPanels].title == 'Loose', 'addControls')
    local Host = require('source.engine.scenes.runtime.host')
    local lazy = setmetatable({}, Host)
    local built = 0
    lazy:lazyField('thing', function()
        built = built + 1
        return { 1 }
    end)
    self:check(built == 0 and rawget(lazy, 'thing') == nil, 'A lazy field is not built on load')
    self:check(lazy.thing[1] == 1 and lazy.thing == lazy.thing, 'It is built on first read')
    self:check(built == 1, 'and only once')
end

return Module
