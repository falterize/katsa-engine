-- canvas_item shaders (Shader2D): the screen and node coordinates, the picture under the effect
-- (the 3D render included) and textures of their own given as uniforms.
local Resources = require('source.engine.core.resources')
local World3D = require('source.engine.world.world')
local Renderer = require('source.engine.graphics.pipeline.renderer')
local UI = require('source.engine.ui')

local Module = {}

local WIDTH, HEIGHT = 120, 60
local fixtures = 'validation/tests/fixtures/shaders/'

local function near(a, b, tolerance)
    return math.abs(a - b) <= (tolerance or 0.05)
end

-- A world with a red wall filling the view, and a screen UI over it.
local function scene()
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local settings = require('source.engine.graphics.lighting.defaults').create()
    settings.shadows.enabled, settings.sky.enabled, settings.fog.enabled = false, false, false
    settings.ambient = { 255, 255, 255 }
    local world = World3D.new(resources, settings)
    local camera = world:addCamera({ position = { 0, 5, 0 }, drawDistance = 800 })
    world:setCamera(camera)
    world.environment.render.msaa, world.environment.render.renderDensity = 0, 1
    world:create(
        'Mesh3D',
        { name = 'Wall', position = { 0, 5, 40 }, size = { 400, 200, 2 }, color = { 1, 0, 0 } }
    )
    local renderer = Renderer.new(resources)
    renderer.targetWidth, renderer.targetHeight = WIDTH, HEIGHT
    local ui = UI.new(WIDTH, HEIGHT, resources):bindWorld(world)
    ui.parent = world._node
    ui.layoutMode = 'Fit'
    local canvas = katsa.graphics.newCanvas(WIDTH, HEIGHT)
    local frame = 0
    local function shot()
        frame = frame + 1
        -- As the scene presents a frame: the 3D render first, the interface over it.
        local picture = renderer:draw(world, camera, frame, true)
        ui.backgroundRenderer, ui.backgroundCanvas = renderer, renderer.canvas
        katsa.graphics.setCanvas(canvas)
        katsa.graphics.clear(0, 0, 0, 1)
        katsa.graphics.draw(picture)
        ui:draw()
        katsa.graphics.setCanvas()
        return canvas:newImageData()
    end
    return { world = world, ui = ui, shot = shot, resources = resources }
end

local function effect(s, file, properties)
    properties = properties or {}
    properties.name = properties.name or file
    properties.shaderPath = fixtures .. file
    properties.position = properties.position or { 0, 0, 0, 0 }
    properties.size = properties.size or { 1, 0, 1, 0 }
    return s.ui:create('Shader2D', properties, s.ui.content)
end

local function screenUV(self)
    local s = scene()
    -- Interface under the effect (a Default2D effect works on the interface).
    s.ui:create(
        'Frame',
        { position = { 0, 0, 0, 0 }, size = { 1, 0, 1, 0 }, backgroundColor = { 1, 1, 1 } },
        s.ui.content
    )
    local node = effect(s, 'screenUV2D.glsl')
    s.shot()
    local image = s.shot()
    local r, g = image:getPixel(WIDTH * 0.25, HEIGHT * 0.75)
    self:check(
        near(r, 0.25) and near(g, 0.75),
        ('SCREEN_UV runs 0..1 over the screen from the top-left (%.2f, %.2f at 25%%, 75%%)'):format(
            r,
            g
        )
    )
    -- On a node covering the right half, UV runs 0..1 inside the node and SCREEN_UV over the
    -- screen.
    node.shaderPath = fixtures .. 'nodeUV2D.glsl'
    node.position, node.size = { 0.5, 0, 0, 0 }, { 0.5, 0, 1, 0 }
    s.shot()
    image = s.shot()
    r, g = image:getPixel(WIDTH * 0.75, HEIGHT * 0.5)
    local b = select(3, image:getPixel(WIDTH * 0.75, HEIGHT * 0.5))
    self:check(
        near(r, 0.5) and near(g, 0.5) and near(b, 0.75),
        ('UV runs 0..1 inside the node, SCREEN_UV over the screen (%.2f, %.2f, %.2f)'):format(
            r,
            g,
            b
        )
    )
    s.world:release()
end

local function screenTexture(self)
    local s = scene()
    -- A layer of its own interacts with every layer, Default3D included.
    s.world.shaderLayers:add('Screen', 10)
    local node = effect(s, 'screenOver3D2D.glsl', { shaderLayer = 'Screen' })
    s.shot()
    local r, g, b = s.shot():getPixel(WIDTH / 2, HEIGHT / 2)
    self:check(
        b > 0.4 and r < 0.1,
        ('hint_screen_texture reads the 3D render under a Shader2D whose layer reaches it (%.2f, %.2f, %.2f)'):format(
            r,
            g,
            b
        )
    )
    -- Default2D does not interact with Default3D: the effect works on the interface only and
    -- leaves the 3D render as it is, instead of covering it with the empty interface picture.
    node.shaderLayer = 'Default2D'
    s.shot()
    r, g, b = s.shot():getPixel(WIDTH / 2, HEIGHT / 2)
    self:check(
        r > 0.4 and b < 0.1,
        ('A Shader2D whose layer does not reach 3D leaves the 3D render untouched (%.2f, %.2f, %.2f)'):format(
            r,
            g,
            b
        )
    )
    s.ui:create(
        'Frame',
        {
            position = { 0, 0, 0, 0 },
            size = { 1, 0, 1, 0 },
            backgroundColor = { 0, 1, 0 },
            zIndex = -1,
        },
        s.ui.content
    )
    s.shot()
    r, g, b = s.shot():getPixel(WIDTH / 2, HEIGHT / 2)
    self:check(
        g > 0.9 and r < 0.1 and b < 0.1,
        ('...and still processes the interface under it (%.2f, %.2f, %.2f)'):format(r, g, b)
    )
    s.world:release()
end

local function ownTexture(self)
    local s = scene()
    local green = katsa.graphics.newCanvas(4, 4)
    katsa.graphics.setCanvas(green)
    katsa.graphics.clear(0, 1, 0, 1)
    katsa.graphics.setCanvas()
    -- The effect works on the interface: a blue frame under it.
    s.ui:create(
        'Frame',
        { position = { 0, 0, 0, 0 }, size = { 1, 0, 1, 0 }, backgroundColor = { 0, 0, 1 } },
        s.ui.content
    )
    local node = effect(s, 'sampler2D.glsl', { uniforms = { pattern = green } })
    s.shot()
    local image = s.shot()
    local r, g = image:getPixel(WIDTH * 0.25, HEIGHT / 2)
    local r2, g2 = image:getPixel(WIDTH * 0.75, HEIGHT / 2)
    self:check(
        g > 0.9 and r < 0.1 and r2 < 0.1 and g2 < 0.1,
        ('A sampler2D uniform shows its own texture (left %.2f %.2f, right %.2f %.2f)'):format(
            r,
            g,
            r2,
            g2
        )
    )
    node.uniforms = { pattern = 'white' }
    s.shot()
    image = s.shot()
    r, g = image:getPixel(WIDTH * 0.25, HEIGHT / 2)
    local _, _, blue = image:getPixel(WIDTH * 0.25, HEIGHT / 2)
    self:check(
        r > 0.9 and g > 0.9 and blue > 0.9,
        'A sampler2D uniform also takes a texture path or manifest name'
    )
    s.world:release()
end

function Module.run(self)
    screenUV(self)
    screenTexture(self)
    ownTexture(self)
end

return Module
