-- A box whose texture repeats every `tile` meters on every face, whatever its size. The built-in Box
-- shape stretches one texture over each face, which smears a big wall; here the UVs are in meters.
-- Geometry is cached per size, so many equal crates share one mesh.
local BoxMesh = { className = 'BoxMesh' }

-- Each face: normal, then the u and v axes (their cross product is the normal) and which size
-- component runs along each.
local FACES = {
    { n = { 1, 0, 0 }, u = { 0, 0, -1 }, v = { 0, 1, 0 } },
    { n = { -1, 0, 0 }, u = { 0, 0, 1 }, v = { 0, 1, 0 } },
    { n = { 0, 1, 0 }, u = { 1, 0, 0 }, v = { 0, 0, -1 } },
    { n = { 0, -1, 0 }, u = { 1, 0, 0 }, v = { 0, 0, 1 } },
    { n = { 0, 0, 1 }, u = { 1, 0, 0 }, v = { 0, 1, 0 } },
    { n = { 0, 0, -1 }, u = { -1, 0, 0 }, v = { 0, 1, 0 } },
}

local cache = setmetatable({}, { __mode = 'k' })

local function extent(axis, half)
    return math.abs(axis[1]) * half[1] + math.abs(axis[2]) * half[2] + math.abs(axis[3]) * half[3]
end

-- The geometry of a box of `size`; `tile` is the meters per texture repeat (0: the texture covers
-- each face once).
function BoxMesh.geometry(world, size, tile)
    local key = string.format('%.3f,%.3f,%.3f,%.3f', size[1], size[2], size[3], tile)
    cache[world] = cache[world] or {}
    local found = cache[world][key]
    if found then
        return found
    end
    local half = { size[1] / 2, size[2] / 2, size[3] / 2 }
    local vertices = {}
    for _, face in ipairs(FACES) do
        local n, u, v = face.n, face.u, face.v
        local width, height = extent(u, size), extent(v, size)
        local center = { n[1] * extent(n, half), n[2] * extent(n, half), n[3] * extent(n, half) }
        local uScale = tile > 0 and width / tile or 1
        local vScale = tile > 0 and height / tile or 1
        local corner = {}
        for i = 1, 3 do
            corner[i] = center[i] - u[i] * width / 2 - v[i] * height / 2
        end
        local function point(a, b)
            return {
                corner[1] + u[1] * width * a + v[1] * height * b,
                corner[2] + u[2] * width * a + v[2] * height * b,
                corner[3] + u[3] * width * a + v[3] * height * b,
                a * uScale,
                (1 - b) * vScale,
                n[1],
                n[2],
                n[3],
            }
        end
        local p0, p1, p2, p3 = point(0, 0), point(1, 0), point(1, 1), point(0, 1)
        vertices[#vertices + 1] = p0
        vertices[#vertices + 1] = p1
        vertices[#vertices + 1] = p2
        vertices[#vertices + 1] = p0
        vertices[#vertices + 1] = p2
        vertices[#vertices + 1] = p3
    end
    local geometry = Geometry.mesh(vertices)
    world.resources:own(geometry.mesh)
    cache[world][key] = geometry
    return geometry
end

-- Creates the mesh node of a box under `parent` (usually a body): the textured picture only.
function BoxMesh.createMesh(world, props, parent)
    local surface = Surfaces.get(props.surface)
    local mesh = world:create('Mesh3D', {
        name = props.name,
        geometry = BoxMesh.geometry(world, props.size, surface.tile),
        size = { 1, 1, 1 },
        color = props.color or surface.tint,
        castShadow = props.castShadow ~= false,
        receiveShadow = true,
        position = props.meshPosition,
    }, parent)
    world:create('SurfaceAppearance3D', {
        colorMap = surface.map,
        color = props.color or surface.tint,
        roughness = 0.9,
        pixelate = true,
    }, mesh)
    return mesh
end

return BoxMesh
