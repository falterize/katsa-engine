local unpack = require('../../math.array').unpack
local Math = require('../../math.math3d')

local Cascades = {}
-- Each directional source uses three nested, camera-centred snapped maps. The centre is snapped to
-- whole texels on all three light axes and rebuilt from the snapped coordinates alone, so a map's
-- matrix changes only when the camera crosses a texel: snapping only across the light let every
-- camera move (a head bob of millimetres) shift the depth range and redraw all three maps.
Cascades.count = 3
Cascades.matrixRows = 32 * 6
Cascades.fractions = { 1 / 8, 1 / 3, 1 }

function Cascades.prepare(camera, direction, distance, resolution, cascade, position)
    local fx, fy, fz = Math.normalize(unpack(direction))
    local rx, ry, rz = Math.normalize(fz, 0, -fx + (math.abs(fy) > 0.99 and 0.00001 or 0))
    local ux, uy, uz = fy * rz - fz * ry, fz * rx - fx * rz, fx * ry - fy * rx
    local p = camera.worldPosition or camera.position
    local extent = distance * Cascades.fractions[cascade]
    local texel = 2 * extent / resolution
    local right = math.floor((p[1] * rx + p[2] * ry + p[3] * rz) / texel + 0.5) * texel
    local up = math.floor((p[1] * ux + p[2] * uy + p[3] * uz) / texel + 0.5) * texel
    local forward = math.floor((p[1] * fx + p[2] * fy + p[3] * fz) / texel + 0.5) * texel - distance
    position[1], position[2], position[3] =
        rx * right + ux * up + fx * forward,
        ry * right + uy * up + fy * forward,
        rz * right + uz * up + fz * forward
    return extent, texel
end

return Cascades
