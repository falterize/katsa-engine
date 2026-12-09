-- Reads a file the katsa runtime itself ships (default font, default icon): from the fused host
-- when there is one, otherwise from the repository the runtime was started from.
local RuntimeAsset = {}

-- `relative` is a path from the runtime root, such as 'assets/fonts/engine/DejaVuSans.ttf'.
-- Returns the file contents, or nil when the runtime does not carry it.
function RuntimeAsset.read(relative)
    local host = rawget(_G, 'katsa_host')
    local contents = host and host.read and host.read(relative)
    if contents then
        return contents
    end
    local source = debug.getinfo(1, 'S').source:gsub('^@', '')
    local directory = source:match('^(.*)[/\\][^/\\]*$') or '.'
    local file = io.open(directory .. '/../../../../' .. relative, 'rb')
    if file then
        contents = file:read('*a')
        file:close()
    end
    return contents
end

return RuntimeAsset
