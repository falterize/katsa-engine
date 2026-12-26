local ipairs = require('source.engine.math.array').ipairs
local pairs = require('source.engine.math.array').pairs
local Policy = require('./bodyPolicy')
local Describe = require('../../../core.util.describe')
local vec, valid, types, observedProperties =
    Policy.vec, Policy.valid, Policy.types, Policy.observedProperties
local BodyProperties = {}
local warnedBullet = false -- the backend cannot sweep bodies; said once per run

function BodyProperties.install(Physics, Body3D)
    function Body3D:set(values)
        if self.space._stepping or self.space._flushing or self.space._querying then
            local copy = {}
            for key, value in pairs(values) do
                copy[key] = value
            end
            self.space.pendingSettings = self.space.pendingSettings or {}
            table.insert(self.space.pendingSettings, { body = self, values = copy })
            return
        end
        if values.type then
            assert(types[values.type] ~= nil, 'Unknown body type')
        end
        if values.isTrigger ~= nil then
            self.isTrigger = values.isTrigger == true
            -- Keep disabled sensors until their pending exit events have been processed.
            self.space.triggerBodies[self] = true
        end
        for key, value in pairs(values) do
            if key == 'density' or key == 'mass' then
                valid(value, 'Body3D.density', 0.00001)
            elseif
                key == 'friction'
                or key == 'restitution'
                or key == 'linearDamping'
                or key == 'angularDamping'
            then
                valid(value, 'Body3D.' .. key, 0)
            end
        end
        for key, value in pairs(values) do
            self.settings[key] = value
        end
        if values.collisionGroup then
            self.group = self.space.collisionGroups:canonical(values.collisionGroup)
        end
        if values.canCollide ~= nil then
            self.canCollide = values.canCollide
        end
        if values.canQuery ~= nil then
            self.canQuery = values.canQuery
        end
        self:refreshFilters()
        for _, shape in ipairs(self.shapes) do
            if values.friction then
                shape.raw:setFriction(values.friction)
            end
            if values.restitution then
                shape.raw:setRestitution(values.restitution)
            end
            if values.density then
                shape.raw:setDensity(values.density)
            end
        end
        if values.gravityScale then
            self.raw:setGravityScale(values.gravityScale)
        end
        if values.linearDamping then
            self.raw:setLinearDamping(values.linearDamping)
        end
        if values.angularDamping then
            self.raw:setAngularDamping(values.angularDamping)
        end
        if values.rotationFactor then
            self.raw:setRotationFactor(vec(values.rotationFactor, 1))
        end
        if values.autoSleep ~= nil then
            self.raw:setAutoSleep(values.autoSleep)
        end
        if values.bullet ~= nil and self.raw.setContinuous then
            self.raw:setContinuous(values.bullet == true)
        elseif values.bullet == true and not warnedBullet then
            warnedBullet = true
            katsa.log.warn('bullet needs the Jolt backend; this one ignores it', 'Physics')
        end
        if values.type then
            assert(types[values.type] ~= nil, 'Unknown body type')
            self.type = values.type
            self.raw:setType(types[values.type])
        end
        if self.settings.mass and self.type == 'Dynamic' then
            self:setMass(self.settings.mass)
        end
        self.space.adapter:applySettings(self, values)
        self.raw:wakeUp()
        if values.type and self._renderPose then
            self:resetRenderPose()
        end
        if self.node._independentBody then
            for key, value in pairs(values) do
                if key == 'type' then
                    self.node.bodyType = value
                else
                    self.node[key] = value
                end
            end
        end
    end

    function Body3D:setMass(value)
        valid(value, 'Body3D.mass', 0.00001)
        if self.space._stepping or self.space._flushing or self.space._querying then
            return self:set({ mass = value })
        end
        if not (self.type == 'Dynamic') then
            error('Custom mass requires a dynamic body, got ' .. Describe.value(self.type))
        end
        self.settings.mass = value
        local data = self.raw:getMassData()
        if not (data.mass > 0) then
            error(
                'Body3D collider must have positive volume before setting mass, got '
                    .. Describe.value(data.mass)
            )
        end
        data.localInertia:scaleEq(value / data.mass)
        data.mass = value
        self.raw:setMassData(data)
    end

    function Body3D:applyProperties()
        -- Observe all inputs before applying: a failed set must retry the complete
        -- delta, and unchanged bodies must not refresh filters or wake the solver.
        local delta = self._observedDelta or {}
        self._observedDelta = delta
        for key in pairs(delta) do
            delta[key] = nil
        end
        for _, key in ipairs(observedProperties) do
            local value = self.properties[key]
            if value ~= nil and self._propertySnapshot[key] ~= value then
                delta[key] = value
            end
        end
        if next(delta) then
            self:set(delta)
            for key, value in pairs(delta) do
                self._propertySnapshot[key] = value
            end
        end
    end
end

return BodyProperties
