-- Collider3D primitives (Sphere, Capsule, Cylinder, Cone) are sized by `size`, like a Mesh3D:
-- X and Z are the diameters and Y is the height (a Sphere uses the three axes as its diameters,
-- a Capsule's Y is its total height). The native shape of a backend is a round one, so a size
-- that is not round becomes a convex hull of the stretched shape.
local PrimitiveShape = {}

local SEGMENTS, RINGS = 24, 8
local MINIMUM = 1e-3
local round = { Sphere = true, Capsule = true, Cylinder = true, Cone = true }

local function same(a, b)
    return math.abs(a - b) <= 1e-4 * math.max(math.abs(a), math.abs(b))
end

-- One half of an ellipsoid (up = 1 above the equator, -1 below it), moved by `offset` along Y.
local function dome(vertices, rx, ry, rz, offset, up)
    for ring = 0, RINGS do
        local latitude = (math.pi * 0.5) * ring / RINGS
        local radius, height = math.cos(latitude), math.sin(latitude) * ry * up
        local count = ring == RINGS and 1 or SEGMENTS
        for i = 0, count - 1 do
            local angle = 2 * math.pi * i / SEGMENTS
            vertices[#vertices + 1] = {
                math.cos(angle) * rx * radius,
                height + offset,
                math.sin(angle) * rz * radius,
            }
        end
    end
end

local function circle(vertices, rx, rz, y)
    for i = 0, SEGMENTS - 1 do
        local angle = 2 * math.pi * i / SEGMENTS
        vertices[#vertices + 1] = { math.cos(angle) * rx, y, math.sin(angle) * rz }
    end
end

-- The points of the stretched shape, centred on the origin.
function PrimitiveShape.hull(shape, x, y, z)
    local rx, rz, vertices = x * 0.5, z * 0.5, {}
    if shape == 'Sphere' then
        dome(vertices, rx, y * 0.5, rz, 0, 1)
        dome(vertices, rx, y * 0.5, rz, 0, -1)
    elseif shape == 'Capsule' then
        local cap = (rx + rz) * 0.5
        local half = math.max(y * 0.5 - cap, MINIMUM * 0.5)
        dome(vertices, rx, cap, rz, half, 1)
        dome(vertices, rx, cap, rz, -half, -1)
    elseif shape == 'Cylinder' then
        circle(vertices, rx, rz, y * 0.5)
        circle(vertices, rx, rz, -y * 0.5)
    else
        vertices[1] = { 0, y * 0.5, 0 }
        circle(vertices, rx, rz, -y * 0.5)
    end
    return vertices
end

-- Returns the collider itself, or (for a primitive) a view of it with the round shape the
-- backends build: `radius` and `height` for a round size, `Convex` vertices otherwise.
function PrimitiveShape.resolve(collider, fallback)
    if not round[collider.shape] then
        return collider
    end
    local size = collider.size or fallback or { 1, 1, 1 }
    local x, y, z = size[1], size[2], size[3]
    for axis = 1, 3 do
        local value = size[axis]
        assert(
            type(value) == 'number' and value > 0 and value < math.huge,
            'Collider3D.size must be positive numbers for a '
                .. collider.shape
                .. ', got '
                .. tostring(value)
        )
    end
    local resolved
    if same(x, z) and (collider.shape ~= 'Sphere' or same(x, y)) then
        local shape, height = collider.shape, y
        if shape == 'Capsule' then
            -- A capsule with no straight part is a sphere (native capsules need one).
            height = y - x
            if height <= MINIMUM then
                shape = 'Sphere'
            end
        end
        resolved = { shape = shape, radius = x * 0.5, height = height }
    else
        resolved = { shape = 'Convex', vertices = PrimitiveShape.hull(collider.shape, x, y, z) }
    end
    return setmetatable(resolved, { __index = collider })
end

return PrimitiveShape
