-- Owns every visual effect module and updates them. Each effect is independent and listens to the
-- game events itself; to add an effect, write a module with `new(state)`, `update(dt)` and
-- `release()` and list it here. Removing a line removes the effect and nothing else breaks.
local Effects = { className = 'Effects' }
Effects.__index = Effects

function Effects.new(state)
    local self = setmetatable({ list = {} }, Effects)
    for _, class in ipairs({ MuzzleFlash, Impacts, Tracers, Shells, Destruction, ScreenFx }) do
        -- SHOTGUN_SKIP=Tracers,Shells leaves the named effects out (to find which one draws what).
        local skip = os.getenv('SHOTGUN_SKIP')
        if not (skip and (',' .. skip .. ','):find(',' .. class.className .. ',', 1, true)) then
            self.list[#self.list + 1] = class.new(state)
        end
    end
    return self
end

function Effects:update(dt, command)
    for _, effect in ipairs(self.list) do
        effect:update(dt, command)
    end
end

function Effects:release()
    for _, effect in ipairs(self.list) do
        effect:release()
    end
end

return Effects
