local Describe = require('../../../core.util.describe')
local Polygon = {}

function Polygon.flatten(values)
    if not (type(values) == 'table') then
        error('Expected a table of 2D points, got ' .. Describe.value(values))
    end
    local result = {}
    if type(values[1]) == 'table' or type(values[1]) == 'userdata' then
        for _, point in ipairs(values) do
            result[#result + 1], result[#result + 2] = point[1], point[2]
        end
    else
        for i = 1, #values do
            result[i] = values[i]
        end
    end
    if not (#result >= 6 and #result % 2 == 0) then
        error('A polygon requires at least three 2D points, got ' .. #result .. ' items')
    end
    for _, value in ipairs(result) do
        assert(
            type(value) == 'number' and value == value and math.abs(value) < math.huge,
            'Polygon points must be finite numbers'
        )
    end
    return result
end

function Polygon.parts(values)
    local flat = Polygon.flatten(values)
    local sign, convex = 0, true
    for i = 1, #flat, 2 do
        local j, k = (i + 1) % #flat + 1, (i + 3) % #flat + 1
        local cross = (flat[j] - flat[i]) * (flat[k + 1] - flat[j + 1])
            - (flat[j + 1] - flat[i + 1]) * (flat[k] - flat[j])
        if math.abs(cross) > 0.000001 then
            local current = cross > 0 and 1 or -1
            if sign ~= 0 and sign ~= current then
                convex = false
            end
            sign = current
        end
    end
    if not (sign ~= 0) then
        error('Polygon points are collinear, got ' .. Describe.value(sign))
    end
    if convex and #flat <= 16 then
        return { flat }
    end
    return katsa.math.triangulate(flat)
end

return Polygon
