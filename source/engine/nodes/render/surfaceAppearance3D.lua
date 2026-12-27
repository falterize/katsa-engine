local ipairs = require('../../math.array').ipairs
local Node = require('../core.baseNode')
local Tint = require('../../components.rendering.tint')
local Describe = require('../../core.util.describe')
local GroupOptions = require('source.engine.nodes.core.groupOptions')
local Properties = require('source.engine.nodes.core.properties')

local C = Node.define('SurfaceAppearance3D', 'Node')
Properties.define(C, {
    { 'layerGroup', type = 'string', options = GroupOptions.layer },
    { 'transparency', type = 'number', min = 0, max = 1 },
    { 'colorMap', type = 'string' },
    { 'normalMap', type = 'string' },
    { 'roughnessMap', type = 'string' },
    { 'metalnessMap', type = 'string' },
    { 'occlusionMap', type = 'string' },
    { 'emissionMap', type = 'string' },
    { 'color', type = 'color' },
    { 'roughness', type = 'number', min = 0, max = 1 },
    { 'metalness', type = 'number', min = 0, max = 1 },
    { 'normalScale', type = 'number', min = 0 },
    { 'occlusionStrength', type = 'number', min = 0, max = 1 },
    { 'emissionColor', type = 'color' },
    { 'emissionStrength', type = 'number', min = 0 },
    { 'pixelate', type = 'boolean' },
    { 'alphaMode', type = 'string', options = { 'Inherit', 'Opaque', 'Mask', 'Blend' } },
    {
        'alphaCutoff',
        type = 'number',
        min = 0,
        max = 1,
        visibleWhen = { key = 'alphaMode', equals = 'Mask' },
    },
    { 'atlasFrame', type = 'number' },
    { 'atlasGrid', type = 'vector2' },
    { 'fitMode', type = 'string', options = { 'Fit', 'Crop', 'Stretch', 'Tile' } },
    { 'imageMode', type = 'string' },
    { 'textureOffset', type = 'vector2' },
    { 'textureSize', type = 'vector2' },
    { 'tileOffset', type = 'vector2' },
    { 'tileSize', type = 'udim2' },
    { 'xml', type = 'string' },
})
require('../../components.media.image').describe(C)

function C.initialize(self)
    require('source.engine.components.media.image').initialize(self)
    for _, key in ipairs({
        'colorMap',
        'normalMap',
        'roughnessMap',
        'metalnessMap',
        'occlusionMap',
        'emissionMap',
    }) do
        self[key] = self[key] or ''
    end
    self.layerGroup = self.layerGroup or 'Default'
    Tint.normalize(self, 'SurfaceAppearance3D')
    self.emissionColor = self.emissionColor or { 1, 1, 1 }
    self.emissionStrength = self.emissionStrength or 0
    self.normalScale = self.normalScale or 1
    self.roughness = self.roughness or 0.6
    self.metalness = self.metalness or 0
    self.occlusionStrength = self.occlusionStrength or 1
    self.alphaMode = self.alphaMode or 'Inherit'
    self.alphaCutoff = self.alphaCutoff or 0.5
    self.pixelate = self.pixelate == true
    self.enabled = self.enabled ~= false
end

function C.mount(world, properties, parent)
    if not (parent and parent:isA('Mesh3D')) then
        error('SurfaceAppearance3D belongs directly to Mesh3D, got ' .. Describe.value(parent))
    end
    local node = Node.new('SurfaceAppearance3D', properties, parent)
    node._world = world
    return node
end

return C
