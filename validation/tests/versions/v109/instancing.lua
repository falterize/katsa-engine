-- Instancing: identical opaque Mesh3D nodes share one draw call, and graphics.drawInstanced draws
-- a mesh several times with per-instance attributes or katsa_InstanceID (docs/manual/3d/09-lod-and-instancing.md).
local Resources = require('source.engine.core.resources')
local World3D = require('source.engine.world.world')
local Renderer = require('source.engine.graphics.pipeline.renderer')

local Module = {}

local function build()
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local settings = require('source.engine.graphics.lighting.defaults').create()
    settings.debug.gizmos.enabled, settings.shadows.enabled = false, false
    local world = World3D.new(resources, settings)
    local camera = world:addCamera({ position = { 0, 0, -30 }, drawDistance = 200 })
    world:setCamera(camera)
    local renderer = Renderer.new(resources)
    renderer.targetWidth, renderer.targetHeight = 160, 90
    world.environment.render.msaa, world.environment.render.renderDensity = 0, 1
    return world, camera, renderer
end

local frame = 0

-- Draw calls of the first frame after a change (later frames may reuse the image).
local function draws(world, camera, renderer)
    frame = frame + 1
    local before = katsa.graphics.getStats().drawcalls
    renderer:draw(world, camera, frame, true)
    return katsa.graphics.getStats().drawcalls - before
end

local function cubes(world, prefix, count, extra)
    for i = 1, count do
        local props = { name = prefix .. i, position = { i - 10, 0, 0 }, size = { 0.5, 0.5, 0.5 } }
        for key, value in pairs(extra and extra(i) or {}) do
            props[key] = value
        end
        world:create('Mesh3D', props)
    end
end

local function automatic(self)
    local world, camera, renderer = build()
    cubes(world, 'One', 1)
    local one = draws(world, camera, renderer)
    cubes(world, 'Same', 20, function(i)
        return {
            size = { 0.2 + i / 40, 0.5, 0.5 },
            scale = { 1 + i / 20, 1, 1 + i / 10 },
            rotation = { 0, i * 10, 0 },
        }
    end)
    self:check(
        draws(world, camera, renderer) == one,
        'Twenty-one cubes with one material cost the draw calls of one'
    )
    cubes(world, 'Colour', 20, function(i)
        return { color = { i / 20, 0.2, 0.2 } }
    end)
    self:check(
        draws(world, camera, renderer) >= one + 20,
        'Every different colour is a separate draw call'
    )
    local before = draws(world, camera, renderer)
    cubes(world, 'Glass', 20, function()
        return { transparency = 0.5 }
    end)
    self:check(draws(world, camera, renderer) >= before + 20, 'Transparent cubes are not instanced')
end

local function lowLevel(self)
    local graphics = katsa.graphics
    local canvas = graphics.newCanvas(32, 8)
    local function render(shader, mesh, count)
        graphics.push('all')
        graphics.setCanvas(canvas)
        graphics.clear(0, 0, 0, 1)
        graphics.setShader(shader)
        graphics.setColor(1, 1, 1, 1)
        graphics.drawInstanced(mesh, count)
        graphics.setCanvas()
        graphics.pop()
        return canvas:newImageData()
    end
    local base = graphics.newMesh({ { 'VertexPosition', 'float', 2 } }, {
        { 0, 0 },
        { 6, 0 },
        { 0, 6 },
        { 6, 0 },
        { 0, 6 },
        { 6, 6 },
    }, 'triangles')
    local offsets = graphics.newMesh({ { 'Offset', 'float', 2 } }, {
        { 2, 1 },
        { 12, 1 },
        { 22, 1 },
    }, 'points')
    local withAttribute = graphics.newShader([[
attribute vec2 Offset;
vec4 position(mat4 transformProjection, vec4 vertexPosition) {
    return transformProjection * (vertexPosition + vec4(Offset, 0.0, 0.0));
}]])
    base:attachAttribute('Offset', offsets, 'perinstance')
    local image = render(withAttribute, base, 3)
    local lit = function(x)
        return (image:getPixel(x, 4)) > 0.9
    end
    self:check(
        lit(4) and lit(14) and lit(24) and not lit(10) and not lit(20),
        'drawInstanced draws one copy per instance at its per-instance offset'
    )
    image = render(withAttribute, base, 2)
    self:check(lit(14) and not lit(24), 'The count decides how many instances are drawn')
    base:detachAttribute('Offset')
    local byIndex = graphics.newShader([[
vec4 position(mat4 transformProjection, vec4 vertexPosition) {
    return transformProjection * (vertexPosition + vec4(float(katsa_InstanceID) * 10.0, 0.0, 0.0, 0.0));
}]])
    image = render(byIndex, base, 3)
    self:check(
        lit(2) and lit(12) and lit(22) and not lit(8),
        'katsa_InstanceID tells the vertex shader which instance it draws'
    )
end

function Module.run(self)
    automatic(self)
    lowLevel(self)
end

return Module
