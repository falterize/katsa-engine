-- Running the desktop helpers (zenity, kdialog, osascript, notify-send) and reading their output.
local Shell = {}

function Shell.quote(text)
    return "'" .. (tostring(text):gsub("'", "'\\''")) .. "'"
end

-- Runs a command line and returns everything it printed, or nil when it could not start.
function Shell.run(command)
    local pipe = io.popen(command .. ' 2>/dev/null', 'r')
    if not pipe then
        return nil
    end
    local output = pipe:read('*a') or ''
    pipe:close()
    return output
end

function Shell.exists(name)
    local output = Shell.run('command -v ' .. Shell.quote(name))
    return output ~= nil and output:match('%S') ~= nil
end

function Shell.lines(output)
    local list = {}
    for line in (output or ''):gmatch('[^\r\n]+') do
        list[#list + 1] = line
    end
    return list
end

return Shell
