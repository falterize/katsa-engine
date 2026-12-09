-- Client side of time: adapts the interpolation delay and draws entities from buffered snapshots.
local Registry = require('../rpc.registry')
local State = require('./state')

local Interpolate = {}

function Interpolate.adaptDelay(self, dt)
    if not self.adaptiveDelay then
        return
    end
    local period = 1 / (self.snapshotRate or 20)
    local floor = math.min(period * 1.25, self.maxInterpolationDelay)
    local target =
        math.max(floor, math.min(self.maxInterpolationDelay, period + 3 * self.jitter + 0.02))
    local delay = self.interpolationDelay
    if target > delay then
        delay = math.min(target, delay + dt * 0.5)
    else
        delay = math.max(target, delay - dt * 0.02)
    end
    self.interpolationDelay = delay
end

function Interpolate.interpolate(self)
    local renderTime = self:getServerTime() - self.interpolationDelay
    local extrapolated = 0
    for _, entity in pairs(self.entities) do
        local definition = entity.definition
        if not (entity.local_ and (definition.simulate or definition.clientAuthoritative)) then
            local buffer = entity.buffer
            local from, to = buffer[1], buffer[#buffer]
            for index = 1, #buffer - 1 do
                if buffer[index + 1].time >= renderTime then
                    from, to = buffer[index], buffer[index + 1]
                    break
                end
            end
            if renderTime > to.time and #buffer >= 2 then
                -- Past the newest snapshot: continue the last movement for a moment.
                from = buffer[#buffer - 1]
            end
            local span = to.time - from.time
            local t = 1
            if span > 0 then
                local limit = 1 + self.maxExtrapolation / span
                t = math.max(0, math.min(limit, (renderTime - from.time) / span))
                if t > 1 then
                    extrapolated = extrapolated + 1
                end
            end
            -- Starving: the render time is already past the newest snapshot, so the entity holds
            -- still until the next one arrives and then jumps.
            -- A parked entity sends nothing (unchanged state), so only count one that was moving.
            local moving = #buffer > 1 and not Registry.sameState(definition, from.state, to.state)
            if moving and renderTime > to.time + 0.02 then
                entity.starvedFor = (entity.starvedFor or 0) + self.frameDelta
                entity.starvedPast = renderTime - to.time
            elseif entity.starvedFor then
                if entity.starvedFor >= State.STARVED_LOG then
                    katsa.log.warn(
                        ('Entity %d held still for %.0f ms (render time %.0f ms past the newest snapshot, %d buffered)'):format(
                            entity.id,
                            entity.starvedFor * 1000,
                            (entity.starvedPast or 0) * 1000,
                            #buffer
                        ),
                        'Net',
                        false
                    )
                end
                entity.starvedFor = nil
            end
            for _, field in ipairs(definition.parsedFields) do
                local a, b = from.state[field.name], to.state[field.name]
                local value
                if a ~= nil and b ~= nil then
                    value = field.type.lerp(a, b, t)
                else
                    value = b or a
                end
                if value ~= nil then
                    Registry.write(definition, entity.object, field.name, value)
                end
            end
        end
    end
    self.extrapolated = extrapolated
end

return Interpolate
