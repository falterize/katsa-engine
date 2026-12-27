local Node = require('../core.baseNode')
local Describe = require('../../core.util.describe')
local Properties = require('source.engine.nodes.core.properties')

local Effect = Node.define('SoundEffect', 'Node')
Properties.define(Effect, {
    { 'enabled', type = 'boolean' },
    { 'volume', type = 'number', min = 0, max = 1 },
    { 'effectType', type = 'string' },
    { 'status', type = 'string' },
})
local serial = 0

function Effect.initialize(self)
    serial = serial + 1
    self.enabled = self.enabled ~= false
    self.volume = self.volume or 1
    self._effectName = 'KatsaEffect' .. serial
    self.status = 'Not applied'
end

function Effect.mount(world, properties, parent)
    if not world.audio then
        error(
            'World3D.audio must be assigned before creating sound effects, got '
                .. Describe.value(world.audio)
        )
    end
    properties._audio = world.audio
    local node = Node.new(properties.className, properties, parent)
    local effects = world.audio.effects
    effects[#effects + 1] = node
    node:onDestroy(function()
        world.audio:removeEffect(node)
        for i = #effects, 1, -1 do
            if effects[i] == node then
                table.remove(effects, i)
                break
            end
        end
    end)
    return node
end

return Effect
