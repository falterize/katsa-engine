-- The text of a string or of a colored-text table ({ color, 'text', ... }).
local function plain(text)
    if type(text) == 'table' then
        local parts = {}
        for i = 1, #text do
            if type(text[i]) == 'string' then
                parts[#parts + 1] = text[i]
            end
        end
        return table.concat(parts)
    end
    return tostring(text)
end

return plain
