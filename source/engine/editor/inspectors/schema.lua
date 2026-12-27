local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
-- What the Inspector lists and how: the rows of a node come from its class's property declarations
-- (nodes/core/properties.lua); the editor's own targets (Environment settings sections, input
-- panels, a physics body) are described here.
local Schema = {}
local Properties = require('../../nodes.core.properties')
local GroupOptions = require('../../nodes.core.groupOptions')
local bodyOf = require('../../physics.bodyOf')

function Schema.keys(target, fallback)
    local pluginKeys = require('source.engine.plugins').settingsKeys[target]
    if pluginKeys then
        return pluginKeys
    end
    local post = require('source.engine.graphics.post.settings').definition(target._settingsKind)
    if post then
        local result = {}
        for _, key in ipairs(post.keys) do
            if Schema.visible(target, key) then
                result[#result + 1] = key
            end
        end
        return result
    end
    if target._settingsKind == 'Particles' then
        return { 'wind', 'maxParticles', 'collisionBudget', 'fixedDelta', 'maxSteps' }
    end
    if target._settingsKind == 'Debug' then
        return { 'bones', 'wireframe', 'orientation3D' }
    end
    if target._settingsKind == 'World2DDebug' then
        return { 'orientation2D' }
    end
    if target._settingsKind == 'Physics2DDebug' then
        return { 'enabled', 'shapes', 'joints', 'centers', 'velocities', 'contacts' }
    end
    if target._settingsKind == 'Shadows' then
        local result = { 'mode', 'lightSize', 'softnessLimit', 'blockerSearchRadius' }
        for _, key in ipairs(fallback) do
            if
                key ~= 'mode'
                and key ~= 'lightSize'
                and key ~= 'softnessLimit'
                and key ~= 'blockerSearchRadius'
            then
                result[#result + 1] = key
            end
        end
        for i = #result, 1, -1 do
            if not Schema.visible(target, result[i]) then
                table.remove(result, i)
            end
        end
        return result
    end
    if target._settingsKind == 'Sky' then
        return { 'enabled', 'texture', 'pixelate', 'layout', 'yaw', 'color', 'brightness' }
    end
    if target.emitters and target.collisionBudget then
        return { 'wind', 'maxParticles', 'collisionBudget', 'fixedDelta', 'maxSteps' }
    end
    if target._inputKind == 'Joystick' then
        return { 'x', 'y', 'radius' }
    elseif target._inputKind == 'Input' then
        return { 'sensitivity', 'speed', 'verticalSpeed' }
    end
    if target._body then
        local keys = {
            'type',
            'density',
            'friction',
            'restitution',
            'linearDamping',
            'angularDamping',
            'gravityScale',
            'autoSleep',
            'isTrigger',
            'canCollide',
            'canQuery',
            'collisionGroup',
        }
        for i = #keys, 1, -1 do
            if not Schema.visible(target, keys[i]) then
                table.remove(keys, i)
            end
        end
        return keys
    end
    if not target._class then
        return fallback
    end
    local keys = Properties.list(target._class)
    for i = #keys, 1, -1 do
        if Schema.descriptor(target, keys[i]).createOnly or not Schema.visible(target, keys[i]) then
            table.remove(keys, i)
        end
    end
    return keys
end

-- Strict component check: a class-based node only accepts the properties its own class chain
-- declares. Special inspector targets (settings, bodies, inputs, modifiers) list their own keys.
function Schema.hasProperty(target, key)
    if
        not target._class
        or target._settingsKind
        or target._body
        or target._inputKind
        or target.emitters
        or target.modifier
    then
        return true
    end
    for _, name in ipairs(Schema.keys(target, {})) do
        if name == key then
            return true
        end
    end
    return false
end

function Schema.options(target, key)
    local options = Schema.descriptor(target, key).options
    if type(options) == 'function' then
        -- Dynamic lists (the bones of a model, the groups of a world) may be empty: no list means
        -- a free text field.
        options = options(target)
        return options and #options > 0 and options or nil
    end
    if options then
        return options
    end
    -- The editor's own targets: a physics body and the Environment settings sections.
    if target._body and key == 'collisionGroup' then
        return GroupOptions.collision(target._body.node or target)
    end
    if target._body and key == 'type' then
        return { 'Dynamic', 'Static', 'Kinematic' }
    end
    if key == 'poseMode' then
        return { 'Render', 'Solver', 'Both' }
    end
    if key == 'mode' and target._settingsKind then
        return { 'Exponential', 'Linear' }
    end
end

function Schema.colorMaximum(target, key)
    if not (key:find('Color') or key == 'color' or key == 'ambient') then
        return
    end
    if target._colorMaximum then
        return target._colorMaximum
    end
    return target.isA
            and (target:isA('UINode') or target:isA('Mesh3D') or target:isA('Decal3D'))
            and 1
        or key:find('Color') and 1
        or 255
end

function Schema.reason(target, key)
    if Schema.descriptor(target, key).readOnly then
        return 'Reported by the runtime.'
    end
    if target.isA and target:isA('SurfaceUI') and key == 'sizeMode' then
        return 'SurfaceUI uses local surface units.'
    end
    if key == 'layoutStatus' then
        return 'Reported by responsive layout; authored Size is preserved.'
    end
    if key == 'parent' then
        return 'Use the hierarchy API to reparent nodes.'
    end
    if target.replica == true and key == 'replicated' then
        return 'A client copy; the server owns this flag.'
    end
    if target.replica == true then
        for _, name in ipairs(rawget(target, 'replicatedProperties') or {}) do
            if name == key then
                return 'Replicated: the server owns this value.'
            end
        end
    end
    if key == 'supportStatus' then
        return 'Reported by the spatial support validator.'
    end
    if key == 'status' or key == 'effectType' or key == 'actualMSAA' then
        return 'Reported by the runtime.'
    end
    if bodyOf(target) and (key == 'size' or key == 'scale') then
        return 'Rebuild the rigid body to change collider dimensions.'
    end
    if
        target.isA
        and target:isA('World3D')
        and ({ position = true, rotation = true, scale = true })[key]
    then
        return 'World3D defines the fixed physics coordinate system.'
    end
end
function Schema.descriptor(target, key)
    local post = require('source.engine.graphics.post.settings').definition(target._settingsKind)
    if post then
        return post.descriptors[key] or {}
    end
    if key == 'screenSpaceAA' and target.msaa ~= nil then
        return {
            options = require('source.engine.graphics.post.settings').antialiasing,
        }
    end
    if target._settingsKind == 'Shadows' then
        if key == 'filterSamples' then
            return {
                visibleWhen = { key = 'mode', equals = 'Standard' },
            }
        end
        if key == 'mode' then
            return { options = { 'Standard', 'Realistic' } }
        end
        if key == 'lightSize' then
            return {
                min = 0,
                max = 0.25,
                visibleWhen = { key = 'mode', equals = 'Realistic' },
            }
        end
        if key == 'softnessLimit' then
            return { min = 1, max = 16 }
        end
        if key == 'blockerSearchRadius' then
            return {
                min = 1,
                max = 12,
                visibleWhen = { key = 'mode', equals = 'Realistic' },
            }
        end
    end
    if target._settingsKind == 'Sky' then
        if key == 'texture' then
            return {}
        end
        if key == 'pixelate' then
            return {}
        end
        if key == 'layout' then
            return { options = { 'Cross', 'Panorama' } }
        end
        if key == 'yaw' then
            return {}
        end
    end
    return target._class and Properties.descriptor(target._class, key) or {}
end

function Schema.visible(target, key)
    local descriptor = Schema.descriptor(target, key)
    if descriptor.hidden then
        return false
    end
    local rule = descriptor.visibleWhen
    -- A physics body target shows the mass settings only while it is Dynamic (a node class says
    -- the same with visibleWhen).
    if
        target._body
        and ({
            mass = true,
            density = true,
            gravityScale = true,
            linearDamping = true,
            angularDamping = true,
            autoSleep = true,
        })[key]
    then
        return target._body.type == 'Dynamic'
    end
    if not rule then
        return true
    end
    if type(rule) == 'function' then
        return rule(target)
    end

    local function matches(r)
        if r.present then
            return target[r.key] ~= nil
        end
        if r.oneOf then
            for _, v in ipairs(r.oneOf) do
                if target[r.key] == v then
                    return true
                end
            end
            return false
        end
        return target[r.key] == r.equals
    end
    if rule.key then
        return matches(rule)
    end
    for _, r in ipairs(rule) do
        if not matches(r) then
            return false
        end
    end
    return true
end

function Schema.signature(target)
    local text = table.concat(Schema.keys(target, {}) or {}, '|')
    -- The replicatedProperties row exists only while the node is replicated (or a replica): the
    -- Inspector must rebuild when that is switched at run time.
    if rawget(target, 'replicated') == true or rawget(target, 'replica') then
        text = text .. '|replicatedProperties'
    end
    if target._node and target.getAttributeNames then
        -- Attributes appear, disappear or change type at run time.
        for _, name in ipairs(target:getAttributeNames()) do
            text = text
                .. '|@'
                .. name
                .. ':'
                .. (target:isAttributeReference(name) and 'node' or type(target:getAttribute(name)))
        end
    end
    return text
end

-- The text of the Inspector's hint popup, from the enabled plugins (editor/inspectors/hints.lua).
function Schema.hint(target, key)
    return require('source.engine.editor.inspectors.hints').get(
        target,
        key,
        Schema.descriptor(target, key).hint
    )
end

-- The hint of one of the Inspector's own rows (tags, attributes, blend shapes ...).
function Schema.rowHint(name)
    return require('source.engine.editor.inspectors.hints').row(name)
end

return Schema
