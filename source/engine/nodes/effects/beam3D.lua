-- Beam3D: a textured ribbon between two attachments (Roblox Beam). The centre line is a cubic
-- Bezier whose end tangents follow each attachment's X axis scaled by curveSize0 / curveSize1.
local Node = require('../core.baseNode')
local V = require('../../core.util.validate')
local Ribbon = require('./ribbon')
local GroupOptions = require('source.engine.nodes.core.groupOptions')
local Properties = require('source.engine.nodes.core.properties')

local C = Node.define('Beam3D', 'Node3D')
Properties.define(C, {
    { 'atlasAnimation', type = 'string' },
    { 'atlasEnabled', type = 'boolean' },
    { 'atlasFPS', type = 'number' },
    { 'atlasFrame', type = 'number' },
    { 'atlasGrid', type = 'vector2' },
    { 'atlasLoop', type = 'boolean' },
    { 'attachment0', type = 'node' },
    { 'attachment1', type = 'node' },
    { 'brightness', type = 'number', min = 0 },
    { 'castShadow', type = 'boolean' },
    { 'color', type = 'color' },
    { 'curveSize0', type = 'number' },
    { 'curveSize1', type = 'number' },
    { 'faceCamera', type = 'boolean' },
    { 'fitMode', type = 'string', options = { 'Fit', 'Crop', 'Stretch', 'Tile' } },
    { 'imageMode', type = 'string' },
    { 'lightEmission', type = 'number' },
    { 'lightInfluence', type = 'number' },
    { 'maxDistance', type = 'number', min = 0 },
    { 'pixelate', type = 'boolean' },
    { 'receiveShadow', type = 'boolean' },
    { 'ribbonKind', type = 'string' },
    { 'segments', type = 'number' },
    { 'shadowAlphaCutoff', type = 'number' },
    { 'shadowGroup', type = 'string', options = GroupOptions.layer },
    { 'texture', type = 'string' },
    { 'textureLength', type = 'number' },
    { 'textureMode', type = 'string' },
    { 'textureOffset', type = 'vector2' },
    { 'textureSize', type = 'vector2' },
    { 'textureSpeed', type = 'number' },
    { 'tileOffset', type = 'vector2' },
    { 'tileSize', type = 'table' },
    { 'width0', type = 'number' },
    { 'width1', type = 'number' },
    { 'xml', type = 'string' },
    { 'zOffset', type = 'number' },
    { 'rampBindings', type = 'table', createOnly = true },
})
C.defaults = {
    width0 = 1,
    width1 = 1,
    curveSize0 = 0,
    curveSize1 = 0,
    segments = 10,
}
for key, value in pairs(Ribbon.defaults) do
    C.defaults[key] = value
end
C.defaults.textureLength = 4

Ribbon.describe(C, {
    attachment0 = {
        kind = 'node',
        nodeClass = 'Node3D',
    },
    attachment1 = { kind = 'node', nodeClass = 'Node3D' },
    width0 = { min = 0 },
    width1 = { min = 0 },
    curveSize0 = {},
    curveSize1 = {},
    segments = {
        min = 1,
        max = 128,
    },
})

function C.initialize(self)
    Ribbon.initialize(self, 'Beam3D', C.defaults)
    V.number(self.width0, 'Beam3D.width0', 0)
    V.number(self.width1, 'Beam3D.width1', 0)
    V.number(self.segments, 'Beam3D.segments', 1, 128)
end

function C.mount(world, properties, parent)
    return Ribbon.mount(world, properties, parent, 'Beam3D')
end

return C
