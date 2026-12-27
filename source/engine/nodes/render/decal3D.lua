local Node = require('../core.baseNode')
local Math = require('../../math.math3d')
local Brightness = require('../../components.rendering.brightness')
local Tint = require('../../components.rendering.tint')
local Properties = require('source.engine.nodes.core.properties')

local Class = Node.define('Decal3D', 'Node3D')
Properties.define(Class, {
    { 'adornee', type = 'node' },
    { 'supportStatus', type = 'string' },
    { 'brightness', type = 'number', min = 0 },
    { 'supportSize', type = 'table' },
    { 'spatialPosition', type = 'table' },
    { 'position', type = 'vector3' },
    { 'size', type = 'udim2' },
    { 'anchorPoint', type = 'vector2', min = 0, max = 1 },
    { 'relativeTo', type = 'string', options = { 'XY', 'XX', 'YY' } },
    { 'positionRelativeTo', type = 'string', options = { 'XY', 'XX', 'YY' } },
    { 'sizeRelativeTo', type = 'string', options = { 'XY', 'XX', 'YY' } },
    { 'face', type = 'string', options = { 'Front', 'Back', 'Left', 'Right', 'Top', 'Bottom' } },
    { 'surfaceOffset', type = 'number', min = 0.0001 },
    { 'image', type = 'string' },
    { 'fitMode', type = 'string', options = { 'Fit', 'Crop', 'Stretch', 'Tile' } },
    { 'pixelate', type = 'boolean' },
    { 'textureSize', type = 'vector2' },
    { 'textureOffset', type = 'vector2' },
    { 'tileSize', type = 'udim2' },
    { 'tileOffset', type = 'vector2' },
    {
        'canvasPixelsPerUnit',
        type = 'number',
        visibleWhen = { key = 'imageMode', equals = 'Tiles' },
    },
    { 'imageOffset', type = 'table', visibleWhen = { key = 'imageMode', equals = 'Decal' } },
    { 'imageRotation', type = 'number' },
    { 'color', type = 'color' },
    { 'transparency', type = 'number', min = 0, max = 1 },
    { 'onTop', type = 'boolean' },
    { 'lightInfluence', type = 'number' },
    { 'receiveShadow', type = 'boolean' },
    { 'maxDistance', type = 'number', min = 0 },
    { 'zIndex', type = 'number', min = -100000, max = 100000, integer = true },
    { 'doubleSided', type = 'boolean' },
    { 'atlasFrame', type = 'number' },
    { 'atlasGrid', type = 'vector2' },
    { 'imageMode', type = 'string' },
    { 'xml', type = 'string' },
})
require('../../components.media.image').describe(Class)
require('../../components.illumination.lighting').describe(Class)
require('../../components.rendering.renderRange').describe(Class)
Brightness.describe(Class)
function Class.mount(world, properties, parent)
    properties.face = properties.face or 'Front'
    require('source.engine.world.rendering.surfaces.faces').validate(properties.face)
    properties.imageMode = properties.imageMode or 'Decal'
    Tint.normalize(properties, 'Decal3D')
    properties.onTop = properties.onTop == true
    -- A decal faces one way like a mesh face; doubleSided also shows (and picks) its back.
    properties.doubleSided = properties.doubleSided == true
    require('source.engine.components.illumination.lighting').normalize(properties, 0)
    require('source.engine.components.rendering.renderRange').normalize(properties, 500)
    properties.zIndex = properties.zIndex or 0
    properties.atlasGrid = properties.atlasGrid or { 1, 1 }
    properties.atlasFrame = properties.atlasFrame or 0
    properties.textureSize = properties.textureSize or { 8, 8 }
    properties.textureOffset = properties.textureOffset or { 0, 0 }
    properties.tileSize = properties.tileSize or { 0.25, 0, 0.25, 0 }
    properties.tileOffset = properties.tileOffset or { 0, 0 }
    properties.fitMode = properties.fitMode or 'Stretch'
    properties.canvasPixelsPerUnit = properties.canvasPixelsPerUnit or 16
    properties.imageOffset = properties.imageOffset or { 0, 0 }
    properties.imageRotation = properties.imageRotation or 0
    if properties.position and #properties.position == 3 then
        properties.spatialPosition = properties.position
        properties.position = nil
    end
    properties.anchorPoint = properties.anchorPoint or { 0.5, 0.5 }
    properties.relativeTo = properties.relativeTo or 'XY'
    properties.spatialPosition = properties.spatialPosition or { 0, 0, 0 }
    properties.position = properties.position or { 0.5, 0, 0.5, 0 }
    assert(not properties.size or #properties.size == 4, 'Decal3D Size requires four components')
    properties.size = properties.size or { 1, 0, 1, 0 }
    require('source.engine.components.media.image').initialize(properties)
    properties._decalMode = properties.imageMode
    properties._world = world
    properties.matrix = Math.identity()
    properties.normal = {}
    properties.geometry = world.surfaceQuad
    properties.image = properties.image or ''
    properties.textureImage = require('source.engine.components.media.image').resolve(
        world.resources,
        properties,
        properties.image,
        world.environment
    )
    local reference = properties.adornee
    if reference then
        local ok, reason = require('source.engine.world.rendering.surfaces.support').valid(
            { _world = world },
            reference
        )
        assert(ok, reason)
    end
    rawset(properties, 'adornee', nil)
    Brightness.normalize(properties, 1, 'Decal3D')
    properties.supportSize = properties.supportSize or { 1, 1, 1 }
    require('source.engine.core.util.validate').vector(
        properties.supportSize,
        'Decal3D.supportSize',
        3
    )
    for i = 1, 3 do
        assert(properties.supportSize[i] > 0, 'Decal3D.supportSize must be positive')
    end
    local node = Node.adopt(properties, 'Decal3D')
    require('source.engine.world.rendering.surfaces.support').initialize(node, reference)
    node.parent = parent
    world.decals[#world.decals + 1] = node
    node:onDestroy(function()
        for i = #world.decals, 1, -1 do
            if world.decals[i] == node then
                table.remove(world.decals, i)
                break
            end
        end
    end)
    return node
end

-- Rebinds the image, the XML manifest or the image mode when their properties changed. Called by
-- the renderer.
function Class:update(world, camera)
    if
        self.image ~= self._imagePath
        or self.xml ~= self._xmlPath
        or self.imageMode ~= self._decalMode
        or require('source.engine.components.media.image').pixelate(self, world.environment)
            ~= self._imagePixel
    then
        self.textureImage = require('source.engine.components.media.image').resolve(
            world.resources,
            self,
            self.image,
            world.environment
        )
        self._xmlPath, self._decalMode = self.xml, self.imageMode
        self._imagePath, self._imagePixel =
            self.image,
            require('source.engine.components.media.image').pixelate(self, world.environment)
    end
    assert(
        self.imageMode == 'Decal'
            or self.imageMode == 'Texture'
            or self.imageMode == 'Tiles'
            or self.imageMode == 'Atlas'
            or self.imageMode == 'XML',
        'Decal3D.imageMode must be Decal, Texture, Tiles, Atlas or XML'
    )
    require('source.engine.world.rendering.surfaces.faces').update(self, camera)
end

-- Sets the adornee: the node or surface the decal is projected onto instead of its parent; nil
-- clears it.
function Class:setAdornee(reference)
    return require('source.engine.world.rendering.surfaces.support').set(self, reference)
end

return Class
