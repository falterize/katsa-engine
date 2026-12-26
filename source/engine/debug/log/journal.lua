-- Error-only bounded storage: there is no frame polling or tree traversal.
local Describe = require('../../core.util.describe')

local Journal = {}
Journal.__index = Journal

function Journal.new(limit)
    return setmetatable({ entries = {}, limit = limit or 64 }, Journal)
end

-- The console line names the node (path and class) and the script or resource with the message.
local function where(node, script)
    local parts = {}
    if node then
        parts[#parts + 1] = Describe.node(node)
    end
    if script and script ~= '' and not (node and tostring(script) == node.name) then
        parts[#parts + 1] = tostring(script)
    end
    return #parts > 0 and (table.concat(parts, ', ') .. ': ') or ''
end

function Journal:record(system, message, node, script)
    local entry = {
        system = system,
        message = tostring(message),
        node = node and (node.name or node.className) or '',
        path = node and node.getFullName and node:getFullName() or '',
        class = node and node.className or '',
        script = script or '',
        time = katsa.timer.getTime(),
    }
    self.entries[#self.entries + 1] = entry
    local context = where(node, script)
    -- A message that already starts with its file (a compiler or Lua error) is not repeated.
    if script and script ~= '' and entry.message:find(tostring(script), 1, true) == 1 then
        context = where(node, nil)
    end
    katsa.log.error(context .. entry.message, system, true)
    if #self.entries > self.limit then
        table.remove(self.entries, 1)
    end
    return entry
end

-- Warnings go to the console and log only; they are not runtime errors, so they stay out of
-- `entries` (which tests and the diagnostics panel treat as failures).
function Journal:warn(system, message, node)
    local text = where(node, nil) .. tostring(message)
    katsa.log.warn(text, system, false)
    return text
end

function Journal:clear()
    self.entries = {}
end

return Journal
