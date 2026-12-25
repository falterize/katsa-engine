-- glTF stores file references as URIs (RFC 3986): `my%20texture.png` is the file
-- `my texture.png`. Every relative URI goes through here before it becomes a path.
local Uri = {}

-- The path of a relative URI beside the glTF file in `directory`.
function Uri.path(directory, uri)
    local decoded = uri:gsub('%%(%x%x)', function(hex)
        return string.char(tonumber(hex, 16))
    end)
    return directory .. decoded
end

return Uri
