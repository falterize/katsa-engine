-- Fade curves shared by Transition and StateMachine: a name or a function of 0..1.
local Curves = {}

local named = {
    Linear = function(t)
        return t
    end,
    Smooth = function(t)
        return t * t * (3 - 2 * t)
    end,
    EaseIn = function(t)
        return t * t
    end,
    EaseOut = function(t)
        return 1 - (1 - t) * (1 - t)
    end,
}

Curves.names = { 'Linear', 'Smooth', 'EaseIn', 'EaseOut' }

function Curves.get(curve)
    curve = curve or 'Linear'
    if type(curve) == 'function' then
        return curve
    end
    return assert(named[curve], 'Unknown curve: ' .. tostring(curve))
end

return Curves
