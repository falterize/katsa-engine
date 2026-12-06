-- File filters in Godot's notation: 'Name' is optional and follows a semicolon, patterns are
-- separated by commas: '*.png, *.jpg ; Images', '*.txt', '*'. A third part (a MIME type) is ignored.
-- The older { 'Name', 'png;jpg' } pairs are accepted too and converted.
local Filters = {}

local function trim(text)
    return (text:gsub('^%s+', ''):gsub('%s+$', ''))
end

local function pattern(text)
    text = trim(text)
    if text == '*' or text == '*.*' then
        return '*'
    end
    return '*.' .. text:gsub('^%*?%.?', '')
end

-- Returns a list of { name = string, patterns = { '*.png', ... } }. A pattern '*' means "any file".
function Filters.parse(filters)
    local list = {}
    for _, filter in ipairs(filters or {}) do
        local patterns, name = {}, nil
        if type(filter) == 'table' then
            name = filter[1]
            for part in tostring(filter[2] or '*'):gmatch('[^;,]+') do
                patterns[#patterns + 1] = pattern(part)
            end
        else
            local first, second = tostring(filter):match('^([^;]*);?([^;]*)')
            name = trim(second or '')
            for part in first:gmatch('[^,]+') do
                if trim(part) ~= '' then
                    patterns[#patterns + 1] = pattern(part)
                end
            end
        end
        if #patterns > 0 then
            list[#list + 1] = { name = (name and name ~= '') and name or table.concat(patterns, ', '), patterns = patterns }
        end
    end
    return list
end

-- The file extensions of every filter ('png', 'jpg'), or nil when any file is allowed.
function Filters.extensions(list)
    local result = {}
    for _, filter in ipairs(list) do
        for _, item in ipairs(filter.patterns) do
            if item == '*' then
                return nil
            end
            result[#result + 1] = item:sub(3)
        end
    end
    return #result > 0 and result or nil
end

return Filters
