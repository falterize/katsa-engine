-- Node:clone copies every child, also siblings that share a name and class (only the children a
-- class creates itself are skipped), and works for nodes outside any world.
local World = require('source.engine.world.world')
local Node = require('source.engine.nodes.core.baseNode')

local Module = {}

function Module.run(self)
    local world = World.new(self.manager.resources:scope())
    local car = world:create('Node3D', { name = 'Car' })
    for index = 1, 4 do
        world:create('Mesh3D', { name = 'Wheel', position = { index, 0, 0 } }, car)
    end
    local copy = car:clone()
    local wheels = copy:findAll({ name = 'Wheel' })
    self:check(
        #wheels == 4 and wheels[4].position[1] == 4,
        ('Cloning keeps all four children named Wheel (%d)'):format(#wheels)
    )
    local ui = world:create('World2D', { name = 'Hud', width = 320, height = 200 })
    local uiCopy = ui:clone()
    self:check(
        #uiCopy:findAll({ className = 'Environment' }) == 1,
        'A child the class creates itself (Environment) is not copied twice'
    )
    world:release()

    local loose = Node.new('Folder', { name = 'Loose' })
    Node.new('Folder', { name = 'Child' }, loose)
    local ok, result = pcall(loose.clone, loose)
    self:check(
        ok and result.name == 'Loose' and result:find('Child') ~= nil,
        'A node outside any world can be cloned: ' .. tostring(ok or result)
    )
end

return Module
