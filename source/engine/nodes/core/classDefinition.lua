local ValueTypes = require('../../math.valueTypes')
local PropertyChanges = require('./propertyChanges')
local Describe = require('../../core.util.describe')

local spatialKeys =
    { position = true, rotation = true, scale = true, size = true, spatialPosition = true }
local ClassDefinition = {}

-- Live runtime state (`class.computed[key] = {get, set}`) and signals (`class.signalSet[name]`, see
-- nodes/core/signals.lua; read-only), looked up through the base classes: a subclass that defines
-- its own table (Body3D) still has the ones its bases define (Node3D).
local function computedEntry(class, key)
    while class do
        local computed = rawget(class, 'computed')
        local entry = computed and computed[key]
        if entry then
            return entry
        end
        local signals = rawget(class, 'signalSet')
        entry = signals and signals[key]
        if entry then
            return entry
        end
        class = rawget(class, 'base')
    end
end

function ClassDefinition.install(Node)
    function Node.define(name, base, registry)
        local classes = registry or Node.classes
        if not (type(name) == 'string' and not classes[name]) then
            error('Duplicate or invalid node class: ' .. tostring(name))
        end
        base = type(base) == 'string'
                and assert(classes[base] or Node.classes[base], 'Unknown base class: ' .. base)
            or base
        local class = { name = name, base = base }
        class._types = { [name] = true }
        local ancestor = base
        while ancestor do
            class._types[ancestor.name] = true
            ancestor = ancestor.base
        end
        setmetatable(class, { __index = base })
        local spatial = class._types.Node3D
        local trackable = spatial or class._types.SurfaceAppearance3D
        class.instanceMetatable = {
            __index = function(instance, key)
                -- Internal cache misses still inherit private class defaults, but
                -- never need public property, alias or setter resolution.
                if type(key) == 'string' and key:byte() == 95 then
                    return class[key]
                end
                if spatial and spatialKeys[key] then
                    local typed = rawget(instance, '_typedValues')
                    local value = typed and typed[key]
                    if value ~= nil then
                        return value
                    end
                end
                local method = class[key]
                if type(method) == 'function' then
                    return method
                end
                if class.name == 'AnimationTrack' and key == 'priority' then
                    return instance.order
                end
                local observed = trackable and rawget(instance, '_observedValues')
                if observed and observed[key] ~= nil then
                    return observed[key]
                end
                local typed = rawget(instance, '_typedValues')
                if typed and typed[key] ~= nil then
                    return typed[key]
                end
                local vectors = rawget(instance, '_billboardVectors')
                if vectors and vectors[key] then
                    return vectors[key]
                end
                if key == 'debug' and class.name == 'World2D' then
                    return instance.environment and instance.environment.debug
                end
                if key == 'TimeScale' then
                    return instance.timeScale
                end
                if key == 'Pixelate' then
                    return instance.pixelate
                end
                if
                    (key == 'currentCamera' or key == 'CurrentCamera')
                    and (class.name == 'World3D' or class.name == 'World2D')
                then
                    if class.name == 'World2D' then
                        return rawget(instance, '_currentCamera')
                    end
                    return instance._world and instance._world.activeCamera
                end
                if key == 'playing' and instance.setPlaying then
                    return rawget(instance, '_playing') or false
                end
                if key == 'enabled' and instance.getEnabled then
                    return instance:getEnabled()
                end
                if key == 'adornee' and instance.setAdornee then
                    return rawget(instance, '_adornee')
                end
                if key == 'parent' then
                    return rawget(instance, '_parent')
                end
                -- Live runtime state such as Body velocity: `class.computed[key] = {get, set}`.
                local entry = computedEntry(class, key)
                if entry then
                    return entry.get(instance)
                end
                return class[key]
            end,
            __newindex = function(instance, key, value)
                -- Engine cache writes never invoke authored vector conversion or setters.
                if type(key) == 'string' and key:byte() == 95 then
                    rawset(instance, key, value)
                    return
                end
                if class.name == 'AnimationTrack' and key == 'priority' then
                    key = 'order'
                end
                local entry = computedEntry(class, key)
                if entry then
                    if not entry.set then
                        error(
                            ('%s.%s is read-only (on %s)'):format(
                                class.name,
                                tostring(key),
                                Describe.node(instance)
                            )
                        )
                    end
                    entry.set(instance, value)
                    return
                end
                if key == 'debug' and class.name == 'World2D' and instance.environment then
                    instance.environment.debug = value
                    return
                end
                if key == 'TimeScale' then
                    key = 'timeScale'
                end
                if key == 'Pixelate' then
                    key = 'pixelate'
                end
                local observed = trackable and rawget(instance, '_observedFields')
                if observed and observed[key] and key ~= 'parent' then
                    PropertyChanges.set(instance, key, value)
                    return
                end
                local typed = rawget(instance, '_typedValues')
                local kind = typed and ValueTypes.kind(instance, key)
                if kind then
                    ValueTypes.assign(instance, key, value, kind)
                    return
                end
                local vectors = rawget(instance, '_billboardVectors')
                if vectors and vectors[key] then
                    require('source.engine.core.util.validate').vector(
                        value,
                        'BillboardUI.' .. key,
                        3
                    )
                    if not (#value == 3) then
                        error('BillboardUI.' .. key .. ' requires three components')
                    end
                    local Managed = require('source.engine.math.managedValue')
                    Managed.unbind(vectors[key], instance)
                    vectors[key] = Managed.bind(
                        require('source.engine.math.vector3').fromArray(value),
                        instance
                    )
                    rawset(
                        instance,
                        '_propertyRevision',
                        (rawget(instance, '_propertyRevision') or 0) + 1
                    )
                    return
                end
                if
                    (key == 'currentCamera' or key == 'CurrentCamera')
                    and (class.name == 'World3D' or class.name == 'World2D')
                then
                    instance:setCurrentCamera(value)
                    return
                end
                if key == 'playing' and instance.setPlaying then
                    instance:setPlaying(value)
                    return
                end
                if key == 'enabled' and instance.setEnabled then
                    instance:setEnabled(value)
                    return
                end
                if key == 'adornee' and instance.setAdornee then
                    instance:setAdornee(value)
                elseif key == 'parent' then
                    instance:setParent(value)
                else
                    -- A key that was absent is now set: a scanned UI node must rebuild its key
                    -- list (ui/layout/changeTracking.lua).
                    if rawget(instance, '_snapshot') then
                        rawset(instance, '_watchDirty', true)
                    end
                    rawset(instance, key, value)
                end
            end,
        }
        classes[name] = class
        return class
    end
end

return ClassDefinition
