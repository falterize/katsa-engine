-- Console export: JSON, CSV or plain-text (`log`) snapshots of katsa.log entries, written to `logs/`
-- in the save directory. Serialization is manual and never runs while idle.
local Json = require('vendor.json')
local Csv = require('./csv')
local Version = require('../../core.version')

local Export = {}
local columns = { 'id', 'utc', 'time', 'level', 'source', 'message' }

function Export.build(entries, format)
    if format == 'json' then
        local rows = {}
        for index, entry in ipairs(entries) do
            rows[index] = {
                id = entry.id,
                utc = entry.utc,
                time = entry.time,
                level = entry.level,
                source = entry.source,
                message = entry.message,
            }
        end
        return Json.encode({ schema = 1, app_version = Version.value, entries = rows })
    elseif format == 'csv' then
        local lines = { table.concat(columns, ',') }
        for _, entry in ipairs(entries) do
            local values = {}
            for index, name in ipairs(columns) do
                values[index] = entry[name]
            end
            lines[#lines + 1] = Csv.row(values, #columns)
        end
        return table.concat(lines, '\r\n') .. '\r\n'
    elseif format == 'log' then
        return Export.text(entries) .. '\n'
    end
    error('Unknown log export format: ' .. tostring(format) .. ' (json, csv or log)')
end

-- Plain text, one line per entry, for the clipboard and the failure screens.
function Export.text(entries)
    local lines = {}
    for index, entry in ipairs(entries) do
        lines[index] = string.format('[%s] %8.2f  %s', entry.level, entry.time, entry.message)
    end
    return table.concat(lines, '\n')
end

-- The last `count` lines of a text, each cut to one screen line.
function Export.tail(text, count)
    local lines = {}
    for line in text:gmatch('[^\n]+') do
        lines[#lines + 1] = #line > 70 and (line:sub(1, 67) .. '...') or line
    end
    return table.concat(lines, '\n', math.max(1, #lines - count + 1), #lines)
end

-- Copies the (filtered) log to the system clipboard; returns how many entries were copied.
function Export.copy(entries)
    katsa.system.setClipboardText(Export.text(entries))
    return #entries
end

function Export.save(entries, format)
    local data = Export.build(entries, format)
    assert(katsa.filesystem.createDirectory('logs'), 'Could not create the logs directory')
    local stem = 'logs/console-' .. os.date('!%Y%m%dT%H%M%SZ')
    local path, index = stem .. '.' .. format, 1
    while katsa.filesystem.getInfo(path) do
        path = stem .. '-' .. index .. '.' .. format
        index = index + 1
    end
    assert(katsa.filesystem.write(path, data))
    return path
end

return Export
