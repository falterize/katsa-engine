local ipairs = require('../../math.array').ipairs
local Node = require('../core.baseNode')
local ShaderNode = require('../core.shaderNode')
local Properties = require('../core.properties')

local Shader = Node.define('Shader3D', 'Folder')
Properties.define(
    Shader,
    ShaderNode.properties({
        { 'animated', type = 'boolean' },
        { 'boundsMode', type = 'string', options = { 'Conservative', 'Padding' } },
        {
            'shadowBoundsPadding',
            type = 'number',
            min = 0,
            visibleWhen = { key = 'boundsMode', equals = 'Padding' },
        },
    })
)

function Shader.initialize(self)
    ShaderNode.initialize(self, 'Default3D')
    self.animated = self.animated == true
    self.boundsMode = self.boundsMode or 'Conservative'
    self.shadowBoundsPadding = self.shadowBoundsPadding or 0
end

function Shader.mount(world, properties, parent)
    local node = Node.new('Shader3D', properties, parent)
    world.shaderNodes = world.shaderNodes or {}
    world.shaderNodes[#world.shaderNodes + 1] = node
    node:onDestroy(function()
        for i, item in ipairs(world.shaderNodes) do
            if item == node then
                table.remove(world.shaderNodes, i)
                break
            end
        end
    end)
    return node
end

return Shader
