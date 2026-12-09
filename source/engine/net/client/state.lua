-- Client mirror helpers shared by receiving, interpolation and disconnecting.
local State = {}

State.BUFFER_SECONDS = 1.5
State.SLOW_SNAPSHOT_GAP = 0.15 -- seconds between two received snapshots that is worth a log line
State.STARVED_LOG = 0.1 -- seconds an entity had nothing newer than the render time

function State.noteServerTime(self, serverTime)
    local offset = serverTime - self.clock
    if not self.timeOffset then
        self.timeOffset = offset
    else
        -- Smooth against jitter, but follow the server if it drifts.
        self.timeOffset = self.timeOffset + (offset - self.timeOffset) * 0.1
    end
end

function State.removeEntity(self, netId)
    local entity = self.entities[netId]
    if entity then
        self.entities[netId] = nil
        self.entityRemoved:fire(entity.object, entity.kind, netId)
        if entity.definition.destroy then
            entity.definition.destroy(entity.object)
        end
    end
end

return State
