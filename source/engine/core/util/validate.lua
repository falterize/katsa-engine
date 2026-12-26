local Array = require('../../math.array')
local Describe = require('./describe')

local Validate = {}

function Validate.number(value, name, minimum, maximum)
    if type(value) ~= 'number' or value ~= value or math.abs(value) == math.huge then
        error(name .. ' must be a finite number, got ' .. Describe.value(value), 2)
    end
    if minimum and value < minimum then
        error(name .. ' must be at least ' .. tostring(minimum) .. ', got ' .. tostring(value), 2)
    end
    if maximum and value > maximum then
        error(name .. ' must be at most ' .. tostring(maximum) .. ', got ' .. tostring(value), 2)
    end
    return value
end

function Validate.vector(value, name, count)
    if not Array.is(value) then
        error(
            ('%s must be a table of %d numbers, got %s'):format(name, count, Describe.value(value)),
            2
        )
    end
    for i = 1, count do
        local component = value[i]
        if
            type(component) ~= 'number'
            or component ~= component
            or math.abs(component) == math.huge
        then
            Validate.number(component, name .. '[' .. i .. ']')
        end
    end
end

return Validate
