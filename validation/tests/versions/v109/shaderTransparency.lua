-- Shader3D `transparency` mixes each shader of a stack back towards what it was given (0 only the
-- shader, 1 as if it were not there), in vertex, fragment and sky shaders; `enabled` switches a
-- Shader3D or a Shader2D off. The UICorner default radius stays { 0, 12 }.
local Resources = require('source.engine.core.resources')
local World3D = require('source.engine.world.world')
local Renderer = require('source.engine.graphics.pipeline.renderer')
local UI = require('source.engine.ui')

local Module = {}

local WIDTH, HEIGHT = 120, 60
local fixtures = 'validation/tests/fixtures/shaders/'

local function near(a, b, tolerance)
    return math.abs(a - b) <= (tolerance or 0.06)
end

local function scene(sky)
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local settings = require('source.engine.graphics.lighting.defaults').create()
    settings.shadows.enabled, settings.fog.enabled = false, false
    settings.sky.enabled = sky == true
    settings.ambient = { 255, 255, 255 }
    local world = World3D.new(resources, settings)
    local camera = world:addCamera({ position = { 0, 5, 0 }, drawDistance = 800 })
    world:setCamera(camera)
    world.environment.render.msaa, world.environment.render.renderDensity = 0, 1
    local renderer = Renderer.new(resources)
    renderer.targetWidth, renderer.targetHeight = WIDTH, HEIGHT
    local frame = 0
    local function shot()
        frame = frame + 1
        return renderer:draw(world, camera, frame, true):newImageData()
    end
    return {
        world = world,
        camera = camera,
        renderer = renderer,
        resources = resources,
        shot = shot,
    }
end

local function pixel(image, x, y)
    local r, g, b = image:getPixel(math.floor(WIDTH * x), math.floor(HEIGHT * y))
    return r, g, b
end

local function fragment(self)
    local s = scene()
    local wall = s.world:create('Mesh3D', {
        name = 'Wall',
        position = { 0, 5, 40 },
        size = { 400, 200, 2 },
        color = { 1, 1, 1 },
    })
    local green = s.world:create('Shader3D', { shaderPath = fixtures .. 'green.glsl' }, wall)
    local r, g, b = pixel(s.shot(), 0.5, 0.5)
    self:check(near(r, 0) and near(g, 1) and near(b, 0), 'transparency 0: only the shader')
    green.transparency = 0.5
    r, g, b = pixel(s.shot(), 0.5, 0.5)
    self:check(
        near(r, 0.5) and near(g, 1) and near(b, 0.5),
        ('transparency 0.5 mixes ALBEDO halfway (%.2f %.2f %.2f)'):format(r, g, b)
    )
    green.transparency = 1
    local lit = { pixel(s.shot(), 0.5, 0.5) }
    self:check(
        not near(lit[1], 0, 0.2) and near(lit[1], lit[2]) and near(lit[2], lit[3]),
        'transparency 1: the shader does not run (the lit white wall)'
    )
    self:check(
        require('source.engine.graphics.shaders.materialResolver').resolve(s.world, wall) == nil,
        'A fully transparent Shader3D is left out of the material'
    )
    green.transparency, green.enabled = 0, false
    local off = { pixel(s.shot(), 0.5, 0.5) }
    self:check(near(off[1], lit[1]) and near(off[2], lit[2]), 'enabled = false: not applied')
    green.enabled = true
    -- A stack: the second shader's transparency mixes towards the first one's result.
    local rotate = s.world:create(
        'Shader3D',
        { shaderPath = fixtures .. 'rotate3D.glsl', zIndex = 1, transparency = 0.5 },
        wall
    )
    r, g, b = pixel(s.shot(), 0.5, 0.5)
    self:check(
        near(r, 0) and near(g, 0.5) and near(b, 0.5),
        ('In a stack the weight mixes towards the previous shader (%.2f %.2f %.2f)'):format(r, g, b)
    )
    rotate:destroy()
end

local function vertex(self)
    local s = scene()
    local wall = s.world:create('Mesh3D', {
        name = 'Wall',
        position = { 0, 5, 40 },
        size = { 120, 200, 2 },
        color = { 1, 0, 0 },
    })
    local shrink = s.world:create('Shader3D', { shaderPath = fixtures .. 'shrink3D.glsl' }, wall)
    local image = s.shot()
    -- The wall is red, the empty background is not: its drawn width is the red span of a row.
    local function span()
        local count = 0
        for x = 0, WIDTH - 1 do
            local r, g = image:getPixel(x, math.floor(HEIGHT / 2))
            if r > 0.5 and g < 0.2 then
                count = count + 1
            end
        end
        return count
    end
    self:check(span() == 0, 'VERTEX *= 0 collapses the wall')
    shrink.transparency = 1 - 1e-4
    image = s.shot()
    local whole = span()
    shrink.transparency = 0.5
    image = s.shot()
    local half = span()
    self:check(
        whole > 20 and whole < WIDTH and math.abs(half - whole * 0.5) <= 2,
        ('transparency 0.5 mixes VERTEX: half the width (%d of %d pixels)'):format(half, whole)
    )
    local material =
        require('source.engine.graphics.shaders.materialResolver').resolve(s.world, wall)
    local weight = material and material.program.transparency[1]
    self:check(
        weight ~= nil and material.shadowShader:hasUniform(weight),
        'The shadow program mixes VERTEX with the same weight'
    )
end

local function sky(self)
    local s = scene(true)
    local node = s.world:create('Shader3D', { shaderPath = fixtures .. 'skyPlain.glsl' })
    local full = { pixel(s.shot(), 0.5, 0.15) }
    node.transparency = 1
    local plain = { pixel(s.shot(), 0.5, 0.15) }
    node.transparency = 0.5
    local half = { pixel(s.shot(), 0.5, 0.15) }
    local ok = near(full[2], 1, 0.05)
    for i = 1, 3 do
        ok = ok and near(half[i], (full[i] + plain[i]) * 0.5, 0.04)
    end
    self:check(
        ok,
        ('A sky shader at transparency 0.5 is halfway to the world sky (%.2f %.2f %.2f)'):format(
            half[1],
            half[2],
            half[3]
        )
    )
end

local function shader2D(self)
    local s = scene()
    s.world:create('Mesh3D', {
        name = 'Wall',
        position = { 0, 5, 40 },
        size = { 400, 200, 2 },
        color = { 1, 1, 1 },
    })
    local ui = UI.new(WIDTH, HEIGHT, s.resources):bindWorld(s.world)
    ui.parent = s.world._node
    ui.layoutMode = 'Fit'
    local canvas = katsa.graphics.newCanvas(WIDTH, HEIGHT)
    local panel = ui:create('Frame', {
        position = { 0, 0, 0, 0 },
        size = { 1, 0, 1, 0 },
        backgroundColor = { 1, 1, 0 },
        backgroundTransparency = 0,
    }, ui.content)
    local effect = ui:create('Shader2D', { shaderPath = fixtures .. 'invert.glsl' }, panel)
    local frame = 0
    local function shot()
        frame = frame + 1
        local picture = s.renderer:draw(s.world, s.camera, frame, true)
        ui.backgroundRenderer, ui.backgroundCanvas = s.renderer, s.renderer.canvas
        katsa.graphics.setCanvas(canvas)
        katsa.graphics.clear(0, 0, 0, 1)
        katsa.graphics.draw(picture)
        ui:draw()
        katsa.graphics.setCanvas()
        return canvas:newImageData()
    end
    shot()
    local r, g, b = pixel(shot(), 0.5, 0.5)
    self:check(near(r, 0) and near(g, 0) and near(b, 1), 'Shader2D inverts its yellow parent')
    effect.enabled = false
    shot()
    r, g, b = pixel(shot(), 0.5, 0.5)
    self:check(near(r, 1) and near(g, 1) and near(b, 0), 'Shader2D enabled = false: not applied')
    local corner = ui:create('UICorner', {}, panel)
    self:check(
        corner.radius[1] == 0 and corner.radius[2] == 12,
        'UICorner radius defaults to { 0, 12 }'
    )
end

function Module.run(self)
    fragment(self)
    vertex(self)
    sky(self)
    shader2D(self)
end

return Module
