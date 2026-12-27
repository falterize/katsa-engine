-- Node properties are declared in the class files (nodes/core/properties.lua): `create` accepts
-- exactly those names and names the closest one on a typo, the Inspector and `clone` read the
-- same list, and descriptions come from the plugins (propertyHints extensions, loaded lazily).
local World = require('source.engine.world.world')
local Node = require('source.engine.nodes')
local Plugins = require('source.engine.plugins')
local Extensions = require('source.engine.plugins.extensions')
local Properties = require('source.engine.nodes.core.properties')
local Schema = require('source.engine.editor.inspectors.schema')

local Module = {}

local function failure(fn)
    local ok, message = pcall(fn)
    return not ok and tostring(message) or nil
end

local function has(list, name)
    for _, item in ipairs(list) do
        if item == name then
            return true
        end
    end
    return false
end

function Module.run(self)
    local world = World.new(self.manager.resources:scope())
    local ui = world:create('World2D', { width = 320, height = 240 })

    -- One curve point holds its value over the whole life, at any time; a bad curve names the
    -- emitter and the curve.
    local Sequence = require('source.engine.animation.clips.sequence')
    local single = { { time = 0.5, value = { 0.6, 0.5, 0.4 } } }
    local held = world:create('ParticleEmitter3D', {
        name = 'Chips',
        rate = 0,
        lifetimeBindings = { color = single },
    })
    local early, late = Sequence.evaluate(single, 0), Sequence.evaluate(single, 1)
    self:check(
        held.lifetimeRamp.bindings.color == single
            and early[1] == 0.6
            and early[3] == 0.4
            and late[1] == 0.6
            and Sequence.evaluate({ { time = 0.3, value = 2 } }, 0.9) == 2,
        'A one-point curve (time 0.5) holds its value from 0 to 1'
    )
    held:destroy()
    local curve = failure(function()
        world:create('ParticleEmitter3D', {
            name = 'Chips',
            rate = 0,
            lifetimeBindings = { color = {} },
        })
    end)
    self:check(
        curve
            and curve:find(
                'Cannot create ParticleEmitter3D "Chips": lifetimeBindings.color: A Ramp needs at least one point',
                1,
                true
            ),
        'An empty lifetime curve names the emitter and the curve: ' .. tostring(curve)
    )

    -- Unknown names.
    local message = failure(function()
        ui:create('Frame', { backgroundColour = { 1, 0, 0 } })
    end)
    self:check(
        message
            and message:find(
                'Cannot create Frame: Frame has no property "backgroundColour"',
                1,
                true
            )
            and message:find('perhaps you meant "backgroundColor"', 1, true),
        'a typo names the closest property: ' .. tostring(message)
    )
    message = failure(function()
        world:create('Mesh3D', { name = 'Crate', colour = { 1, 0, 0 } })
    end)
    self:check(
        message
            and message:find('Cannot create Mesh3D "Crate"', 1, true)
            and message:find('perhaps you meant "color"', 1, true),
        'the node name is part of the message: ' .. tostring(message)
    )
    message = failure(function()
        world:create('PointLight3D', { rotation = { 70, 0, 0 } })
    end)
    self:check(
        message and message:find('(PointLight3D omits it)', 1, true),
        'an omitted property says so: ' .. tostring(message)
    )
    message = failure(function()
        world:create('DirectionalLight3D', { direction = { 0, -1, 0 } })
    end)
    self:check(message ~= nil, 'DirectionalLight3D takes its rotation only')
    message = failure(function()
        ui:create('TextBox', { onSubmit = function() end })
    end)
    self:check(message ~= nil, 'TextBox reports through its signals, not callback properties')
    self:check(failure(function()
        world:create('Node3D', { _note = 'state' })
    end) == nil, 'names starting with _ are the engine own state and pass')

    -- Declarations.
    local Frame = Node.getClass('Frame', world)
    local frameNames = Properties.list(Frame)
    self:check(
        has(frameNames, 'capture')
            and has(frameNames, 'backgroundColor')
            and has(frameNames, 'name'),
        'a class lists its own and inherited properties'
    )
    self:check(
        not has(Properties.list(Node.getClass('UINode', world)), 'backgroundColor'),
        'what is drawn and takes input belongs to Frame, not to UINode'
    )
    local fov = Properties.descriptor(Node.getClass('Camera3D', world), 'fov')
    self:check(
        fov.type == 'number' and fov.min == 1 and fov.max == 179,
        'type and limits live in the class'
    )
    local position = Properties.descriptor(Node.getClass('World3D', world), 'position')
    self:check(
        position.hidden == true and position.type == 'vector3',
        'a refinement hides an inherited property and keeps its type'
    )

    -- The Inspector and clone read the declarations.
    local corner = ui:create('UICorner', {}, ui:create('Frame', {}, ui.content))
    local cornerKeys = Schema.keys(corner, {})
    self:check(
        has(cornerKeys, 'radius')
            and not has(cornerKeys, 'position')
            and not has(cornerKeys, 'zIndex'),
        'a modifier has no rectangle or drawing order of its own'
    )
    local shader = ui:create('Shader2D', {}, ui:create('Frame', {}, ui.content))
    self:check(has(Schema.keys(shader, {}), 'zIndex'), 'Shader2D keeps the zIndex it declares')
    local mesh = world:create('Mesh3D', { surfaceAppearance = { roughness = 0.5 } })
    local appearance = mesh.children and mesh.children[1]
    self:check(
        appearance and appearance:isA('SurfaceAppearance3D') and appearance.roughness == 0.5,
        'a creation-only description still builds its child'
    )
    self:check(
        not has(Schema.keys(mesh, {}), 'surfaceAppearance'),
        'a creation-only property is not an Inspector row'
    )
    self:check(
        require('source.engine.nodes.core.clone').collect(mesh).surfaceAppearance == nil,
        'clone does not copy a creation-only property'
    )

    -- Plugins work together through extensions: modules load only when asked.
    Extensions.add('strictPropertiesProbe', 'probe', {
        module = 'validation.tests.fixtures.extensionProbe',
    }, 'test')
    self:check(
        package.loaded['validation.tests.fixtures.extensionProbe'] == nil,
        'an extension module is not loaded when it is offered'
    )
    local entries = Extensions.modules('strictPropertiesProbe')
    self:check(
        #entries == 1 and entries[1].module.probe == true,
        'Extensions.modules loads it when it is asked for'
    )
    Plugins.activate(world, { 'pathfinding', 'devTools' })
    local entry = Extensions.get('propertyHints', 'pathfinding')
    self:check(
        entry and entry.spec.module == 'source.plugins.world.pathfinding.hints',
        'the short manifest form offers one module named after the plugin'
    )
    world:createPhysics({ backend = 'oimo' })
    local body = world:create('Body3D', { navFloor = 2 })
    self:check(body.navFloor == 2, 'an extension property is accepted by create')
    self:check(
        (Schema.hint(body, 'navFloor') or ''):find('NavMap3D floor', 1, true) ~= nil,
        'a plugin describes the properties it adds'
    )
    self:check(
        (Schema.hint(ui:create('Frame', {}, ui.content), 'capture') or ''):find(
            'pointer input',
            1,
            true
        ) ~= nil,
        'devTools describes the engine classes'
    )
end

return Module
