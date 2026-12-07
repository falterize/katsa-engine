-- Canonical authored rendering fields shared by node tracking and renderer snapshots.
local Keys = require('../../graphics.materials.keys')

local nodeKeys = {
    'parent',
    'visible',
    'enabled',
    'transparency',
    'inheritScale',
    'layerGroup',
    'shadowGroup',
    'layers',
    'shadowLayers',
}
local nodeVectors =
    { 'position', 'spatialPosition', 'rotation', 'scale', 'size', 'poseMatrix', 'physicsMatrix' }
local meshKeys = {
    'maxBoneInfluences',
    'bonePaletteLimit',
    'geometry',
    'castShadow',
    'receiveShadow',
    'onTop',
    'doubleSided',
    'lightInfluence',
    'blend',
    'alphaCutoff',
    'maxDistance',
    'shadowBoundsPadding',
    'imageMode',
    'xml',
    'fitMode',
    'atlasFrame',
    'pixelate',
    'shadowRevision',
}
local meshVectors = {
    'color',
    'localMatrix',
    'atlasGrid',
    'textureSize',
    'textureOffset',
    'tileSize',
    'tileOffset',
}
local surfaceKeys = { 'layerGroup', 'enabled' }
for _, key in ipairs(Keys.scalars) do
    surfaceKeys[#surfaceKeys + 1] = key
end
surfaceKeys[#surfaceKeys + 1] = '_packedMR'
local surfaceVectors = {}
for _, key in ipairs(Keys.vectors) do
    surfaceVectors[#surfaceVectors + 1] = key
end
local lightKeys = {
    'enabled',
    'type',
    'range',
    'radius',
    'brightness',
    'rainbow',
    'fogClearing',
    'castShadow',
    'priority',
    'forceUpdate',
}
local lightVectors = { 'color', 'direction' }
local cameraKeys = {
    'near',
    'far',
    'drawDistance',
    'referenceHeight',
    'fov',
    'projectionMode',
    'orthoSize',
    'orthoNear',
    'zoom',
}
return {
    nodeKeys = nodeKeys,
    nodeVectors = nodeVectors,
    meshKeys = meshKeys,
    meshVectors = meshVectors,
    surfaceKeys = surfaceKeys,
    surfaceVectors = surfaceVectors,
    lightKeys = lightKeys,
    lightVectors = lightVectors,
    cameraKeys = cameraKeys,
}
