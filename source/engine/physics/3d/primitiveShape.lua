-- Collider3D primitives (Sphere, Capsule, Cylinder, Cone) are sized by `size`, like a Mesh3D, but
-- they are always round: a Sphere uses the largest of X, Y, Z for all three, the others use the
-- larger of X and Z for both (Y stays the height). A stretched shape needs a Geometry or Points
-- collider with its own model.
local PrimitiveShape = {}

local MINIMUM = 1e-3
local round = { Sphere = true, Capsule = true, Cylinder = true, Cone = true }
local warned = {}

PrimitiveShape.round = round

local function same(a, b)
    return math.abs(a - b) <= 1e-4 * math.max(math.abs(a), math.abs(b))
end

-- True when `size` holds three positive finite numbers.
function PrimitiveShape.valid(size)
    for axis = 1, 3 do
        local value = size[axis]
        if type(value) ~= 'number' or not (value > 0 and value < math.huge) then
            return false
        end
    end
    return true
end

-- Returns the round size for a primitive shape and whether `size` had to change.
function PrimitiveShape.normalize(shape, size)
    for axis = 1, 3 do
        local value = size[axis]
        assert(
            type(value) == 'number' and value > 0 and value < math.huge,
            'Collider3D.size must be positive numbers for a '
                .. shape
                .. ', got '
                .. tostring(value)
        )
    end
    local x, y, z = size[1], size[2], size[3]
    if shape == 'Sphere' then
        local largest = math.max(x, y, z)
        return { largest, largest, largest }, not (same(x, y) and same(y, z))
    end
    local largest = math.max(x, z)
    return { largest, y, largest }, not same(x, z)
end

-- The message for a size that was made round, or nil when the size already was.
function PrimitiveShape.describe(shape, size)
    local fixed, changed = PrimitiveShape.normalize(shape, size)
    if not changed then
        return nil, fixed
    end
    return string.format(
        '%s size { %g, %g, %g } is not round, so it is used as { %g, %g, %g }; for a stretched '
            .. 'shape use a Geometry or Points collider with your own model',
        shape,
        size[1],
        size[2],
        size[3],
        fixed[1],
        fixed[2],
        fixed[3]
    ),
        fixed
end

-- Returns the collider itself, or (for a primitive) a view of it with the `radius` and `height`
-- the backends build. Sizes that are not round are fixed here and reported once per value.
function PrimitiveShape.resolve(collider, fallback, owner)
    if not round[collider.shape] then
        return collider
    end
    local size = collider.size or fallback or { 1, 1, 1 }
    local message, fixed = PrimitiveShape.describe(collider.shape, size)
    if message and not warned[message] then
        warned[message] = true
        katsa.log.warn(
            (
                owner and require('source.engine.core.util.describe').node(owner) .. ': '
                or 'Collider3D '
            ) .. message,
            'Physics'
        )
    end
    local shape, radius, height = collider.shape, fixed[1] * 0.5, fixed[2]
    if shape == 'Capsule' then
        -- A capsule with no straight part is a sphere (native capsules need one).
        height = fixed[2] - fixed[1]
        if height <= MINIMUM then
            shape = 'Sphere'
        end
    end
    return setmetatable({ shape = shape, radius = radius, height = height }, { __index = collider })
end

return PrimitiveShape
