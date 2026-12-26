-- All the targets of the arena: builds them from the layout, routes pellet hits to the right one,
-- keeps the score and updates them each frame. The only link between combat and targets is the
-- `pelletHit` event.
local TargetField = { className = 'TargetField' }
TargetField.__index = TargetField

function TargetField.new(world, events)
    local self = setmetatable({
        world = world,
        events = events,
        targets = {},
                score = 0,
        destroyed = 0,
    }, TargetField)
    for index, entry in ipairs(ArenaLayout.targets) do
        self.targets[#self.targets + 1] = Target.new(world, events, entry, index)
    end
    events:on('pelletHit', function(hit)
        self:onHit(hit)
    end)
    events:on('targetDestroyed', function(target)
        self.score = self.score + target.kind.score
        self.destroyed = self.destroyed + 1
        events:emit('scoreChanged', self.score, self.destroyed)
    end)
    return self
end

-- A node that was hit may be the body or one of its children.
local function owner(self, node)
    local current = node
    while current do
        local name = current.name
        if name and name:sub(1, 6) == 'Target' then
            return self.targets[tonumber(name:sub(7))]
        end
        current = current.parent
    end
end

function TargetField:onHit(hit)
    local target = owner(self, hit.node)
    if target then
        hit.target = target
        target:damage(hit.damage, hit)
    end
end

function TargetField:update(dt)
    for _, target in ipairs(self.targets) do
        target:update(dt)
    end
end

-- Brings every destroyed target back at once.
function TargetField:respawnAll()
    for _, target in ipairs(self.targets) do
        if not target.alive then
            target.fall = nil
            target:respawn()
        end
    end
end

function TargetField:release()
    for _, target in ipairs(self.targets) do
        target:release()
    end
end

return TargetField
