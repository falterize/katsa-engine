local ipairs = require('../../math.array').ipairs
local Node = require('../core.baseNode')
local Describe = require('../../core.util.describe')
local Properties = require('source.engine.nodes.core.properties')

local Group = Node.define('SoundGroup', 'Node')
Properties.define(Group, {
    { 'volume', type = 'number', min = 0, max = 1 },
    { 'muted', type = 'boolean' },
})

function Group.initialize(self)
    self.volume = self.volume or 1
    self.muted = self.muted == true
end

function Group.mount(world, properties, parent)
    if not world.audio then
        error(
            'World3D.audio must be assigned before creating sound nodes, got '
                .. Describe.value(world.audio)
        )
    end
    properties._audio = world.audio
    local node = Node.new(properties.className or 'SoundGroup', properties, parent)
    node:onDestroy(function()
        for _, sound in ipairs(world.audio.nodes) do
            if sound.group == node then
                sound:stop()
                sound.group = nil
            end
        end
    end)
    return node
end

return Group
