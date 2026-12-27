-- Shader3D and Shader2D in one frame: Shader3D nodes on a mesh and on the whole World3D shape the
-- 3D render, then Shader2D effects run on a panel and on the whole World2D, in layers that reach the
-- 3D render and in layers that do not. The effects are picked so that every wrong order or scope
-- gives a different colour.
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

local function rgb(image, x, y)
    local r, g, b = image:getPixel(math.floor(WIDTH * x), math.floor(HEIGHT * y))
    return r, g, b
end

local function scene()
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local settings = require('source.engine.graphics.lighting.defaults').create()
    settings.shadows.enabled, settings.sky.enabled, settings.fog.enabled = false, false, false
    settings.ambient = { 255, 255, 255 }
    local world = World3D.new(resources, settings)
    local camera = world:addCamera({ position = { 0, 5, 0 }, drawDistance = 800 })
    world:setCamera(camera)
    world.environment.render.msaa, world.environment.render.renderDensity = 0, 1
    -- Two walls side by side fill the view: the left one gets a Shader3D of its own.
    local left = world:create('Mesh3D', {
        name = 'Left',
        position = { -100, 5, 40 },
        size = { 200, 200, 2 },
        color = { 1, 1, 1 },
    })
    world:create('Mesh3D', {
        name = 'Right',
        position = { 100, 5, 40 },
        size = { 200, 200, 2 },
        color = { 1, 1, 1 },
    })
    local renderer = Renderer.new(resources)
    renderer.targetWidth, renderer.targetHeight = WIDTH, HEIGHT
    local ui = UI.new(WIDTH, HEIGHT, resources):bindWorld(world)
    ui.parent = world._node
    ui.layoutMode = 'Fit'
    local canvas = katsa.graphics.newCanvas(WIDTH, HEIGHT)
    local frame = 0
    local function shot()
        frame = frame + 1
        local picture = renderer:draw(world, camera, frame, true)
        ui.backgroundRenderer, ui.backgroundCanvas = renderer, renderer.canvas
        katsa.graphics.setCanvas(canvas)
        katsa.graphics.clear(0, 0, 0, 1)
        katsa.graphics.draw(picture)
        ui:draw()
        katsa.graphics.setCanvas()
        return canvas:newImageData()
    end
    local function settle()
        shot()
        return shot()
    end
    return { world = world, ui = ui, left = left, settle = settle }
end

function Module.run(self)
    local s = scene()
    local world, ui = s.world, s.ui
    -- 3D: the left wall turns green (unshaded), then a shader on the whole world rotates the
    -- channels of every object: green becomes blue, the grey right wall stays grey.
    local green =
        world:create('Shader3D', { shaderPath = fixtures .. 'green.glsl', zIndex = 0 }, s.left)
    local rotate =
        world:create('Shader3D', { shaderPath = fixtures .. 'rotate3D.glsl', zIndex = 1 })
    -- 2D: a yellow panel in the lower right quarter, inverted by its own effect; a red-up effect on
    -- the whole World2D after it.
    local panel = ui:create('Frame', {
        name = 'Panel',
        position = { 0.5, 0, 0.5, 0 },
        size = { 0.5, 0, 0.5, 0 },
        backgroundColor = { 1, 1, 0 },
    }, ui.content)
    ui:create('Shader2D', { shaderPath = fixtures .. 'invert.glsl' }, panel)
    local screen = ui:create('Shader2D', { shaderPath = fixtures .. 'redUp2D.glsl' }, ui)

    local image = s.settle()
    local lr, lg, lb = rgb(image, 0.25, 0.5)
    local rr, rg, rb = rgb(image, 0.75, 0.25)
    local pr, pg, pb = rgb(image, 0.75, 0.75)
    self:check(
        lr < 0.1 and lg < 0.1 and lb > 0.9,
        ('Shader3D on a mesh, then on the World3D by zIndex: green then rotated to blue (%.2f %.2f %.2f)'):format(
            lr,
            lg,
            lb
        )
    )
    local grey = rr
    self:check(
        grey > 0.2 and near(rr, rg) and near(rg, rb),
        ('A World3D shader reaches the other wall too, which stays grey (%.2f %.2f %.2f)'):format(
            rr,
            rg,
            rb
        )
    )
    self:check(
        pr > 0.9 and pg < 0.1 and pb > 0.9,
        ('The panel effect runs before the World2D effect: yellow inverted to blue, then red up (%.2f %.2f %.2f)'):format(
            pr,
            pg,
            pb
        )
    )

    -- On a layer that reaches the 3D render, the World2D effect also processes the 3D render, with
    -- the Shader3D results already in it.
    world.shaderLayers:add('Screen', 10)
    screen.shaderLayer = 'Screen'
    image = s.settle()
    lr, lg, lb = rgb(image, 0.25, 0.5)
    rr, rg, rb = rgb(image, 0.75, 0.25)
    pr, pg, pb = rgb(image, 0.75, 0.75)
    self:check(
        lr > 0.9 and lg < 0.1 and lb > 0.9,
        ('A World2D effect on a layer reaching Default3D processes the 3D render after its Shader3D (%.2f %.2f %.2f)'):format(
            lr,
            lg,
            lb
        )
    )
    self:check(
        rr > 0.9 and near(rg, grey) and near(rb, grey),
        ('...on both walls (%.2f %.2f %.2f)'):format(rr, rg, rb)
    )
    self:check(
        pr > 0.9 and pg < 0.1 and pb > 0.9,
        ('...and the interface once (%.2f %.2f %.2f)'):format(pr, pg, pb)
    )

    -- The Shader3D order follows zIndex: rotated first, then painted green.
    green.zIndex, rotate.zIndex = 2, 1
    screen.shaderLayer = 'Default2D'
    image = s.settle()
    lr, lg, lb = rgb(image, 0.25, 0.5)
    self:check(
        lr < 0.1 and lg > 0.9 and lb < 0.1,
        ('Swapping zIndex swaps the Shader3D order (%.2f %.2f %.2f)'):format(lr, lg, lb)
    )
    -- A Shader3D layer that does not interact with Default3D wins on its objects: the world shader
    -- no longer touches the left wall.
    world.shaderLayers:add('Paint', 20)
    world.shaderLayers:setInteracts('Paint', 'Default3D', false)
    -- A Shader2D also reaches the 3D render through the layer of any enabled Shader3D it interacts
    -- with; keep Default2D on the interface alone.
    world.shaderLayers:setInteracts('Paint', 'Default2D', false)
    green.shaderLayer = 'Paint'
    green.zIndex = 0
    image = s.settle()
    lr, lg, lb = rgb(image, 0.25, 0.5)
    rr, rg, rb = rgb(image, 0.75, 0.25)
    self:check(
        lr < 0.1 and lg > 0.9 and lb < 0.1 and near(rr, grey) and near(rg, grey),
        ('A non-interacting Shader3D layer replaces the world shader on its object only (%.2f %.2f %.2f; %.2f %.2f)'):format(
            lr,
            lg,
            lb,
            rr,
            rg
        )
    )
    -- The World2D effect on that layer still processes the 3D render: Paint interacts with the
    -- Shader2D layer Screen (a new layer interacts with every layer).
    screen.shaderLayer = 'Screen'
    image = s.settle()
    lr, lg, lb = rgb(image, 0.25, 0.5)
    self:check(
        lr > 0.9 and lg > 0.9 and lb < 0.1,
        ('...and the World2D effect still processes that object (%.2f %.2f %.2f)'):format(
            lr,
            lg,
            lb
        )
    )
    s.world:release()
end

return Module
