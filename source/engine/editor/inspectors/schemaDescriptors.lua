local bodyOf = require('source.engine.physics.bodyOf')
local descriptions = {
    Camera3D = {
        projectionMode = {
            options = { 'Perspective', 'Orthographic' },
        },
        fov = {
            min = 1,
            max = 179,
            visibleWhen = { key = 'projectionMode', equals = 'Perspective' },
        },
        orthoSize = {
            min = 0.001,
            visibleWhen = { key = 'projectionMode', equals = 'Orthographic' },
        },
        zoom = {
            min = 0.01,
            visibleWhen = { key = 'projectionMode', equals = 'Orthographic' },
        },
        orthoNear = {
            visibleWhen = { key = 'projectionMode', equals = 'Orthographic' },
        },
        near = {
            min = 0.001,
            visibleWhen = { key = 'projectionMode', equals = 'Perspective' },
        },
        far = { min = 0.002 },
    },
    Body3D = {
        mass = {
            get = function(node)
                return node.mass or bodyOf(node) and bodyOf(node):getMass()
            end,
            min = 0.00001,
        },
        density = { min = 0.00001 },
    },
    Decal3D = {
        canvasPixelsPerUnit = { visibleWhen = { key = 'imageMode', equals = 'Tiles' } },
        imageOffset = { visibleWhen = { key = 'imageMode', equals = 'Decal' } },
    },
}

return descriptions
