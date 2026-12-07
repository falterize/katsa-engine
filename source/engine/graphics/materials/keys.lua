-- The authored surface fields a material copies, compares and blends. One list for the surface
-- renderer, the blend cache and the node tracking policy: a field added here reaches all three.
local Keys = {}

Keys.scalars = {
    'transparency',
    'colorMap',
    'normalMap',
    'roughnessMap',
    'metalnessMap',
    'occlusionMap',
    'emissionMap',
    'roughness',
    'metalness',
    'normalScale',
    'occlusionStrength',
    'emissionStrength',
    'pixelate',
    'alphaMode',
    'alphaCutoff',
    'imageMode',
    'xml',
    'fitMode',
    'atlasFrame',
}

Keys.vectors = {
    'color',
    'emissionColor',
    'atlasGrid',
    'textureSize',
    'textureOffset',
    'tileSize',
    'tileOffset',
}

return Keys
